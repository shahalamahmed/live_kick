import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_constants.dart';
import '../../../core/di/repository_providers.dart';
import '../../../domain/entities/standing.dart';

final StateProvider<String> selectedLeagueForTableProvider =
    StateProvider<String>((Ref ref) => AppConstants.leagueEpl);

final FutureProvider<List<Standing>> standingsProvider = FutureProvider<List<Standing>>((Ref ref) async {
  return ref.watch(standingsRepositoryProvider).fetchStandings(ref.watch(selectedLeagueForTableProvider));
});
