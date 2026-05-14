import '../../domain/entities/match.dart';
import '../../domain/entities/match_status.dart';

Match mapBackendMatch(Map<String, dynamic> json) {
  final String rawStatus = json['status']?.toString() ?? 'upcoming';
  return Match(
    id: json['id']?.toString() ?? '',
    homeTeam: json['homeTeam']?.toString() ?? '',
    awayTeam: json['awayTeam']?.toString() ?? '',
    homeScore: json['homeScore']?.toString(),
    awayScore: json['awayScore']?.toString(),
    minute: json['minute']?.toString(),
    status: MatchStatus.values.firstWhere(
      (MatchStatus item) => item.name == rawStatus,
      orElse: () => MatchStatus.upcoming,
    ),
    league: json['league']?.toString() ?? '',
    leagueId: json['leagueId']?.toString() ?? '',
    homeLogo: json['homeLogo']?.toString(),
    awayLogo: json['awayLogo']?.toString(),
    matchDate: DateTime.tryParse(json['matchDate']?.toString() ?? '') ?? DateTime.now(),
  );
}
