import '../entities/standing.dart';

abstract class StandingsRepository {
  Future<List<Standing>> fetchStandings(String leagueId);
}
