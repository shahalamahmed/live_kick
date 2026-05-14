import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/admin_prefs.dart';
import '../../../core/config/app_constants.dart';
import '../../../core/di/repository_providers.dart';
import '../../../data/datasources/admin_api_client.dart';
import '../../../domain/entities/match.dart';
import '../../../domain/entities/stream_link.dart';
import '../../../domain/entities/standing.dart';

final Provider<AdminApiClient> adminApiClientProvider = Provider<AdminApiClient>((Ref ref) {
  final AdminApiClient client = AdminApiClient();
  ref.onDispose(client.dispose);
  return client;
});

final StateProvider<String> adminTokenProvider = StateProvider<String>((Ref ref) => '');

final StateProvider<DateTime> adminSelectedDateProvider = StateProvider<DateTime>((Ref ref) => DateTime.now());

final FutureProvider<SharedPreferences> sharedPreferencesProvider = FutureProvider<SharedPreferences>((Ref ref) async {
  return SharedPreferences.getInstance();
});

final FutureProvider<List<Match>> adminMatchesProvider = FutureProvider<List<Match>>((Ref ref) async {
  return ref.watch(matchesRepositoryProvider).fetchMatchesByDate(ref.watch(adminSelectedDateProvider));
});

final FutureProviderFamily<List<StreamLink>, String> adminStreamsProvider =
    FutureProvider.family<List<StreamLink>, String>((Ref ref, String matchId) async {
  return ref.watch(streamsRepositoryProvider).fetchStreams(matchId);
});

final StateProvider<String> adminSyncLeagueProvider = StateProvider<String>((Ref ref) => AppConstants.leagueEpl);

final FutureProvider<List<Standing>> adminStandingsPreviewProvider = FutureProvider<List<Standing>>((Ref ref) async {
  return ref.watch(standingsRepositoryProvider).fetchStandings(ref.watch(adminSyncLeagueProvider));
});

final Provider<List<MapEntry<String, String>>> adminLeagueOptionsProvider = Provider<List<MapEntry<String, String>>>((Ref ref) {
  return const <MapEntry<String, String>>[
    MapEntry<String, String>('Premier League', AppConstants.leagueEpl),
    MapEntry<String, String>('La Liga', AppConstants.leagueLaLiga),
    MapEntry<String, String>('Bundesliga', AppConstants.leagueBundesliga),
    MapEntry<String, String>('Serie A', AppConstants.leagueSerieA),
    MapEntry<String, String>('Ligue 1', AppConstants.leagueLigue1),
    MapEntry<String, String>('Champions League', AppConstants.leagueUcl),
  ];
});

final FutureProvider<String> savedAdminTokenProvider = FutureProvider<String>((Ref ref) async {
  final SharedPreferences prefs = await ref.watch(sharedPreferencesProvider.future);
  return prefs.getString(AdminPrefs.adminTokenKey) ?? '';
});
