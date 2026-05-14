import 'package:flutter_test/flutter_test.dart';
import 'package:live_kick/data/mappers/backend_match_mapper.dart';
import 'package:live_kick/domain/entities/match_status.dart';

void main() {
  test('maps live match payload', () {
    final match = mapBackendMatch(<String, dynamic>{
      'id': '123',
      'homeTeam': 'Arsenal',
      'awayTeam': 'Chelsea',
      'homeScore': '2',
      'awayScore': '1',
      'status': 'live',
      'minute': "67'",
      'league': 'Premier League',
      'leagueId': '4328',
      'matchDate': '2026-05-14T18:30:00.000Z',
    });

    expect(match.id, '123');
    expect(match.status, MatchStatus.live);
    expect(match.scoreDisplay, '2 - 1');
    expect(match.league, 'Premier League');
  });

  test('maps upcoming match payload', () {
    final match = mapBackendMatch(<String, dynamic>{
      'id': '456',
      'homeTeam': 'Barcelona',
      'awayTeam': 'Real Madrid',
      'status': 'upcoming',
      'league': 'La Liga',
      'leagueId': '4335',
      'matchDate': '2026-05-16T20:00:00.000Z',
    });

    expect(match.status, MatchStatus.upcoming);
    expect(match.scoreDisplay, 'vs');
  });
}
