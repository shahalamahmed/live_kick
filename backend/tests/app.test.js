const test = require('node:test');
const assert = require('node:assert/strict');
const request = require('supertest');

const { createApp } = require('../src/app');
const { MemoryStreamRepository } = require('../src/repositories/memory-stream-repository');
const { StreamService } = require('../src/services/stream-service');
const { SyncService } = require('../src/services/sync-service');

const adminToken = process.env.ADMIN_TOKEN || 'change-me';

function createProviderServiceStub() {
  return {
    async fetchLiveMatches() {
      return [{ id: '1', homeTeam: 'Arsenal', awayTeam: 'Chelsea', status: 'live' }];
    },
    async fetchMatchesByDate() {
      return [{ id: '2', homeTeam: 'Brazil', awayTeam: 'Argentina', status: 'upcoming' }];
    },
    async fetchMatchById(matchId) {
      return { id: matchId, homeTeam: 'Arsenal', awayTeam: 'Chelsea', status: 'live' };
    },
    async fetchStandings() {
      return [{ position: 1, teamId: '10', teamName: 'Arsenal', points: 80 }];
    },
    async fetchHighlights() {
      return [{ id: '1', title: 'Highlights', league: 'Premier League', youtubeId: 'abc', publishedAt: new Date().toISOString() }];
    },
    async fetchTeam(teamId) {
      return { id: teamId, name: 'Bangladesh', category: 'national' };
    }
  };
}

function createTestApp() {
  const providerService = createProviderServiceStub();
  const streamService = new StreamService(new MemoryStreamRepository());
  const syncService = new SyncService(providerService);
  return createApp({ providerService, streamService, syncService });
}

test('GET /api/matches/live returns live matches', async () => {
  const response = await request(createTestApp()).get('/api/matches/live');
  assert.equal(response.statusCode, 200);
  assert.equal(response.body[0].status, 'live');
});

test('GET /api/matches/:matchId/streams returns defaults', async () => {
  const response = await request(createTestApp()).get('/api/matches/123/streams');
  assert.equal(response.statusCode, 200);
  assert.ok(Array.isArray(response.body));
  assert.equal(response.body[0].type, 'm3u8');
});

test('admin routes require token', async () => {
  const response = await request(createTestApp()).post('/api/admin/sync/fixtures').send({});
  assert.equal(response.statusCode, 401);
});

test('admin can delete stream', async () => {
  const app = createTestApp();
  const created = await request(app)
    .post('/api/admin/matches/test-match/streams')
    .set('x-admin-token', adminToken)
    .send({
      label: 'Delete Me',
      url: 'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8',
      type: 'm3u8',
      quality: 'HD',
      priority: 1
    });

  const removed = await request(app)
    .delete(`/api/admin/streams/${created.body.id}`)
    .set('x-admin-token', adminToken);

  assert.equal(removed.statusCode, 204);
});
