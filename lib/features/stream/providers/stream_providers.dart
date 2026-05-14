import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../../../domain/entities/stream_link.dart';

final FutureProviderFamily<List<StreamLink>, String> streamLinksProvider =
    FutureProvider.family<List<StreamLink>, String>((Ref ref, String matchId) async {
  return ref.watch(streamsRepositoryProvider).fetchStreams(matchId);
});

final StateProviderFamily<int, String> activeStreamIndexProvider =
    StateProvider.family<int, String>((Ref ref, String matchId) => 0);

final StateProviderFamily<String?, String> streamPlaybackErrorProvider =
    StateProvider.family<String?, String>((Ref ref, String matchId) => null);
