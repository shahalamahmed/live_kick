import '../../domain/entities/stream_link.dart';
import '../../domain/repositories/streams_repository.dart';
import '../datasources/backend_api_client.dart';
import '../mappers/backend_stream_mapper.dart';

class StreamsRepositoryImpl implements StreamsRepository {
  StreamsRepositoryImpl(this._apiClient);

  final BackendApiClient _apiClient;

  @override
  Future<List<StreamLink>> fetchStreams(String matchId) async {
    final List<Map<String, dynamic>> items = await _apiClient.fetchStreams(matchId);
    return items.map(mapBackendStream).toList();
  }
}
