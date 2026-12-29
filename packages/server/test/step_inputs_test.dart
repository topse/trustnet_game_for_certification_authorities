import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:trustnet_server/application/recorded_game.dart';
import 'package:trustnet_server/application/step_inputs.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_shared/trustnet_shared.dart' show SideTaskKind;

import 'support.dart';

void main() {
  test('outside of a step nothing comes in', () {
    final draws = TestDraws();
    final inputs = StepInputs(
      keys: TestKeys(),
      draws: draws,
      authorities: testAuthorities(DateTime.utc(2027, 1, 11, 8)),
    );
    final uses = <void Function()>[
      () => inputs.random.nextInt(2),
      () => inputs.draws.countOf(SideTaskKind.keyMatch),
      () => inputs.draws.add(SideTaskKind.keyMatch),
      () => buildCsr(
        subject: DistinguishedName.of(commonName: 'Root'),
        key: inputs.authorities.root.key,
      ),
    ];
    for (final use in uses) {
      expect(use, throwsStateError);
    }

    inputs.open(DateTime.utc(2027, 1, 11, 8), Uint8List(32));
    for (final use in uses) {
      use();
    }
    inputs.close();
    for (final use in uses) {
      expect(use, throwsStateError);
    }
    expect(draws.countOf(SideTaskKind.keyMatch), 1);
  });

  test('a key that is there comes with the next step', () {
    final inputs = StepInputs(
      keys: TestKeys(),
      draws: TestDraws(),
      authorities: testAuthorities(DateTime.utc(2027, 1, 11, 8)),
    );
    expect(inputs.keys.take(), isNull);
    inputs.open(DateTime.utc(2027, 1, 11, 8), Uint8List(32));
    expect(inputs.keys.take(), isNotNull);
  });

  test('a game cannot be changed outside of a step', () {
    final record = RecordedGame(TestServer().surroundings);
    expect(() => record.game.found('NordCert'), throwsStateError);
  });
}
