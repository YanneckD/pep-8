// Startet die Godot-Tests ohne Fenster:
//   node tools/godot_tests.mjs          GUT-Unit-Tests (tests/unit)
//   node tools/godot_tests.mjs skripte  alle GDScript-Dateien kompilieren
import { spawnSync } from "node:child_process";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { godotPfad } from "./godot_pfad.mjs";

const wurzel = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const godot = godotPfad();
const modus = process.argv[2] ?? "unit";
const args = modus === "skripte"
	? ["--headless", "--path", wurzel, "res://tests/check_scripts.tscn"]
	: ["--headless", "--path", wurzel, "-s", "addons/gut/gut_cmdln.gd", "-gdir=res://tests/unit", "-gexit", "-glog=1"];
const r = spawnSync(godot, args, { stdio: "inherit" });
process.exit(r.status ?? 1);
