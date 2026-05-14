import '../../domain/entities/stream_link.dart';
import '../../domain/entities/stream_type.dart';

StreamLink mapBackendStream(Map<String, dynamic> json) {
  return StreamLink(
    id: json['id']?.toString() ?? '',
    label: json['label']?.toString() ?? '',
    url: json['url']?.toString() ?? '',
    type: json['type']?.toString() == 'embed' ? StreamType.embed : StreamType.m3u8,
    quality: json['quality']?.toString() ?? 'HD',
    referer: json['referer']?.toString(),
    userAgent: json['userAgent']?.toString(),
    isAvailable: json['isAvailable'] as bool? ?? true,
  );
}
