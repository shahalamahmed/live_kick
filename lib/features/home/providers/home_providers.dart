import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../../../core/utils/match_filters.dart';
import '../../../domain/entities/match.dart';
import '../../../domain/entities/match_status.dart';

final FutureProvider<List<Match>> todayMatchesProvider = FutureProvider<List<Match>>((Ref ref) async {
  return ref.watch(matchesRepositoryProvider).fetchTodayMatches();
});

final Provider<AsyncValue<List<Match>>> liveMatchesProvider = Provider<AsyncValue<List<Match>>>((Ref ref) {
  return ref.watch(todayMatchesProvider).whenData(
        (List<Match> matches) => matches.where((Match match) => match.status == MatchStatus.live).toList(),
      );
});

final Provider<AsyncValue<List<Match>>> upcomingMatchesProvider = Provider<AsyncValue<List<Match>>>((Ref ref) {
  return ref.watch(todayMatchesProvider).whenData(
        (List<Match> matches) => matches.where((Match match) => match.status == MatchStatus.upcoming).toList(),
      );
});

final Provider<AsyncValue<List<Match>>> nationalTeamMatchesProvider = Provider<AsyncValue<List<Match>>>((Ref ref) {
  return ref.watch(todayMatchesProvider).whenData(
        (List<Match> matches) => matches.where(isNationalTeamMatch).toList(),
      );
});
