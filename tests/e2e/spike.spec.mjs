// Spike: Godot -> JS -> Worker -> Python -> zurück, Spur, Endlosschleifen.
import { expect, test } from "@playwright/test";

async function bereit(page) {
	await page.goto("index.html?szene=systemcheck&nosw");
	await page.waitForFunction(() => window.pep8_spike_ready === true, null, { timeout: 120_000 });
	await page.waitForFunction(() => window.PEP8 && window.PEP8.status === "bereit", null, { timeout: 120_000 });
}

async function lauf(page, code) {
	await page.evaluate(() => { window.pep8_spike_last = null; });
	await page.evaluate((c) => window.pep8_spike_run(c), code);
	const handle = await page.waitForFunction(() => window.pep8_spike_last, null, { timeout: 90_000 });
	return JSON.parse(await handle.jsonValue());
}

async function frames(page) {
	return page.evaluate(() => window.pep8_frames || 0);
}

test("Rundweg, Spur, Fehler und Endlosschleifen", async ({ page }) => {
	const fremd = [];
	page.on("request", (r) => {
		const host = new URL(r.url()).hostname;
		if (host !== "localhost" && !r.url().startsWith("data:") && !r.url().startsWith("blob:")) {
			fremd.push(r.url());
		}
	});

	await bereit(page);
	expect(await page.evaluate(() => window.crossOriginIsolated)).toBe(false);

	// 1. Variablen und Spur
	const v = await lauf(page, "energie = 10\nreserve = 5\nenergie = energie + reserve\nprint(energie)\n");
	expect(v.fehler).toBeNull();
	expect(v.ausgabe).toBe("15\n");
	expect(v.spur).toBeGreaterThanOrEqual(5);
	expect(v.variablen.sort()).toEqual(["energie", "reserve"]);
	expect(v.angezeigt).toContain("Zeile 1");

	// 2. Typfehler auf Deutsch zugeordnet
	const t = await lauf(page, 'reserve = "50"\nzufuhr = 25\ngesamt = reserve + zufuhr\n');
	expect(t.fehler).toBe("typ_text_plus_zahl");
	expect(t.zeile).toBe(3);

	// 3. Endlosschleife: Schrittlimit, Spiel läuft weiter
	const vorher = await frames(page);
	const e = await lauf(page, "zaehler = 0\nwhile True:\n    zaehler = zaehler + 1\n");
	expect(e.fehler).toBe("endlosschleife");
	await page.waitForTimeout(500);
	expect(await frames(page)).toBeGreaterThan(vorher);

	// 4. Harte Schleife außerhalb des Tracers: Worker wird beendet und neu gestartet
	const start = await frames(page);
	const laufPromise = lauf(page, "x = sum(range(10**12))\n");
	await page.waitForTimeout(2500);
	const mitten = await frames(page);
	expect(mitten - start).toBeGreaterThan(20); // Godot rendert weiter, während Python hängt
	const h = await laufPromise;
	expect(h.fehler).toBe("zeitlimit");
	expect(h.hart).toBe(true);
	expect(await page.evaluate(() => window.PEP8.neustarts)).toBe(1);

	// 5. Nach dem Neustart funktioniert Python wieder
	await page.waitForFunction(() => window.PEP8.status === "bereit", null, { timeout: 120_000 });
	const n = await lauf(page, "print('wieder da')\n");
	expect(n.ausgabe).toBe("wieder da\n");

	expect(fremd).toEqual([]);
	await page.screenshot({ path: `test-results/spike-${test.info().project.name}.png` });
});
