// Simple per-source rate limiter middleware (fixed window)
module.exports = function rateLimiter(options = {}) {
  const windowMs = options.windowMs || 60 * 1000; // default 60s
  const maxRequests = options.maxRequests || 100;
  const keyGenerator = options.keyGenerator || (req => {
    // Prefer X-Forwarded-For, else req.ip
    const xf = req.headers['x-forwarded-for'];
    if (xf) return xf.split(',')[0].trim();
    return req.ip || (req.connection && req.connection.remoteAddress) || 'unknown';
  });

  const store = new Map(); // key -> { count, windowStart }

  // Periodic cleanup to avoid memory growth
  setInterval(() => {
    const now = Date.now();
    for (const [key, entry] of store) {
      if (now - entry.windowStart > windowMs * 2) store.delete(key);
    }
  }, Math.max(10000, Math.floor(windowMs)));

  return function (req, res, next) {
    try {
      const key = keyGenerator(req) || 'unknown';
      const now = Date.now();
      const entry = store.get(key);

      if (!entry || (now - entry.windowStart) >= windowMs) {
        // start a new window
        store.set(key, { count: 1, windowStart: now });
        res.setHeader('X-RateLimit-Limit', maxRequests);
        res.setHeader('X-RateLimit-Remaining', Math.max(0, maxRequests - 1));
        return next();
      }

      // inside window
      entry.count += 1;
      const remaining = Math.max(0, maxRequests - entry.count);
      res.setHeader('X-RateLimit-Limit', maxRequests);
      res.setHeader('X-RateLimit-Remaining', remaining);

      if (entry.count > maxRequests) {
        const retryAfter = Math.ceil((entry.windowStart + windowMs - now) / 1000);
        res.setHeader('Retry-After', retryAfter);
        // Log the event for monitoring
        console.warn(`[rateLimiter] Blocking key=${key} count=${entry.count} limit=${maxRequests}`);
        return res.status(429).json({ error: 'Too many requests', retry_after_seconds: retryAfter });
      }

      return next();
    } catch (err) {
      // On errors, don't block traffic: fail open
      console.error('[rateLimiter] error', err);
      return next();
    }
  };
};
