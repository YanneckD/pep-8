// Code-Eingabe für Touch-Geräte: ein natives HTML-Eingabefeld über dem Spiel.
// Godots eigene Bildschirmtastatur-Unterstützung ist im Web-Export nicht
// zuverlässig (siehe docs/spike_bericht.md, Punkt 9).
//
//   PEP8Editor.oeffnen(text, bausteineJson, titel, fn(textOderNull))
//
// Enthält eine Bausteinleiste und automatisches Einrücken (4 Leerzeichen).
(function () {
	"use strict";

	const STIL = `
#pep8-editor { position: fixed; inset: 0; z-index: 50; background: rgba(5, 9, 18, 0.96);
	display: flex; flex-direction: column; font-family: system-ui, sans-serif; color: #e6edf3; }
#pep8-editor header { display: flex; align-items: center; gap: .5rem; padding: .5rem .75rem;
	background: #121b2e; border-bottom: 1px solid #2a3a5c; }
#pep8-editor header h2 { font-size: 1rem; margin: 0; flex: 1; font-weight: 600; }
#pep8-editor button { font: inherit; font-size: 1rem; color: #e6edf3; background: #1d2a45;
	border: 1px solid #3a5080; border-radius: .4rem; padding: .45rem .8rem; min-height: 2.5rem; min-width: 2.5rem; }
#pep8-editor button.haupt { background: #1f6f9a; border-color: #5cc4ff; font-weight: 600; }
#pep8-editor textarea { flex: 1; margin: 0; padding: .75rem; border: 0; outline: none; resize: none;
	background: #0d1526; color: #e6edf3; font-family: ui-monospace, "Cascadia Mono", Menlo, Consolas, monospace;
	font-size: 16px; line-height: 1.5; tab-size: 4; white-space: pre; overflow: auto; }
#pep8-editor .leiste { display: flex; gap: .35rem; padding: .4rem .5rem; overflow-x: auto;
	background: #121b2e; border-top: 1px solid #2a3a5c; }
#pep8-editor .leiste button { font-family: ui-monospace, Menlo, Consolas, monospace; white-space: nowrap; }
`;

	const STANDARD = [":", "()", "[]", "\"\"", "=", "+", "-", "*", "/", "⇥ Einrücken", "⇤ Ausrücken"];

	function einfuegen(ta, text) {
		const start = ta.selectionStart;
		const ende = ta.selectionEnd;
		const paare = { "()": 1, "[]": 1, "\"\"": 1, "''": 1, "{}": 1 };
		let einsatz = text;
		let cursor = start + text.length;
		if (paare[text]) {
			einsatz = text[0] + ta.value.slice(start, ende) + text[1];
			cursor = start + 1 + (ende - start);
		} else if (text.endsWith("()") && text.length > 2) {
			cursor = start + text.length - 1;
		}
		ta.setRangeText(einsatz, start, ende, "end");
		ta.selectionStart = ta.selectionEnd = cursor;
		ta.focus();
	}

	function zeilenAnfang(ta) {
		return ta.value.lastIndexOf("\n", ta.selectionStart - 1) + 1;
	}

	function einruecken(ta, ausruecken) {
		const anfang = zeilenAnfang(ta);
		if (ausruecken) {
			const zeile = ta.value.slice(anfang, anfang + 4);
			const n = zeile.length - zeile.trimStart().length;
			if (n > 0) {
				const pos = ta.selectionStart;
				ta.setRangeText("", anfang, anfang + Math.min(n, 4), "preserve");
				ta.selectionStart = ta.selectionEnd = Math.max(anfang, pos - Math.min(n, 4));
			}
		} else {
			const pos = ta.selectionStart;
			ta.setRangeText("    ", anfang, anfang, "preserve");
			ta.selectionStart = ta.selectionEnd = pos + 4;
		}
		ta.focus();
	}

	function oeffnen(text, bausteineJson, titel, fn) {
		if (!document.getElementById("pep8-editor-stil")) {
			const s = document.createElement("style");
			s.id = "pep8-editor-stil";
			s.textContent = STIL;
			document.head.appendChild(s);
		}
		let bausteine = [];
		try {
			bausteine = JSON.parse(bausteineJson || "[]");
		} catch (err) {
			bausteine = [];
		}
		const alt = document.getElementById("pep8-editor");
		if (alt) {
			alt.remove();
		}
		const box = document.createElement("div");
		box.id = "pep8-editor";
		box.setAttribute("role", "dialog");
		box.setAttribute("aria-label", "Code bearbeiten");
		box.innerHTML = `<header><button type="button" data-aktion="abbrechen" aria-label="Abbrechen">✕</button>
			<h2></h2><button type="button" class="haupt" data-aktion="ok">Übernehmen</button></header>
			<textarea spellcheck="false" autocapitalize="off" autocomplete="off" autocorrect="off" wrap="off"></textarea>
			<div class="leiste" role="toolbar" aria-label="Code-Bausteine"></div>`;
		box.querySelector("h2").textContent = titel || "Code";
		const ta = box.querySelector("textarea");
		ta.value = text || "";
		const leiste = box.querySelector(".leiste");
		for (const b of STANDARD.concat(bausteine.filter((x) => !STANDARD.includes(x)))) {
			const knopf = document.createElement("button");
			knopf.type = "button";
			knopf.textContent = b;
			knopf.addEventListener("mousedown", (ev) => ev.preventDefault());
			knopf.addEventListener("click", () => {
				if (b.startsWith("⇥")) {
					einruecken(ta, false);
				} else if (b.startsWith("⇤")) {
					einruecken(ta, true);
				} else {
					einfuegen(ta, b);
				}
			});
			leiste.appendChild(knopf);
		}
		ta.addEventListener("keydown", (ev) => {
			if (ev.key === "Tab") {
				ev.preventDefault();
				einruecken(ta, ev.shiftKey);
			} else if (ev.key === "Enter") {
				ev.preventDefault();
				const anfang = zeilenAnfang(ta);
				const zeile = ta.value.slice(anfang, ta.selectionStart);
				let einzug = zeile.match(/^ */)[0];
				if (zeile.trimEnd().endsWith(":")) {
					einzug += "    ";
				}
				einfuegen(ta, "\n" + einzug);
			}
		});
		let beendet = false;
		function schliessen(ergebnis) {
			if (beendet) {
				return;
			}
			beendet = true;
			box.remove();
			fn(ergebnis);
			const canvas = document.getElementById("canvas");
			if (canvas) {
				canvas.focus();
			}
		}
		box.querySelector('[data-aktion="ok"]').addEventListener("click", () => schliessen(ta.value));
		box.querySelector('[data-aktion="abbrechen"]').addEventListener("click", () => schliessen(null));
		document.body.appendChild(box);
		ta.focus();
	}

	window.PEP8Editor = { oeffnen, offen: () => !!document.getElementById("pep8-editor") };
}());
