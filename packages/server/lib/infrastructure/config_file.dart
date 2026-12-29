import 'dart:convert';
import 'dart:io';

import 'package:trustnet_shared/trustnet_shared.dart'
    show GameSettings, SideTaskMode;
import 'package:yaml/yaml.dart';

import '../domain/game/game_config.dart';
import '../domain/game/revocation_list.dart' show revocationRound;

/// Why the configuration file can't be used, in words for the facilitator.
class ConfigFileException implements Exception {
  const ConfigFileException(this.message, {required this.invalid});

  final String message;

  /// Whether the content is at fault, not the access.
  final bool invalid;

  @override
  String toString() => message;
}

/// Reads the game's numbers from the YAML file at [path]. A value the file
/// leaves out keeps its default, and so do all of them if an [optional] file
/// is not there.
GameConfig readConfigFile(String path, {bool optional = false}) {
  final String text;
  try {
    final file = File(path);
    if (optional &&
        FileSystemEntity.typeSync(path) == FileSystemEntityType.notFound) {
      return const GameConfig();
    }
    text = utf8.decode(file.readAsBytesSync());
  } on FileSystemException catch (error) {
    throw ConfigFileException(
      'Die Konfigurationsdatei "$path" lässt sich nicht lesen: '
      '${error.osError?.message.trim() ?? error.message}.',
      invalid: false,
    );
  } on FormatException {
    throw ConfigFileException(
      'Die Konfigurationsdatei "$path" ist kein UTF-8-Text.',
      invalid: true,
    );
  }

  final YamlNode document;
  try {
    document = loadYamlNode(text);
  } on YamlException catch (error) {
    final line = error.span?.start.line;
    throw ConfigFileException(
      'Die Konfigurationsdatei "$path" ist kein gültiges YAML'
      '${line == null ? '' : ' (Zeile ${line + 1})'}: ${error.message}',
      invalid: true,
    );
  }
  return _read(
    _Section(path, document, line: document.span.start.line, leaves: {}),
  );
}

/// Every key the file may have, those of a section as `section.key`.
Set<String> get configFileKeys {
  final empty = _Section('', YamlScalar.wrap(null), line: 0, leaves: {});
  _read(empty);
  return empty.leaves;
}

GameConfig _read(_Section file) {
  const defaults = GameConfig();
  Duration minutes(String key, Duration fallback) =>
      Duration(minutes: file.number(key, fallback.inMinutes, min: 1));

  final roundDuration = Duration(
    minutes: file.number(
      'roundDurationMinutes',
      defaults.roundDuration.inMinutes,
      min: GameSettings.minRoundMinutes,
      max: GameSettings.maxRoundMinutes,
    ),
  );
  final roundCount = file.number(
    'roundCount',
    defaults.roundCount,
    min: 1,
    max: 4,
  );
  final config = GameConfig(
    roundDuration: roundDuration,
    extension: minutes('extensionMinutes', defaults.extension),
    roundCount: roundCount,
    slotsPerDesk: file.number(
      'slotsPerDesk',
      defaults.slotsPerDesk,
      min: 1,
      max: 6,
    ),
    refillDelay: Duration(
      seconds: file.number(
        'refillDelaySeconds',
        defaults.refillDelay.inSeconds,
      ),
    ),
    requestDeadline: minutes(
      'requestDeadlineMinutes',
      defaults.requestDeadline,
    ),
    connectionDeadline: minutes(
      'connectionDeadlineMinutes',
      defaults.connectionDeadline,
    ),
    shares: _readShares(file.section('difficulty')),
    maxPresentations: file.number(
      'maxPresentations',
      defaults.maxPresentations,
      min: 1,
    ),
    currentRoundWeight: file.number(
      'currentRoundWeight',
      defaults.currentRoundWeight,
      min: 1,
      max: 100,
    ),
    handCheckRounds: file.numbers(
      'handCheckRounds',
      defaults.handCheckRounds,
      min: 1,
      max: 4,
    ),
    revocation: _readRevocation(
      file.section('revocation'),
      round: roundCount < revocationRound ? null : roundDuration,
    ),
    sideTasks: _readSideTasks(file.section('sideTasks'), round: roundDuration),
    points: _readPoints(file.section('points')),
    trust: _readTrust(file.section('trust')),
  );
  file.rejectUnknownKeys();
  return config;
}

LevelShares _readShares(_Section levels) {
  const defaults = LevelShares();
  final shares = LevelShares(
    easy: _readLevel(levels.section('easy'), defaults.easy),
    normal: _readLevel(levels.section('normal'), defaults.normal),
    hard: _readLevel(levels.section('hard'), defaults.hard),
  );
  levels.rejectUnknownKeys();
  return shares;
}

CaseShares _readLevel(_Section level, CaseShares defaults) {
  final gate = level.section('gate');
  int share(String key, int fallback) => gate.number(key, fallback, max: 1000);

  final shares = CaseShares(
    counterAttack: level.number(
      'counterAttackPercent',
      defaults.counterAttack,
      max: 100,
    ),
    gateAttack: share('attack', defaults.gateAttack),
    gateStudent: share('student', defaults.gateStudent),
    gateNeighbour: share('neighbour', defaults.gateNeighbour),
  );
  if (shares.gateAttack + shares.gateStudent + shares.gateNeighbour == 0) {
    level.fail('gate', 'braucht mindestens einen Anteil über 0');
  }
  gate.rejectUnknownKeys();
  level.rejectUnknownKeys();
  return shares;
}

/// A [round] of null stands for a game without the one that has notices. If the
/// file names none of the times, they are fitted to a short round later on.
RevocationRules _readRevocation(
  _Section revocation, {
  required Duration? round,
}) {
  const defaults = RevocationRules();
  Duration minutes(String key, Duration fallback, {int min = 0}) => Duration(
    minutes: revocation.number(key, fallback.inMinutes, min: min, max: 60),
  );

  final rules = RevocationRules(
    earliestNotice: minutes('earliestNoticeMinutes', defaults.earliestNotice),
    latestNotice: minutes('latestNoticeMinutes', defaults.latestNotice),
    inTime: minutes('inTimeMinutes', defaults.inTime, min: 1),
    circulationAfter: minutes(
      'circulationAfterMinutes',
      defaults.circulationAfter,
    ),
    stolenPresentations: revocation.number(
      'stolenPresentations',
      defaults.stolenPresentations,
    ),
  );
  revocation.rejectUnknownKeys();
  if (rules.latestNotice < rules.earliestNotice) {
    revocation.fail(
      'latestNoticeMinutes',
      'darf nicht unter earliestNoticeMinutes '
          '(${rules.earliestNotice.inMinutes}) liegen',
    );
  }
  final timed = revocation.names(const [
    'earliestNoticeMinutes',
    'latestNoticeMinutes',
    'inTimeMinutes',
    'circulationAfterMinutes',
  ]);
  if (round == null || !timed) return rules;
  final latest = rules.latestNotice.inMinutes;
  if (rules.latestNotice + rules.circulationAfter >= round) {
    revocation.fail(
      'latestNoticeMinutes',
      '($latest) und revocation.circulationAfterMinutes '
          '(${rules.circulationAfter.inMinutes}) müssen zusammen unter '
          'roundDurationMinutes (${round.inMinutes}) liegen',
    );
  }
  if (rules.latestNotice + rules.inTime > round) {
    revocation.fail(
      'latestNoticeMinutes',
      '($latest) und revocation.inTimeMinutes (${rules.inTime.inMinutes}) '
          'dürfen zusammen nicht über roundDurationMinutes '
          '(${round.inMinutes}) liegen',
    );
  }
  return rules;
}

/// The times have to fit the [round] only if the file names one of them and
/// side tasks are on. Else they are fitted to it later on.
SideTaskRules _readSideTasks(_Section sideTasks, {required Duration round}) {
  const defaults = SideTaskRules();
  Duration minutes(String key, Duration fallback, {int min = 0}) => Duration(
    minutes: sideTasks.number(key, fallback.inMinutes, min: min, max: 60),
  );
  Duration seconds(String key, Duration fallback) => Duration(
    seconds: sideTasks.number(key, fallback.inSeconds, min: 10, max: 600),
  );

  final rules = SideTaskRules(
    mode: sideTasks.choice('mode', defaults.mode, SideTaskMode.values),
    earliest: minutes('earliestMinutes', defaults.earliest),
    latest: minutes('latestMinutes', defaults.latest),
    deadline: minutes('deadlineMinutes', defaults.deadline, min: 1),
    namesNeeded: sideTasks.number(
      'namesNeeded',
      defaults.namesNeeded,
      min: 1,
      max: 8,
    ),
    breakInChoice: seconds('breakInChoiceSeconds', defaults.breakInChoice),
    breakInDefence: seconds('breakInDefenceSeconds', defaults.breakInDefence),
  );
  sideTasks.rejectUnknownKeys();
  if (rules.latest < rules.earliest) {
    sideTasks.fail(
      'latestMinutes',
      'darf nicht unter earliestMinutes (${rules.earliest.inMinutes}) liegen',
    );
  }
  final timed = sideTasks.names(const [
    'earliestMinutes',
    'latestMinutes',
    'deadlineMinutes',
  ]);
  if (timed &&
      rules.mode != SideTaskMode.off &&
      rules.latest + rules.deadline > round) {
    sideTasks.fail(
      'latestMinutes',
      '(${rules.latest.inMinutes}) und sideTasks.deadlineMinutes '
          '(${rules.deadline.inMinutes}) dürfen zusammen nicht über '
          'roundDurationMinutes (${round.inMinutes}) liegen',
    );
  }
  return rules;
}

PointValues _readPoints(_Section points) {
  const defaults = PointValues();
  int gain(String key, int fallback) => points.number(key, fallback);
  int loss(String key, int fallback) =>
      points.number(key, fallback, min: null, max: 0);

  final values = PointValues(
    issuedCorrectly: gain('issuedCorrectly', defaults.issuedCorrectly),
    issuedFaulty: loss('issuedFaulty', defaults.issuedFaulty),
    refusedRightReason: gain('refusedRightReason', defaults.refusedRightReason),
    refusedWrongReason: gain('refusedWrongReason', defaults.refusedWrongReason),
    refusedLegitimate: loss('refusedLegitimate', defaults.refusedLegitimate),
    attackSigned: loss('attackSigned', defaults.attackSigned),
    complaintResolved: gain('complaintResolved', defaults.complaintResolved),
    trustedRightly: gain('trustedRightly', defaults.trustedRightly),
    rejectedRightReason: gain(
      'rejectedRightReason',
      defaults.rejectedRightReason,
    ),
    rejectedWrongReason: gain(
      'rejectedWrongReason',
      defaults.rejectedWrongReason,
    ),
    rejectedFlawless: loss('rejectedFlawless', defaults.rejectedFlawless),
    trustedFaulty: loss('trustedFaulty', defaults.trustedFaulty),
    revokedInTime: gain('revokedInTime', defaults.revokedInTime),
    revokedLate: gain('revokedLate', defaults.revokedLate),
    stolenCertificateUsed: loss(
      'stolenCertificateUsed',
      defaults.stolenCertificateUsed,
    ),
    expired: loss('expired', defaults.expired),
    stationWithoutMiss: gain('stationWithoutMiss', defaults.stationWithoutMiss),
    hint1: loss('hint1', defaults.hint1),
    hint2: loss('hint2', defaults.hint2),
    hint3: loss('hint3', defaults.hint3),
    sideTaskSolved: gain('sideTaskSolved', defaults.sideTaskSolved),
    duelWon: gain('duelWon', defaults.duelWon),
  );
  points.rejectUnknownKeys();
  return values;
}

TrustValues _readTrust(_Section trust) {
  const defaults = TrustValues();
  final values = TrustValues(
    start: trust.number('start', defaults.start, min: 1),
    recovery: trust.number('recovery', defaults.recovery),
    afterOutage: trust.number('afterOutage', defaults.afterOutage, min: 1),
    attackTrusted: trust.number('attackTrusted', defaults.attackTrusted),
    attackSigned: trust.number('attackSigned', defaults.attackSigned),
    faultyCertificateTrusted: trust.number(
      'faultyCertificateTrusted',
      defaults.faultyCertificateTrusted,
    ),
    stolenCertificateUsed: trust.number(
      'stolenCertificateUsed',
      defaults.stolenCertificateUsed,
    ),
    referenceCompanies: trust.number(
      'referenceCompanies',
      defaults.referenceCompanies,
      min: 1,
    ),
    stableFrom: trust.number('stableFrom', defaults.stableFrom),
    damagedFrom: trust.number('damagedFrom', defaults.damagedFrom),
  );
  trust.rejectUnknownKeys();
  if (values.afterOutage > values.start) {
    trust.fail('afterOutage', 'darf nicht über start (${values.start}) liegen');
  }
  if (values.stableFrom > values.start) {
    trust.fail('stableFrom', 'darf nicht über start (${values.start}) liegen');
  }
  if (values.damagedFrom >= values.stableFrom) {
    trust.fail(
      'damagedFrom',
      'muss unter stableFrom (${values.stableFrom}) liegen',
    );
  }
  return values;
}

/// The keys of one level of the file. Those nobody has asked for by the time of
/// [rejectUnknownKeys] are unknown.
class _Section {
  _Section(
    this.path,
    YamlNode node, {
    required this.line,
    required this.leaves,
    this.prefix = '',
  }) {
    if (node is YamlMap) {
      for (final MapEntry(:key, :value) in node.nodes.entries) {
        final keyNode = key as YamlNode;
        _entries['${keyNode.value}'] = (
          line: keyNode.span.start.line,
          value: value,
        );
      }
    } else if (node.value != null) {
      _failAt(
        line,
        prefix.isEmpty
            ? 'Die Datei muss aus Einträgen „Schlüssel: Wert“ bestehen'
            : '„${prefix.substring(0, prefix.length - 1)}“ erwartet '
                  'eingerückte Einträge „Schlüssel: Wert“',
      );
    }
  }

  final String path;

  /// What stands before a key of this level in messages.
  final String prefix;

  /// Where the section begins, counted from 0.
  final int line;

  final _entries = <String, ({int line, YamlNode value})>{};
  final _known = <String>{};

  /// The keys of values asked for so far, in all sections of the file.
  final Set<String> leaves;

  _Section section(String key) {
    _known.add(key);
    final entry = _entries[key];
    return _Section(
      path,
      entry?.value ?? YamlScalar.wrap(null),
      line: entry?.line ?? line,
      leaves: leaves,
      prefix: '$prefix$key.',
    );
  }

  /// Whether the file has one of these [keys].
  bool names(List<String> keys) => keys.any(_entries.containsKey);

  ({int line, YamlNode value})? _valueOf(String key) {
    _known.add(key);
    leaves.add('$prefix$key');
    return _entries[key];
  }

  /// A whole number from [min] to [max]; null means unbounded.
  int number(String key, int fallback, {int? min = 0, int? max}) {
    final entry = _valueOf(key);
    if (entry == null) return fallback;
    return _checked(key, entry.value.value, min, max);
  }

  /// One of the [values] by its name.
  T choice<T extends Enum>(String key, T fallback, List<T> values) {
    final entry = _valueOf(key);
    if (entry == null) return fallback;
    return values.asNameMap()[entry.value.value] ??
        fail(key, 'erwartet ${_alternatives(values)}');
  }

  Set<int> numbers(
    String key,
    Set<int> fallback, {
    required int min,
    required int max,
  }) {
    final entry = _valueOf(key);
    if (entry == null) return fallback;
    final list = entry.value;
    if (list is! YamlList) fail(key, 'erwartet eine Liste, z. B. [1, 2]');
    return {for (final value in list) _checked(key, value, min, max)};
  }

  int _checked(String key, Object? value, int? min, int? max) {
    if (value is! int) fail(key, 'erwartet eine ganze Zahl');
    if (min != null && value < min) fail(key, 'muss mindestens $min sein');
    if (max != null && value > max) fail(key, 'darf höchstens $max sein');
    return value;
  }

  void rejectUnknownKeys() {
    for (final key in _entries.keys) {
      if (!_known.contains(key)) fail(key, 'ist ein unbekannter Schlüssel');
    }
  }

  /// Names the line of [key], or of the section if the file leaves it out.
  Never fail(String key, String problem) =>
      _failAt(_entries[key]?.line ?? line, '„$prefix$key“ $problem');

  Never _failAt(int line, String problem) => throw ConfigFileException(
    'Konfigurationsdatei "$path", Zeile ${line + 1}: $problem.',
    invalid: true,
  );
}

/// For example `off, single oder duel`.
String _alternatives(List<Enum> values) {
  final names = [for (final value in values) value.name];
  final last = names.removeLast();
  return names.isEmpty ? last : '${names.join(', ')} oder $last';
}
