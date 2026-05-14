import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../../../core/utils/match_filters.dart';
import '../../../domain/entities/match.dart';

final StateProvider<DateTime> selectedDateProvider = StateProvider<DateTime>((Ref ref) => DateTime.now());

final StateProvider<String?> selectedLeagueProvider = StateProvider<String?>((Ref ref) => null);

final FutureProvider<List<Match>> scheduleMatchesProvider = FutureProvider<List<Match>>((Ref ref) async {
  return ref.watch(matchesRepositoryProvider).fetchMatchesByDate(ref.watch(selectedDateProvider));
});

final Provider<AsyncValue<List<Match>>> filteredScheduleProvider = Provider<AsyncValue<List<Match>>>((Ref ref) {
  final String? league = ref.watch(selectedLeagueProvider);
  return ref.watch(scheduleMatchesProvider).whenData(
        (List<Match> matches) {
          if (league == null) {
            return matches;
          }
          if (league == 'National Teams') {
            return matches.where(isNationalTeamMatch).toList();
          }
          return matches.where((Match match) => match.league == league).toList();
        },
      );
});
