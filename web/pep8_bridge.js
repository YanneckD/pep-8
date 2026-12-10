// Brücke zwischen Godot (JavaScriptBridge) und dem Python-Worker.
//
// Schnittstelle (window.PEP8):
//   PEP8.start()                      Worker starten (Pyodide vorladen)
//   PEP8.run(anfrageJson, hartMs)     -> id; Ergebnis kommt über den Handler
//   PEP8.setHandler(fn(id, text))     Ergebnis-Callback (Godot)
//   PEP8.onStatus(fn(status, text))   Statusmeldungen (laedt, bereit, neustart, fehler)
//   PEP8.status / PEP8.info           aktueller Zustand
//
// Es läuft immer höchstens eine Anfrage gleichzeitig. Antwortet der Worker
// nicht innerhalb des harten Zeitlimits, wird er beendet und neu gestartet.
// Das Spiel friert dabei nicht ein, weil Python nie im Hauptthread läuft.
(function () {
	"use strict";

	const STANDARD_HART_MS = 10000;
	// Basis = Ordner dieser Datei. So funktioniert die Brücke auch aus
	// Unterseiten wie lehrkraft/index.html heraus.
	const BASIS = new URL(".", document.currentScript ? document.currentScript.src : document.baseURI);

	const PEP8 = {
		status: "aus",
		statusText: "",
		info: {},
		neustarts: 0,
		_worker: null,
		_handler: null,
		_statusHandler: [],
		_warteschlange: [],
		_aktiv: null,
		_naechsteId: 1,
		_bereit: false,
	};

	function melde(status, text) {
		PEP8.status = status;
		PEP8.statusText = text || "";
		for (const fn of PEP8._statusHandler) {
			try {
				fn(status, PEP8.statusText);
			} catch (err) {
				console.error(err);
			}
		}
	}

	function liefere(id, text) {
		if (PEP8._handler) {
			PEP8._handler(id, text);
		}
		const ev = new CustomEvent("pep8-ergebnis", { detail: { id, text } });
		window.dispatchEvent(ev);
	}

	function workerStarten() {
		PEP8._bereit = false;
		const worker = new Worker(new URL("py_worker.mjs", BASIS), { type: "module" });
		worker.onmessage = (ev) => {
			const n = ev.data;
			if (n.typ === "status") {
				melde(n.status, n.text);
			} else if (n.typ === "bereit") {
				PEP8._bereit = true;
				PEP8.info = { python: n.python, pyodide: n.pyodide };
				melde("bereit", "Python " + n.python + " bereit");
				naechste();
			} else if (n.typ === "fehler") {
				melde("fehler", n.text);
			} else if (n.typ === "ergebnis") {
				const aktiv = PEP8._aktiv;
				if (aktiv && aktiv.id === n.id) {
					clearTimeout(aktiv.timer);
					PEP8._aktiv = null;
					liefere(n.id, n.text);
					naechste();
				}
			}
		};
		worker.onerror = (ev) => {
			melde("fehler", "Worker-Fehler: " + (ev.message || "unbekannt"));
		};
		PEP8._worker = worker;
	}

	function hartAbbrechen(auftrag) {
		if (PEP8._aktiv !== auftrag) {
			return;
		}
		PEP8._aktiv = null;
		PEP8.neustarts += 1;
		PEP8._worker.terminate();
		liefere(auftrag.id, JSON.stringify({
			id: auftrag.id,
			ausgabe: "",
			spur: [],
			schritte: 0,
			variablen: {},
			hart_abgebrochen: true,
			fehler: {
				art: "Abbruch",
				schluessel: "zeitlimit",
				zeile: null,
				spalte: null,
				meldung: "hart",
				original: "Die Ausführung wurde nach " + (auftrag.hartMs / 1000) + " Sekunden abgebrochen.",
				parameter: { limit: auftrag.hartMs / 1000 },
			},
		}));
		melde("neustart", "Python-Kern wird neu gestartet …");
		workerStarten();
	}

	function naechste() {
		if (PEP8._aktiv || !PEP8._bereit || PEP8._warteschlange.length === 0) {
			return;
		}
		const auftrag = PEP8._warteschlange.shift();
		PEP8._aktiv = auftrag;
		auftrag.timer = setTimeout(() => hartAbbrechen(auftrag), auftrag.hartMs);
		PEP8._worker.postMessage({ typ: "ausfuehren", id: auftrag.id, anfrage: auftrag.anfrage });
	}

	PEP8.start = function () {
		if (!PEP8._worker) {
			melde("laedt", "Python-Kern wird geladen …");
			workerStarten();
		}
		return true;
	};

	PEP8.run = function (anfrage, hartMs) {
		PEP8.start();
		const id = PEP8._naechsteId++;
		const ms = Number(hartMs) > 0 ? Number(hartMs) : STANDARD_HART_MS;
		PEP8._warteschlange.push({ id, anfrage: String(anfrage), hartMs: ms, timer: null });
		naechste();
		return id;
	};

	// Promise-Variante für das Lehrkraft-Werkzeug und Tests
	PEP8.runAsync = function (anfrage, hartMs) {
		return new Promise((resolve) => {
			const id = PEP8.run(typeof anfrage === "string" ? anfrage : JSON.stringify(anfrage), hartMs);
			const hoerer = (ev) => {
				if (ev.detail.id === id) {
					window.removeEventListener("pep8-ergebnis", hoerer);
					resolve(JSON.parse(ev.detail.text));
				}
			};
			window.addEventListener("pep8-ergebnis", hoerer);
		});
	};

	PEP8.setHandler = function (fn) {
		PEP8._handler = fn;
	};

	PEP8.onStatus = function (fn) {
		PEP8._statusHandler.push(fn);
		fn(PEP8.status, PEP8.statusText);
	};

	PEP8.isReady = function () {
		return PEP8._bereit;
	};

	// ------------------------------------------------------------------
	// Dateien vom Server laden (Inhalte). Ergebnis: fn(id, ok, text)
	PEP8.basis = BASIS.href;
	PEP8._ladeHandler = null;
	PEP8._ladeId = 1;
	PEP8.setLadeHandler = function (fn) {
		PEP8._ladeHandler = fn;
	};
	PEP8.laden = function (pfad) {
		const id = PEP8._ladeId++;
		fetch(new URL(String(pfad), BASIS), { cache: "no-cache" }).then(async (r) => {
			const text = await r.text();
			if (PEP8._ladeHandler) {
				PEP8._ladeHandler(id, r.ok, r.ok ? text : "HTTP " + r.status);
			}
		}).catch((err) => {
			if (PEP8._ladeHandler) {
				PEP8._ladeHandler(id, false, String(err));
			}
		});
		return id;
	};

	// Datei vom Rechner wählen (Spielstand/Schlüssel laden). fn(name, text) oder fn(null, null)
	PEP8.dateiWaehlen = function (accept, fn) {
		const input = document.createElement("input");
		input.type = "file";
		input.accept = accept || "";
		input.style.display = "none";
		document.body.appendChild(input);
		let fertig = false;
		input.addEventListener("change", () => {
			const datei = input.files && input.files[0];
			fertig = true;
			if (!datei) {
				fn(null, null);
				input.remove();
				return;
			}
			datei.text().then((text) => fn(datei.name, text)).finally(() => input.remove());
		});
		input.addEventListener("cancel", () => {
			if (!fertig) {
				fertig = true;
				fn(null, null);
				input.remove();
			}
		});
		input.click();
	};

	// Geräteinfo für das Layout
	PEP8.geraet = function () {
		return JSON.stringify({
			touch: ("ontouchstart" in window) || navigator.maxTouchPoints > 0,
			grob: window.matchMedia ? window.matchMedia("(pointer: coarse)").matches : false,
			dpr: window.devicePixelRatio || 1,
			breite: window.innerWidth,
			hoehe: window.innerHeight,
			sprache: navigator.language || "de",
			parameter: location.search,
		});
	};

	window.PEP8 = PEP8;
}());
