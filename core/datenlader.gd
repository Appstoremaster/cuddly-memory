class_name Datenlader
extends RefCounted
## Lädt Datendateien aus res://data/ (Agent 1).
## Fehlende oder kaputte Dateien führen zu einer Warnung und leeren Daten,
## damit das Spiel nicht abstürzt.

const BASIS_PFAD: String = "res://data/"

## Bekannte Datendateien (ohne .json). Schema: res://data/schema/schema.md
const DATEIEN: Array[String] = [
	"tiere",
	"items",
	"accessoires",
	"gebiete",
	"gebaeude",
	"quellen",
	"rezepte",
	"kurven",
	"runs",
	"tutorials",
]


## Lädt eine JSON-Datei als Dictionary. Gibt {} zurück, wenn sie fehlt oder ungültig ist.
static func laden(dateiname: String) -> Dictionary:
	var pfad: String = BASIS_PFAD + dateiname + ".json"
	if not FileAccess.file_exists(pfad):
		return {}
	var datei: FileAccess = FileAccess.open(pfad, FileAccess.READ)
	if datei == null:
		push_warning("Datenlader: Datei nicht lesbar: " + pfad)
		return {}
	var text: String = datei.get_as_text()
	datei.close()
	var daten: Variant = JSON.parse_string(text)
	if typeof(daten) != TYPE_DICTIONARY:
		push_warning("Datenlader: Ungültiges JSON in " + pfad)
		return {}
	return daten


## Lädt eine Liste aus einer Datendatei, z. B. liste("tiere", "tiere").
static func liste(dateiname: String, schluessel: String) -> Array:
	var daten: Dictionary = laden(dateiname)
	var wert: Variant = daten.get(schluessel, [])
	if typeof(wert) != TYPE_ARRAY:
		return []
	return wert


## Sucht einen Eintrag mit passender "id". Gibt {} zurück, wenn er fehlt.
static func eintrag(dateiname: String, schluessel: String, id: String) -> Dictionary:
	for eintrag_daten: Variant in liste(dateiname, schluessel):
		if typeof(eintrag_daten) == TYPE_DICTIONARY and str(eintrag_daten.get("id", "")) == id:
			return eintrag_daten
	return {}
