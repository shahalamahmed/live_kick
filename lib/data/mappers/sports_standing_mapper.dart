import '../../domain/entities/standing.dart';

Standing mapSportsStanding(Map<String, dynamic> json) {
  return Standing(
    position: int.tryParse(json['intRank']?.toString() ?? '0') ?? 0,
    teamId: json['idTeam']?.toString() ?? '',
    teamName: json['strTeam']?.toString() ?? '',
    teamLogo: json['strBadge']?.toString() ?? json['strTeamBadge']?.toString(),
    played: int.tryParse(json['intPlayed']?.toString() ?? '0') ?? 0,
    won: int.tryParse(json['intWin']?.toString() ?? '0') ?? 0,
    drawn: int.tryParse(json['intDraw']?.toString() ?? '0') ?? 0,
    lost: int.tryParse(json['intLoss']?.toString() ?? '0') ?? 0,
    goalsFor: int.tryParse(json['intGoalsFor']?.toString() ?? '0') ?? 0,
    goalsAgainst: int.tryParse(json['intGoalsAgainst']?.toString() ?? '0') ?? 0,
    points: int.tryParse(json['intPoints']?.toString() ?? '0') ?? 0,
  );
}
