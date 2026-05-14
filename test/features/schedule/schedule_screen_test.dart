import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_kick/core/di/repository_providers.dart';
import 'package:live_kick/domain/entities/match.dart';
import 'package:live_kick/domain/entities/match_status.dart';
import 'package:live_kick/domain/repositories/matches_repository.dart';
import 'package:live_kick/features/schedule/presentation/schedule_screen.dart';

class _ScheduleMatchesRepository implements MatchesRepository {
  @override
  Future<List<Match>> fetchMatchesByDate(DateTime date) async {
    return <Match>[
      Match(
        id: '1',
        homeTeam: 'Arsenal',
        awayTeam: 'Chelsea',
        status: MatchStatus.live,
        league: 'Premier League',
        leagueId: '4328',
        matchDate: DateTime(2026, 5, 14, 18),
      ),
    ];
  }

  @override
  Future<List<Match>> fetchTodayMatches() async {
    return fetchMatchesByDate(DateTime.now());
  }
}

void main() {
  testWidgets('schedule screen renders repository matches', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          matchesRepositoryProvider.overrideWithValue(_ScheduleMatchesRepository()),
        ],
        child: const MaterialApp(
          home: ScheduleScreen(),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Arsenal'), findsOneWidget);
    expect(find.text('Chelsea'), findsOneWidget);
  });
}
