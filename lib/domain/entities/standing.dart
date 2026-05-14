class Standing {
  const Standing({
    required this.position,
    required this.teamId,
    required this.teamName,
    this.teamLogo,
    required this.played,
    required this.won,
    required this.drawn,
    required this.lost,
    required this.goalsFor,
    required this.goalsAgainst,
    required this.points,
  });

  final int position;
  final String teamId;
  final String teamName;
  final String? teamLogo;
  final int played;
  final int won;
  final int drawn;
  final int lost;
  final int goalsFor;
  final int goalsAgainst;
  final int points;

  int get goalDifference => goalsFor - goalsAgainst;

  String get goalDifferenceLabel => goalDifference >= 0 ? '+$goalDifference' : '$goalDifference';
}
