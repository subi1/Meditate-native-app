const CACHE_NAME = 'meditate-v2';
const BASE = '/Meditate-native-app/Web/';
const ASSETS = [
    BASE,
    BASE + 'index.html',
    BASE + 'manifest.json',
    BASE + 'icons/icon.svg',
    BASE + 'icons/icon-72.png',
    BASE + 'icons/icon-96.png',
    BASE + 'icons/icon-128.png',
    BASE + 'icons/icon-144.png',
    BASE + 'icons/icon-152.png',
    BASE + 'icons/icon-192.png',
    BASE + 'icons/icon-384.png',
    BASE + 'icons/icon-512.png'
];

self.addEventListener('install', (event) => {
    event.waitUntil(
        caches.open(CACHE_NAME)
            .then((cache) => cache.addAll(ASSETS))
            .then(() => self.skipWaiting())
    );
});

self.addEventListener('activate', (event) => {
    event.waitUntil(
        caches.keys()
            .then((keys) => Promise.all(
                keys.filter((key) => key !== CACHE_NAME)
                    .map((key) => caches.delete(key))
            ))
            .then(() => self.clients.claim())
    );
});

self.addEventListener('fetch', (event) => {
    if (event.request.method !== 'GET') return;

    const url = new URL(event.request.url);
    if (!url.pathname.startsWith(BASE)) return;

    event.respondWith(
        caches.match(event.request)
            .then((cached) => {
                const networked = fetch(event.request)
                    .then((response) => {
                        if (response.ok) {
                            const clone = response.clone();
                            caches.open(CACHE_NAME).then((cache) => cache.put(event.request, clone));
                        }
                        return response;
                    })
                    .catch(() => cached);

                return cached || networked;
            })
    );
});

self.addEventListener('message', (event) => {
    if (event.data === 'skipWaiting' || (event.data && event.data.type === 'SKIP_WAITING')) {
        self.skipWaiting();
    }
});