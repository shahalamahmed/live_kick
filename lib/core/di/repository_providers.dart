import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/backend_api_client.dart';
import '../../data/repositories/highlights_repository_impl.dart';
import '../../data/repositories/matches_repository_impl.dart';
import '../../data/repositories/standings_repository_impl.dart';
import '../../data/repositories/streams_repository_impl.dart';
import '../../domain/repositories/highlights_repository.dart';
import '../../domain/repositories/matches_repository.dart';
import '../../domain/repositories/standings_repository.dart';
import '../../domain/repositories/streams_repository.dart';

final Provider<BackendApiClient> backendApiClientProvider = Provider<BackendApiClient>((Ref ref) {
  final BackendApiClient client = BackendApiClient();
  ref.onDispose(client.dispose);
  return client;
});

final Provider<MatchesRepository> matchesRepositoryProvider = Provider<MatchesRepository>((Ref ref) {
  return MatchesRepositoryImpl(ref.watch(backendApiClientProvider));
});

final Provider<StandingsRepository> standingsRepositoryProvider = Provider<StandingsRepository>((Ref ref) {
  return StandingsRepositoryImpl(ref.watch(backendApiClientProvider));
});

final Provider<HighlightsRepository> highlightsRepositoryProvider = Provider<HighlightsRepository>((Ref ref) {
  return HighlightsRepositoryImpl(ref.watch(backendApiClientProvider));
});

final Provider<StreamsRepository> streamsRepositoryProvider = Provider<StreamsRepository>((Ref ref) {
  return StreamsRepositoryImpl(ref.watch(backendApiClientProvider));
});
