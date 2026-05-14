import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/match.dart';
import '../../../shared/widgets/widgets.dart';
import '../providers/schedule_providers.dart';

class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key});

  static const List<String> _leagues = <String>[
    'All',
    'National Teams',
    'Premier League',
    'La Liga',
    'Champions League',
    'Bundesliga',
    'Serie A',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DateTime selectedDate = ref.watch(selectedDateProvider);
    final String? selectedLeague = ref.watch(selectedLeagueProvider);
    final AsyncValue<List<Match>> matchesAsync = ref.watch(filteredScheduleProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Schedule')),
      body: Column(
        children: <Widget>[
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: 7,
              itemBuilder: (BuildContext context, int index) {
                final DateTime date = DateTime.now().add(Duration(days: index - 2));
                final bool isSelected = _isSameDay(date, selectedDate);
                return GestureDetector(
                  onTap: () => ref.read(selectedDateProvider.notifier).state = date,
                  child: Container(
                    width: 56,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.primary : AppTheme.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? AppTheme.primary : AppTheme.border,
                        width: 0.5,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          _dayLabel(date, index),
                          style: TextStyle(
                            fontSize: 9,
                            color: isSelected ? Colors.white70 : AppTheme.textSecondary,
                          ),
                        ),
                        Text(
                          '${date.day}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _leagues.length,
              itemBuilder: (BuildContext context, int index) {
                final String league = _leagues[index];
                final bool isAll = league == 'All';
                final bool isSelected = isAll ? selectedLeague == null : selectedLeague == league;
                return GestureDetector(
                  onTap: () => ref.read(selectedLeagueProvider.notifier).state = isAll ? null : league,
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.primary : AppTheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? AppTheme.primary : AppTheme.border,
                        width: 0.5,
                      ),
                    ),
                    child: Text(
                      league,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isSelected ? Colors.white : AppTheme.textSecondary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: matchesAsync.when(
              loading: () => ListView(
                padding: const EdgeInsets.all(16),
                children: List<Widget>.generate(4, (int index) => const ShimmerMatchCard()),
              ),
              error: (Object error, StackTrace stackTrace) => ApiErrorWidget(
                message: 'Could not load schedule',
                onRetry: () => ref.invalidate(scheduleMatchesProvider),
              ),
              data: (List<Match> matches) {
                if (matches.isEmpty) {
                  return const Center(
                    child: Text('No matches', style: TextStyle(color: AppTheme.textSecondary)),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  itemCount: matches.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Match match = matches[index];
                    return MatchCard(
                      match: match,
                      onWatchTap: () => context.push('/stream', extra: match),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _dayLabel(DateTime date, int index) {
    if (index == 2) {
      return 'Today';
    }
    if (index == 3) {
      return 'Tomorrow';
    }
    if (index == 1) {
      return 'Yesterday';
    }
    const List<String> days = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1];
  }
}
