import '../../domain/entities/stream_link.dart';
import '../../domain/entities/stream_type.dart';
import '../../domain/repositories/streams_repository.dart';

class StreamsRepositoryImpl implements StreamsRepository {
  @override
  Future<List<StreamLink>> fetchStreams(String matchId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return <StreamLink>[
      StreamLink(
        id: '${matchId}_main',
        label: 'Main Stream',
        url: 'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8',
        type: StreamType.m3u8,
        quality: 'HD',
      ),
      StreamLink(
        id: '${matchId}_backup',
        label: 'Backup Stream',
        url: 'https://demo.unified-streaming.com/k8s/features/stable/video/tears-of-steel/tears-of-steel.ism/.m3u8',
        type: StreamType.m3u8,
        quality: 'HD',
      ),
      StreamLink(
        id: '${matchId}_embed',
        label: 'Embed Stream',
        url: 'https://www.youtube.com/embed/M7lc1UVf-VE?autoplay=1&playsinline=1',
        type: StreamType.embed,
        quality: 'SD',
      ),
    ];
  }
}
