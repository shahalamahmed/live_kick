import '../../domain/entities/standing.dart';
import '../../domain/repositories/standings_repository.dart';
import '../datasources/backend_api_client.dart';
import '../mappers/backend_standing_mapper.dart';

class StandingsRepositoryImpl implements StandingsRepository {
  StandingsRepositoryImpl(this._apiClient);

  final BackendApiClient _apiClient;

  @override
  Future<List<Standing>> fetchStandings(String leagueId) async {
    final List<Map<String, dynamic>> items = await _apiClient.fetchStandings(leagueId);
    final List<Standing> standings = items.map(mapBackendStanding).toList();
    standings.sort((Standing a, Standing b) => a.position.compareTo(b.position));
    return standings;
  }
}
