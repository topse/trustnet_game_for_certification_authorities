import 'package:trustnet_shared/trustnet_shared.dart'
    show SideTaskKind, TimelineBoard, TimelineEvent;

import 'side_task_type.dart';

const _genuine = 0;
const _detectable = 1;
const _undetectable = 2;

/// Katalog §8, SA5.
class RevocationTimeline implements SideTaskType {
  const RevocationTimeline();

  static const _options = [
    'echt',
    'Missbrauch – die prüfende Firma kann ihn erkennen',
    'Missbrauch – die prüfende Firma kann ihn nicht erkennen',
  ];

  @override
  SideTaskKind get kind => SideTaskKind.revocationTimeline;

  @override
  int get minRound => 4;

  @override
  String get title => 'Sperr-Zeitstrahl';

  @override
  SideTaskInstance build(SideTaskContext context) {
    final random = context.random;
    int between(int least, int most) =>
        least + random.nextInt(most - least + 1);
    Duration minutes(int count) => Duration(minutes: count);

    // Between 8 and 17 o'clock, so that all of it lies within one day.
    final stolen = between(8 * 60, 17 * 60);
    final reported = stolen + between(2, 20);
    final published = reported + between(2, 20);
    final attempts = [
      (
        time: stolen - between(2, 20),
        choice: _genuine,
        why: 'Der echte Kunde: Der Schlüssel war noch nicht gestohlen.',
      ),
      (
        time: between(stolen + 1, reported - 1),
        choice: _undetectable,
        why: 'Der Dieb: Noch wusste niemand vom Diebstahl.',
      ),
      (
        time: between(reported + 1, published - 1),
        choice: _undetectable,
        why: 'Der Dieb: Die Sperrliste war noch nicht veröffentlicht.',
      ),
      (
        time: published + between(2, 20),
        choice: _detectable,
        why: 'Der Dieb: Das Zertifikat stand schon auf der Sperrliste.',
      ),
    ]..shuffle(random);

    return SideTaskInstance(
      task: 'Ordne jeden Verbindungsversuch ein.',
      board: PlainBoard(
        TimelineBoard(
          events: [
            TimelineEvent(time: minutes(stolen), text: 'Schlüssel gestohlen'),
            TimelineEvent(
              time: minutes(reported),
              text: 'Kunde meldet den Diebstahl',
            ),
            TimelineEvent(
              time: minutes(published),
              text: 'Firma veröffentlicht die Sperrliste',
            ),
          ],
          attempts: [for (final attempt in attempts) minutes(attempt.time)],
          options: _options,
        ),
      ),
      choices: List.filled(attempts.length, _options.length),
      start: List.filled(attempts.length, null),
      solution: [for (final attempt in attempts) attempt.choice],
      notes: [for (final attempt in attempts) attempt.why],
      explanation:
          'Ein gestohlenes Zertifikat ist kryptografisch einwandfrei. '
          'Erkennbar wird der Missbrauch erst, wenn die Sperrliste '
          'veröffentlicht ist. Die Zeit zwischen Meldung und Sperrliste liegt '
          'allein in der Hand der ausstellenden Firma.',
    );
  }
}
