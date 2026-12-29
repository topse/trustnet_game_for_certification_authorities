import 'dart:convert';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:trustnet_shared/trustnet_shared.dart' show SideTaskKind;

import '../domain/game/game.dart';
import '../domain/pki/pki.dart';
import 'step_random.dart';

/// Everything the game gets from outside. During a step time stands still and
/// what comes in is recorded; when the step is replayed, the same comes in
/// again and nothing outside is touched.
class StepInputs {
  StepInputs({
    required this._keys,
    required this._draws,
    required Authorities authorities,
  }) {
    this.authorities = _signingThrough(authorities);
  }

  final KeySource _keys;
  final SideTaskDraws _draws;

  DateTime _at = DateTime.utc(0);

  /// When the running step or the one before takes place.
  DateTime get at => _at;

  late final Clock clock = Clock(() => _at);
  final StepRandom random = StepRandom();
  late final KeySource keys = _StepKeys(this);
  late final SideTaskDraws draws = _StepDraws(this);

  /// Their signatures are inputs as well: calculating them again would take
  /// more than half the time of a replay.
  late final Authorities authorities;

  /// Null unless a recorded step is replayed.
  _Record? _replayed;
  _Record _record = _Record();

  /// Hashes of what was signed: a replay that signs something else must not go
  /// unnoticed.
  final _signed = <String>[];

  /// Begins a step, with the inputs [recorded] for it if it is replayed.
  void open(DateTime at, Uint8List seed, {String? recorded}) {
    _at = at;
    random.open(seed);
    _record = _Record();
    _signed.clear();
    _replayed = recorded == null ? null : _Record.fromJson(recorded);
  }

  /// Ends the step.
  void close() => random.close();

  /// Whether the step has used up anything.
  bool get used =>
      random.drawn > 0 ||
      _record.keys.any((key) => key != null) ||
      _record.draws.isNotEmpty ||
      _record.signatures.isNotEmpty;

  /// What came in, as JSON.
  String get recorded => _record.toJson();

  /// How the game has used its inputs. A replay has to match in it.
  String get usage => [random.drawn, ..._signed].join(' ');

  /// What comes in or is counted without a step is missing in the replay.
  void _requireStep() {
    if (!random.isOpen) throw StateError('Inputs used outside of a step.');
  }

  T _take<T>(List<T> Function(_Record) list, T Function() fromOutside) {
    _requireStep();
    final position = list(_record).length;
    final replayed = _replayed;
    final value = replayed == null ? fromOutside() : list(replayed)[position];
    list(_record).add(value);
    return value;
  }

  PrivateKey? _takeKey() {
    // None arrives during a step. A place that waits asks several times, and a
    // request that is refused must not leave its own share in the record.
    if (_record.keys case [..., null]) return null;
    PrivateKey? taken;
    final encoded = _take((record) => record.keys, () {
      taken = _keys.take();
      return switch (taken) {
        null => null,
        final key => base64.encode(key.encoded),
      };
    });
    if (encoded == null) return null;
    return (taken ?? readPrivateKey(base64.decode(encoded))).signingThrough(
      _sign,
    );
  }

  Uint8List _sign(Uint8List content, Uint8List Function() calculate) {
    _requireStep();
    _signed.add(base64.encode(sha256(content)));
    Uint8List? calculated;
    final encoded = _take(
      (record) => record.signatures,
      () => base64.encode(calculated = calculate()),
    );
    return calculated ?? base64.decode(encoded);
  }

  Authorities _signingThrough(Authorities all) {
    Authority through(Authority authority) => (
      certificate: authority.certificate,
      key: authority.key.signingThrough(_sign),
    );
    return Authorities(
      root: through(all.root),
      neighbours: {
        for (final MapEntry(:key, :value) in all.neighbours.entries)
          key: through(value),
      },
      foreignRoot: through(all.foreignRoot),
      foreignCa: through(all.foreignCa),
      sampleChain: (
        root: through(all.sampleChain.root),
        ca: through(all.sampleChain.ca),
        server: through(all.sampleChain.server),
      ),
    );
  }
}

/// The inputs of one step in the order in which they were asked for.
class _Record {
  _Record() : keys = [], draws = [], signatures = [];

  factory _Record.fromJson(String json) {
    final map = jsonDecode(json) as Map<String, Object?>;
    List<T> list<T>(String name) =>
        ((map[name] ?? const <Object?>[]) as List).cast<T>();
    return _Record._(list('keys'), list('draws'), list('signatures'));
  }

  _Record._(this.keys, this.draws, this.signatures);

  /// PKCS#8 in Base64; null where none was ready.
  final List<String?> keys;

  /// How often the kinds asked for had been drawn.
  final List<int> draws;

  /// In Base64.
  final List<String> signatures;

  String toJson() => jsonEncode({
    if (keys.isNotEmpty) 'keys': keys,
    if (draws.isNotEmpty) 'draws': draws,
    if (signatures.isNotEmpty) 'signatures': signatures,
  });
}

class _StepKeys implements KeySource {
  _StepKeys(this._inputs);

  final StepInputs _inputs;

  /// A place that waits for a key asks whenever the game is looked at. One that
  /// has arrived belongs to the next step.
  @override
  PrivateKey? take() => _inputs.random.isOpen ? _inputs._takeKey() : null;

  @override
  Stream<void> get arrivals => _inputs._keys.arrivals;
}

class _StepDraws implements SideTaskDraws {
  _StepDraws(this._inputs);

  final StepInputs _inputs;

  @override
  int countOf(SideTaskKind kind) => _inputs._take(
    (record) => record.draws,
    () => _inputs._draws.countOf(kind),
  );

  /// A draw that is replayed has been counted already.
  @override
  void add(SideTaskKind kind) {
    _inputs._requireStep();
    if (_inputs._replayed == null) _inputs._draws.add(kind);
  }
}
