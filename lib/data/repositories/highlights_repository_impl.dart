import '../../domain/entities/highlight.dart';
import '../../domain/repositories/highlights_repository.dart';
import '../datasources/backend_api_client.dart';
import '../mappers/backend_highlight_mapper.dart';

class HighlightsRepositoryImpl implements HighlightsRepository {
  HighlightsRepositoryImpl(this._apiClient);

  final BackendApiClient _apiClient;

  @override
  Future<List<Highlight>> fetchHighlights() async {
    final List<Map<String, dynamic>> items = await _apiClient.fetchHighlights();
    return items.map(mapBackendHighlight).toList();
  }
}
