import '../entities/match.dart';

abstract class MatchesRepository {
  Future<List<Match>> fetchTodayMatches();

  Future<List<Match>> fetchMatchesByDate(DateTime date);
}
