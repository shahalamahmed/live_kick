const express = require('express');
const { z } = require('zod');
const { requireAdmin } = require('../utils/admin-auth');

const createStreamSchema = z.object({
  label: z.string().min(1),
  url: z.string().url(),
  type: z.enum(['m3u8', 'embed']),
  quality: z.string().min(1).default('HD'),
  referer: z.string().url().optional().nullable(),
  userAgent: z.string().optional().nullable(),
  isAvailable: z.boolean().optional(),
  priority: z.number().int().positive().optional()
});

const updateStreamSchema = createStreamSchema.partial();

function createAdminRouter({ streamService, syncService }) {
  const router = express.Router();

  router.use(requireAdmin);

  router.post('/matches/:matchId/streams', async (req, res, next) => {
    try {
      const payload = createStreamSchema.parse(req.body);
      const created = await streamService.create(req.params.matchId, payload);
      res.status(201).json(created);
    } catch (error) {
      next(error);
    }
  });

  router.patch('/streams/:streamId', async (req, res, next) => {
    try {
      const payload = updateStreamSchema.parse(req.body);
      const updated = await streamService.update(req.params.streamId, payload);
      if (!updated) {
        res.status(404).json({ message: 'Stream not found' });
        return;
      }
      res.json(updated);
    } catch (error) {
      next(error);
    }
  });

  router.delete('/streams/:streamId', async (req, res, next) => {
    try {
      const removed = await streamService.remove(req.params.streamId);
      if (!removed) {
        res.status(404).json({ message: 'Stream not found' });
        return;
      }
      res.status(204).send();
    } catch (error) {
      next(error);
    }
  });

  router.post('/sync/fixtures', async (req, res, next) => {
    try {
      const date = req.body.date ? new Date(`${req.body.date}T00:00:00.000Z`) : new Date();
      const result = await syncService.syncFixtures(date);
      res.json(result);
    } catch (error) {
      next(error);
    }
  });

  router.post('/sync/standings', async (req, res, next) => {
    try {
      const leagueId = `${req.body.leagueId ?? ''}`;
      const season = `${req.body.season ?? '2024-2025'}`;
      if (!leagueId) {
        res.status(400).json({ message: 'leagueId is required' });
        return;
      }
      const result = await syncService.syncStandings(leagueId, season);
      res.json(result);
    } catch (error) {
      next(error);
    }
  });

  return router;
}

module.exports = { createAdminRouter };
