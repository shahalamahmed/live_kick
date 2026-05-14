import '../../domain/entities/highlight.dart';

Highlight mapBackendHighlight(Map<String, dynamic> json) {
  return Highlight(
    id: json['id']?.toString() ?? '',
    title: json['title']?.toString() ?? '',
    league: json['league']?.toString() ?? '',
    youtubeId: json['youtubeId']?.toString() ?? '',
    thumbnail: json['thumbnail']?.toString(),
    duration: json['duration']?.toString() ?? '',
    views: json['views']?.toString() ?? '',
    publishedAt: DateTime.tryParse(json['publishedAt']?.toString() ?? '') ?? DateTime.now(),
  );
}
