// Service Worker: hält das Spiel für wiederholte Besuche im Cache.
// __BUILD__ wird beim Build durch eine Build-Kennung ersetzt; ein neuer Build
// verwirft damit automatisch den alten Cache.
//
// Strategien:
//   vendor/ (Pyodide)          Cache zuerst (ändert sich nur mit neuem Build)
//   content/, python/          Netz zuerst (Lehrkräfte können Inhalte ändern)
//   alles andere               Cache zuerst, im Hintergrund aktualisieren
const CACHE = "pep8-__BUILD__";

self.addEventListener("install", (ev) => {
	self.skipWaiting();
	ev.waitUntil(caches.open(CACHE));
});

self.addEventListener("activate", (ev) => {
	ev.waitUntil((async () => {
		for (const name of await caches.keys()) {
			if (name !== CACHE && name.startsWith("pep8-")) {
				await caches.delete(name);
			}
		}
		await self.clients.claim();
	})());
});

async function netzZuerst(anfrage) {
	const cache = await caches.open(CACHE);
	try {
		const antwort = await fetch(anfrage);
		if (antwort.ok) {
			cache.put(anfrage, antwort.clone());
		}
		return antwort;
	} catch (err) {
		const alt = await cache.match(anfrage);
		if (alt) {
			return alt;
		}
		throw err;
	}
}

async function cacheZuerst(anfrage, aktualisieren) {
	const cache = await caches.open(CACHE);
	const alt = await cache.match(anfrage);
	const holen = () => fetch(anfrage).then((antwort) => {
		if (antwort.ok) {
			cache.put(anfrage, antwort.clone());
		}
		return antwort;
	});
	if (alt) {
		if (aktualisieren) {
			holen().catch(() => {});
		}
		return alt;
	}
	return holen();
}

self.addEventListener("fetch", (ev) => {
	const anfrage = ev.request;
	const url = new URL(anfrage.url);
	if (anfrage.method !== "GET" || url.origin !== self.location.origin) {
		return;
	}
	const pfad = url.pathname;
	if (pfad.includes("/content/") || pfad.includes("/python/")) {
		ev.respondWith(netzZuerst(anfrage));
	} else if (pfad.includes("/vendor/")) {
		ev.respondWith(cacheZuerst(anfrage, false));
	} else {
		ev.respondWith(cacheZuerst(anfrage, true));
	}
});
