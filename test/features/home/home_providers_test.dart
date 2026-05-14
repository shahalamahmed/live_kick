import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_kick/core/di/repository_providers.dart';
import 'package:live_kick/domain/entities/match.dart';
import 'package:live_kick/domain/entities/match_status.dart';
import 'package:live_kick/domain/repositories/matches_repository.dart';
import 'package:live_kick/features/home/providers/home_providers.dart';

class _FakeMatchesRepository implements MatchesRepository {
  _FakeMatchesRepository(this.matches);

  final List<Match> matches;

  @override
  Future<List<Match>> fetchMatchesByDate(DateTime date) async {
    return matches;
  }

  @override
  Future<List<Match>> fetchTodayMatches() async {
    return matches;
  }
}

void main() {
  test('liveMatchesProvider returns only live matches', () async {
    final container = ProviderContainer(
      overrides: <Override>[
        matchesRepositoryProvider.overrideWithValue(
          _FakeMatchesRepository(<Match>[
            Match(
              id: '1',
              homeTeam: 'Arsenal',
              awayTeam: 'Chelsea',
              status: MatchStatus.live,
              league: 'Premier League',
              leagueId: '4328',
              matchDate: DateTime(2026, 5, 14, 18),
            ),
            Match(
              id: '2',
              homeTeam: 'Barcelona',
              awayTeam: 'Girona',
              status: MatchStatus.upcoming,
              league: 'La Liga',
              leagueId: '4335',
              matchDate: DateTime(2026, 5, 14, 20),
            ),
          ]),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(todayMatchesProvider.future);
    final value = container.read(liveMatchesProvider).requireValue;

    expect(value, hasLength(1));
    expect(value.first.id, '1');
  });
}
