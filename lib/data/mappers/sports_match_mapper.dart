import '../../domain/entities/match.dart';
import '../../domain/entities/match_status.dart';

Match mapSportsMatch(Map<String, dynamic> json) {
  final String rawStatus = json['strStatus']?.toString() ?? '';
  final String minuteText = json['strProgress']?.toString().trim() ?? '';
  return Match(
    id: json['idEvent']?.toString() ?? '',
    homeTeam: json['strHomeTeam']?.toString() ?? '',
    awayTeam: json['strAwayTeam']?.toString() ?? '',
    homeScore: json['intHomeScore']?.toString(),
    awayScore: json['intAwayScore']?.toString(),
    minute: minuteText.isNotEmpty ? minuteText : rawStatus,
    status: _parseStatus(rawStatus, minuteText),
    league: json['strLeague']?.toString() ?? '',
    leagueId: json['idLeague']?.toString() ?? '',
    homeLogo: json['strHomeTeamBadge']?.toString(),
    awayLogo: json['strAwayTeamBadge']?.toString(),
    matchDate: _parseMatchDate(
      json['dateEvent']?.toString(),
      json['strTime']?.toString(),
    ),
  );
}

MatchStatus _parseStatus(String rawStatus, String minuteText) {
  final String value = rawStatus.toLowerCase();
  if (value.contains('finished') || value == 'ft') {
    return MatchStatus.finished;
  }
  if (minuteText.isNotEmpty || value.contains('live') || value.contains('in progress') || value.contains('half time')) {
    return MatchStatus.live;
  }
  return MatchStatus.upcoming;
}

DateTime _parseMatchDate(String? date, String? time) {
  final String datePart = date?.trim() ?? '';
  final String timePart = time?.trim() ?? '';
  if (datePart.isEmpty) {
    return DateTime.now();
  }
  final DateTime? parsed = DateTime.tryParse('$datePart ${timePart.isEmpty ? '00:00:00' : timePart}');
  return parsed ?? DateTime.now();
}
