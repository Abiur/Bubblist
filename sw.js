/* Bubblist service worker: offline shell + notification taps */
const CACHE = 'bubblist-v3';
const SHELL = ['./', 'index.html', 'manifest.json', 'icon.svg', 'supabase.js', 'config.js', 'privacy.html'];

self.addEventListener('install', (e) => {
  e.waitUntil(caches.open(CACHE).then((c) => c.addAll(SHELL)).catch(() => {}).then(() => self.skipWaiting()));
});

self.addEventListener('activate', (e) => {
  e.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', (e) => {
  if (e.request.method !== 'GET') return;
  e.respondWith(
    fetch(e.request)
      .then((res) => {
        const copy = res.clone();
        caches.open(CACHE).then((c) => c.put(e.request, copy)).catch(() => {});
        return res;
      })
      .catch(() => caches.match(e.request).then((hit) => hit || caches.match('index.html')))
  );
});

self.addEventListener('notificationclick', (e) => {
  e.notification.close();
  e.waitUntil(
    self.clients.matchAll({ type: 'window', includeUncontrolled: true }).then((list) => {
      if (list.length) return list[0].focus();
      return self.clients.openWindow('./');
    })
  );
});

/* Web Push: the server sends this when a task is due, even if the app is closed */
self.addEventListener('push', (e) => {
  let d = {};
  try { d = e.data ? e.data.json() : {}; } catch (err) { d = { title: 'Bubblist', body: e.data ? e.data.text() : 'A task is due.' }; }
  e.waitUntil(
    self.registration.showNotification(d.title || 'Bubblist', {
      body: d.body || 'A task is due.',
      tag: d.tag || 'bubblist',
      icon: 'icon-192.png',
      badge: 'icon-192.png',
      vibrate: [180, 90, 180],
      renotify: true,
      data: { url: d.url || './' },
    })
  );
});
