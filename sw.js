const scope = self.registration.scope;
const CACHE_PREFIX = 'sonara-radio:' + scope + ':';
const CACHE_NAME = CACHE_PREFIX + 'v3.1.0';
const indexURL = new URL('index.html', scope).href;
const shellURLs = new Set([
    indexURL,
    ...['horizon.css', 'js/sonara-core.js', 'manifest.json', 'logo-192.png', 'logo-256.png',
        'logo-512.png', 'vendor/hls.min.js', 'vendor/inter-latin.woff2',
        'vendor/inter-cyrillic.woff2', 'vendor/fa-solid.woff2'].map(asset => new URL(asset, scope).href)
]);

self.addEventListener('install', event => {
    event.waitUntil(caches.open(CACHE_NAME)
        .then(cache => cache.addAll([...shellURLs].map(url => new Request(url, { cache: 'reload' }))))
        .then(() => self.skipWaiting()));
});

self.addEventListener('activate', event => {
    event.waitUntil(caches.keys().then(keys => Promise.all(keys
        .filter(key => key.startsWith(CACHE_PREFIX) && key !== CACHE_NAME)
        .map(key => caches.delete(key)))).then(() => self.clients.claim()));
});

self.addEventListener('fetch', event => {
    if (event.request.method !== 'GET') return;
    const url = new URL(event.request.url);
    url.search = '';
    const isAppNavigation = event.request.mode === 'navigate' && (url.href === scope || url.href === indexURL);
    if (!isAppNavigation && !shellURLs.has(url.href)) return;

    event.respondWith(caches.open(CACHE_NAME).then(async cache => {
        const response = await cache.match(isAppNavigation ? indexURL : url.href);
        return response || fetch(event.request);
    }));
});
