const cors = require('cors');
const express = require('express');

const { createAdminRouter } = require('./routes/admin-routes');
const { createPublicRouter } = require('./routes/public-routes');

function createApp(dependencies) {
  const app = express();

  app.use(cors());
  app.use(express.json());

  app.use('/api', createPublicRouter(dependencies));
  app.use('/api/admin', createAdminRouter(dependencies));

  app.use((error, req, res, next) => {
    if (error?.issues) {
      res.status(400).json({ message: 'Validation failed', issues: error.issues });
      return;
    }
    res.status(500).json({ message: error?.message ?? 'Internal server error' });
  });

  return app;
}

module.exports = { createApp };
