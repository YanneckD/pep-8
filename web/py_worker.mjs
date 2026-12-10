// Web Worker: führt Python (Pyodide) außerhalb des Hauptthreads aus.
//
// Nachrichten an den Worker:   {typ: "ausfuehren", id, anfrage: "<JSON-Text>"}
// Nachrichten vom Worker:      {typ: "status", status, text}
//                              {typ: "bereit", python, pyodide}
//                              {typ: "ergebnis", id, text: "<JSON-Text>"}
//                              {typ: "fehler", text}
//
// Hängt der Schülercode, beendet die Brücke (pep8_bridge.js) diesen Worker
// und startet einen neuen. Pyodide liegt dann bereits im Cache.

import { loadPyodide } from "./vendor/pyodide/pyodide.mjs";

const basis = new URL("./", import.meta.url);
let ausfuehren = null;

function status(s, text) {
	postMessage({ typ: "status", status: s, text });
}

async function laden() {
	status("laedt", "Python-Kern wird geladen …");
	const pyodide = await loadPyodide({
		indexURL: new URL("vendor/pyodide/", basis).href,
		stdout: () => {},
		stderr: () => {},
	});
	status("laedt", "Stationssoftware wird eingespielt …");
	const antwort = await fetch(new URL("python/files.json", basis));
	if (!antwort.ok) {
		throw new Error(`python/files.json nicht gefunden (${antwort.status})`);
	}
	const dateien = await antwort.json();
	for (const datei of dateien) {
		const r = await fetch(new URL(`python/${datei}`, basis));
		if (!r.ok) {
			throw new Error(`python/${datei} nicht gefunden (${r.status})`);
		}
		const ziel = `/home/pyodide/rt/${datei}`;
		pyodide.FS.mkdirTree(ziel.substring(0, ziel.lastIndexOf("/")));
		pyodide.FS.writeFile(ziel, await r.text());
	}
	pyodide.runPython("import sys\nsys.path.insert(0, '/home/pyodide/rt')\nsys.setrecursionlimit(400)");
	const modul = pyodide.pyimport("pep8_runtime");
	ausfuehren = modul.ausfuehren_json;
	const pythonVersion = pyodide.runPython("import sys; sys.version.split()[0]");
	postMessage({ typ: "bereit", python: pythonVersion, pyodide: pyodide.version });
}

const bereit = laden().catch((err) => {
	postMessage({ typ: "fehler", text: String(err && err.message ? err.message : err) });
	throw err;
});

onmessage = async (ev) => {
	const nachricht = ev.data;
	if (nachricht.typ !== "ausfuehren") {
		return;
	}
	try {
		await bereit;
		const text = ausfuehren(nachricht.anfrage);
		postMessage({ typ: "ergebnis", id: nachricht.id, text });
	} catch (err) {
		postMessage({
			typ: "ergebnis",
			id: nachricht.id,
			text: JSON.stringify({ id: nachricht.id, interner_fehler: String(err && err.message ? err.message : err) }),
		});
	}
};
