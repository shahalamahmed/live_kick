const { createApp } = require('./app');
const { env } = require('./config/env');
const { MemoryStreamRepository } = require('./repositories/memory-stream-repository');
const { PostgresStreamRepository } = require('./repositories/postgres-stream-repository');
const { ProviderService } = require('./services/provider-service');
const { StreamService } = require('./services/stream-service');
const { SyncService } = require('./services/sync-service');

async function bootstrap() {
  const providerService = new ProviderService();
  const streamRepository = env.useMemoryStore
    ? new MemoryStreamRepository()
    : new PostgresStreamRepository(env.databaseUrl);
  const streamService = new StreamService(streamRepository);
  const syncService = new SyncService(providerService);
  const app = createApp({ providerService, streamService, syncService });

  app.listen(env.port, () => {
    process.stdout.write(`Live Kick backend listening on port ${env.port}\n`);
  });
}

bootstrap();
