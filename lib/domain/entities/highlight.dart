class Highlight {
  const Highlight({
    required this.id,
    required this.title,
    required this.league,
    required this.youtubeId,
    this.thumbnail,
    this.duration = '',
    this.views = '',
    required this.publishedAt,
  });

  final String id;
  final String title;
  final String league;
  final String youtubeId;
  final String? thumbnail;
  final String duration;
  final String views;
  final DateTime publishedAt;

  String get youtubeEmbedUrl => 'https://www.youtube.com/embed/$youtubeId?autoplay=1&playsinline=1';

  String get youtubeThumbnail => thumbnail ?? 'https://img.youtube.com/vi/$youtubeId/mqdefault.jpg';
}
