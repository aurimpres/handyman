// Service Worker – Cum Dreg
// Cache-first strategy for guide pages visited by the user.

const CACHE_VERSION = "v3";
const STATIC_CACHE  = `handyman-static-${CACHE_VERSION}`;
const GUIDE_CACHE   = `handyman-guides-${CACHE_VERSION}`;

const STATIC_ASSETS = [];

self.addEventListener("install", (event) => {
  event.waitUntil(
    caches.open(STATIC_CACHE).then((cache) => cache.addAll(STATIC_ASSETS))
  );
  self.skipWaiting();
});

self.addEventListener("activate", (event) => {
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(
        keys
          .filter((k) => k !== STATIC_CACHE && k !== GUIDE_CACHE)
          .map((k) => caches.delete(k))
      )
    )
  );
  self.clients.claim();
});

self.addEventListener("fetch", (event) => {
  const { request } = event;
  const url = new URL(request.url);

  // Only ever handle GET. Non-GET requests (e.g. the POST that starts a Stripe
  // checkout) must pass straight through to the network — intercepting them
  // breaks the external redirect and the navigation silently fails.
  if (request.method !== "GET") return;

  // Never intercept external requests (e.g. Stripe checkout)
  if (url.origin !== self.location.origin) return;

  // Cache guide pages for offline use
  if (url.pathname.startsWith("/guides/")) {
    event.respondWith(staleWhileRevalidate(GUIDE_CACHE, request));
    return;
  }

  // Cache-first for static assets
  if (STATIC_ASSETS.some((a) => url.pathname.endsWith(a))) {
    event.respondWith(cacheFirst(STATIC_CACHE, request));
    return;
  }

  // Network-first for everything else (AI calls, sessions)
  event.respondWith(networkFirst(request));
});

async function staleWhileRevalidate(cacheName, request) {
  const cache    = await caches.open(cacheName);
  const cached   = await cache.match(request);
  const fetchPr  = fetch(request).then((res) => {
    if (res.ok) cache.put(request, res.clone());
    return res;
  }).catch(() => cached);
  return cached || fetchPr;
}

async function cacheFirst(cacheName, request) {
  const cached = await caches.match(request);
  return cached || fetch(request);
}

async function networkFirst(request) {
  try {
    return await fetch(request);
  } catch {
    const cached = await caches.match(request);
    if (cached) return cached;
    return new Response("Offline", { status: 503, statusText: "Service Unavailable" });
  }
}
