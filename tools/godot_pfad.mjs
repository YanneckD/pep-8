// Sucht die Godot-Programmdatei: Umgebungsvariable GODOT, sonst Standardpfade.
import fs from "node:fs";

export function godotPfad() {
	const kandidaten = [
		process.env.GODOT,
		"D:/SteamLibrary/steamapps/common/Godot Engine/godot.windows.opt.tools.64.exe",
		"C:/Program Files (x86)/Steam/steamapps/common/Godot Engine/godot.windows.opt.tools.64.exe",
		"/usr/bin/godot",
		"/usr/local/bin/godot",
		"/Applications/Godot.app/Contents/MacOS/Godot",
	].filter(Boolean);
	for (const k of kandidaten) {
		if (fs.existsSync(k)) {
			return k;
		}
	}
	throw new Error("Godot nicht gefunden. Bitte Umgebungsvariable GODOT setzen.");
}
