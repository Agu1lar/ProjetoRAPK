const express = require('express');
const rateLimiter = require('./rateLimiter');

const app = express();
app.set('trust proxy', true); // respect X-Forwarded-For when behind a proxy

const WINDOW_SECONDS = parseInt(process.env.RATE_LIMIT_WINDOW_SECONDS || '60', 10);
const MAX_REQUESTS = parseInt(process.env.RATE_LIMIT_MAX_REQUESTS || '100', 10);

app.use(rateLimiter({ windowMs: WINDOW_SECONDS * 1000, maxRequests: MAX_REQUESTS }));
app.use(express.json());

// Example routes
app.get('/health', (req, res) => res.json({ status: 'ok' }));

app.post('/api/data', (req, res) => {
  // Your existing middleware (HMAC/allowlist) should run before this in a full implementation.
  res.json({ ok: true, received: req.body });
});

const port = process.env.PORT || 3001;
app.listen(port, () => console.log(`Server listening on ${port} (rate limit: ${MAX_REQUESTS}/${WINDOW_SECONDS}s)`));
