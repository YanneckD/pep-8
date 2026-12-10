// Gemeinsame Hilfsfunktionen für die Spiel-Tests (Testschnittstelle game/e2e_hooks.gd).
import { expect } from "@playwright/test";

export const START = "index.html?e2e=1&speichern=0&nosw";

/** Lädt das Spiel und wartet, bis Inhalte und Python bereit sind. */
export async function spielLaden(page, extra = "") {
	const fehler = [];
	page.on("pageerror", (e) => fehler.push(String(e)));
	page.on("console", (m) => {
		if (m.type() === "error") fehler.push(m.text());
	});
	const extern = [];
	page.on("request", (r) => {
		const u = new URL(r.url());
		if (!["localhost", "127.0.0.1"].includes(u.hostname) && u.protocol.startsWith("http")) extern.push(r.url());
	});
	await page.goto(START + extra);
	await page.waitForFunction(() => window.pep8_test_ready === true, null, { timeout: 60_000 });
	await expect.poll(async () => (await befehl(page, "zustand")).wert.inhalte, { timeout: 60_000 }).toBe(true);
	await expect.poll(async () => (await befehl(page, "zustand")).wert.python, { timeout: 90_000 }).toBe("bereit");
	// Der Startbildschirm wechselt mit kurzer Verzögerung; erst danach ist das Spiel bedienbar.
	await expect.poll(async () => (await befehl(page, "zustand")).wert.bildschirm, { timeout: 30_000 }).not.toBe("BootScreen");
	return { fehler, extern };
}

/** Schickt einen Befehl an die Testschnittstelle und wartet auf das Ergebnis. */
export async function befehl(page, cmd, args = {}, timeout = 60_000) {
	await page.waitForFunction(() => !window.pep8_test_busy, null, { timeout });
	await page.evaluate(([c, a]) => {
		window.pep8_test_result = null;
		window.pep8_test_cmd(JSON.stringify({ cmd: c, args: a }));
	}, [cmd, args]);
	await page.waitForFunction(() => window.pep8_test_result != null, null, { timeout });
	return JSON.parse(await page.evaluate(() => window.pep8_test_result));
}

export async function mission(page) {
	return (await befehl(page, "zustand")).wert.mission;
}
