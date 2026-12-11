// Lehrkraft-Werkzeug: Schlüssel erzeugen → im Spiel einlösen → Abgabe
// exportieren → importieren, Signatur prüfen, erneut ausführen, Übersicht,
// Ähnlichkeit, CSV. Dazu eine manipulierte und eine gefälschte Abgabe.
import { test, expect } from "@playwright/test";
import crypto from "node:crypto";
import { spielLaden, befehl } from "./hilfen.mjs";

test.describe("Lehrkraft-Werkzeug", () => {
	test.skip(({ isMobile }) => isMobile, "Lehrkraft-Werkzeug wird am Desktop benutzt");

	test("Schlüssel, Abgaben prüfen, Nachprüfung, Übersicht", async ({ page, context }, info) => {
		test.setTimeout(240_000);
		const fehler = [];
		page.on("pageerror", (e) => fehler.push(String(e)));
		await page.goto("lehrkraft/index.html");
		await expect(page.locator("#python-status")).toHaveText(/bereit/, { timeout: 90_000 });

		// 1 Klasse anlegen
		await page.fill("#klasse-name", "9b");
		await page.fill("#pseudonyme", "nova\nVEGA12\n");
		await page.click("#schluessel-erzeugen");
		await expect(page.locator("#schluessel-tabelle tbody tr")).toHaveCount(2);
		const klasse = await page.evaluate(() => window.pep8Lehrkraft.zustand().klassen["9B"]);
		const geheim = Object.fromEntries(klasse.schueler.map((s) => [s.pseudonym, s.geheimnis]));
		const novaSchluessel = (await page.locator("#schluessel-tabelle tbody tr", { hasText: "NOVA" }).locator("td.mono").textContent()).trim();
		expect(novaSchluessel).toMatch(/^9B-NOVA-[A-Z2-9]{4}(-[A-Z2-9]{4}){3}-[A-Z2-9]$/);
		// Erneutes Erzeugen behält bestehende Geheimnisse
		await page.click("#schluessel-erzeugen");
		const nochmal = await page.evaluate(() => window.pep8Lehrkraft.zustand().klassen["9B"].schueler[0].geheimnis);
		expect(nochmal).toBe(geheim.NOVA);
		await page.screenshot({ path: info.outputPath("klasse.png"), fullPage: true });

		// Wochen-Code für die Klasse festlegen
		await page.click("#tab-woche");
		await page.click("#woche-neu");
		await expect(page.locator("#woche-code")).toHaveText(/^W-\d{6}$/);
		const wochenSeed = Number((await page.locator("#woche-code").textContent()).slice(2));

		// 2 Im Spiel: Schlüssel einlösen, zwei Missionen lösen, exportieren
		const spiel = await context.newPage();
		await spielLaden(spiel);
		expect((await befehl(spiel, "schluessel", { code: novaSchluessel })).wert.ok).toBe(true);
		await befehl(spiel, "woche", { seed: wochenSeed });
		await befehl(spiel, "oeffne_mission", { id: "k00_m03_schreiben_systemcheck" });
		await befehl(spiel, "code", { text: 'print("falsch")\n' });
		await befehl(spiel, "ausfuehren");
		await befehl(spiel, "code", { text: '# Systemcheck\nprint("Lebenserhaltung: OK")\nprint("Kommunikation: GESTÖRT")\nprint("Navigation: OK")\n' });
		await befehl(spiel, "ausfuehren");
		await befehl(spiel, "oeffne_mission", { id: "k01_m10_live_notstrom" });
		await befehl(spiel, "code", { text: "reserve = 10\nv = energie - reserve\nlebenserhaltung = v * 0.6\nlicht = v * 0.25\nlabor = v - lebenserhaltung - licht\n" });
		await befehl(spiel, "ausfuehren");
		const echt = (await befehl(spiel, "export")).wert;
		await spiel.close();

		// Manipuliert: Freigabe hochgesetzt, Signatur passt nicht mehr
		const d = JSON.parse(echt);
		const manip = { ...d, payload: d.payload.replace('"schueler_id":"NOVA"', '"schueler_id":"VEGA12"').replace(/"freigabe":\d+/, '"freigabe":5') };
		expect(manip.payload).not.toBe(d.payload);
		// Gefälscht: korrekt mit VEGA12 signiert, aber gespeichertes „bestanden“ passt nicht zum Code
		const p = JSON.parse(d.payload);
		p.schueler_id = "VEGA12";
		const m3 = p.missionen.find((m) => m.mission === "k00_m03_schreiben_systemcheck");
		m3.abgaben[0].bestanden = true;
		m3.abgaben[0].faelle = [true];
		m3.abgaben.splice(1);
		const fakeText = JSON.stringify(p);
		const fake = { ...d, payload: fakeText, signatur: crypto.createHmac("sha256", geheim.VEGA12).update(fakeText, "utf8").digest("hex") };

		// 3 Abgaben einlesen
		await page.click("#tab-abgaben");
		await page.setInputFiles("#abgaben-dateien", [
			{ name: "nova.pep8", mimeType: "application/json", buffer: Buffer.from(echt) },
			{ name: "manipuliert.pep8", mimeType: "application/json", buffer: Buffer.from(JSON.stringify(manip)) },
			{ name: "kaputt.pep8", mimeType: "application/json", buffer: Buffer.from("kein json") },
		]);
		const zeilen = page.locator("#abgaben-tabelle tbody tr");
		await expect(zeilen).toHaveCount(3);
		await expect(zeilen.filter({ hasText: "NOVA" })).toContainText("gültig");
		await expect(zeilen.filter({ hasText: "VEGA12" })).toContainText("ungültig");
		await expect(zeilen.filter({ hasText: "kaputt.pep8" })).toContainText("keine lesbare Datei");

		// Gefälschte Abgabe ersetzt die manipulierte (gleiche Person, neuere oder gleiche Zeit)
		await page.setInputFiles("#abgaben-dateien", [{ name: "vega.pep8", mimeType: "application/json", buffer: Buffer.from(JSON.stringify(fake)) }]);
		await expect(zeilen.filter({ hasText: "VEGA12" })).toContainText("gültig");

		// 4 Erneut ausführen: echte Abgabe bestätigt, Fälschung fällt auf
		await page.click("#alle-nachpruefen");
		await expect(page.locator("#nachpruef-fortschritt")).toContainText("Fertig", { timeout: 120_000 });
		await expect(zeilen.filter({ hasText: "NOVA" })).toContainText("bestätigt");
		await expect(zeilen.filter({ hasText: "VEGA12" })).toContainText("1 abweichend");
		await zeilen.filter({ hasText: "VEGA12" }).getByRole("button", { name: /Details/ }).click();
		await expect(page.locator("#details")).toContainText("Systemcheck");
		await page.screenshot({ path: info.outputPath("abgaben.png"), fullPage: true });

		// 5 Übersicht, Klassenziel, CSV
		await page.click("#tab-uebersicht");
		await expect(page.locator("#uebersicht-tabelle tbody tr")).toHaveCount(2);
		await page.selectOption("#ziel-mission", "k00_m03_schreiben_systemcheck");
		await expect(page.locator("#ziel-anzeige")).toContainText("2 von 2");
		await expect(page.locator("#uebersicht-tabelle tbody tr").first()).toContainText("–");
		const [download] = await Promise.all([page.waitForEvent("download"), page.click("#csv-export")]);
		const csv = await (await download.createReadStream()).toArray();
		const text = Buffer.concat(csv).toString("utf8");
		expect(text).toContain("NOVA;9B;gueltig");
		expect(text).toContain("Lagebeurteilung zutreffend;Lagebeurteilung gesamt;Effizient;Herausforderungen erstellt;Herausforderungen gelöst");
		await page.screenshot({ path: info.outputPath("uebersicht.png"), fullPage: true });

		// 6 Ähnlichkeit: beide Lösungen gleich -> Paar gefunden
		await page.click("#tab-aehnlich");
		await page.click("#aehnlich-start");
		await expect(page.locator("#aehnlich-tabelle tbody tr").first()).toContainText(/NOVA|VEGA12/);
		await page.screenshot({ path: info.outputPath("aehnlich.png"), fullPage: true });

		// 7 Wochen-Simulation: Ergebnisvergleich mit Pseudonymen
		await page.click("#tab-woche");
		await expect(page.locator("#woche-tabelle tbody tr")).toHaveCount(2);
		await expect(page.locator("#woche-tabelle tbody")).toContainText("NOVA");
		await expect(page.locator("#woche-klasse")).toContainText("% aller Wellen gehalten");
		await expect(page.locator("#woche-missionen tbody tr").first()).toContainText("von");
		await expect(page.locator("#woche-tabelle thead")).not.toContainText("Platz");
		await page.screenshot({ path: info.outputPath("woche.png"), fullPage: true });

		expect(fehler).toEqual([]);
	});
});
