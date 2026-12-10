class_name SyncProvider
extends RefCounted
## Schnittstelle für die Abgabe von Exportdateien.
##
## Jetzt: [LocalFileProvider] (Datei herunterladen bzw. lokal speichern).
## Später nachrüstbar ohne Umbau, z. B.:
##   SchoolServerProvider  – POST der Datei an einen Schulserver (HTTPRequest)
##   SharedFolderProvider  – Ablage in einem synchronisierten Schulordner
## Das Spiel ruft nur submit() auf und zeigt das Ergebnis an.


## Liefert {ok: bool, meldung: String, ort: String}
func submit(_file_name: String, _content: String) -> Dictionary:
	return {"ok": false, "meldung": "nicht implementiert", "ort": ""}


func describe() -> String:
	return "SyncProvider"
