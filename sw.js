const CACHE_NAME = "pulsecad-v3";
const APP_VERSION = "3.0.0";
const ICONS = [
  "/assets/icon-192.png",
  "/assets/icon-512.png",
  "/assets/pulsecad-icon.png"
];
const SHELL = [
  "/",
  "/index.html",
  "/pulsecad-revamp.html",
  "/manifest.webmanifest",
  "/assets/icon-192.png",
  "/assets/icon-512.png",
  "/assets/pulsecad-icon.png"
];

self.addEventListener("install", (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME)
      .then((cache) => cache.addAll([...SHELL, ...ICONS]))
      .catch(() => undefined)
  );
  self.skipWaiting();
});

self.addEventListener("activate", (event) => {
  event.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(
        keys.filter((key) => key !== CACHE_NAME).map((key) => caches.delete(key))
      ))
      .then(() => self.clients.claim())
  );
  // Notify all open clients that a new version is active and they should reload
  self.clients.matchAll().then((clients) => {
    clients.forEach((client) => {
      client.postMessage({ type: "APP_UPDATE_READY" });
    });
  });
});

self.addEventListener("fetch", (event) => {
  const { request } = event;
  if (request.method !== "GET") return;

  const url = new URL(request.url);
  const isIcon = url.origin === self.location.origin && url.pathname.startsWith("/assets/icon-");
  const isHtml = request.mode === "navigate" || url.pathname.endsWith(".html");

  if (isIcon) {
    event.respondWith(
      caches.match(request).then((cached) => cached || fetch(request))
    );
    return;
  }

  // Always fetch HTML/navigation from network first so users get fresh pages
  if (isHtml) {
    event.respondWith(fetch(request));
    return;
  }

  event.respondWith(
    caches.match(request).then((cached) => {
      return cached || fetch(request).then((response) => {
        const responseClone = response.clone();
        caches.open(CACHE_NAME).then((cache) => {
          cache.put(request, responseClone);
        });
        return response;
      });
    }).catch(() => cached || new Response("Offline", { status: 503 }))
  );
});

// Notify clients when a new version is ready
self.addEventListener("message", (event) => {
  if (event.data && event.data.type === "GET_VERSION") {
    event.ports[0].postMessage({ version: APP_VERSION, cache: CACHE_NAME });
  }
});
