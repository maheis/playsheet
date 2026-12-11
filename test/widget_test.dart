import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:playsheet/src/app_controller.dart';
import 'package:playsheet/src/data/app_repository.dart';
import 'package:playsheet/src/models.dart';
import 'package:playsheet/src/pages.dart';

void main() {
  test('Wizard is registered and uses the correct round counts', () {
    expect(gameBlocks.where((block) => block.id == 'wizard'), isNotEmpty);
    expect(wizardRoundCountForPlayerCount(3), 20);
    expect(wizardRoundCountForPlayerCount(4), 15);
    expect(wizardRoundCountForPlayerCount(5), 12);
    expect(wizardRoundCountForPlayerCount(6), 10);
  });

  testWidgets('Wizard shows the next and latest rounds first with sum zoom',
      (tester) async {
    final controller = AppController(_EmptyRepository());
    final session = GameSession(
      id: 'session',
      gameBlockId: 'wizard',
      name: 'Wizard',
      highWins: true,
      playerIds: const ['1', '2', '3'],
      createdAt: DateTime(2025),
    );
    final round = GameRound(
      id: 'round',
      sessionId: session.id,
      gameBlockId: 'wizard',
      playerIds: session.playerIds,
      createdAt: DateTime(2025),
    );
    controller
      ..players = [
        Player(id: '1', name: 'Ada', createdAt: DateTime(2025)),
        Player(id: '2', name: 'Lin', createdAt: DateTime(2025)),
        Player(id: '3', name: 'Kim', createdAt: DateTime(2025)),
      ]
      ..gameSessions = [session]
      ..gameRounds = [round]
      ..games = [
        GameRecord(
          id: 'game-1',
          roundId: round.id,
          sessionId: session.id,
          gameBlockId: 'wizard',
          playerIds: round.playerIds,
          scores: const {'1': 20, '2': -10, '3': 0},
          playedAt: DateTime(2025, 1),
          wizardBets: const {'1': 1, '2': 0, '3': 0},
          wizardTricks: const {'1': 1, '2': 0, '3': 0},
        ),
        GameRecord(
          id: 'game-2',
          roundId: round.id,
          sessionId: session.id,
          gameBlockId: 'wizard',
          playerIds: round.playerIds,
          scores: const {'1': -20, '2': 30, '3': 0},
          playedAt: DateTime(2025, 2),
          wizardBets: const {'1': 0, '2': 2, '3': 0},
          wizardTricks: const {'1': 1, '2': 2, '3': 0},
        ),
      ];

    await tester.pumpWidget(MaterialApp(
      home: GameRoundsPage(
        controller: controller,
        session: session,
        initialRound: round,
      ),
    ));
    await tester.pumpAndSettle();

    if (find.text('Wer ist dran?').evaluate().isNotEmpty) {
      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();
    }

    expect(find.byKey(const ValueKey('dealer-1')), findsOneWidget);

    final betFields = find.byType(TextField);
    expect(betFields, findsNWidgets(3));
    await tester.tap(betFields.first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add_circle_outline_rounded).last);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(6));

    final nextRoundY = tester.getTopLeft(find.text('3')).dy;
    final latestRoundY = tester.getTopLeft(find.text('2')).dy;
    final oldestRoundY = tester.getTopLeft(find.text('1')).dy;
    expect(nextRoundY, lessThan(latestRoundY));
    expect(latestRoundY, lessThan(oldestRoundY));
    expect(find.byTooltip('Spielerreihenfolge ändern'), findsOneWidget);

    final sumY = tester.getCenter(find.text('Σ')).dy;
    final zoomY = tester.getCenter(find.byTooltip('Ergebnisse vergrößern')).dy;
    expect((sumY - zoomY).abs(), lessThan(24));
  });
}

class _EmptyRepository implements AppRepository {
  @override
  Future<List<Player>> loadPlayers() async => [];

  @override
  Future<List<GameRecord>> loadGames() async => [];

  @override
  Future<List<GameRound>> loadGameRounds() async => [];

  @override
  Future<List<GameSession>> loadGameSessions() async => [];

  @override
  Future<void> savePlayers(List<Player> players) async {}

  @override
  Future<void> saveGames(List<GameRecord> games) async {}

  @override
  Future<void> saveGameRounds(List<GameRound> rounds) async {}

  @override
  Future<void> saveGameSessions(List<GameSession> sessions) async {}
}
