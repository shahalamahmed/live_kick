import '../../domain/entities/match.dart';
import '../../domain/repositories/matches_repository.dart';
import '../datasources/backend_api_client.dart';
import '../mappers/backend_match_mapper.dart';

class MatchesRepositoryImpl implements MatchesRepository {
  MatchesRepositoryImpl(this._apiClient);

  final BackendApiClient _apiClient;

  @override
  Future<List<Match>> fetchMatchesByDate(DateTime date) async {
    final List<Map<String, dynamic>> items = await _apiClient.fetchMatchesByDate(date);
    return items.map(mapBackendMatch).toList();
  }

  @override
  Future<List<Match>> fetchTodayMatches() async {
    final List<Map<String, dynamic>> items = await _apiClient.fetchTodayMatches();
    return items.map(mapBackendMatch).toList();
  }
}
