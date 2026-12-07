// Served as flutter_service_worker.js.
//
// Earlier web builds installed Flutter's caching service worker, which keeps
// serving an old copy of the app after every deploy. The app no longer uses a
// service worker (built with --pwa-strategy=none). A browser that still has
// the old worker re-fetches this file on its next visit; this replacement
// takes over at once, deletes every cache, removes itself, and reloads the
// page so the visitor gets the current build.
self.addEventListener('install', () => self.skipWaiting());

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    const cacheNames = await caches.keys();
    await Promise.all(cacheNames.map((name) => caches.delete(name)));
    await self.registration.unregister();
    const windows = await self.clients.matchAll({ type: 'window' });
    windows.forEach((client) => client.navigate(client.url));
  })());
});
