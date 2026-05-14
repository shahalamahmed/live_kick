import 'match_status.dart';
import 'stream_link.dart';

class Match {
  const Match({
    required this.id,
    required this.homeTeam,
    required this.awayTeam,
    this.homeScore,
    this.awayScore,
    this.minute,
    required this.status,
    required this.league,
    required this.leagueId,
    this.homeLogo,
    this.awayLogo,
    required this.matchDate,
    this.streams = const <StreamLink>[],
  });

  final String id;
  final String homeTeam;
  final String awayTeam;
  final String? homeScore;
  final String? awayScore;
  final String? minute;
  final MatchStatus status;
  final String league;
  final String leagueId;
  final String? homeLogo;
  final String? awayLogo;
  final DateTime matchDate;
  final List<StreamLink> streams;

  String get scoreDisplay {
    if (status == MatchStatus.upcoming) {
      return 'vs';
    }
    return '${homeScore ?? '0'} - ${awayScore ?? '0'}';
  }

  Match copyWith({
    List<StreamLink>? streams,
  }) {
    return Match(
      id: id,
      homeTeam: homeTeam,
      awayTeam: awayTeam,
      homeScore: homeScore,
      awayScore: awayScore,
      minute: minute,
      status: status,
      league: league,
      leagueId: leagueId,
      homeLogo: homeLogo,
      awayLogo: awayLogo,
      matchDate: matchDate,
      streams: streams ?? this.streams,
    );
  }
}
