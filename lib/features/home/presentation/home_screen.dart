import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/match.dart';
import '../../../shared/widgets/widgets.dart';
import '../providers/home_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Match>> liveAsync = ref.watch(liveMatchesProvider);
    final AsyncValue<List<Match>> upcomingAsync = ref.watch(upcomingMatchesProvider);
    final AsyncValue<List<Match>> nationalAsync = ref.watch(nationalTeamMatchesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: <Widget>[
          IconButton(
            onPressed: () => context.push('/admin'),
            icon: const Icon(Icons.admin_panel_settings_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.primary,
        onRefresh: () async {
          ref.invalidate(todayMatchesProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: <Widget>[
            _SectionHeader(
              title: 'Live Now',
              trailing: liveAsync.whenOrNull(
                data: (List<Match> matches) => matches.isEmpty ? null : _LiveCount(count: matches.length),
              ),
            ),
            liveAsync.when(
              loading: () => Column(
                children: List<Widget>.generate(2, (int index) => const ShimmerMatchCard()),
              ),
              error: (Object error, StackTrace stackTrace) => ApiErrorWidget(
                message: 'Could not load live matches',
                onRetry: () => ref.invalidate(todayMatchesProvider),
              ),
              data: (List<Match> matches) {
                if (matches.isEmpty) {
                  return const _EmptyState(message: 'No live matches right now');
                }
                return Column(
                  children: matches
                      .map(
                        (Match match) => MatchCard(
                          match: match,
                          onWatchTap: () => context.push('/stream', extra: match),
                        ),
                      )
                      .toList(),
                );
              },
            ),
            const SizedBox(height: 12),
            const _SectionHeader(title: 'Upcoming Today'),
            upcomingAsync.when(
              loading: () => Column(
                children: List<Widget>.generate(3, (int index) => const ShimmerMatchCard()),
              ),
              error: (Object error, StackTrace stackTrace) => ApiErrorWidget(
                message: 'Could not load upcoming matches',
                onRetry: () => ref.invalidate(todayMatchesProvider),
              ),
              data: (List<Match> matches) {
                if (matches.isEmpty) {
                  return const _EmptyState(message: 'No upcoming matches today');
                }
                return Column(
                  children: matches.map((Match match) => MatchCard(match: match)).toList(),
                );
              },
            ),
            const SizedBox(height: 12),
            nationalAsync.when(
              data: (List<Match> matches) {
                if (matches.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const _SectionHeader(title: 'National Teams Today'),
                    ...matches.map(
                      (Match match) => MatchCard(
                        match: match,
                        onWatchTap: () => context.push('/stream', extra: match),
                      ),
                    ),
                  ],
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (Object error, StackTrace stackTrace) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.trailing,
  });

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          trailing ?? const SizedBox.shrink(),
        ],
      ),
    );
  }
}

class _LiveCount extends StatelessWidget {
  const _LiveCount({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.liveRed.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.liveRed.withValues(alpha: 0.3)),
      ),
      child: Text(
        '$count Live',
        style: const TextStyle(
          color: AppTheme.liveRed,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
      ),
    );
  }
}
