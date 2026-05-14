import '../../domain/entities/match.dart';

const List<String> _nationalCompetitionKeywords = <String>[
  'world cup',
  'uefa nations league',
  'euro',
  'copa america',
  'africa cup',
  'asian cup',
  'concacaf',
  'friendly international',
  'international',
  'qualifier',
  'olympic',
];

bool isNationalTeamMatch(Match match) {
  final String league = match.league.toLowerCase();
  return _nationalCompetitionKeywords.any(league.contains);
}
