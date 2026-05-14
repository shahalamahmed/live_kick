import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../../../domain/entities/highlight.dart';

final FutureProvider<List<Highlight>> highlightsProvider = FutureProvider<List<Highlight>>((Ref ref) async {
  return ref.watch(highlightsRepositoryProvider).fetchHighlights();
});
