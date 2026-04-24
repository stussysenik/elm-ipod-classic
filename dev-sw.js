// No-op service worker: self-unregisters to clear stale registrations
self.addEventListener('install', () => {
  self.skipWaiting();
});

self.addEventListener('activate', () => {
  self.registration.unregister().then(() => {
    self.clients.matchAll({ type: 'window' }).then(clients => {
      clients.forEach(client => client.navigate(client.url));
    });
  });
});

self.addEventListener('fetch', event => {
  event.respondWith(fetch(event.request));
});
