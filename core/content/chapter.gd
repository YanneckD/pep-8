class_name Chapter
extends RefCounted
## Ein Kapitel = ein Stationsmodul (content/<sprache>/kapitel_XX/kapitel.json).

var folder: String = ""
var number: int = 0
var title: String = ""
var module_id: String = ""
var module_name: String = ""
var description: String = ""
var python_topics: String = ""
## Freigabestufe, die zum Betreten nötig ist.
var required_clearance: int = 0
## Mission, deren Bestehen die nächste Freigabestufe bringt (Freigabeprüfung).
var exam_mission_id: String = ""
var clearance_reward: int = 0
var story_start: String = ""
var story_end: String = ""
var mission_ids: PackedStringArray = []
var missions: Array[Mission] = []
## Varianten (nicht in der normalen Reihenfolge, werden zur Wiederholung angeboten).
var variants: Dictionary = {}
## Story-Einträge dieses Kapitels: id -> Eintrag
var story: Dictionary = {}
var planned: bool = false


static func from_dict(data: Dictionary, chapter_folder: String) -> Chapter:
	var c := Chapter.new()
	c.folder = chapter_folder
	c.number = int(data.get("nummer", 0))
	c.title = str(data.get("titel", chapter_folder))
	c.module_id = str(data.get("modul", ""))
	c.module_name = str(data.get("modul_name", c.title))
	c.description = str(data.get("beschreibung", ""))
	c.python_topics = str(data.get("python", ""))
	c.required_clearance = int(data.get("freigabe_noetig", 0))
	var exam: Dictionary = data.get("freigabepruefung", {})
	c.exam_mission_id = str(exam.get("mission", ""))
	c.clearance_reward = int(exam.get("stufe", 0))
	c.story_start = str(data.get("story_start", ""))
	c.story_end = str(data.get("story_ende", ""))
	c.mission_ids = PackedStringArray(data.get("missionen", []))
	c.planned = bool(data.get("geplant", false))
	return c


func find_mission(mission_id: String) -> Mission:
	for m in missions:
		if m.id == mission_id:
			return m
	return variants.get(mission_id)


func mission_index(mission_id: String) -> int:
	for i in missions.size():
		if missions[i].id == mission_id:
			return i
	return -1
