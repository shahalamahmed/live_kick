import '../../domain/entities/standing.dart';

Standing mapBackendStanding(Map<String, dynamic> json) {
  return Standing(
    position: json['position'] as int? ?? 0,
    teamId: json['teamId']?.toString() ?? '',
    teamName: json['teamName']?.toString() ?? '',
    teamLogo: json['teamLogo']?.toString(),
    played: json['played'] as int? ?? 0,
    won: json['won'] as int? ?? 0,
    drawn: json['drawn'] as int? ?? 0,
    lost: json['lost'] as int? ?? 0,
    goalsFor: json['goalsFor'] as int? ?? 0,
    goalsAgainst: json['goalsAgainst'] as int? ?? 0,
    points: json['points'] as int? ?? 0,
  );
}
