// Minimaler statischer Webserver zum Testen, absichtlich OHNE besondere
// Header (kein COOP/COEP), um einen einfachen Schulserver nachzubilden.
//
//   node tools/serve.mjs [ordner] [port]
//   Standard: build/web auf Port 8060

import fs from "node:fs";
import http from "node:http";
import path from "node:path";
import { fileURLToPath } from "node:url";

const wurzel = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const ordner = path.resolve(process.argv[2] || path.join(wurzel, "build", "web"));
const port = Number(process.argv[3] || process.env.PORT || 8060);

const TYPEN = {
	".html": "text/html; charset=utf-8",
	".js": "text/javascript; charset=utf-8",
	".mjs": "text/javascript; charset=utf-8",
	".wasm": "application/wasm",
	".pck": "application/octet-stream",
	".json": "application/json; charset=utf-8",
	".py": "text/plain; charset=utf-8",
	".css": "text/css; charset=utf-8",
	".png": "image/png",
	".svg": "image/svg+xml",
	".ico": "image/x-icon",
	".zip": "application/zip",
	".ttf": "font/ttf",
	".md": "text/plain; charset=utf-8",
};

const server = http.createServer((req, res) => {
	const url = new URL(req.url, "http://localhost");
	let pfad = path.normalize(decodeURIComponent(url.pathname)).replace(/^([/\\])+/, "");
	let datei = path.join(ordner, pfad);
	if (!datei.startsWith(ordner)) {
		res.writeHead(403).end();
		return;
	}
	if (fs.existsSync(datei) && fs.statSync(datei).isDirectory()) {
		datei = path.join(datei, "index.html");
	}
	if (!fs.existsSync(datei)) {
		res.writeHead(404, { "Content-Type": "text/plain" }).end("404");
		return;
	}
	const typ = TYPEN[path.extname(datei).toLowerCase()] || "application/octet-stream";
	res.writeHead(200, { "Content-Type": typ, "Cache-Control": "no-cache" });
	fs.createReadStream(datei).pipe(res);
});

server.listen(port, () => {
	console.log(`PEP-8 Testserver: http://localhost:${port}/  (Ordner: ${ordner})`);
});
