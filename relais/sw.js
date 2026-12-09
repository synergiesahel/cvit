/* C-VIT, espace relais : le formulaire s'ouvre et se remplit sans connexion.
   Ce fichier garde sur l'appareil la page, ses scripts, ses polices et les fonds de carte déjà vus.
   Les échanges avec la base (Supabase) ne passent jamais par ce cache : ils partent directement sur le réseau.
   Les saisies elles-mêmes sont gardées par la page dans IndexedDB (boîte d'envoi), pas ici.
   À chaque changement de la page ou d'une bibliothèque, augmenter VERSION. */
"use strict";
var VERSION = "cvit-relais-2026-12-09b";
var CARTE = "cvit-relais-carte";
var MAX_TUILES = 400;

var PRECACHE = [
  "./",
  "./manifest.webmanifest",
  "./icone-192.png",
  "./icone-512.png",
  "./icone-maskable-512.png",
  "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.120.0/dist/umd/supabase.js",
  "https://cdn.jsdelivr.net/npm/leaflet@1.9.4/dist/leaflet.js",
  "https://cdn.jsdelivr.net/npm/leaflet@1.9.4/dist/leaflet.css",
  "https://cdn.jsdelivr.net/npm/leaflet@1.9.4/dist/images/marker-icon.png",
  "https://cdn.jsdelivr.net/npm/leaflet@1.9.4/dist/images/marker-icon-2x.png",
  "https://cdn.jsdelivr.net/npm/leaflet@1.9.4/dist/images/marker-shadow.png",
  "https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=Geist+Mono:wght@400;500&display=swap"
];

function requete(url) {
  return new Request(url, url.indexOf("http") === 0 ? { mode: "cors", credentials: "omit" } : {});
}

self.addEventListener("install", function (e) {
  e.waitUntil(caches.open(VERSION).then(function (c) {
    /* Une ressource absente ne bloque pas l'installation : elle sera gardée à sa première utilisation */
    return Promise.all(PRECACHE.map(function (u) { return c.add(requete(u)).catch(function () {}); }));
  }).then(function () { return self.skipWaiting(); }));
});

self.addEventListener("activate", function (e) {
  e.waitUntil(caches.keys().then(function (keys) {
    return Promise.all(keys.filter(function (k) { return k !== VERSION && k !== CARTE; }).map(function (k) { return caches.delete(k); }));
  }).then(function () { return self.clients.claim(); }));
});

/* La page : le réseau d'abord (pour recevoir les mises à jour), la copie de l'appareil si le réseau ne répond pas en 4 secondes */
function page(req) {
  return new Promise(function (resolve) {
    var fini = false;
    var repli = function () { if (fini) return; caches.match("./", { ignoreSearch: true }).then(function (r) { if (r && !fini) { fini = true; resolve(r); } }); };
    var t = setTimeout(repli, 4000);
    fetch(req).then(function (r) {
      clearTimeout(t);
      if (r && r.ok) { var copie = r.clone(); caches.open(VERSION).then(function (c) { c.put("./", copie); }); }
      if (!fini) { fini = true; resolve(r); }
    }).catch(function () {
      clearTimeout(t);
      caches.match("./", { ignoreSearch: true }).then(function (r) {
        if (fini) return; fini = true;
        resolve(r || new Response("<!DOCTYPE html><meta charset=utf-8><title>Hors connexion</title><p style=\"font-family:sans-serif;padding:24px\">Pas de connexion. Ouvrez cette page une première fois avec du réseau pour pouvoir saisir ensuite sans connexion.</p>", { headers: { "Content-Type": "text/html; charset=utf-8" } }));
      });
    });
  });
}

/* Scripts, polices, icônes : la copie de l'appareil d'abord, mise à jour en arrière-plan */
function ressource(req) {
  return caches.open(VERSION).then(function (c) {
    return c.match(req, { ignoreVary: true }).then(function (gardee) {
      var reseau = fetch(req).then(function (r) { if (r && (r.ok || r.type === "opaque")) c.put(req, r.clone()); return r; }).catch(function () { return gardee; });
      return gardee || reseau;
    });
  });
}

/* Fonds de carte : seulement ceux que le relais a déjà affichés, 400 au plus */
function tuile(req) {
  return caches.open(CARTE).then(function (c) {
    return c.match(req).then(function (gardee) {
      if (gardee) return gardee;
      return fetch(req).then(function (r) {
        if (r && (r.ok || r.type === "opaque")) {
          c.put(req, r.clone());
          c.keys().then(function (k) { if (k.length > MAX_TUILES) k.slice(0, k.length - MAX_TUILES).forEach(function (x) { c.delete(x); }); });
        }
        return r;
      });
    });
  });
}

self.addEventListener("fetch", function (e) {
  var req = e.request;
  if (req.method !== "GET") return;
  var u = new URL(req.url);
  if (/\.supabase\.co$/.test(u.hostname)) return;
  if (req.mode === "navigate" && u.origin === self.location.origin) { e.respondWith(page(req)); return; }
  if (u.hostname === "tile.openstreetmap.org") { e.respondWith(tuile(req)); return; }
  if (u.origin === self.location.origin || u.hostname === "cdn.jsdelivr.net" || u.hostname === "fonts.googleapis.com" || u.hostname === "fonts.gstatic.com") { e.respondWith(ressource(req)); return; }
});

/* Synchronisation en arrière-plan (Chrome) : réveille la page ouverte pour qu'elle vide sa boîte d'envoi */
self.addEventListener("sync", function (e) {
  if (e.tag !== "cvit-envoi") return;
  e.waitUntil(self.clients.matchAll({ type: "window" }).then(function (list) { list.forEach(function (c) { c.postMessage({ type: "cvit-envoyer" }); }); }));
});
