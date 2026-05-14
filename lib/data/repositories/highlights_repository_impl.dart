import '../../domain/entities/highlight.dart';
import '../../domain/repositories/highlights_repository.dart';

class HighlightsRepositoryImpl implements HighlightsRepository {
  @override
  Future<List<Highlight>> fetchHighlights() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final DateTime now = DateTime.now();
    return <Highlight>[
      Highlight(
        id: '1',
        title: 'Arsenal vs Man City Highlights',
        league: 'Premier League',
        youtubeId: 'dQw4w9WgXcQ',
        duration: '4:32',
        views: '1.2M',
        publishedAt: now.subtract(const Duration(hours: 3)),
      ),
      Highlight(
        id: '2',
        title: 'Barcelona vs Real Madrid Highlights',
        league: 'La Liga',
        youtubeId: 'M7lc1UVf-VE',
        duration: '6:10',
        views: '3.8M',
        publishedAt: now.subtract(const Duration(hours: 8)),
      ),
      Highlight(
        id: '3',
        title: 'Champions League Top Goals',
        league: 'Champions League',
        youtubeId: 'ysz5S6PUM-U',
        duration: '8:45',
        views: '5.1M',
        publishedAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }
}
