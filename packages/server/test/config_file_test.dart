import 'dart:io';

import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game_config.dart';
import 'package:trustnet_server/infrastructure/config_file.dart';
import 'package:yaml/yaml.dart';

const _shipped = 'config/trustnet.yaml';

/// The values of a file as `key` or `section.key`.
Map<String, Object?> _entries(String yaml) => {
  for (final MapEntry(:key, :value) in (loadYaml(yaml) as YamlMap).entries)
    if (value is YamlMap)
      for (final inner in value.entries) '$key.${inner.key}': inner.value
    else
      '$key': value,
};

/// Every value differs from its default and from all others.
const _different = '''
roundDurationMinutes: 10
extensionMinutes: 4
roundCount: 3
slotsPerDesk: 6
refillDelaySeconds: 8
requestDeadlineMinutes: 9
connectionDeadlineMinutes: 5
gateShares:
  attack: 50
  student: 11
  neighbour: 12
maxPresentations: 7
currentRoundWeight: 13
handCheckRounds: [2, 4]
points:
  issuedCorrectly: 21
  issuedFaulty: -11
  complaintResolved: 14
  trustedRightly: 15
  rejectedRightReason: 16
  rejectedWrongReason: 17
  rejectedFlawless: -12
  trustedFaulty: -21
  expired: -6
trust:
  start: 99
  recovery: 18
  afterOutage: 51
  attackTrusted: 19
  faultyCertificateTrusted: 22
  referenceCompanies: 23
  stableFrom: 76
  damagedFrom: 41
''';

List<Object> _values(GameConfig c) => [
  c.roundDuration,
  c.extension,
  c.roundCount,
  c.slotsPerDesk,
  c.refillDelay,
  c.requestDeadline,
  c.connectionDeadline,
  c.attackShare,
  c.studentShare,
  c.neighbourShare,
  c.maxPresentations,
  c.currentRoundWeight,
  c.handCheckRounds,
  c.points.issuedCorrectly,
  c.points.issuedFaulty,
  c.points.complaintResolved,
  c.points.trustedRightly,
  c.points.rejectedRightReason,
  c.points.rejectedWrongReason,
  c.points.rejectedFlawless,
  c.points.trustedFaulty,
  c.points.expired,
  c.trust.start,
  c.trust.recovery,
  c.trust.afterOutage,
  c.trust.attackTrusted,
  c.trust.faultyCertificateTrusted,
  c.trust.referenceCompanies,
  c.trust.stableFrom,
  c.trust.damagedFrom,
];

void main() {
  late Directory directory;
  setUp(() => directory = Directory.systemTemp.createTempSync('trustnet'));
  tearDown(() => directory.deleteSync(recursive: true));

  String write(String content) {
    final file = File('${directory.path}/trustnet.yaml')
      ..writeAsStringSync(content);
    return file.path;
  }

  Matcher refused(String line, String key) => throwsA(
    isA<ConfigFileException>()
        .having((e) => e.invalid, 'invalid', isTrue)
        .having((e) => e.message, 'message', contains(line))
        .having((e) => e.message, 'message', contains(key)),
  );

  test('the shipped file equals the defaults', () {
    expect(_values(readConfigFile(_shipped)), _values(const GameConfig()));
  });

  test('the shipped file mentions every key', () {
    expect(
      _entries(File(_shipped).readAsStringSync()).keys,
      unorderedEquals(configFileKeys),
    );
  });

  test('every key leads to its own value', () {
    final entries = _entries(_different);
    expect(entries.keys, unorderedEquals(configFileKeys));
    expect(entries.values.toSet(), hasLength(entries.length));
    final values = _values(readConfigFile(write(_different)));
    final defaults = _values(const GameConfig());
    for (final (index, value) in values.indexed) {
      expect(value, isNot(defaults[index]));
    }

    expect(values, [
      const Duration(minutes: 10),
      const Duration(minutes: 4),
      3,
      6,
      const Duration(seconds: 8),
      const Duration(minutes: 9),
      const Duration(minutes: 5),
      50,
      11,
      12,
      7,
      13,
      {2, 4},
      21,
      -11,
      14,
      15,
      16,
      17,
      -12,
      -21,
      -6,
      99,
      18,
      51,
      19,
      22,
      23,
      76,
      41,
    ]);
  });

  test('a value the file names replaces the default, the others stay', () {
    final config = readConfigFile(
      write('roundDurationMinutes: 20\npoints:\n  expired: -1\n'),
    );

    expect(config.roundDuration, const Duration(minutes: 20));
    expect(config.points.expired, -1);
    expect(config.points.issuedCorrectly, 20);
    expect(config.extension, const Duration(minutes: 2));
  });

  test('an empty file means the defaults', () {
    expect(_values(readConfigFile(write(''))), _values(const GameConfig()));
  });

  test('a missing optional file means the defaults', () {
    final config = readConfigFile(
      '${directory.path}/none.yaml',
      optional: true,
    );

    expect(_values(config), _values(const GameConfig()));
  });

  test('a missing file that was named is an error', () {
    expect(
      () => readConfigFile('${directory.path}/none.yaml'),
      throwsA(
        isA<ConfigFileException>().having((e) => e.invalid, 'invalid', isFalse),
      ),
    );
  });

  for (final (name, content, line, key) in [
    ('an unknown key', 'roundCount: 2\nroundLength: 3\n', '2', 'roundLength'),
    ('an unknown key below', 'points:\n  bonus: 1\n', '2', 'points.bonus'),
    ('a wrong type', 'roundCount: vier\n', '1', 'roundCount'),
    ('a negative time', 'refillDelaySeconds: -1\n', '1', 'refillDelaySeconds'),
    ('a desk without room', 'slotsPerDesk: 7\n', '1', 'slotsPerDesk'),
    ('a round without time', 'roundDurationMinutes: 0\n', '1', 'roundDuration'),
    (
      'shares that are all empty',
      'gateShares:\n  attack: 0\n  student: 0\n  neighbour: 0\n',
      '1',
      'gateShares',
    ),
    (
      'thresholds in the wrong order',
      'trust:\n  stableFrom: 40\n  damagedFrom: 75\n',
      '3',
      'trust.damagedFrom',
    ),
    ('a penalty that pays', 'points:\n  expired: 5\n', '2', 'points.expired'),
    ('a round there is none of', 'handCheckRounds: [5]\n', '1', 'handCheck'),
    ('a section without entries', 'trust: 5\n', '1', 'trust'),
  ]) {
    test('$name is refused with key and line', () {
      expect(() => readConfigFile(write(content)), refused('Zeile $line', key));
    });
  }

  test('a file that is no YAML is refused with its line', () {
    expect(
      () => readConfigFile(write('roundCount: 2\n  : [\n')),
      refused('Zeile', 'YAML'),
    );
  });
}
