// QA 2.5 – Ladezeit beim ersten und zweiten Start (Cache) und externe Anfragen.
//
// Aufruf (Build muss existieren, Server läuft z. B. über die E2E-Tests oder
//   node tools/serve.mjs build/web 8060):
//   PLAYWRIGHT_BROWSERS_PATH=0 node qa/ladezeit.mjs [http://localhost:8060/]
//
// Misst in Chromium: Zeit bis „Inhalte geladen“ und bis „Python bereit“,
// einmal mit leerem Cache, einmal mit gefülltem Cache (gleicher Browser-Kontext,
// mit Service Worker). Alle Anfragen an fremde Hosts werden blockiert und gezählt.
// Schreibt qa/ergebnisse/ladezeit.json. Exit-Code 1 bei externen Anfragen.
import { chromium } from "@playwright/test";
import { writeFileSync } from "node:fs";

const BASIS = process.argv[2] || "http://localhost:8060/";
const URL_START = BASIS + "index.html?e2e=1&speichern=0";

async function zustand(page) {
	await page.waitForFunction(() => !window.pep8_test_busy, null, { timeout: 60_000 });
	await page.evaluate(() => {
		window.pep8_test_result = null;
		window.pep8_test_cmd(JSON.stringify({ cmd: "zustand", args: {} }));
	});
	await page.waitForFunction(() => window.pep8_test_result != null, null, { timeout: 60_000 });
	return JSON.parse(await page.evaluate(() => window.pep8_test_result)).wert;
}

async function messen(page) {
	const t0 = Date.now();
	await page.goto(URL_START);
	await page.waitForFunction(() => window.pep8_test_ready === true, null, { timeout: 120_000 });
	const tBereit = Date.now() - t0;
	let tInhalte = null;
	let tPython = null;
	while (Date.now() - t0 < 180_000) {
		const z = await zustand(page);
		if (z.inhalte && tInhalte === null) tInhalte = Date.now() - t0;
		if (z.python === "bereit") {
			tPython = Date.now() - t0;
			break;
		}
		await page.waitForTimeout(100);
	}
	return { engine_bereit_ms: tBereit, inhalte_ms: tInhalte, python_bereit_ms: tPython };
}

const browser = await chromium.launch();
const kontext = await browser.newContext();
const extern = [];
await kontext.route("**/*", (route) => {
	const u = new URL(route.request().url());
	if (!["localhost", "127.0.0.1"].includes(u.hostname) && u.protocol.startsWith("http")) {
		extern.push(u.href);
		return route.abort();
	}
	return route.continue();
});
const seite = await kontext.newPage();
const erster = await messen(seite);
await seite.waitForTimeout(2000); // Service Worker füllt den Cache
const zweiter = await messen(seite);
await browser.close();
const ergebnis = { browser: "chromium (Playwright)", erster_start: erster, zweiter_start_cache: zweiter, externe_anfragen: extern };
writeFileSync("qa/ergebnisse/ladezeit.json", JSON.stringify(ergebnis, null, 2));
console.log(JSON.stringify(ergebnis, null, 2));
process.exit(extern.length ? 1 : 0);
