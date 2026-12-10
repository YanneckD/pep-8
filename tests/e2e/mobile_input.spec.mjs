// Texteingabe auf Mobilgeräten (Spike 6.1/9 und Lösung aus 6.8).
//
// Befund des Spikes: Auf Touch-Geräten kommt Text, der in Godots eigenes
// verstecktes Eingabefeld getippt wird, nicht zuverlässig im CodeEdit an.
// Lösung: Auf Touch-Geräten öffnet der Editor ein HTML-Eingabefeld über dem
// Spiel (web/mobile_editor.js) mit Bausteinleiste. Dieser Test prüft:
//   Desktop: direkte Eingabe im Godot-Editor (Systemcheck-Szene)
//   Touch:   Overlay öffnen, tippen, Baustein antippen, übernehmen, ausführen
import { expect, test } from "@playwright/test";
import { spielLaden, befehl, mission } from "./hilfen.mjs";

test("Desktop: Texteingabe direkt im Godot-Editor", async ({ page }, info) => {
	test.skip(Boolean(info.project.use.hasTouch), "Touch-Geräte nutzen das HTML-Eingabefeld (eigener Test)");
	await page.goto("index.html?szene=systemcheck&nosw");
	await page.waitForFunction(() => window.pep8_spike_ready === true, null, { timeout: 120_000 });
	const box = await page.locator("#canvas").boundingBox();
	await page.mouse.click(box.x + box.width * 0.25, box.y + box.height * 0.5);
	await page.waitForFunction(() => window.pep8_spike_focus === true, null, { timeout: 10_000 });
	await page.keyboard.press("Control+End");
	await page.keyboard.type("\nx = 42");
	await page.waitForTimeout(500);
	expect(await page.evaluate(() => window.pep8_spike_code || "")).toContain("x = 42");
});

test("Touch: Code über das HTML-Eingabefeld bearbeiten", async ({ page }, info) => {
	test.skip(!info.project.use.hasTouch, "nur auf Touch-Geräten");
	await spielLaden(page);
	await befehl(page, "profil_frei", { name: "Nova" });
	await befehl(page, "oeffne_mission", { id: "k01_m05_reparatur_text_zahl" });
	await befehl(page, "editor_oeffnen");
	const feld = page.locator("#pep8-editor textarea");
	await expect(feld).toBeVisible();
	await expect(feld).toBeFocused();
	await expect(feld).toHaveValue(/reserve_energie = "50"/);
	// Zeile 1 ersetzen: tippen wie auf einer Bildschirmtastatur
	await feld.fill("");
	await feld.pressSequentially("reserve_energie = 50");
	await page.keyboard.press("Enter");
	await feld.pressSequentially("zusatz = 25");
	await page.keyboard.press("Enter");
	await feld.pressSequentially("reserve_energie = reserve_energie + zusatz");
	await page.keyboard.press("Enter");
	await feld.pressSequentially("print");
	// Baustein „()“ antippen fügt Klammern ein
	await page.locator("#pep8-editor .leiste button", { hasText: "()" }).first().tap();
	await feld.pressSequentially("reserve_energie");
	await page.screenshot({ path: info.outputPath("eingabefeld.png") });
	await page.locator('#pep8-editor [data-aktion="ok"]').tap();
	await expect(page.locator("#pep8-editor")).toHaveCount(0);
	await expect.poll(async () => (await mission(page)).code).toContain("print(reserve_energie)");
	await befehl(page, "ausfuehren");
	expect((await mission(page)).geloest).toBe(true);
});
