import 'dart:io';

import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game_config.dart';
import 'package:trustnet_server/infrastructure/config_file.dart';
import 'package:trustnet_shared/trustnet_shared.dart' show Difficulty;
import 'package:yaml/yaml.dart';
import 'package:trustnet_shared/trustnet_shared.dart' show SideTaskMode;

const _shipped = 'config/trustnet.yaml';

/// The values of a file; the key of one in a section begins with `section.`.
Map<String, Object?> _entries(String yaml) =>
    _leaves(loadYaml(yaml) as YamlMap, '');

Map<String, Object?> _leaves(YamlMap section, String prefix) => {
  for (final MapEntry(:key, :value) in section.entries)
    if (value is YamlMap)
      ..._leaves(value, '$prefix$key.')
    else
      '$prefix$key': value,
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
difficulty:
  easy:
    counterAttackPercent: 24
    gate:
      attack: 25
      student: 26
      neighbour: 27
  normal:
    counterAttackPercent: 28
    gate:
      attack: 50
      student: 11
      neighbour: 12
  hard:
    counterAttackPercent: 29
    gate:
      attack: 31
      student: 32
      neighbour: 33
maxPresentations: 7
currentRoundWeight: 13
handCheckRounds: [2, 4]
revocation:
  earliestNoticeMinutes: 37
  latestNoticeMinutes: 38
  inTimeMinutes: 39
  circulationAfterMinutes: 40
  stolenPresentations: 42
sideTasks:
  mode: off
  earliestMinutes: 52
  latestMinutes: 53
  deadlineMinutes: 54
  namesNeeded: 1
  breakInChoiceSeconds: 48
  breakInDefenceSeconds: 49
points:
  issuedCorrectly: 21
  issuedFaulty: -11
  refusedRightReason: 34
  refusedWrongReason: 35
  refusedLegitimate: -13
  attackSigned: -14
  complaintResolved: 14
  trustedRightly: 15
  rejectedRightReason: 16
  rejectedWrongReason: 17
  rejectedFlawless: -12
  trustedFaulty: -21
  revokedInTime: 43
  revokedLate: 44
  stolenCertificateUsed: -15
  expired: -6
  stationWithoutMiss: 46
  hint1: -3
  hint2: -7
  hint3: -9
  sideTaskSolved: 47
  duelWon: 55
trust:
  start: 99
  recovery: 18
  afterOutage: 51
  attackTrusted: 19
  attackSigned: 36
  faultyCertificateTrusted: 22
  stolenCertificateUsed: 45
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
  for (final level in Difficulty.values) ...[
    c.shares.of(level).counterAttack,
    c.shares.of(level).gateAttack,
    c.shares.of(level).gateStudent,
    c.shares.of(level).gateNeighbour,
  ],
  c.maxPresentations,
  c.currentRoundWeight,
  c.handCheckRounds,
  c.revocation.earliestNotice,
  c.revocation.latestNotice,
  c.revocation.inTime,
  c.revocation.circulationAfter,
  c.revocation.stolenPresentations,
  c.sideTasks.mode,
  c.sideTasks.earliest,
  c.sideTasks.latest,
  c.sideTasks.deadline,
  c.sideTasks.namesNeeded,
  c.sideTasks.breakInChoice,
  c.sideTasks.breakInDefence,
  c.points.issuedCorrectly,
  c.points.issuedFaulty,
  c.points.refusedRightReason,
  c.points.refusedWrongReason,
  c.points.refusedLegitimate,
  c.points.attackSigned,
  c.points.complaintResolved,
  c.points.trustedRightly,
  c.points.rejectedRightReason,
  c.points.rejectedWrongReason,
  c.points.rejectedFlawless,
  c.points.trustedFaulty,
  c.points.revokedInTime,
  c.points.revokedLate,
  c.points.stolenCertificateUsed,
  c.points.expired,
  c.points.stationWithoutMiss,
  c.points.hint1,
  c.points.hint2,
  c.points.hint3,
  c.points.sideTaskSolved,
  c.points.duelWon,
  c.trust.start,
  c.trust.recovery,
  c.trust.afterOutage,
  c.trust.attackTrusted,
  c.trust.attackSigned,
  c.trust.faultyCertificateTrusted,
  c.trust.stolenCertificateUsed,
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
      ...[24, 25, 26, 27],
      ...[28, 50, 11, 12],
      ...[29, 31, 32, 33],
      7,
      13,
      {2, 4},
      const Duration(minutes: 37),
      const Duration(minutes: 38),
      const Duration(minutes: 39),
      const Duration(minutes: 40),
      42,
      SideTaskMode.off,
      const Duration(minutes: 52),
      const Duration(minutes: 53),
      const Duration(minutes: 54),
      1,
      const Duration(seconds: 48),
      const Duration(seconds: 49),
      21,
      -11,
      34,
      35,
      -13,
      -14,
      14,
      15,
      16,
      17,
      -12,
      -21,
      43,
      44,
      -15,
      -6,
      46,
      -3,
      -7,
      -9,
      47,
      55,
      99,
      18,
      51,
      19,
      36,
      22,
      45,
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

  test('a game without round 4 needs no room for its notice', () {
    final config = readConfigFile(
      write(
        'roundDurationMinutes: 5\nroundCount: 3\nsideTasks:\n  mode: off\n',
      ),
    );
    expect(config.roundDuration, const Duration(minutes: 5));
  });

  test('a short round alone needs no other times', () {
    final config = readConfigFile(
      write(
        'roundDurationMinutes: 8\nsideTasks:\n  namesNeeded: 6\n'
        'revocation:\n  stolenPresentations: 1\n',
      ),
    );
    expect(config.roundDuration, const Duration(minutes: 8));
    expect(config.sideTasks.latest, const Duration(minutes: 7));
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
      'difficulty:\n  hard:\n    gate:\n      attack: 0\n      student: 0\n'
          '      neighbour: 0\n',
      '3',
      'difficulty.hard.gate',
    ),
    (
      'more attacks than requests',
      'difficulty:\n  easy:\n    counterAttackPercent: 101\n',
      '3',
      'difficulty.easy.counterAttackPercent',
    ),
    for (final share in ['attack', 'student', 'neighbour'])
      (
        'a share of $share beyond all measure',
        'difficulty:\n  easy:\n    gate:\n      $share: 1001\n',
        '4',
        'difficulty.easy.gate.$share“ darf höchstens 1000 sein',
      ),
    (
      'a weight beyond all measure',
      'currentRoundWeight: 101\n',
      '1',
      'currentRoundWeight“ darf höchstens 100 sein',
    ),
    (
      'an unknown level',
      'difficulty:\n  extreme:\n    gate:\n',
      '2',
      'difficulty.extreme',
    ),
    (
      'thresholds in the wrong order',
      'trust:\n  stableFrom: 40\n  damagedFrom: 75\n',
      '3',
      'trust.damagedFrom',
    ),
    (
      'a latest notice before the earliest',
      'revocation:\n  earliestNoticeMinutes: 4\n  latestNoticeMinutes: 3\n',
      '3',
      'revocation.latestNoticeMinutes',
    ),
    (
      'a notice whose certificate would not come before the end',
      'roundDurationMinutes: 9\nrevocation:\n  latestNoticeMinutes: 6\n',
      '3',
      'latestNoticeMinutes“ (6) und revocation.circulationAfterMinutes (3) '
          'müssen zusammen unter roundDurationMinutes (9) liegen',
    ),
    (
      'a notice without time for the full points',
      'revocation:\n  latestNoticeMinutes: 6\n  inTimeMinutes: 7\n',
      '2',
      'latestNoticeMinutes“ (6) und revocation.inTimeMinutes (7) dürfen '
          'zusammen nicht über roundDurationMinutes (12) liegen',
    ),
    for (final key in [
      'earliestNoticeMinutes',
      'latestNoticeMinutes',
      'inTimeMinutes',
      'circulationAfterMinutes',
    ])
      (
        '$key beyond all measure',
        'revocation:\n  $key: 61\n',
        '2',
        'revocation.$key“ darf höchstens 60 sein',
      ),
    ('a round too long', 'roundDurationMinutes: 61\n', '1', 'höchstens 60'),
    ('a round too short', 'roundDurationMinutes: 4\n', '1', 'mindestens 5'),
    (
      'a way of side tasks there is none of',
      'sideTasks:\n  mode: beide\n',
      '2',
      'sideTasks.mode“ erwartet off, single oder duel',
    ),
    (
      'a latest side task before the earliest',
      'sideTasks:\n  earliestMinutes: 4\n  latestMinutes: 3\n',
      '3',
      'sideTasks.latestMinutes“ darf nicht unter earliestMinutes (4) liegen',
    ),
    (
      'a side task that would outlast the round',
      'sideTasks:\n  latestMinutes: 10\n',
      '2',
      'latestMinutes“ (10) und sideTasks.deadlineMinutes (3) dürfen zusammen '
          'nicht über roundDurationMinutes (12) liegen',
    ),
    (
      'a deadline of side tasks the round has no room for',
      'roundDurationMinutes: 8\nsideTasks:\n  deadlineMinutes: 2\n',
      '2',
      'latestMinutes“ (7) und sideTasks.deadlineMinutes (2)',
    ),
    (
      'more names than there are',
      'sideTasks:\n  namesNeeded: 9\n',
      '2',
      'sideTasks.namesNeeded“ darf höchstens 8 sein',
    ),
    (
      'too little time to break in',
      'sideTasks:\n  breakInDefenceSeconds: 5\n',
      '2',
      'sideTasks.breakInDefenceSeconds“ muss mindestens 10 sein',
    ),
    ('a hint that pays', 'points:\n  hint2: 1\n', '2', 'points.hint2'),
    (
      'a reward for a stolen certificate',
      'points:\n  stolenCertificateUsed: 1\n',
      '2',
      'points.stolenCertificateUsed',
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
