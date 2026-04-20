Simple server with per-source rate limiting

Files:
- server.js         : Express server using the rate limiter
- rateLimiter.js    : middleware implementing fixed-window per-source limits
- package.json      : minimal dependencies (express)

Usage:
1) Install dependencies:
   npm install

2) Run server:
   RATE_LIMIT_WINDOW_SECONDS=60 RATE_LIMIT_MAX_REQUESTS=20 node server.js

Defaults:
- window: 60 seconds
- max requests per window: 20

Notes:
- The key used to identify a source defaults to X-Forwarded-For (first entry) or req.ip. If your deployment uses a proxy, ensure the proxy sets X-Forwarded-For and configure app.set('trust proxy', true) if needed.
- The middleware sets headers: X-RateLimit-Limit, X-RateLimit-Remaining, Retry-After.
- This implementation uses an in-memory Map and is suitable for single-instance deployments. For multiple instances, use a centralized store (Redis) for counters.
