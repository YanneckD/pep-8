// Spieltests: Kapitel 0 bis 7 und Finale vollständig durchspielen, Fehlererklärungen,
// Hinweise, Live-Einsatz, signierte Abgabe, Endlosschleife, Englisch, Layout.
// Die Lösungen kommen aus den Inhaltsdateien (Musterlösungen), damit die Tests
// mit den Inhalten synchron bleiben.
import { test, expect } from "@playwright/test";
import fs from "node:fs";
import path from "node:path";
import crypto from "node:crypto";
import { fileURLToPath } from "node:url";
import { spielLaden, befehl, mission } from "./hilfen.mjs";

const WURZEL = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../..");
const ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

function ersetze(text, abbildung) {
	let t = text;
	for (const [k, v] of Object.entries(abbildung || {})) t = t.split(`{{${k}}}`).join(v);
	return t;
}

function ladeMissionen(sprache, ordner) {
	const basis = path.join(WURZEL, "content", sprache, ordner);
	const kap = JSON.parse(fs.readFileSync(path.join(basis, "kapitel.json"), "utf8"));
	return kap.missionen.map((id) => {
		const roh = JSON.parse(fs.readFileSync(path.join(basis, "missionen", id + ".json"), "utf8"));
		return JSON.parse(ersetze(JSON.stringify(roh), roh.bezeichner));
	});
}

function schluessel(klasse, pseudonym, geheimnis) {
	const nutz = `${klasse}-${pseudonym}-${geheimnis}`;
	let summe = 0;
	for (let i = 0; i < nutz.length; i++) summe += (i + 1) * nutz.codePointAt(i);
	const g = geheimnis.match(/.{4}/g).join("-");
	return `${klasse}-${pseudonym}-${g}-${ALPHABET[summe % 31]}`;
}

// Richtige Antworten der Vorhersage-Aufgaben (bewusst getrennt von den Inhalten)
const VORHERSAGEN = {
	k00_m01_vorhersage_status: "Notstrom: aktiv\nBordterminal: online\nVerbindung zu ZEN wird aufgebaut",
	k01_m01_vorhersage_energie: "55",
	k01_m02_ausfuehren_reserve: "30",
	k01_m04_vorhersage_reihenfolge: "25",
	k02_m01_vorhersage_vergleich: "False",
	k02_m02_ausfuehren_einstufung: "Shuttle",
	k03_m01_vorhersage_durchlaeufe: "5",
	k03_m02_ausfuehren_welle: "3",
	k04_m01_vorhersage_index: "Rakete",
	k04_m02_ausfuehren_laenge: "4 EMP",
	k05_m01_vorhersage_aufruf: "Station bereit\nWerkzeug startet\nSchild: 30",
	k05_m02_ausfuehren_arbeitsbereich: "3 45",
	k05_m03_vorhersage_print_return: "40\nSchild A: None\nSchild B: 40",
	k06_m01_vorhersage_split: "Drohne-7 3",
	k06_m02_ausfuehren_strip: "11 drohne-7",
	k07_m01_vorhersage_abc: "ValueError",
	k07_m02_ausfuehren_try: "ok 12\nkaputt x7\nok 30\n42",
	fin_m01_vorhersage_kombiniert: "['Objekt', 'Störung', 'Rauschen']",
	fin_m04p_vorhersage_funkpause: "KERN HÄLT NOCH!",
};

async function loese(page, m) {
	const r = await befehl(page, "oeffne_mission", { id: m.id });
	expect(r.wert, `Mission ${m.id} öffnen`).toBeNull();
	if (m.werkzeuge) {
		// Werkzeugkasten: die eigene Funktion aus einem früheren Kapitel steht im Startcode
		expect((await mission(page)).code, `${m.id}: eigenes Werkzeug im Startcode`).toContain("# Dein Werkzeug aus Kapitel");
	}
	switch (m.typ) {
		case "vorhersage":
			await befehl(page, "vorhersage", { antwort: VORHERSAGEN[m.id] });
			expect((await mission(page)).letztes.richtig, `${m.id}: Vorhersage richtig`).toBe(true);
			break;
		case "zeile_anklicken":
			await befehl(page, "zeilen", { zeilen: m.zeile_anklicken.richtige_zeilen });
			break;
		case "parsons":
			await befehl(page, "parsons", { bloecke: m.parsons.zeilen.map((t) => ({ text: t.trim(), einrueckung: (t.length - t.trimStart().length) / 4 })) });
			await befehl(page, "ausfuehren");
			break;
		default:
			await befehl(page, "code", { text: m.musterloesung });
			if (m.modus === "live") {
				await befehl(page, "probelauf");
				const probe = await mission(page);
				expect(probe.geloest, "Probelauf löst den Einsatz nicht").toBe(false);
			}
			await befehl(page, "ausfuehren");
	}
	const z = await mission(page);
	expect(z.geloest, `${m.id} gelöst (${JSON.stringify(z.letztes)})`).toBe(true);
	await befehl(page, "weiter");
}

test.describe("Raumstation PEP-8", () => {
	test("Kapitel 0 bis 7 und Finale durchspielen, signierte Abgabe", async ({ page }, info) => {
		test.setTimeout(900_000);
		const { fehler, extern } = await spielLaden(page);
		expect((await befehl(page, "zustand")).wert.bildschirm).toBe("ProfileScreen");

		const code = schluessel("9B", "NOVA", "ABCDEFGHJKLMNPQR");
		const falsch = await befehl(page, "schluessel", { code: code.slice(0, -1) + (code.endsWith("A") ? "B" : "A") });
		expect(falsch.wert.ok).toBe(false);
		const ok = await befehl(page, "schluessel", { code });
		expect(ok.wert.ok, JSON.stringify(ok.wert)).toBe(true);
		await befehl(page, "station");
		await page.screenshot({ path: info.outputPath("station.png") });

		for (const ordner of ["kapitel_00", "kapitel_01", "kapitel_02", "kapitel_03", "kapitel_04", "kapitel_05", "kapitel_06", "kapitel_07", "finale"]) {
			await befehl(page, "kapitel", { ordner });
			for (const m of ladeMissionen("de", ordner)) {
				await loese(page, m);
			}
		}
		const z = (await befehl(page, "zustand")).wert;
		expect(z.freigabe).toBe(5);
		expect(z.abzeichen).toEqual(expect.arrayContaining(["freigabe_1", "freigabe_5", "modul_terminal", "modul_notstrom", "modul_forensik", "modul_sensoren", "modul_kern", "erste_vorhersage"]));
		await page.screenshot({ path: info.outputPath("nach_kapitel_1.png") });

		// Signierte Abgabe: HMAC-SHA256 über den Payload-Text mit dem Geheimnis
		const datei = JSON.parse((await befehl(page, "export")).wert);
		expect(datei.format).toBe("pep8-export");
		const erwartet = crypto.createHmac("sha256", "ABCDEFGHJKLMNPQR").update(datei.payload, "utf8").digest("hex");
		expect(datei.signatur).toBe(erwartet);
		const payload = JSON.parse(datei.payload);
		expect(payload.schueler_id).toBe("NOVA");
		expect(payload.klasse).toBe("9B");
		const manipuliert = datei.payload.replace('"NOVA"', '"MAX"');
		expect(crypto.createHmac("sha256", "ABCDEFGHJKLMNPQR").update(manipuliert, "utf8").digest("hex")).not.toBe(datei.signatur);
		fs.writeFileSync(info.outputPath("abgabe.pep8"), JSON.stringify(datei, null, "\t"));

		expect(extern, "keine externen Anfragen").toEqual([]);
		expect(fehler.filter((f) => !f.includes("favicon")), "keine Konsolenfehler").toEqual([]);
	});

	test("Fehlererklärung, Hinweise und Lösungssperre", async ({ page }, info) => {
		await spielLaden(page);
		await befehl(page, "profil_frei", { name: "Nova" });
		await befehl(page, "oeffne_mission", { id: "k01_m05_reparatur_text_zahl" });
		await befehl(page, "ausfuehren");
		let z = await mission(page);
		expect(z.letztes.fehler).toBe("typ_text_plus_zahl");
		expect(z.letztes.fehler_zeile).toBe(3);
		expect(z.letztes.fehler_titel).toBe("Text und Zahl gemischt");
		await page.screenshot({ path: info.outputPath("fehler.png") });

		expect((await befehl(page, "hinweis")).wert.ok).toBe(true);
		expect((await befehl(page, "hinweis")).wert.ok).toBe(true);
		// Lösung erst nach zwei eigenen Versuchen
		const gesperrt = (await befehl(page, "hinweis")).wert;
		expect(gesperrt.ok).toBe(false);
		expect(gesperrt.grund).toBe("erst_versuchen");
		await befehl(page, "code", { text: 'reserve_energie = "50" + "25"\n' });
		await befehl(page, "ausfuehren");
		const loesung = (await befehl(page, "hinweis")).wert;
		expect(loesung.ok).toBe(true);
		expect(loesung.text).toContain("reserve_energie = 50");
		await page.screenshot({ path: info.outputPath("hinweise.png") });
	});

	test("Kapitel 5: Die Station ruft die Funktion auf", async ({ page }, info) => {
		await spielLaden(page);
		await befehl(page, "profil_frei", { name: "Nova" });
		await befehl(page, "oeffne_mission", { id: "k05_m04_reparatur_return" });
		expect((await mission(page)).station_anzeige).toContain("schildstaerke(bedrohung)");
		// Startcode: print statt return, die Station bekommt None
		await befehl(page, "ausfuehren");
		let z = await mission(page);
		expect(z.geloest).toBe(false);
		expect(z.station.aufruf).toBe("schildstaerke(20)");
		expect(z.station.rueckgabe.r).toBe("None");
		expect(z.station_anzeige).toContain("None");
		await page.screenshot({ path: info.outputPath("station_none.png") });
		await befehl(page, "code", { text: "def schildstaerke(bedrohung):\n    staerke = bedrohung * 2 + 10\n    return staerke\n" });
		await befehl(page, "ausfuehren", { schritte: true });
		z = await mission(page);
		expect(z.geloest).toBe(true);
		expect(z.station.rueckgabe.r).toBe("50");
		// Vorletzter Schritt: Rückgabe aus dem Arbeitsbereich der Funktion
		await befehl(page, "spur", { index: z.schritte - 2 });
		z = await mission(page);
		expect(z.ereignis).toBe("rueckgabe");
		expect(z.rahmen).toEqual(["<modul>", "schildstaerke"]);
		await page.screenshot({ path: info.outputPath("station_rueckgabe.png") });
		// Falsche Parameterzahl wird erklärt
		await befehl(page, "oeffne_mission", { id: "k05_m05_reparatur_parameter" });
		await befehl(page, "ausfuehren");
		z = await mission(page);
		expect(z.letztes.fehler).toBe("station_argumente");
		expect(z.letztes.fehler_zeile).toBe(1);
		expect(z.letztes.fehler_titel).toBe("Falsche Anzahl Parameter");
		await page.screenshot({ path: info.outputPath("station_argumente.png") });
	});

	test("Herausforderungen: entwerfen, als Datei weitergeben, laden und lösen", async ({ page }, info) => {
		await spielLaden(page);
		await befehl(page, "profil_frei", { name: "Nova" });
		await befehl(page, "freigabe", { stufe: 5 });
		await befehl(page, "herausforderungen");
		expect((await befehl(page, "zustand")).wert.bildschirm).toBe("ChallengeScreen");
		// Referenz scheitert am leeren Fall: Die Herausforderung ist ungültig
		let r = await befehl(page, "herausforderung_entwerfen", {
			titel: "Kaputt", beschreibung: "", faelle: '["EMP"]\n[]\n["Laser"]',
			referenz: "def abwehr(angriffe):\n    return angriffe[0]\n",
		});
		expect(r.wert.ok).toBe(false);
		expect([r.wert.problem, r.wert.zeile]).toEqual(["referenz_fehler", 2]);
		// Gültig: Rückgabe mit ganzer Zahl (bleibt int, nicht 1.0)
		const referenz = "def abwehr(angriffe):\n    return [len(angriffe), 'Schild' if 'EMP' in angriffe else 'Spiegel']\n";
		r = await befehl(page, "herausforderung_entwerfen", {
			titel: "Zählwerk", beschreibung: "Die Abwehr meldet etwas über die Folge.",
			faelle: '["EMP"]\n[]\n["Laser", "Laser"]', referenz,
		});
		expect(r.wert.ok, JSON.stringify(r.wert)).toBe(true);
		const datei = JSON.parse(r.wert.datei);
		expect(datei.format).toBe("pep8-herausforderung");
		expect(datei.payload).not.toContain("def abwehr");
		await page.screenshot({ path: info.outputPath("herausforderung_entwurf.png") });
		// Eine andere Person lädt die Datei
		r = await befehl(page, "herausforderung_laden", { text: r.wert.datei });
		expect(r.wert.ok).toBe(true);
		const id = r.wert.id;
		await page.screenshot({ path: info.outputPath("herausforderung_liste.png") });
		await befehl(page, "herausforderung_spielen", { id });
		let z = await mission(page);
		expect(z.code).toContain("def abwehr(angriffe):");
		await befehl(page, "ausfuehren");
		expect((await mission(page)).geloest).toBe(false);
		// Falsche Rückgabe: Die Rückmeldung nennt den erwarteten Wert (ganze Zahl bleibt 1, nicht 1.0)
		await befehl(page, "code", { text: "def abwehr(angriffe):\n    return [0, 'x']\n" });
		await befehl(page, "ausfuehren");
		z = await mission(page);
		expect(z.geloest).toBe(false);
		expect(z.letztes.faelle[0].meldung).toContain("[1, 'Schild']");
		await befehl(page, "code", { text: "def abwehr(angriffe):\n    meldung = 'Spiegel'\n    for a in angriffe:\n        if a == 'EMP':\n            meldung = 'Schild'\n    return [len(angriffe), meldung]\n" });
		await befehl(page, "ausfuehren");
		z = await mission(page);
		expect(z.geloest, JSON.stringify(z.letztes)).toBe(true);
		await page.screenshot({ path: info.outputPath("herausforderung_geloest.png") });
		// Abgabe: nur gezählt, keine Einträge mit Code der Herausforderung
		const abgabe = JSON.parse(JSON.parse((await befehl(page, "export")).wert).payload);
		expect(abgabe.herausforderungen).toEqual({ erstellt: 1, geloest: 1 });
		expect(abgabe.missionen.some((e) => e.mission.startsWith("hf_"))).toBe(false);
	});

	test("Maschinen ab Kapitel 2 zeigen Variablen und Rückgabewerte", async ({ page }, info) => {
		test.setTimeout(180_000);
		await spielLaden(page);
		await befehl(page, "profil_frei", { name: "Nova" });
		const faelle = [
			["kapitel_02", "k02_m09_live_radarwache", (w) => expect(w.einstufung).toBe("Freund")],
			["kapitel_04", "k04_m09_live_mutterschiff", (w) => expect(w.abwehr).toEqual(["Spiegel", "Abfangen", "Abschirmen", "Spiegel"])],
			["kapitel_05", "k05_m07_parsons_sortieranlage", (w) => expect(w.rueckgabe).toEqual([120, 101])],
			["kapitel_05", "k05_m09_live_werkzeugtest", (w) => expect(w.rueckgabe).toBe(2)],
			["kapitel_07", "k07_m09_live_stoersignal", (w) => expect(w.rueckgabe).toBe(22)],
		];
		for (const [ordner, id, pruefe] of faelle) {
			const m = ladeMissionen("de", ordner).find((x) => x.id === id);
			await befehl(page, "oeffne_mission", { id });
			if (m.typ === "parsons") {
				await befehl(page, "parsons", { bloecke: m.parsons.zeilen.map((t) => ({ text: t.trim(), einrueckung: (t.length - t.trimStart().length) / 4 })) });
				await befehl(page, "ausfuehren");
			} else {
				await befehl(page, "code", { text: m.musterloesung });
				await befehl(page, m.modus === "live" ? "probelauf" : "ausfuehren");
			}
			const z = await mission(page);
			pruefe(z.maschine);
			await page.waitForTimeout(800);
			await page.screenshot({ path: info.outputPath(`maschine_${id}.png`) });
		}
		// print statt return: Die Maschine zeigt „keine Wirkung“
		await befehl(page, "oeffne_mission", { id: "k05_m04_reparatur_return" });
		await befehl(page, "ausfuehren");
		expect((await mission(page)).maschine.rueckgabe).toBeNull();
		await page.waitForTimeout(500);
		await page.screenshot({ path: info.outputPath("maschine_keine_wirkung.png") });
	});

	test("Live-Einsatz: falscher Code verliert Wellen, kein Game Over", async ({ page }, info) => {
		await spielLaden(page);
		await befehl(page, "profil_frei", { name: "Nova" });
		await befehl(page, "oeffne_mission", { id: "k01_m10_live_notstrom" });
		// Reserve vergessen: Beispielwelle 110 kW ergibt falsche Werte
		await befehl(page, "code", { text: "reserve = 10\nlebenserhaltung = energie * 60 / 100\nlicht = energie * 25 / 100\nlabor = energie - lebenserhaltung - licht\n" });
		await befehl(page, "lage", { tipp: 0 });
		await befehl(page, "ausfuehren");
		let z = await mission(page);
		expect(z.letztes.live.bestanden).toBe(false);
		// Lagebeurteilung „alle Wellen“ war zu optimistisch
		expect(z.letztes.lage.getroffen).toBe(false);
		expect(z.letztes.lage.verloren).toBeGreaterThan(2);
		expect(z.geloest).toBe(false);
		await page.waitForTimeout(1500);
		await page.screenshot({ path: info.outputPath("live_fehlgeschlagen.png") });
		// Verlorene Welle ansehen: derselbe Fall mit Spur, zählt nicht als Versuch
		const verloren = z.letztes.faelle.find((f) => !f.bestanden);
		const versucheVorher = z.versuche;
		await befehl(page, "welle_ansehen", { index: verloren.index });
		z = await mission(page);
		expect(z.ansicht.fall_ansicht).toBe(true);
		expect(z.ansicht.beispiel_index).toBe(verloren.index);
		expect(z.ansicht.faelle).toHaveLength(1);
		expect(z.ansicht.faelle[0].bestanden).toBe(false);
		expect(z.schritte).toBeGreaterThan(1);
		expect(z.versuche).toBe(versucheVorher);
		await page.screenshot({ path: info.outputPath("live_welle_ansehen.png") });
		// Erster Hinweis im Einsatz ist frei, der zweite kostet den Stern für Eigenständigkeit
		const h1 = (await befehl(page, "hinweis")).wert;
		expect(h1.ok).toBe(true);
		expect(h1.kostet_eigenstaendigkeit).toBe(false);
		const h = (await befehl(page, "hinweis")).wert;
		expect(h.ok).toBe(true);
		expect(h.kostet_eigenstaendigkeit).toBe(true);
		await befehl(page, "code", { text: "reserve = 10\nverfuegbar = energie - reserve\nlebenserhaltung = verfuegbar * 0.6\nlicht = verfuegbar * 0.25\nlabor = verfuegbar - lebenserhaltung - licht\n" });
		await befehl(page, "lage", { tipp: 0 });
		await befehl(page, "ausfuehren");
		z = await mission(page);
		expect(z.letztes.live.bestanden).toBe(true);
		expect(z.letztes.lage.getroffen).toBe(true);
		expect(z.letztes.live.eigenstaendigkeit).toBe(false);
		expect(z.letztes.live.sterne).toBe(2);
		expect(z.letztes.live.punkte).toBeUndefined();
		// Bonusziel Effizienz: Schritte der Musterlösung liegen vor
		expect(z.letztes.referenz_schritte).toBeGreaterThan(0);
		expect(z.letztes.effizient).toBe(z.letztes.schritte <= z.letztes.referenz_schritte);
		await page.waitForTimeout(6000);
		await page.screenshot({ path: info.outputPath("live_bestanden.png") });
	});

	test("Endlosschleife wird abgebrochen, Spiel bleibt bedienbar", async ({ page }) => {
		await spielLaden(page);
		await befehl(page, "profil_frei", { name: "Nova" });
		await befehl(page, "oeffne_mission", { id: "k00_m03_schreiben_systemcheck" });
		await befehl(page, "code", { text: "x = 0\nwhile True:\n    x = x + 1\n" });
		await befehl(page, "ausfuehren");
		expect((await mission(page)).letztes.fehler).toBe("endlosschleife");
		const m = ladeMissionen("de", "kapitel_00").find((x) => x.id === "k00_m03_schreiben_systemcheck");
		await befehl(page, "code", { text: m.musterloesung });
		await befehl(page, "ausfuehren");
		expect((await mission(page)).geloest).toBe(true);
	});

	test("Englisch: neue Sprache ohne Codeänderung", async ({ page }, info) => {
		await spielLaden(page, "&sprache=en");
		const z = (await befehl(page, "zustand")).wert;
		expect(z.sprache).toBe("en");
		expect(z.kapitel).toEqual(["kapitel_01"]);
		await befehl(page, "profil_frei", { name: "Nova" });
		await befehl(page, "oeffne_mission", { id: "k01_m05_repair_text_number" });
		expect((await mission(page)).code).toContain("backup_power");
		await befehl(page, "ausfuehren");
		const fehler = (await mission(page)).letztes;
		expect(fehler.fehler).toBe("typ_text_plus_zahl");
		expect(fehler.fehler_titel).toBe("Text and number mixed");
		await page.screenshot({ path: info.outputPath("englisch.png") });
		const m = ladeMissionen("en", "kapitel_01")[0];
		await befehl(page, "code", { text: m.musterloesung });
		await befehl(page, "ausfuehren");
		expect((await mission(page)).geloest).toBe(true);
	});

	test("Layout passt sich an (Smartphone: Reiter)", async ({ page }, info) => {
		await spielLaden(page);
		await befehl(page, "profil_frei", { name: "Nova" });
		await befehl(page, "oeffne_mission", { id: "k01_m07_veraendern_labor" });
		await befehl(page, "ausfuehren", { schritte: true });
		const z = (await befehl(page, "zustand")).wert;
		const schmal = (page.viewportSize()?.width ?? 1280) < 900;
		expect(z.layout_schmal).toBe(schmal);
		await page.screenshot({ path: info.outputPath("mission_layout.png") });

		// Parsons: lange Code-Zeilen dürfen die Anzeige-Spalte nicht zusammendrücken
		await befehl(page, "oeffne_mission", { id: "k01_m08_parsons_reserve" });
		const p = await mission(page);
		expect(p.typ).toBe("parsons");
		if (!schmal) {
			expect(p.anzeige_anteil).toBeGreaterThan(0.3);
		}
		await page.screenshot({ path: info.outputPath("parsons_layout.png") });
	});
});
