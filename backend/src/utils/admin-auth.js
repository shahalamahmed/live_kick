const { env } = require('../config/env');

function requireAdmin(req, res, next) {
  const token = req.header('x-admin-token');
  if (token !== env.adminToken) {
    res.status(401).json({ message: 'Unauthorized' });
    return;
  }
  next();
}

module.exports = { requireAdmin };
