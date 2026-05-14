import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/standing.dart';
import '../../../shared/widgets/api_error_widget.dart';
import '../providers/table_providers.dart';

class TableScreen extends ConsumerWidget {
  const TableScreen({super.key});

  static const Map<String, String> _leagues = <String, String>{
    'Premier League': AppConstants.leagueEpl,
    'La Liga': AppConstants.leagueLaLiga,
    'Bundesliga': AppConstants.leagueBundesliga,
    'Serie A': AppConstants.leagueSerieA,
    'Ligue 1': AppConstants.leagueLigue1,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String selectedLeagueId = ref.watch(selectedLeagueForTableProvider);
    final AsyncValue<List<Standing>> standingsAsync = ref.watch(standingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('League Table')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: DropdownButtonFormField<String>(
              initialValue: selectedLeagueId,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppTheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppTheme.border, width: 0.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppTheme.border, width: 0.5),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              dropdownColor: AppTheme.surface,
              items: _leagues.entries
                  .map(
                    (MapEntry<String, String> entry) => DropdownMenuItem<String>(
                      value: entry.value,
                      child: Text(entry.key),
                    ),
                  )
                  .toList(),
              onChanged: (String? value) {
                ref.read(selectedLeagueForTableProvider.notifier).state = value ?? AppConstants.leagueEpl;
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: AppTheme.surface,
            child: const Row(
              children: <Widget>[
                SizedBox(width: 28, child: Text('#', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w600))),
                Expanded(child: Text('Team', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w600))),
                SizedBox(width: 28, child: Text('P', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w600))),
                SizedBox(width: 28, child: Text('W', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w600))),
                SizedBox(width: 28, child: Text('L', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w600))),
                SizedBox(width: 32, child: Text('GD', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w600))),
                SizedBox(width: 36, child: Text('Pts', textAlign: TextAlign.right, style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w600))),
              ],
            ),
          ),
          const Divider(height: 0),
          Expanded(
            child: standingsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primary)),
              error: (Object error, StackTrace stackTrace) => ApiErrorWidget(
                message: 'Could not load standings',
                onRetry: () => ref.invalidate(standingsProvider),
              ),
              data: (List<Standing> standings) {
                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: 100),
                  itemCount: standings.length,
                  separatorBuilder: (BuildContext context, int index) => const Divider(height: 0),
                  itemBuilder: (BuildContext context, int index) {
                    final Standing standing = standings[index];
                    final bool isTopZone = index < 4;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      color: isTopZone ? Colors.blue.withValues(alpha: 0.05) : Colors.transparent,
                      child: Row(
                        children: <Widget>[
                          SizedBox(
                            width: 28,
                            child: Text(
                              '${standing.position}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isTopZone ? Colors.blue[400] : AppTheme.textSecondary,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: <Widget>[
                                if (standing.teamLogo != null && standing.teamLogo!.isNotEmpty)
                                  CachedNetworkImage(imageUrl: standing.teamLogo!, width: 20, height: 20)
                                else
                                  const SizedBox(width: 20, height: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    standing.teamName,
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 28, child: Text('${standing.played}', textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13))),
                          SizedBox(width: 28, child: Text('${standing.won}', textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13))),
                          SizedBox(width: 28, child: Text('${standing.lost}', textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13))),
                          SizedBox(
                            width: 32,
                            child: Text(
                              standing.goalDifferenceLabel,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: standing.goalDifference >= 0 ? Colors.green[400] : Colors.red[400],
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 36,
                            child: Text(
                              '${standing.points}',
                              textAlign: TextAlign.right,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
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
}
