const express = require('express');
const { competitions } = require('../config/competitions');

function createPublicRouter({ providerService, streamService }) {
  const router = express.Router();

  router.get('/health', (req, res) => {
    res.json({ ok: true, timestamp: new Date().toISOString() });
  });

  router.get('/matches/live', async (req, res, next) => {
    try {
      const matches = await providerService.fetchLiveMatches();
      res.json(matches);
    } catch (error) {
      next(error);
    }
  });

  router.get('/matches/date/:date', async (req, res, next) => {
    try {
      const date = new Date(`${req.params.date}T00:00:00.000Z`);
      const matches = await providerService.fetchMatchesByDate(date);
      res.json(matches);
    } catch (error) {
      next(error);
    }
  });

  router.get('/matches/:matchId', async (req, res, next) => {
    try {
      const match = await providerService.fetchMatchById(req.params.matchId);
      if (!match) {
        res.status(404).json({ message: 'Match not found' });
        return;
      }
      res.json(match);
    } catch (error) {
      next(error);
    }
  });

  router.get('/matches/:matchId/streams', async (req, res, next) => {
    try {
      const streams = await streamService.listByMatchId(req.params.matchId);
      res.json(streams);
    } catch (error) {
      next(error);
    }
  });

  router.get('/standings/:leagueId', async (req, res, next) => {
    try {
      const standings = await providerService.fetchStandings(req.params.leagueId);
      res.json(standings);
    } catch (error) {
      next(error);
    }
  });

  router.get('/highlights', async (req, res, next) => {
    try {
      const highlights = await providerService.fetchHighlights();
      res.json(highlights);
    } catch (error) {
      next(error);
    }
  });

  router.get('/competitions', (req, res) => {
    res.json(competitions);
  });

  router.get('/teams/:teamId', async (req, res, next) => {
    try {
      const team = await providerService.fetchTeam(req.params.teamId);
      if (!team) {
        res.status(404).json({ message: 'Team not found' });
        return;
      }
      res.json(team);
    } catch (error) {
      next(error);
    }
  });

  return router;
}

module.exports = { createPublicRouter };
