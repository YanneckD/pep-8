// Lehrkraft-Werkzeug für Raumstation PEP-8.
//
// Läuft komplett im Browser, ohne Server: Klassen und Schlüssel liegen im
// localStorage dieses Geräts, Abgaben nur im Arbeitsspeicher. Python (Pyodide)
// kommt über dieselbe Bridge wie im Spiel (../pep8_bridge.js).
//
// Sicherheit: Abgabedateien stammen von Schülerinnen und Schülern und gelten
// als nicht vertrauenswürdig. Ihr Inhalt wird nur per textContent angezeigt.
"use strict";

(() => {
	const SPEICHER = "pep8-lehrkraft-v1";
	const HART_MS = 20000;
	// Muss zu GAME_VERSION in core/game_state.gd passen (geprüft von qa/lehrkraft_pruefen.py).
	// Bei jeder Änderung an Missionen oder Tests erhöhen: Ältere Exporte werden dann markiert,
	// weil „Erneut ausführen“ immer die Tests der aktuellen Version nutzt.
	const SPIELVERSION = "0.2.0";
	const $ = (id) => document.getElementById(id);

	// ------------------------------------------------------------ Zustand
	let zustand = zustandLaden();
	let abgaben = []; // {name, ok, fehler, signatur, klasse, pseudonym, payload, nachpruefung: {missionId: {...}}}
	const inhalte = {}; // sprache -> Promise<{liste: [...], nachId: {...}}>

	function zustandLaden() {
		try {
			const d = JSON.parse(localStorage.getItem(SPEICHER) || "{}");
			return { klassen: d.klassen || {}, aktiv: d.aktiv || "" };
		} catch {
			return { klassen: {}, aktiv: "" };
		}
	}

	function zustandSpeichern() {
		localStorage.setItem(SPEICHER, JSON.stringify(zustand));
	}

	function aktiveKlasse() {
		return zustand.klassen[zustand.aktiv] || null;
	}

	// --------------------------------------------------------- DOM-Hilfen
	function el(tag, attrs = {}, ...kinder) {
		const e = document.createElement(tag);
		for (const [k, v] of Object.entries(attrs)) {
			if (v === undefined || v === null || v === false) continue;
			if (k === "class") e.className = v;
			else if (k.startsWith("on")) e.addEventListener(k.slice(2), v);
			else e.setAttribute(k, v === true ? "" : String(v));
		}
		for (const kind of kinder.flat()) {
			if (kind === null || kind === undefined || kind === false) continue;
			e.append(kind instanceof Node ? kind : document.createTextNode(String(kind)));
		}
		return e;
	}

	function marke(text, art) {
		return el("span", { class: `marke ${art}` }, text);
	}

	/** Hinweis, wenn eine Abgabe aus einer anderen Spielversion stammt. */
	function versionsHinweis(p) {
		if (p.spielversion === SPIELVERSION) return "";
		const s = el("span", { class: "marke warn", title: "Die Nachprüfung nutzt die Tests der aktuellen Version. Ergebnisse können vom Spiel abweichen." },
			`andere Spielversion (${p.spielversion ?? "?"})`);
		return s;
	}

	function herunterladen(name, text, typ = "application/json") {
		const url = URL.createObjectURL(new Blob([text], { type: typ }));
		const a = el("a", { href: url, download: name });
		document.body.append(a);
		a.click();
		a.remove();
		setTimeout(() => URL.revokeObjectURL(url), 2000);
	}

	function datum(iso) {
		if (!iso) return "–";
		const d = new Date(iso.endsWith("Z") ? iso : iso + "Z");
		return isNaN(d) ? iso : d.toLocaleString("de-DE", { dateStyle: "short", timeStyle: "short" });
	}

	// ------------------------------------------------------------- Python
	let pythonBereitAufloesen;
	const pythonBereit = new Promise((r) => (pythonBereitAufloesen = r));
	PEP8.onStatus((status, text) => {
		const s = $("python-status");
		s.textContent = text || status;
		s.className = "status" + (status === "bereit" ? " bereit" : status === "fehler" ? " fehler" : "");
		if (status === "bereit") {
			pythonBereitAufloesen();
			aktualisiereKnoepfe();
		}
	});
	PEP8.start();

	async function python(anfrage) {
		await pythonBereit;
		return PEP8.runAsync(anfrage, HART_MS);
	}

	// ------------------------------------------------------------ Inhalte
	function ersetze(wert, abbildung) {
		if (typeof wert === "string") {
			let t = wert;
			for (const [k, v] of Object.entries(abbildung)) t = t.split(`{{${k}}}`).join(String(v));
			return t;
		}
		if (Array.isArray(wert)) return wert.map((x) => ersetze(x, abbildung));
		if (wert && typeof wert === "object") {
			const aus = {};
			for (const [k, v] of Object.entries(wert)) aus[k] = k === "bezeichner" ? v : ersetze(v, abbildung);
			return aus;
		}
		return wert;
	}

	async function holen(pfad, alsText = false) {
		const r = await fetch(new URL(pfad, PEP8.basis), { cache: "no-cache" });
		if (!r.ok) throw new Error(`${pfad}: ${r.status}`);
		return alsText ? r.text() : r.json();
	}

	/** Lädt alle Missionen einer Sprache (Titel, Typ, Tests, Musterlösung). */
	function inhalteLaden(sprache) {
		if (!inhalte[sprache]) {
			inhalte[sprache] = (async () => {
				const info = await holen(`content/${sprache}/sprache.json`);
				const liste = [];
				const nachId = {};
				let zielVorschlag = "";
				for (const ordner of info.kapitel || []) {
					let kap;
					try {
						kap = await holen(`content/${sprache}/${ordner}/kapitel.json`);
					} catch {
						continue;
					}
					if (kap.geplant) continue;
					if (kap.freigabepruefung?.mission) zielVorschlag = zielVorschlag || kap.freigabepruefung.mission;
					const ids = [...(kap.missionen || []).map((id) => [id, false]), ...(kap.varianten || []).map((id) => [id, true])];
					for (const [id, variante] of ids) {
						const roh = await holen(`content/${sprache}/${ordner}/missionen/${id}.json`);
						const m = ersetze(roh, roh.bezeichner || {});
						const nr = String(id).match(/^k(\d+)_m(\d+)([a-z]?)/);
						const eintrag = {
							id,
							ordner,
							variante,
							kapitel: kap.nummer,
							kurz: nr ? `${Number(nr[1])}.${Number(nr[2])}${nr[3]}` : id,
							titel: m.titel || id,
							typ: m.typ,
							modus: m.modus || "simulator",
							tests: m.tests || "",
							schrittlimit: m.schrittlimit || 3000,
							zeitlimit_s: m.zeitlimit_s || 4,
							musterloesung: m.musterloesung || "",
							bezeichner: roh.bezeichner || {},
						};
						liste.push(eintrag);
						nachId[id] = eintrag;
					}
				}
				return { liste, nachId, zielVorschlag };
			})();
		}
		return inhalte[sprache];
	}

	const testTexte = {};
	async function testText(sprache, m) {
		const schluessel = `${sprache}/${m.id}`;
		if (!(schluessel in testTexte)) {
			const roh = await holen(`content/${sprache}/${m.ordner}/${m.tests}`, true);
			testTexte[schluessel] = ersetze(roh, m.bezeichner);
		}
		return testTexte[schluessel];
	}

	// --------------------------------------------------------------- Reiter
	const reiter = [...document.querySelectorAll('[role="tab"]')];
	function zeigeReiter(tab) {
		for (const t of reiter) {
			const aktiv = t === tab;
			t.setAttribute("aria-selected", String(aktiv));
			t.tabIndex = aktiv ? 0 : -1;
			$(t.getAttribute("aria-controls")).hidden = !aktiv;
		}
		if (tab.id === "tab-uebersicht") zeigeUebersicht();
		if (tab.id === "tab-woche") zeigeWoche();
	}
	reiter.forEach((t, i) => {
		t.addEventListener("click", () => zeigeReiter(t));
		t.addEventListener("keydown", (e) => {
			const n = e.key === "ArrowRight" ? 1 : e.key === "ArrowLeft" ? -1 : 0;
			if (n) {
				const z = reiter[(i + n + reiter.length) % reiter.length];
				z.focus();
				zeigeReiter(z);
			}
		});
	});

	// ================================================ 1 Klasse und Schlüssel
	function zeigeKlassenWahl() {
		const wahl = $("klasse-wahl");
		wahl.replaceChildren(el("option", { value: "" }, "– neue Klasse –"));
		for (const name of Object.keys(zustand.klassen).sort()) {
			wahl.append(el("option", { value: name, selected: name === zustand.aktiv }, name));
		}
		const k = aktiveKlasse();
		$("klasse-name").value = k ? k.name : "";
		$("pseudonyme").value = k ? k.schueler.map((s) => s.pseudonym).join("\n") : "";
		zeigeSchluessel();
		$("woche-code").textContent = k?.wochen_code ? `W-${k.wochen_code}` : "–";
	}

	function schluesselDatei(klasse, s) {
		return JSON.stringify({ format: "pep8-schluessel", klasse, pseudonym: s.pseudonym, geheimnis: s.geheimnis }, null, "\t");
	}

	function zeigeSchluessel() {
		const tbody = $("schluessel-tabelle").querySelector("tbody");
		tbody.replaceChildren();
		const k = aktiveKlasse();
		if (!k) return;
		for (const s of k.schueler) {
			const code = Schluessel.bauen(k.name, s.pseudonym, s.geheimnis);
			tbody.append(el("tr", {},
				el("td", {}, s.pseudonym),
				el("td", { class: "mono" }, code),
				el("td", {}, el("button", {
					onclick: () => herunterladen(`schluessel_${k.name.toLowerCase()}_${s.pseudonym.toLowerCase()}.json`, schluesselDatei(k.name, s)),
					"aria-label": `Schlüsseldatei für ${s.pseudonym} speichern`,
				}, "Schlüsseldatei"))));
		}
	}

	function meldeKlasse(text) {
		$("klasse-meldung").textContent = text;
	}

	$("klasse-wahl").addEventListener("change", (e) => {
		zustand.aktiv = e.target.value;
		zustandSpeichern();
		zeigeKlassenWahl();
		meldeKlasse("");
	});

	$("vorschlagen").addEventListener("click", () => {
		const vorhanden = $("pseudonyme").value.split(/\s+/).filter(Boolean);
		const n = Math.max(1, Math.min(40, Number($("vorschlag-anzahl").value) || 25));
		const neu = Schluessel.pseudonymeVorschlagen(n, vorhanden);
		$("pseudonyme").value = [...vorhanden, ...neu].join("\n");
		meldeKlasse(`${neu.length} Pseudonyme vorgeschlagen. Noch nicht gespeichert: „Schlüssel erzeugen“ drücken.`);
	});

	$("schluessel-erzeugen").addEventListener("click", () => {
		const name = Schluessel.normalisiere($("klasse-name").value);
		if (!Schluessel.gueltigerName(name)) {
			meldeKlasse("Bitte einen Klassennamen aus Buchstaben A–Z und Ziffern eingeben (höchstens 16 Zeichen), z. B. 9B.");
			$("klasse-name").focus();
			return;
		}
		const zeilen = $("pseudonyme").value.split(/\r?\n/).map((z) => Schluessel.normalisiere(z)).filter(Boolean);
		const falsch = zeilen.filter((p) => !Schluessel.gueltigerName(p));
		if (falsch.length) {
			meldeKlasse(`Ungültige Pseudonyme (nur A–Z, 0–9, höchstens 16 Zeichen): ${falsch.join(", ")}`);
			return;
		}
		const pseudonyme = [...new Set(zeilen)];
		if (!pseudonyme.length) {
			meldeKlasse("Bitte mindestens ein Pseudonym eintragen.");
			return;
		}
		const alt = zustand.klassen[name];
		const geheim = new Map((alt?.schueler || []).map((s) => [s.pseudonym, s.geheimnis]));
		const entfernt = (alt?.schueler || []).filter((s) => !pseudonyme.includes(s.pseudonym));
		if (entfernt.length && !confirm(`${entfernt.length} Pseudonym(e) werden entfernt (${entfernt.map((s) => s.pseudonym).join(", ")}). Deren Abgaben lassen sich danach nicht mehr prüfen. Fortfahren?`)) {
			return;
		}
		const schueler = pseudonyme.map((p) => ({ pseudonym: p, geheimnis: geheim.get(p) || Schluessel.neuesGeheimnis() }));
		const neu = pseudonyme.filter((p) => !geheim.has(p)).length;
		zustand.klassen[name] = { ...(alt || {}), name, schueler };
		zustand.aktiv = name;
		zustandSpeichern();
		zeigeKlassenWahl();
		meldeKlasse(`Klasse ${name}: ${schueler.length} Schlüssel (${neu} neu, bestehende Schlüssel bleiben gleich). Gespeichert auf diesem Gerät.`);
	});

	$("drucken").addEventListener("click", () => {
		const k = aktiveKlasse();
		if (!k) return meldeKlasse("Erst eine Klasse anlegen oder wählen.");
		const druck = $("druck");
		druck.replaceChildren(...k.schueler.map((s) => el("div", { class: "karte" },
			el("div", {}, el("strong", {}, "Raumstation PEP-8"), ` · Klasse ${k.name}`),
			el("div", {}, "Pseudonym: ", el("strong", {}, s.pseudonym)),
			el("div", { class: "code" }, Schluessel.bauen(k.name, s.pseudonym, s.geheimnis)),
			el("div", { class: "klein" }, "Im Spiel: Profil und Abgabe → Zugangsschlüssel eingeben. Schlüssel nicht weitergeben."))));
		window.print();
	});

	$("klasse-speichern").addEventListener("click", () => {
		const k = aktiveKlasse();
		if (!k) return meldeKlasse("Erst eine Klasse anlegen oder wählen.");
		herunterladen(`pep8_klasse_${k.name.toLowerCase()}.json`, JSON.stringify({ format: "pep8-klasse", version: 1, ...k }, null, "\t"));
	});

	$("klasse-laden").addEventListener("change", async (e) => {
		const datei = e.target.files[0];
		e.target.value = "";
		if (!datei) return;
		try {
			const d = JSON.parse(await datei.text());
			if (d.format !== "pep8-klasse" || !Schluessel.gueltigerName(d.name) || !Array.isArray(d.schueler)) throw new Error("Format");
			for (const s of d.schueler) {
				if (!Schluessel.gueltigerName(s.pseudonym) || !/^[A-Z2-9]{16}$/.test(s.geheimnis)) throw new Error("Eintrag");
			}
			if (zustand.klassen[d.name] && !confirm(`Klasse ${d.name} gibt es schon. Ersetzen?`)) return;
			zustand.klassen[d.name] = { name: d.name, schueler: d.schueler.map((s) => ({ pseudonym: s.pseudonym, geheimnis: s.geheimnis })), wochen_code: d.wochen_code || 0, ziel: d.ziel || null };
			zustand.aktiv = d.name;
			zustandSpeichern();
			zeigeKlassenWahl();
			meldeKlasse(`Klasse ${d.name} geladen (${d.schueler.length} Personen).`);
		} catch {
			meldeKlasse("Diese Datei ist keine gültige Klassenliste.");
		}
	});

	$("klasse-loeschen").addEventListener("click", () => {
		const k = aktiveKlasse();
		if (!k) return;
		if (!confirm(`Klasse ${k.name} mit allen Schlüsseln von diesem Gerät löschen? Ohne gesicherte Klassenliste lassen sich Abgaben danach nicht mehr prüfen.`)) return;
		delete zustand.klassen[k.name];
		zustand.aktiv = "";
		zustandSpeichern();
		zeigeKlassenWahl();
		meldeKlasse(`Klasse ${k.name} gelöscht.`);
	});

	// ======================================================= 2 Abgaben prüfen
	function alleSchluessel() {
		return Object.values(zustand.klassen).flatMap((k) => k.schueler.map((s) => ({ klasse: k.name, pseudonym: s.pseudonym, geheimnis: s.geheimnis })));
	}

	async function dateienEinlesen(dateien) {
		const liste = await Promise.all([...dateien].map(async (f) => ({ name: f.name, text: await f.text() })));
		if (!liste.length) return;
		$("nachpruef-fortschritt").textContent = "Signaturen werden geprüft …";
		const r = await python({ aktion: "lehrkraft_signaturen", dateien: liste, schluessel: alleSchluessel() });
		for (const d of r.dateien || []) {
			d.nachpruefung = {};
			// gleiche Person mehrfach: neueste Abgabe behalten
			const i = d.ok ? abgaben.findIndex((a) => a.ok && a.klasse === d.klasse && a.pseudonym === d.pseudonym) : -1;
			if (i >= 0) {
				if ((d.payload.exportiert || "") >= (abgaben[i].payload.exportiert || "")) abgaben[i] = d;
			} else {
				abgaben.push(d);
			}
		}
		$("nachpruef-fortschritt").textContent = `${liste.length} Datei(en) gelesen.`;
		zeigeAbgaben();
		aktualisiereKnoepfe();
	}

	$("abgaben-dateien").addEventListener("change", (e) => {
		dateienEinlesen(e.target.files);
		e.target.value = "";
	});
	const ablage = $("ablage");
	ablage.addEventListener("dragover", (e) => {
		e.preventDefault();
		ablage.classList.add("aktiv");
	});
	ablage.addEventListener("dragleave", () => ablage.classList.remove("aktiv"));
	ablage.addEventListener("drop", (e) => {
		e.preventDefault();
		ablage.classList.remove("aktiv");
		dateienEinlesen(e.dataTransfer.files);
	});
	$("abgaben-leeren").addEventListener("click", () => {
		abgaben = [];
		$("details").hidden = true;
		zeigeAbgaben();
		aktualisiereKnoepfe();
	});

	const SIGNATUR_TEXT = {
		gueltig: ["gültig", "ok"],
		ungueltig: ["ungültig", "fehler"],
		unsigniert: ["ohne Schlüssel", "warn"],
		unbekannt: ["Person nicht in der Klassenliste", "warn"],
	};
	const FEHLER_TEXT = {
		keine_json_datei: "keine lesbare Datei",
		keine_abgabedatei: "keine PEP-8-Abgabe",
		payload_fehlt: "Datei unvollständig",
		payload_kaputt: "Datei beschädigt",
	};

	function nachpruefZusammenfassung(a) {
		const werte = Object.values(a.nachpruefung || {});
		if (!werte.length) return marke("noch nicht", "neutral");
		const abw = werte.filter((w) => w.status === "abweichend").length;
		const fehler = werte.filter((w) => w.status === "fehler").length;
		if (abw) return marke(`${abw} abweichend`, "fehler");
		if (fehler) return marke(`${fehler} nicht prüfbar`, "warn");
		return marke(`${werte.length} bestätigt`, "ok");
	}

	function zeigeAbgaben() {
		const tbody = $("abgaben-tabelle").querySelector("tbody");
		tbody.replaceChildren();
		const sortiert = [...abgaben].sort((x, y) => (x.pseudonym || x.name).localeCompare(y.pseudonym || y.name));
		for (const a of sortiert) {
			if (!a.ok) {
				tbody.append(el("tr", {}, el("td", {}, a.name), el("td", { colspan: 8 }, marke(FEHLER_TEXT[a.fehler] || a.fehler, "fehler"))));
				continue;
			}
			const p = a.payload;
			const missionen = p.missionen || [];
			const geloest = missionen.filter((m) => m.status === "geloest").length;
			const hinweise = missionen.reduce((s, m) => s + (Number(m.hinweise) || 0), 0);
			const [sigText, sigArt] = SIGNATUR_TEXT[a.signatur] || [a.signatur, "neutral"];
			tbody.append(el("tr", {},
				el("th", { scope: "row" }, `${a.pseudonym || "(ohne)"}`, el("div", { class: "leise" }, a.klasse ? `Klasse ${a.klasse}` : "freies Spiel")),
				el("td", {}, marke(sigText, sigArt)),
				el("td", {}, p.spielstand_manipuliert ? marke("verändert", "fehler") : marke("unverändert", "ok")),
				el("td", {}, String(p.freigabe ?? "–")),
				el("td", {}, String(geloest)),
				el("td", {}, String(hinweise)),
				el("td", {}, nachpruefZusammenfassung(a)),
				el("td", {}, datum(p.exportiert), " ", versionsHinweis(p)),
				el("td", {}, el("button", { onclick: () => zeigeDetails(a), "aria-label": `Details zu ${a.pseudonym}` }, "Details"))));
		}
	}

	/** Welche gespeicherte Abgabe einer Mission wird nachgeprüft? */
	function gewaehlteAbgabe(m) {
		const liste = Array.isArray(m.abgaben) ? m.abgaben : [];
		if (!liste.length) return null;
		if (m.status === "geloest") {
			for (let i = liste.length - 1; i >= 0; i--) if (liste[i].bestanden) return liste[i];
		}
		return liste[liste.length - 1];
	}

	async function nachpruefen(a, m) {
		const e = gewaehlteAbgabe(m);
		if (!e || typeof e.code !== "string") return null;
		const sprache = a.payload.sprache || "de";
		const info = (await inhalteLaden(sprache)).nachId[m.mission];
		if (!info || !info.tests) {
			a.nachpruefung[m.mission] = { status: "fehler", text: "Mission oder Tests unbekannt" };
			return a.nachpruefung[m.mission];
		}
		const tests = await testText(sprache, info);
		const r = await python({ code: e.code, tests, seed: Number(e.seed) || 0, schrittlimit: info.schrittlimit, zeitlimit_s: info.zeitlimit_s, spur: false });
		if (!r.tests || r.tests.testfehler || r.interner_fehler) {
			a.nachpruefung[m.mission] = { status: "fehler", text: "Nachprüfung nicht möglich" };
			return a.nachpruefung[m.mission];
		}
		const jetzt = Boolean(r.tests.bestanden);
		const flagsJetzt = (r.tests.faelle || []).map((f) => Boolean(f.bestanden));
		const flagsDamals = Array.isArray(e.faelle) ? e.faelle.map(Boolean) : null;
		const gleich = jetzt === Boolean(e.bestanden) && (!flagsDamals || JSON.stringify(flagsJetzt) === JSON.stringify(flagsDamals));
		a.nachpruefung[m.mission] = {
			status: gleich ? "bestaetigt" : "abweichend",
			jetzt,
			damals: Boolean(e.bestanden),
			text: gleich ? (jetzt ? "bestanden, bestätigt" : "nicht bestanden, bestätigt") : `gespeichert: ${e.bestanden ? "bestanden" : "nicht bestanden"}, jetzt: ${jetzt ? "bestanden" : "nicht bestanden"}`,
		};
		return a.nachpruefung[m.mission];
	}

	$("alle-nachpruefen").addEventListener("click", async () => {
		const knopf = $("alle-nachpruefen");
		knopf.disabled = true;
		const auftraege = abgaben.filter((a) => a.ok).flatMap((a) => (a.payload.missionen || []).filter((m) => gewaehlteAbgabe(m)).map((m) => [a, m]));
		let n = 0;
		for (const [a, m] of auftraege) {
			n++;
			$("nachpruef-fortschritt").textContent = `Nachprüfung ${n} von ${auftraege.length} …`;
			try {
				await nachpruefen(a, m);
			} catch (err) {
				a.nachpruefung[m.mission] = { status: "fehler", text: String(err.message || err) };
			}
		}
		const abw = abgaben.reduce((s, a) => s + Object.values(a.nachpruefung || {}).filter((w) => w.status === "abweichend").length, 0);
		$("nachpruef-fortschritt").textContent = `Fertig: ${auftraege.length} Lösungen nachgeprüft, ${abw} abweichend.`;
		zeigeAbgaben();
		knopf.disabled = false;
	});

	async function zeigeDetails(a) {
		const box = $("details");
		box.hidden = false;
		const info = await inhalteLaden(a.payload.sprache || "de").catch(() => ({ nachId: {} }));
		const zeilen = (a.payload.missionen || []).map((m) => {
			const meta = info.nachId[m.mission];
			const e = gewaehlteAbgabe(m);
			const np = a.nachpruefung[m.mission];
			const ergebnis = el("span", {}, np ? marke(np.text, np.status === "bestaetigt" ? "ok" : np.status === "abweichend" ? "fehler" : "warn") : "");
			const codeBox = el("pre", { hidden: true }, e?.code ?? "");
			return el("tr", {},
				el("th", { scope: "row" }, meta ? `${meta.kurz} ${meta.titel}` : m.mission),
				el("td", {}, m.status === "geloest" ? "gelöst" : m.status === "begonnen" ? "begonnen" : String(m.status ?? "")),
				el("td", {}, String(m.versuche ?? 0)),
				el("td", {}, `${m.hinweise ?? 0}${m.loesung_gesehen ? " (Lösung gesehen)" : ""}`),
				// Ältere Exporte enthalten noch Freigabepunkte; sie werden ignoriert.
				el("td", {}, m.sterne ? "★".repeat(m.sterne) + "☆".repeat(Math.max(0, 3 - m.sterne)) : ""),
				el("td", {},
					e ? el("button", { onclick: () => (codeBox.hidden = !codeBox.hidden) }, "Code") : "",
					" ",
					e ? el("button", {
						onclick: async (ev) => {
							ev.target.disabled = true;
							const r = await nachpruefen(a, m);
							ergebnis.replaceChildren(r ? marke(r.text, r.status === "bestaetigt" ? "ok" : r.status === "abweichend" ? "fehler" : "warn") : "");
							ev.target.disabled = false;
							zeigeAbgaben();
						},
						disabled: !PEP8.isReady(),
					}, "Erneut ausführen") : "",
					" ", ergebnis, codeBox));
		});
		box.replaceChildren(
			el("h3", {}, `Details: ${a.pseudonym} (Klasse ${a.klasse || "–"})`),
			a.payload.spielversion !== SPIELVERSION
				? el("p", { class: "warnung" }, `Diese Abgabe stammt aus Spielversion ${a.payload.spielversion ?? "?"}, das Werkzeug ist auf Version ${SPIELVERSION}. „Erneut ausführen“ nutzt die aktuellen Tests. Weicht das Ergebnis ab, kann das an geänderten Aufgaben liegen und ist dann kein Hinweis auf Manipulation.`)
				: "",
			el("p", { class: "leise" }, `Spielversion ${a.payload.spielversion ?? "?"} · Sprache ${a.payload.sprache ?? "?"} · Wochen-Code ${a.payload.wochen_seed ? "W-" + a.payload.wochen_seed : "keiner"} · Abzeichen: ${(a.payload.abzeichen || []).length}`),
			el("table", { class: "tabelle" },
				el("thead", {}, el("tr", {}, ...["Mission", "Status", "Versuche", "Hinweise", "Live-Einsatz", "Code"].map((t) => el("th", { scope: "col" }, t)))),
				el("tbody", {}, zeilen)));
		box.scrollIntoView({ behavior: "smooth", block: "start" });
	}

	// ================================================== 3 Übersicht und Ziel
	async function zeigeUebersicht() {
		const gueltige = abgaben.filter((a) => a.ok);
		const sprache = gueltige[0]?.payload.sprache || "de";
		let info;
		try {
			info = await inhalteLaden(sprache);
		} catch {
			return;
		}
		const benutzt = new Set(gueltige.flatMap((a) => (a.payload.missionen || []).map((m) => m.mission)));
		const spalten = info.liste.filter((m) => !m.variante || benutzt.has(m.id));

		// Klassenziel
		const k = aktiveKlasse();
		const wahl = $("ziel-mission");
		if (!wahl.options.length) {
			for (const m of info.liste.filter((x) => !x.variante)) wahl.append(el("option", { value: m.id }, `${m.kurz} ${m.titel}`));
		}
		wahl.value = k?.ziel?.mission || wahl.value || info.zielVorschlag || info.liste[0]?.id || "";
		$("ziel-datum").value = k?.ziel?.datum || "";
		zeigeZiel(info);

		const thead = $("uebersicht-tabelle").querySelector("thead");
		thead.replaceChildren(el("tr", {},
			el("th", { scope: "col" }, "Pseudonym"),
			el("th", { scope: "col" }, "Freigabe"),
			el("th", { scope: "col" }, "Vorhersagen"),
			el("th", { scope: "col", title: "Lagebeurteilung vor Live-Einsätzen: zutreffend / abgegeben" }, "Lage"),
			el("th", { scope: "col", title: "Code-Aufgaben mit höchstens so vielen Schritten wie die Musterlösung" }, "Effizient"),
			el("th", { scope: "col", title: "Herausforderungen für Mitschülerinnen und Mitschüler: erstellt / gelöst" }, "Herausf."),
			...spalten.map((m) => el("th", { scope: "col", title: m.titel }, m.kurz))));
		const tbody = $("uebersicht-tabelle").querySelector("tbody");
		tbody.replaceChildren(...gueltige.sort((x, y) => x.pseudonym.localeCompare(y.pseudonym)).map((a) => {
			const nachId = Object.fromEntries((a.payload.missionen || []).map((m) => [m.mission, m]));
			return el("tr", {},
				el("th", { scope: "row" }, a.pseudonym, a.signatur !== "gueltig" ? " ⚠" : ""),
				el("td", {}, String(a.payload.freigabe ?? 0)),
				el("td", {}, vorhersageText(a)),
				el("td", {}, zusatz(a).lageText),
				el("td", {}, String(zusatz(a).effizient)),
				el("td", {}, zusatz(a).herausforderungText),
				...spalten.map((s) => {
					const m = nachId[s.id];
					return el("td", { title: m ? `${s.titel}: ${m.status}, ${m.versuche ?? 0} Versuche, ${m.hinweise ?? 0} Hinweise` : s.titel }, zelle(m));
				}));
		}));
		if (!gueltige.length) tbody.append(el("tr", {}, el("td", { colspan: spalten.length + 6 }, "Noch keine Abgaben eingelesen (Bereich 2).")));
	}

	function vorhersagen(a) {
		const alle = (a.payload.missionen || []).flatMap((m) => (Array.isArray(m.vorhersagen) ? m.vorhersagen : []));
		return { richtig: alle.filter((v) => v.richtig).length, gesamt: alle.length };
	}

	// Freiwillige Zusatzziele (Balance-Prüfung): Lagebeurteilung, Effizienz, Herausforderungen.
	// Ältere Abgaben ohne diese Felder ergeben „–“ bzw. 0.
	function zusatz(a) {
		const ms = a.payload.missionen || [];
		const lage = ms.reduce((s, m) => s + Number(m.lage_beurteilt || 0), 0);
		const getroffen = ms.reduce((s, m) => s + Number(m.lage_getroffen || 0), 0);
		const effizient = ms.filter((m) => m.effizient).length;
		const h = a.payload.herausforderungen || null;
		return {
			lage, getroffen, effizient,
			erstellt: h ? Number(h.erstellt || 0) : 0,
			geloest: h ? Number(h.geloest || 0) : 0,
			lageText: lage ? `${getroffen}/${lage}` : "–",
			herausforderungText: h ? `${Number(h.erstellt || 0)}/${Number(h.geloest || 0)}` : "–",
		};
	}

	function vorhersageText(a) {
		const v = vorhersagen(a);
		return v.gesamt ? `${v.richtig}/${v.gesamt} (${Math.round((100 * v.richtig) / v.gesamt)} %)` : "–";
	}

	function zelle(m) {
		if (!m) return "";
		let t = m.status === "geloest" ? (m.sterne ? "★".repeat(m.sterne) : "✓") : m.status === "begonnen" ? "◐" : "";
		if (Number(m.hinweise) > 0) t += ` H${m.hinweise}`;
		return t;
	}

	function zeigeZiel(info) {
		const id = $("ziel-mission").value;
		const meta = info.nachId[id];
		const gueltige = abgaben.filter((a) => a.ok);
		const k = aktiveKlasse();
		const personen = k ? k.schueler.map((s) => s.pseudonym) : gueltige.map((a) => a.pseudonym);
		const erreicht = personen.filter((p) => gueltige.some((a) => a.pseudonym === p && (a.payload.missionen || []).some((m) => m.mission === id && m.status === "geloest")));
		const fehlt = personen.filter((p) => !erreicht.includes(p));
		const anteil = personen.length ? Math.round((erreicht.length / personen.length) * 100) : 0;
		const bis = $("ziel-datum").value ? ` bis ${new Date($("ziel-datum").value).toLocaleDateString("de-DE")}` : "";
		$("ziel-anzeige").replaceChildren(
			el("p", {}, el("strong", {}, `${erreicht.length} von ${personen.length}`), ` Personen haben „${meta ? meta.titel : id}“ gelöst${bis} (${anteil} %).`),
			el("div", { class: "balken", role: "img", "aria-label": `${anteil} Prozent` }, el("div", { style: `width:${anteil}%` })),
			fehlt.length ? el("p", { class: "leise" }, `Noch offen: ${fehlt.join(", ")}`) : "");
	}

	function zielSpeichern() {
		const k = aktiveKlasse();
		if (k) {
			k.ziel = { mission: $("ziel-mission").value, datum: $("ziel-datum").value };
			zustandSpeichern();
		}
		const sprache = abgaben.find((a) => a.ok)?.payload.sprache || "de";
		inhalteLaden(sprache).then(zeigeZiel);
	}
	$("ziel-mission").addEventListener("change", zielSpeichern);
	$("ziel-datum").addEventListener("change", zielSpeichern);

	$("csv-export").addEventListener("click", async () => {
		const gueltige = abgaben.filter((a) => a.ok);
		const info = await inhalteLaden(gueltige[0]?.payload.sprache || "de");
		const zellen = (w) => {
			const t = String(w ?? "");
			return /[;"\n]/.test(t) ? `"${t.replace(/"/g, '""')}"` : t;
		};
		const kopf = ["Pseudonym", "Klasse", "Signatur", "Spielstand verändert", "Freigabe", "Nachprüfung abweichend", "Vorhersagen richtig", "Vorhersagen gesamt",
			"Lagebeurteilung zutreffend", "Lagebeurteilung gesamt", "Effizient", "Herausforderungen erstellt", "Herausforderungen gelöst"];
		for (const m of info.liste) kopf.push(`${m.kurz} Status`, `${m.kurz} Versuche`, `${m.kurz} Hinweise`, `${m.kurz} Sterne`);
		const zeilen = [kopf];
		for (const a of gueltige) {
			const nachId = Object.fromEntries((a.payload.missionen || []).map((m) => [m.mission, m]));
			const z = [a.pseudonym, a.klasse, a.signatur, a.payload.spielstand_manipuliert ? "ja" : "nein", a.payload.freigabe ?? 0,
				Object.values(a.nachpruefung).filter((w) => w.status === "abweichend").length, vorhersagen(a).richtig, vorhersagen(a).gesamt];
			const zs = zusatz(a);
			z.push(zs.getroffen, zs.lage, zs.effizient, zs.erstellt, zs.geloest);
			for (const m of info.liste) {
				const e = nachId[m.id];
				z.push(e?.status ?? "", e?.versuche ?? "", e?.hinweise ?? "", e?.sterne ?? "");
			}
			zeilen.push(z);
		}
		// Semikolon und BOM: öffnet sich in deutschsprachigen Tabellenprogrammen direkt richtig
		const text = "﻿" + zeilen.map((z) => z.map(zellen).join(";")).join("\r\n");
		herunterladen(`pep8_uebersicht_${(aktiveKlasse()?.name || "klasse").toLowerCase()}.csv`, text, "text/csv;charset=utf-8");
	});

	// ===================================================== 4 Ähnlichkeit
	$("schwelle").addEventListener("input", (e) => ($("schwelle-wert").textContent = `${e.target.value} %`));

	$("aehnlich-start").addEventListener("click", async () => {
		const gueltige = abgaben.filter((a) => a.ok);
		const sprache = gueltige[0]?.payload.sprache || "de";
		const info = await inhalteLaden(sprache);
		const codeTypen = new Set(["reparatur", "veraendern", "schreiben", "parsons"]);
		const liste = [];
		const codes = {};
		for (const a of gueltige) {
			for (const m of a.payload.missionen || []) {
				const meta = info.nachId[m.mission];
				if (!meta || !codeTypen.has(meta.typ)) continue;
				const e = gewaehlteAbgabe(m);
				if (!e?.code) continue;
				liste.push({ wer: a.pseudonym, mission: m.mission, code: e.code });
				codes[`${a.pseudonym}/${m.mission}`] = e.code;
			}
		}
		const referenzen = Object.fromEntries(info.liste.filter((m) => m.musterloesung).map((m) => [m.id, m.musterloesung]));
		const r = await python({ aktion: "lehrkraft_aehnlichkeit", abgaben: liste, schwelle: Number($("schwelle").value) / 100, referenzen });
		const tbody = $("aehnlich-tabelle").querySelector("tbody");
		tbody.replaceChildren();
		for (const p of r.paare || []) {
			const meta = info.nachId[p.mission];
			const bemerkung = p.nahe_muster ? "durch die Musterlösung erklärt (unauffällig)" : p.identisch ? "zeichengleich" : p.tokens < 12 ? "sehr kurzer Code" : "";
			tbody.append(el("tr", {},
				el("td", {}, meta ? `${meta.kurz} ${meta.titel}` : p.mission),
				el("td", {}, p.a), el("td", {}, p.b),
				el("td", {}, `${Math.round(p.aehnlichkeit * 100)} %`),
				el("td", {}, bemerkung),
				el("td", {}, el("button", { onclick: () => zeigeVergleich(p, codes, meta) }, "Vergleichen"))));
		}
		if (!(r.paare || []).length) tbody.append(el("tr", {}, el("td", { colspan: 6 }, "Keine Paare über der Schwelle.")));
	});

	function zeigeVergleich(p, codes, meta) {
		const box = $("vergleich");
		box.hidden = false;
		box.replaceChildren(
			el("h3", {}, `${meta ? meta.titel : p.mission}: ${p.a} und ${p.b}`),
			el("div", { class: "spalten" },
				el("div", {}, el("strong", {}, p.a), el("pre", {}, codes[`${p.a}/${p.mission}`] || "")),
				el("div", {}, el("strong", {}, p.b), el("pre", {}, codes[`${p.b}/${p.mission}`] || ""))));
		box.scrollIntoView({ behavior: "smooth", block: "start" });
	}

	// ================================================= 5 Wochen-Simulation
	$("woche-neu").addEventListener("click", () => {
		const zahl = new Uint32Array(1);
		crypto.getRandomValues(zahl);
		const code = 100000 + (zahl[0] % 900000);
		const k = aktiveKlasse();
		if (k) {
			k.wochen_code = code;
			zustandSpeichern();
		}
		$("woche-code").textContent = `W-${code}`;
		zeigeWoche();
	});

	// Wochen-Simulation: gemeinsames Klassenergebnis statt Rangliste
	// (Balance-Prüfung, Änderung 4). Verglichen wird nur die Effizienz
	// (Ausführungsschritte), nie ein Platz nach Punkten.
	async function zeigeWoche() {
		const tbody = $("woche-tabelle").querySelector("tbody");
		const mbody = $("woche-missionen").querySelector("tbody");
		const klasse = $("woche-klasse");
		tbody.replaceChildren();
		mbody.replaceChildren();
		klasse.textContent = "";
		const code = aktiveKlasse()?.wochen_code;
		const gueltige = abgaben.filter((a) => a.ok && code && Number(a.payload.wochen_seed) === Number(code));
		if (!gueltige.length) {
			const leer = code ? "Noch keine Abgaben mit diesem Wochen-Code eingelesen." : "Noch kein Wochen-Code für diese Klasse.";
			tbody.append(el("tr", {}, el("td", { colspan: 4 }, leer)));
			mbody.append(el("tr", {}, el("td", { colspan: 4 }, leer)));
			return;
		}
		const info = await inhalteLaden(gueltige[0].payload.sprache || "de");
		let gehalten = 0;
		let gesamt = 0;
		const proMission = new Map();
		const zeilen = gueltige.map((a) => {
			const live = (a.payload.missionen || []).filter((m) => info.nachId[m.mission]?.modus === "live");
			for (const m of live) {
				// Wellen: letzter Einsatz dieser Woche in dieser Mission
				const woche = (m.abgaben || []).filter((e) => Number(e.wochen_seed) === Number(code));
				const letzte = woche[woche.length - 1];
				if (!letzte) continue;
				const faelle = Array.isArray(letzte.faelle) ? letzte.faelle : [];
				gesamt += faelle.length;
				gehalten += faelle.filter(Boolean).length;
				const pm = proMission.get(m.mission) || { personen: 0, geloest: 0, sterne: [0, 0, 0, 0], schritte: 0 };
				pm.personen += 1;
				if (m.status === "geloest") {
					pm.geloest += 1;
					pm.sterne[Math.max(0, Math.min(3, Number(m.sterne) || 0))] += 1;
					const s = Number(m.bester_schritte) || 0;
					if (s > 0 && (pm.schritte === 0 || s < pm.schritte)) pm.schritte = s;
				}
				proMission.set(m.mission, pm);
			}
			const geloest = live.filter((m) => m.status === "geloest");
			return {
				wer: a.pseudonym,
				anzahl: geloest.length,
				sterne: geloest.reduce((s, m) => s + (Number(m.sterne) || 0), 0),
				schritte: geloest.reduce((s, m) => s + (Number(m.bester_schritte) || 0), 0),
			};
		});
		const quote = gesamt ? Math.round((gehalten / gesamt) * 100) : 0;
		klasse.textContent = gesamt
			? `Die Klasse hat ${quote} % aller Wellen gehalten (${gehalten} von ${gesamt}, jeweils der letzte Einsatz dieser Woche).`
			: "Noch keine Live-Einsätze mit diesem Wochen-Code.";
		const missionen = [...proMission.entries()].sort((x, y) => x[0].localeCompare(y[0]));
		for (const [id, pm] of missionen) {
			const meta = info.nachId[id];
			mbody.append(el("tr", {},
				el("th", { scope: "row" }, meta ? `${meta.kurz} ${meta.titel}` : id),
				el("td", {}, `${pm.geloest} von ${pm.personen}`),
				el("td", {}, `★★★ ${pm.sterne[3]} · ★★ ${pm.sterne[2]} · ★ ${pm.sterne[1]}`),
				el("td", {}, pm.schritte ? String(pm.schritte) : "–")));
		}
		zeilen.sort((x, y) => x.wer.localeCompare(y.wer));
		zeilen.forEach((z) => tbody.append(el("tr", {},
			el("th", { scope: "row" }, z.wer), el("td", {}, String(z.anzahl)),
			el("td", {}, String(z.sterne)), el("td", {}, z.schritte ? String(z.schritte) : "–"))));
	}

	// --------------------------------------------------------------- Start
	function aktualisiereKnoepfe() {
		const bereit = PEP8.isReady();
		const daten = abgaben.some((a) => a.ok);
		$("alle-nachpruefen").disabled = !(bereit && daten);
		$("aehnlich-start").disabled = !(bereit && daten);
	}

	zeigeKlassenWahl();
	aktualisiereKnoepfe();
	// Testschnittstelle für Playwright
	window.pep8Lehrkraft = { zustand: () => zustand, abgaben: () => abgaben, inhalteLaden };
})();
