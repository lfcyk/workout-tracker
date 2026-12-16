/* Offline support. The app's own files are always fetched fresh from the network
   (revalidated, so never an old version while online) and the cache is used only when offline.
   Fonts and the sync library come from CDNs: served from cache, refreshed in the background.
   Supabase API calls are not touched. */
const CACHE = 'wt-v1';
const CORE = ['./', 'index.html', 'config.js', 'manifest.webmanifest', 'icon.svg', 'icon-192.png', 'icon-512.png', 'apple-touch-icon.png', 'favicon-32.png'];
const CDN = /^https:\/\/(fonts\.googleapis\.com|fonts\.gstatic\.com|cdn\.jsdelivr\.net)\//;

self.addEventListener('install', e => {
  self.skipWaiting();
  e.waitUntil(caches.open(CACHE).then(c => Promise.all(CORE.map(u => c.add(new Request(u, {cache: 'reload'})).catch(() => {})))));
});
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim()));
});
const key = url => { const u = new URL(url); u.search = ''; u.hash = ''; return u.href; };

self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  if (url.origin === location.origin) {
    e.respondWith((async () => {
      const c = await caches.open(CACHE);
      try {
        const res = await fetch(req.url, {cache: 'no-cache', credentials: 'same-origin'});
        if (res.ok) c.put(key(req.url), res.clone());
        return res;
      } catch (err) {
        const hit = await c.match(key(req.url)) || (req.mode === 'navigate' && (await c.match(key(new URL('./', location).href)) || await c.match(key(new URL('index.html', location).href))));
        if (hit) return hit;
        throw err;
      }
    })());
  } else if (CDN.test(req.url)) {
    e.respondWith((async () => {
      const c = await caches.open(CACHE), hit = await c.match(req.url);
      const net = fetch(req).then(res => { if (res.ok || res.type === 'opaque') c.put(req.url, res.clone()); return res; });
      if (hit) { e.waitUntil(net.catch(() => {})); return hit; }
      return net;
    })());
  }
});

self.addEventListener('notificationclick', e => {
  e.notification.close();
  e.waitUntil(self.clients.matchAll({type: 'window', includeUncontrolled: true}).then(cs => {
    for (const c of cs) if ('focus' in c) return c.focus();
    return self.clients.openWindow('./');
  }));
});
