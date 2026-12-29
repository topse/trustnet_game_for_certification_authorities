import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_shared/trustnet_shared.dart' show Decision, Desk;

import 'table.dart';

/// The legitimate request for a TLS client (A2).
void main() {
  late GameTable table;
  late Company nord;
  late Company sued;

  setUp(() {
    table = GameTable(config: onlyStudents);
    nord = table.join('NordCert', 'ca');
    sued = table.join('SuedCert', 'customer');
    table
      ..start()
      ..goTo(2);
  });

  CounterCase clientRequest() {
    while (true) {
      for (final open in table.requests(nord)) {
        if (open.request.purpose == Purpose.tlsClient) return open;
      }
      table.repeatRound();
    }
  }

  int points() => table.game.scores.pointsOf(nord, withRunning: true);

  test('answered with a client certificate has no defect and brings 20', () {
    final request = clientRequest();
    final before = points();

    final issued = table.grant(
      nord,
      request,
      usage: ExtendedKeyUsage.clientAuth,
    );

    expect(issued.defects, isEmpty);
    expect(points() - before, 20);
  });

  test('answered with a server certificate lacks its purpose and brings '
      'nothing', () {
    final request = clientRequest();
    final before = points();

    final issued = table.grant(
      nord,
      request,
      usage: ExtendedKeyUsage.serverAuth,
    );

    expect(issued.defects, [Defect.purpose]);
    expect(points() - before, 0);
    expect(table.game.scores.tallyOf(nord, Desk.counter).wrong, 1);
  });

  for (final usage in [
    ExtendedKeyUsage.clientAuth,
    ExtendedKeyUsage.serverAuth,
  ]) {
    test('never brings its certificate to a gate, with ${usage.name}', () {
      final clients = <String>{};
      final servers = <String>{};
      final targets = <String>{};
      for (var i = 0; i < 25; i++) {
        for (final request in table.requests(nord)) {
          final client = request.request.purpose == Purpose.tlsClient;
          (client ? clients : servers).add(request.request.hostName);
          table.grant(nord, request, usage: client ? usage : null);
        }
        for (final connection in table.connections(sued)) {
          table.judge(sued, connection, Decision.trust);
        }
        table.wait(const Duration(seconds: 5));
        targets.addAll(table.connections(sued).map((c) => c.target));
      }

      expect(clients, isNotEmpty);
      expect(targets.intersection(servers), isNotEmpty);
      expect(targets.intersection(clients), isEmpty);
    });
  }
}
