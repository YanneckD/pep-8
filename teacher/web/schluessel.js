// Zugangsschlüssel – dieselbe Berechnung wie im Spiel (core/save/access_key.gd).
//
// Format:  KLASSE-PSEUDONYM-XXXX-XXXX-XXXX-XXXX-P
//   KLASSE, PSEUDONYM: A–Z und 0–9, höchstens 16 Zeichen
//   XXXX…: 16 Zeichen Geheimnis aus einem Alphabet ohne verwechselbare Zeichen
//   P:     Prüfzeichen gegen Tippfehler (Summe (i+1)·Zeichencode mod 31)
"use strict";

const Schluessel = (() => {
	const ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
	const GEHEIM_LAENGE = 16;
	const MODUL = 31;

	function normalisiere(text) {
		return String(text).trim().toUpperCase().replace(/ /g, "").replace(/_/g, "-")
			.replace(/Ä/g, "AE").replace(/Ö/g, "OE").replace(/Ü/g, "UE").replace(/ß/g, "SS");
	}

	function pruefzeichen(nutzdaten) {
		let summe = 0;
		for (let i = 0; i < nutzdaten.length; i++) summe += (i + 1) * nutzdaten.codePointAt(i);
		return ALPHABET[summe % MODUL];
	}

	function gueltigerName(t) {
		return /^[A-Z0-9]{1,16}$/.test(t);
	}

	function bauen(klasse, pseudonym, geheimnis) {
		const k = normalisiere(klasse);
		const p = normalisiere(pseudonym);
		const s = normalisiere(geheimnis).replace(/-/g, "");
		const nutz = `${k}-${p}-${s}`;
		return `${k}-${p}-${s.slice(0, 4)}-${s.slice(4, 8)}-${s.slice(8, 12)}-${s.slice(12, 16)}-${pruefzeichen(nutz)}`;
	}

	function lesen(eingabe) {
		const teile = normalisiere(eingabe).split("-").filter(Boolean);
		if (teile.length !== 7) return { ok: false, fehler: "format" };
		const [klasse, pseudonym] = teile;
		const geheimnis = teile.slice(2, 6).join("");
		if (!gueltigerName(klasse) || !gueltigerName(pseudonym) || geheimnis.length !== GEHEIM_LAENGE) return { ok: false, fehler: "format" };
		if ([...geheimnis].some((c) => !ALPHABET.includes(c))) return { ok: false, fehler: "zeichen" };
		if (teile[6] !== pruefzeichen(`${klasse}-${pseudonym}-${geheimnis}`)) return { ok: false, fehler: "pruefzeichen" };
		return { ok: true, klasse, pseudonym, geheimnis };
	}

	// crypto.getRandomValues gibt es auch ohne https (anders als crypto.subtle).
	function neuesGeheimnis() {
		const bytes = new Uint8Array(GEHEIM_LAENGE);
		crypto.getRandomValues(bytes);
		return Array.from(bytes, (b) => ALPHABET[b % ALPHABET.length]).join("");
	}

	const NAMEN = ["ORION", "VEGA", "LYRA", "ATLAS", "NOVA", "SIRIUS", "RIGEL", "DENEB", "ALTAIR", "POLLUX",
		"CASTOR", "CAPELLA", "MIRA", "ANTARES", "SPICA", "TITAN", "KOMET", "PULSAR", "QUASAR", "NEBULA",
		"ZENIT", "AURORA", "FALKE", "LUCHS", "KRANICH", "DELFIN", "PHOENIX", "PEGASUS", "DRACO", "HYDRA",
		"ARKTUR", "BETEIGEUZE", "ELNATH", "MIZAR", "THUBAN", "SAIPH"];

	/** Schlägt n verschiedene Pseudonyme vor, die nicht in `vergeben` stehen. */
	function pseudonymeVorschlagen(n, vergeben = []) {
		const belegt = new Set(vergeben.map(normalisiere));
		const ergebnis = [];
		const zufall = new Uint8Array(2);
		let versuche = 0;
		while (ergebnis.length < n && versuche < 5000) {
			versuche++;
			crypto.getRandomValues(zufall);
			const name = NAMEN[zufall[0] % NAMEN.length] + String(zufall[1] % 90 + 10);
			if (!belegt.has(name)) {
				belegt.add(name);
				ergebnis.push(name);
			}
		}
		return ergebnis;
	}

	return { ALPHABET, normalisiere, pruefzeichen, bauen, lesen, neuesGeheimnis, pseudonymeVorschlagen, gueltigerName };
})();

if (typeof module !== "undefined") module.exports = Schluessel;
