import '../../domain/entities/match.dart';
import '../../domain/repositories/matches_repository.dart';
import '../datasources/sports_api_client.dart';
import '../mappers/sports_match_mapper.dart';

class MatchesRepositoryImpl implements MatchesRepository {
  MatchesRepositoryImpl(this._apiClient);

  final SportsApiClient _apiClient;

  @override
  Future<List<Match>> fetchMatchesByDate(DateTime date) async {
    final List<Map<String, dynamic>> items = await _apiClient.fetchEventsByDate(date);
    return items.map(mapSportsMatch).toList();
  }

  @override
  Future<List<Match>> fetchTodayMatches() {
    return fetchMatchesByDate(DateTime.now());
  }
}
