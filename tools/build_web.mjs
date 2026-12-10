// Baut den Web-Export: Godot-Export + Python-Laufzeit + Pyodide + Inhalte
// + Lehrkraft-Werkzeug in einen Ordner, der als statische Dateien gehostet wird.
//
//   node tools/build_web.mjs            Release-Build nach build/web
//   node tools/build_web.mjs --debug    Debug-Build (Godot-Debug-Vorlage)
//   node tools/build_web.mjs --nur-dateien   nur Dateien kopieren (ohne Godot)
//
// Godot wird gesucht über die Umgebungsvariable GODOT, sonst Standardpfade.

import { execFileSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { godotPfad } from "./godot_pfad.mjs";

const wurzel = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const ziel = path.join(wurzel, "build", "web");
const args = new Set(process.argv.slice(2));


function kopiere(von, nach, filter = () => true) {
	const stat = fs.statSync(von);
	if (stat.isDirectory()) {
		fs.mkdirSync(nach, { recursive: true });
		for (const name of fs.readdirSync(von)) {
			if (name === ".gdignore" || name === "__pycache__" || name.endsWith(".uid")) {
				continue;
			}
			kopiere(path.join(von, name), path.join(nach, name), filter);
		}
	} else if (filter(von)) {
		fs.copyFileSync(von, nach);
	}
}

function dateienUnter(ordner, basis = ordner) {
	const liste = [];
	for (const name of fs.readdirSync(ordner).sort()) {
		const voll = path.join(ordner, name);
		if (fs.statSync(voll).isDirectory()) {
			liste.push(...dateienUnter(voll, basis));
		} else {
			liste.push(path.relative(basis, voll).split(path.sep).join("/"));
		}
	}
	return liste;
}

const buildId = new Date().toISOString().replace(/[-:T]/g, "").slice(0, 14);

if (!args.has("--nur-dateien")) {
	const godot = godotPfad();
	fs.rmSync(ziel, { recursive: true, force: true });
	fs.mkdirSync(ziel, { recursive: true });
	console.log("Godot:", godot);
	console.log("Importiere Ressourcen …");
	execFileSync(godot, ["--headless", "--path", wurzel, "--import"], { stdio: "inherit" });
	const modus = args.has("--debug") ? "--export-debug" : "--export-release";
	console.log(`Exportiere (${modus}) …`);
	execFileSync(godot, ["--headless", "--path", wurzel, modus, "Web", path.join(ziel, "index.html")], { stdio: "inherit" });
	if (!fs.existsSync(path.join(ziel, "index.wasm"))) {
		throw new Error("Godot-Export fehlgeschlagen: index.wasm fehlt");
	}
}

console.log("Kopiere Web-Dateien …");
for (const datei of ["pep8_bridge.js", "py_worker.mjs", "mobile_editor.js"]) {
	fs.copyFileSync(path.join(wurzel, "web", datei), path.join(ziel, datei));
}
const sw = fs.readFileSync(path.join(wurzel, "web", "sw.js"), "utf8").replace("__BUILD__", buildId);
fs.writeFileSync(path.join(ziel, "sw.js"), sw);
for (const datei of fs.readdirSync(path.join(wurzel, "web", "hosting"))) {
	fs.copyFileSync(path.join(wurzel, "web", "hosting", datei), path.join(ziel, datei));
}
fs.rmSync(path.join(ziel, "vendor"), { recursive: true, force: true });
kopiere(path.join(wurzel, "web", "vendor"), path.join(ziel, "vendor"));

console.log("Kopiere Python-Laufzeit …");
const pyZiel = path.join(ziel, "python");
fs.rmSync(pyZiel, { recursive: true, force: true });
kopiere(path.join(wurzel, "python", "pep8_runtime"), path.join(pyZiel, "pep8_runtime"), (d) => d.endsWith(".py"));
fs.writeFileSync(path.join(pyZiel, "files.json"), JSON.stringify(dateienUnter(pyZiel).filter((d) => d.endsWith(".py")), null, 1));

console.log("Kopiere Inhalte …");
const inhaltZiel = path.join(ziel, "content");
fs.rmSync(inhaltZiel, { recursive: true, force: true });
if (fs.existsSync(path.join(wurzel, "content"))) {
	kopiere(path.join(wurzel, "content"), inhaltZiel);
}

const lehrkraft = path.join(wurzel, "teacher", "web");
if (fs.existsSync(lehrkraft)) {
	console.log("Kopiere Lehrkraft-Werkzeug …");
	fs.rmSync(path.join(ziel, "lehrkraft"), { recursive: true, force: true });
	kopiere(lehrkraft, path.join(ziel, "lehrkraft"));
}

fs.writeFileSync(path.join(ziel, "build.json"), JSON.stringify({ build: buildId, erstellt: new Date().toISOString() }, null, 1));
console.log(`Fertig: ${ziel} (Build ${buildId})`);
