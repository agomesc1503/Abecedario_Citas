// Service worker: guarda una copia de la app para que abra sin conexión.
// - La página: primero la red (así llegan los cambios publicados) y, si no hay red, la copia.
// - Iconos y fuentes: la copia, y se refresca por detrás.
// - Fotos de la sala: la copia si ya se vio (cada foto tiene un nombre único y no cambia).
// - Los datos de Supabase no pasan por aquí: de eso se encarga la propia app.
var CACHE = "abecedario-v1";
var SHELL = ["./", "favicon.svg", "favicon-32.png", "apple-touch-icon.png", "icon-192.png", "icon-512.png", "manifest.webmanifest"];

self.addEventListener("install", function (ev) {
  ev.waitUntil(caches.open(CACHE).then(function (c) { return c.addAll(SHELL); }).then(function () { return self.skipWaiting(); }));
});

self.addEventListener("activate", function (ev) {
  ev.waitUntil(caches.keys().then(function (ks) {
    return Promise.all(ks.filter(function (k) { return k !== CACHE; }).map(function (k) { return caches.delete(k); }));
  }).then(function () { return self.clients.claim(); }));
});

function fromNetwork(req, key) {
  return fetch(req).then(function (res) {
    if (res && (res.ok || res.type === "opaque")) {
      var copy = res.clone();
      caches.open(CACHE).then(function (c) { c.put(key || req, copy); });
    }
    return res;
  });
}

self.addEventListener("fetch", function (ev) {
  var req = ev.request;
  if (req.method !== "GET") return;
  var url = new URL(req.url);

  // La página: siempre bajo la misma clave "./", para no guardar redirecciones.
  if (req.mode === "navigate") {
    ev.respondWith(fromNetwork(req, "./").catch(function () { return caches.match("./"); }));
    return;
  }
  // Fotos de la sala.
  if (url.pathname.indexOf("/storage/v1/object/public/") >= 0) {
    ev.respondWith(caches.match(req).then(function (hit) { return hit || fromNetwork(req); }));
    return;
  }
  // Archivos de la propia web y fuentes de Google.
  if (url.origin === self.location.origin || /(^|\.)fonts\.(googleapis|gstatic)\.com$/.test(url.hostname)) {
    ev.respondWith(caches.match(req).then(function (hit) {
      var net = fromNetwork(req).catch(function () { return hit; });
      return hit || net;
    }));
  }
});
