const dotenv = require('dotenv');

dotenv.config();

const env = {
  port: Number.parseInt(process.env.PORT ?? '4000', 10),
  publicApiPrefix: process.env.PUBLIC_API_PREFIX ?? '/api',
  adminToken: process.env.ADMIN_TOKEN ?? 'change-me',
  useMemoryStore: (process.env.USE_MEMORY_STORE ?? 'true') === 'true',
  databaseUrl: process.env.DATABASE_URL ?? '',
  sportsProviderBaseUrl: process.env.SPORTS_PROVIDER_BASE_URL ?? 'https://www.thesportsdb.com/api/v1/json/3',
};

module.exports = { env };
