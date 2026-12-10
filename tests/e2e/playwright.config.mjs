// End-to-End-Tests im echten Browser gegen den Web-Build (build/web).
// Vorher bauen:  npm run build   (oder build:debug)
import { defineConfig, devices } from "@playwright/test";

export default defineConfig({
	testDir: ".",
	timeout: 180_000,
	expect: { timeout: 60_000 },
	fullyParallel: false,
	workers: 1,
	retries: 0,
	reporter: [["list"], ["html", { outputFolder: "report", open: "never" }]],
	outputDir: "test-results",
	use: {
		baseURL: "http://localhost:8060/",
		trace: "retain-on-failure",
		screenshot: "only-on-failure",
	},
	webServer: {
		command: "node ../../tools/serve.mjs ../../build/web 8060",
		url: "http://localhost:8060/index.html",
		reuseExistingServer: true,
		timeout: 30_000,
	},
	projects: [
		{ name: "chromium", use: { ...devices["Desktop Chrome"] } },
		{ name: "firefox", use: { ...devices["Desktop Firefox"] } },
		{ name: "webkit", use: { ...devices["Desktop Safari"] } },
		{ name: "android-chrome", use: { ...devices["Pixel 7"] } },
		{ name: "ios-safari", use: { ...devices["iPhone 15"] } },
		{ name: "tablet", use: { ...devices["iPad (gen 7) landscape"] } },
	],
});
