import '../entities/stream_link.dart';

abstract class StreamsRepository {
  Future<List<StreamLink>> fetchStreams(String matchId);
}
