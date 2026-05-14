import 'package:flutter_test/flutter_test.dart';
import 'package:live_kick/data/mappers/sports_match_mapper.dart';
import 'package:live_kick/domain/entities/match_status.dart';

void main() {
  test('maps live match payload', () {
    final match = mapSportsMatch(<String, dynamic>{
      'idEvent': '123',
      'strHomeTeam': 'Arsenal',
      'strAwayTeam': 'Chelsea',
      'intHomeScore': '2',
      'intAwayScore': '1',
      'strStatus': 'In Progress',
      'strProgress': "67'",
      'strLeague': 'Premier League',
      'idLeague': '4328',
      'dateEvent': '2026-05-14',
      'strTime': '18:30:00',
    });

    expect(match.id, '123');
    expect(match.status, MatchStatus.live);
    expect(match.scoreDisplay, '2 - 1');
    expect(match.league, 'Premier League');
  });

  test('maps upcoming match payload', () {
    final match = mapSportsMatch(<String, dynamic>{
      'idEvent': '456',
      'strHomeTeam': 'Barcelona',
      'strAwayTeam': 'Real Madrid',
      'strStatus': '',
      'strLeague': 'La Liga',
      'idLeague': '4335',
      'dateEvent': '2026-05-16',
      'strTime': '20:00:00',
    });

    expect(match.status, MatchStatus.upcoming);
    expect(match.scoreDisplay, 'vs');
  });
}
