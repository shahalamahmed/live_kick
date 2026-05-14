import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/match.dart';
import '../../domain/entities/match_status.dart';
import 'live_badge.dart';
import 'team_logo.dart';

class MatchCard extends StatelessWidget {
  const MatchCard({
    super.key,
    required this.match,
    this.onTap,
    this.onWatchTap,
  });

  final Match match;
  final VoidCallback? onTap;
  final VoidCallback? onWatchTap;

  @override
  Widget build(BuildContext context) {
    final bool isLive = match.status == MatchStatus.live;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isLive ? AppTheme.liveRed.withValues(alpha: 0.6) : AppTheme.border,
            width: isLive ? 1.5 : 0.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      match.league,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (isLive)
                    LiveBadge(minute: match.minute)
                  else if (match.status == MatchStatus.finished)
                    const Text('FT', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12))
                  else
                    Text(
                      _formatTime(match.matchDate),
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      children: <Widget>[
                        TeamLogo(logoUrl: match.homeLogo, teamName: match.homeTeam),
                        const SizedBox(height: 6),
                        Text(
                          match.homeTeam,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      match.scoreDisplay,
                      style: TextStyle(
                        fontSize: isLive ? 24 : 18,
                        fontWeight: FontWeight.w800,
                        color: isLive ? AppTheme.liveRed : AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: <Widget>[
                        TeamLogo(logoUrl: match.awayLogo, teamName: match.awayTeam),
                        const SizedBox(height: 6),
                        Text(
                          match.awayTeam,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (isLive) ...<Widget>[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onWatchTap,
                    icon: const Icon(Icons.play_arrow_rounded, size: 18),
                    label: const Text('Watch Live'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime value) {
    final String hour = value.hour.toString().padLeft(2, '0');
    final String minute = value.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
