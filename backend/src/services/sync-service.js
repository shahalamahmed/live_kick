class SyncService {
  constructor(providerService) {
    this.providerService = providerService;
  }

  async syncFixtures(date = new Date()) {
    const matches = await this.providerService.fetchMatchesByDate(date);
    return {
      syncedAt: new Date().toISOString(),
      date: date.toISOString(),
      count: matches.length
    };
  }

  async syncStandings(leagueId, season = '2024-2025') {
    const standings = await this.providerService.fetchStandings(leagueId, season);
    return {
      syncedAt: new Date().toISOString(),
      leagueId,
      season,
      count: standings.length
    };
  }
}

module.exports = { SyncService };
