import 'package:test/test.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

void main() {
  test('a view during a round survives the way to the client', () {
    const view = ProjectionView(
      gameAddress: 'http://192.168.1.20:4211',
      companies: [
        CompanySummary(name: 'NordCert', operational: false, tutorialPassed: 3),
      ],
      game: GameStatus(
        state: GameState.round,
        round: RoundStatus(
          number: 1,
          topic: 'Kette',
          remaining: Duration(minutes: 11, seconds: 59, milliseconds: 500),
          untilHalftime: Duration(minutes: 5, seconds: 59),
          paused: true,
        ),
      ),
      trust: 88,
      handledCases: 12,
    );

    final json = view.toJson();

    expect(json, contains('"remaining":719500'));
    expect(ProjectionViewMapper.fromJson(json), view);
  });

  test('a view without a round survives the way to the client', () {
    const view = CompanyView(
      name: 'NordCert',
      slug: 'nordcert',
      namespace: 'nordcert.trustnet.game',
      joinCode: '123456',
      vanishesOnLeaving: true,
      onboarding: OnboardingView(
        state: OnboardingState.open,
        submissionPossible: false,
        issued: null,
      ),
      game: GameStatus(state: GameState.lobby),
      points: 0,
      trust: 100,
      briefings: [],
      unreadBriefings: [],
      canPublishRevocationList: false,
    );

    expect(CompanyViewMapper.fromJson(view.toJson()), view);
  });

  test('the board of a side task survives the way to the client', () {
    const view = SideTaskView(
      id: 'a1',
      kind: SideTaskKind.revocationTimeline,
      title: 'Sperr-Zeitstrahl',
      task: 'Ordne jeden Verbindungsversuch ein.',
      reward: 10,
      board: TimelineBoard(
        events: [
          TimelineEvent(time: Duration(hours: 9), text: 'Schlüssel gestohlen'),
        ],
        attempts: [Duration(hours: 9, minutes: 7)],
        options: ['echt', 'erkennbar', 'nicht erkennbar'],
      ),
      answer: [null],
      state: SideTaskState.open,
      remaining: Duration(minutes: 3),
      resolution: null,
    );

    expect(SideTaskViewMapper.fromJson(view.toJson()), view);
  });
}
