const { env } = require('../config/env');

function formatDate(date) {
  const month = `${date.getUTCMonth() + 1}`.padStart(2, '0');
  const day = `${date.getUTCDate()}`.padStart(2, '0');
  return `${date.getUTCFullYear()}-${month}-${day}`;
}

function parseMatchStatus(rawStatus, minuteText) {
  const value = `${rawStatus ?? ''}`.toLowerCase();
  if (value.includes('finished') || value === 'ft') {
    return 'finished';
  }
  if (minuteText || value.includes('live') || value.includes('in progress') || value.includes('half time')) {
    return 'live';
  }
  return 'upcoming';
}

function parseMatchDate(date, time) {
  if (!date) {
    return new Date().toISOString();
  }
  const parsed = new Date(`${date} ${time || '00:00:00'}`);
  if (Number.isNaN(parsed.getTime())) {
    return new Date().toISOString();
  }
  return parsed.toISOString();
}

function mapMatch(item) {
  const minute = `${item.strProgress ?? ''}`.trim();
  return {
    id: `${item.idEvent ?? ''}`,
    homeTeam: `${item.strHomeTeam ?? ''}`,
    awayTeam: `${item.strAwayTeam ?? ''}`,
    homeScore: item.intHomeScore == null ? null : `${item.intHomeScore}`,
    awayScore: item.intAwayScore == null ? null : `${item.intAwayScore}`,
    minute: minute || `${item.strStatus ?? ''}`,
    status: parseMatchStatus(item.strStatus, minute),
    league: `${item.strLeague ?? ''}`,
    leagueId: `${item.idLeague ?? ''}`,
    homeLogo: item.strHomeTeamBadge ? `${item.strHomeTeamBadge}` : null,
    awayLogo: item.strAwayTeamBadge ? `${item.strAwayTeamBadge}` : null,
    matchDate: parseMatchDate(item.dateEvent, item.strTime)
  };
}

function mapStanding(item) {
  return {
    position: Number.parseInt(`${item.intRank ?? '0'}`, 10) || 0,
    teamId: `${item.idTeam ?? ''}`,
    teamName: `${item.strTeam ?? ''}`,
    teamLogo: item.strBadge || item.strTeamBadge ? `${item.strBadge || item.strTeamBadge}` : null,
    played: Number.parseInt(`${item.intPlayed ?? '0'}`, 10) || 0,
    won: Number.parseInt(`${item.intWin ?? '0'}`, 10) || 0,
    drawn: Number.parseInt(`${item.intDraw ?? '0'}`, 10) || 0,
    lost: Number.parseInt(`${item.intLoss ?? '0'}`, 10) || 0,
    goalsFor: Number.parseInt(`${item.intGoalsFor ?? '0'}`, 10) || 0,
    goalsAgainst: Number.parseInt(`${item.intGoalsAgainst ?? '0'}`, 10) || 0,
    points: Number.parseInt(`${item.intPoints ?? '0'}`, 10) || 0
  };
}

function mapHighlight(item, index) {
  return {
    id: `${item.id ?? index + 1}`,
    title: `${item.title ?? ''}`,
    league: `${item.league ?? ''}`,
    youtubeId: `${item.youtubeId ?? ''}`,
    thumbnail: item.thumbnail ? `${item.thumbnail}` : null,
    duration: `${item.duration ?? ''}`,
    views: `${item.views ?? ''}`,
    publishedAt: item.publishedAt ?? new Date().toISOString()
  };
}

class ProviderService {
  constructor(fetchImpl = fetch) {
    this.fetchImpl = fetchImpl;
  }

  async fetchMatchesByDate(date) {
    const response = await this.fetchImpl(`${env.sportsProviderBaseUrl}/eventsday.php?d=${formatDate(date)}&s=Soccer`);
    if (!response.ok) {
      throw new Error('Failed to fetch matches');
    }
    const payload = await response.json();
    const events = Array.isArray(payload.events) ? payload.events : [];
    return events.map(mapMatch);
  }

  async fetchLiveMatches() {
    const matches = await this.fetchMatchesByDate(new Date());
    return matches.filter((match) => match.status === 'live');
  }

  async fetchMatchById(matchId) {
    const response = await this.fetchImpl(`${env.sportsProviderBaseUrl}/lookupevent.php?id=${matchId}`);
    if (!response.ok) {
      throw new Error('Failed to fetch match');
    }
    const payload = await response.json();
    const event = Array.isArray(payload.events) ? payload.events[0] : null;
    if (!event) {
      return null;
    }
    return mapMatch(event);
  }

  async fetchStandings(leagueId, season = '2024-2025') {
    const response = await this.fetchImpl(`${env.sportsProviderBaseUrl}/lookuptable.php?l=${leagueId}&s=${season}`);
    if (!response.ok) {
      throw new Error('Failed to fetch standings');
    }
    const payload = await response.json();
    const rows = Array.isArray(payload.table) ? payload.table : [];
    return rows.map(mapStanding).sort((a, b) => a.position - b.position);
  }

  async fetchTeam(teamId) {
    const response = await this.fetchImpl(`${env.sportsProviderBaseUrl}/lookupteam.php?id=${teamId}`);
    if (!response.ok) {
      throw new Error('Failed to fetch team');
    }
    const payload = await response.json();
    const team = Array.isArray(payload.teams) ? payload.teams[0] : null;
    if (!team) {
      return null;
    }
    return {
      id: `${team.idTeam ?? ''}`,
      name: `${team.strTeam ?? ''}`,
      badge: team.strBadge ? `${team.strBadge}` : null,
      country: team.strCountry ? `${team.strCountry}` : null,
      league: team.strLeague ? `${team.strLeague}` : null,
      description: team.strDescriptionEN ? `${team.strDescriptionEN}` : null,
      category: team.strSport ? `${team.strSport}` : null
    };
  }

  async fetchHighlights() {
    return [
      mapHighlight({
        id: '1',
        title: 'Arsenal vs Man City Highlights',
        league: 'Premier League',
        youtubeId: 'dQw4w9WgXcQ',
        duration: '4:32',
        views: '1.2M',
        publishedAt: new Date(Date.now() - 3 * 3600 * 1000).toISOString()
      }, 0),
      mapHighlight({
        id: '2',
        title: 'Barcelona vs Real Madrid Highlights',
        league: 'La Liga',
        youtubeId: 'M7lc1UVf-VE',
        duration: '6:10',
        views: '3.8M',
        publishedAt: new Date(Date.now() - 8 * 3600 * 1000).toISOString()
      }, 1)
    ];
  }
}

module.exports = { ProviderService };
