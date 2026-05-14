import 'stream_type.dart';

class StreamLink {
  const StreamLink({
    required this.id,
    required this.label,
    required this.url,
    required this.type,
    this.quality = 'HD',
    this.referer,
    this.userAgent,
    this.isAvailable = true,
  });

  final String id;
  final String label;
  final String url;
  final StreamType type;
  final String quality;
  final String? referer;
  final String? userAgent;
  final bool isAvailable;

  bool get isHighDefinition => quality == 'HD' || quality == 'FHD';
}
