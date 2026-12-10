/* Service worker: lets the app be installed, open fast, and show pages already seen without internet.
   - The app itself (index.html, the text, the layouts): network first, so every update arrives at once;
     the saved copy is used only when there is no connection.
   - Scanned pages, icons, fonts and libraries: saved on first view and served from the phone after that.
   - The sheikh's audio (archive.org) and the speech service are not cached: they need the internet.
   Bump VERSION when the scanned pages or icons change, so phones fetch them again. */
const VERSION = 'v2';
const APP = 'shatibiyyah-app-' + VERSION;
const ASSETS = 'shatibiyyah-assets-' + VERSION;
const SHELL = ['./', 'index.html', 'matn.txt', 'layout.json', 'recitation.json', 'manifest.webmanifest',
               'icons/icon-192.png', 'icons/icon-512.png', 'icons/apple-touch-icon.png', 'icons/favicon-64.png'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(APP).then(c => c.addAll(SHELL)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', e => {
  e.waitUntil(caches.keys()
    .then(keys => Promise.all(keys.filter(k => k.startsWith('shatibiyyah-') && k !== APP && k !== ASSETS).map(k => caches.delete(k))))
    .then(() => self.clients.claim()));
});

const isAsset = url =>
  /\/pages\/p\d+\.jpg$/.test(url.pathname) || /\/icons\//.test(url.pathname) ||
  url.hostname === 'fonts.googleapis.com' || url.hostname === 'fonts.gstatic.com' || url.hostname === 'cdnjs.cloudflare.com';

self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  if (url.hostname.endsWith('archive.org')) return;          // the sheikh's audio streams, never cached
  if (req.headers.has('range')) return;                      // partial requests (audio/pdf seeking)

  if (isAsset(url)) {
    // saved once, then from the phone
    e.respondWith(caches.open(ASSETS).then(async c => {
      const hit = await c.match(req);
      if (hit) return hit;
      const res = await fetch(req);
      if (res.ok || res.type === 'opaque') c.put(req, res.clone());
      return res;
    }));
    return;
  }

  if (url.origin === self.location.origin) {
    // the app: fresh from the server (not the browser's saved copy, which may be minutes old),
    // the saved copy only when offline
    e.respondWith(fetch(req, { cache: 'no-cache' }).then(res => {
      if (res.ok) { const copy = res.clone(); caches.open(APP).then(c => c.put(req, copy)); }
      return res;
    }).catch(() => caches.match(req, { ignoreSearch: true }).then(hit => hit || caches.match('index.html'))));
  }
});
