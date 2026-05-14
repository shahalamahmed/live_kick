import '../entities/highlight.dart';

abstract class HighlightsRepository {
  Future<List<Highlight>> fetchHighlights();
}
