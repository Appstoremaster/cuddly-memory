class_name SammelLogik
extends RefCounted
## Idle-Sammelproduktion für die drei Sammel-Spots im Ressourcenlager (Runde 4).
## Raten und Namen kommen aus data/runs.json ("sammelplaetze"), sonst gilt FALLBACK.
## Schnittstelle: docs/schnittstellen_runs.md Abschnitt 3.

const RUNS_PFAD: String = "res://data/runs.json"

const FALLBACK: Dictionary = {
	"holzfaellerlager": {"name": "Holzfällerlager", "ressource": "holz", "ertrag_pro_tier_minute": 2.0},
	"erzmine": {"name": "Erzmine", "ressource": "erz", "ertrag_pro_tier_minute": 1.5},
	"steinbruch": {"name": "Steinbruch", "ressource": "stein", "ertrag_pro_tier_minute": 2.0},
}


## Konfiguration aller drei Sammel-Spots: {spot_id: {name, ressource, ertrag_pro_tier_minute}}.
static func konfiguration() -> Dictionary:
	var datei: Dictionary = _datei_sammelplaetze()
	var ergebnis: Dictionary = {}
	for spot: Variant in FALLBACK.keys():
		var id: String = str(spot)
		var basis: Dictionary = FALLBACK[id]
		var eintrag: Dictionary = {
			"name": str(basis.get("name", id)),
			"ressource": str(basis.get("ressource", "")),
			"ertrag_pro_tier_minute": maxf(0.0, float(basis.get("ertrag_pro_tier_minute", 0.0))),
		}
		var roh: Variant = datei.get(id, null)
		if typeof(roh) == TYPE_DICTIONARY:
			var d: Dictionary = roh
			if str(d.get("name", "")) != "":
				eintrag["name"] = str(d["name"])
			if str(d.get("ressource", "")) != "":
				eintrag["ressource"] = str(d["ressource"])
			if d.has("ertrag_pro_tier_minute"):
				eintrag["ertrag_pro_tier_minute"] = maxf(0.0, float(d["ertrag_pro_tier_minute"]))
		ergebnis[id] = eintrag
	return ergebnis


## Ein Spot: {name, ressource, ertrag_pro_tier_minute} oder {} bei unbekanntem Spot.
static func spot_info(spot_id: String) -> Dictionary:
	var konf: Dictionary = konfiguration()
	if not konf.has(spot_id):
		return {}
	return (konf[spot_id] as Dictionary).duplicate(true)


## Ertrag pro Minute: Rate × Tierzahl. 0 bei unbekanntem Spot oder Tierzahl <= 0.
static func ertrag_pro_minute(spot_id: String, anzahl_tiere: int) -> float:
	if anzahl_tiere <= 0:
		return 0.0
	var info: Dictionary = spot_info(spot_id)
	if info.is_empty():
		return 0.0
	return float(info.get("ertrag_pro_tier_minute", 0.0)) * float(anzahl_tiere)


## Menge für eine Zeitspanne in Sekunden. 0 bei ungültigem Spot, Tierzahl <= 0 oder Zeit <= 0.
static func ertrag(spot_id: String, anzahl_tiere: int, sekunden: float) -> float:
	if not is_finite(sekunden) or sekunden <= 0.0:
		return 0.0
	return ertrag_pro_minute(spot_id, anzahl_tiere) * sekunden / 60.0


## Schreibt die Erträge aller besetzten Spots für `sekunden` gut (game_state = GameState oder Stub).
## Rückgabe: {spot_id: {"ressource": id, "menge": float}} nur für Spots mit Menge > 0.
## Negative oder 0 Sekunden: {} ohne Gutschrift.
static func anwenden(game_state: Object, sekunden: float) -> Dictionary:
	var ergebnis: Dictionary = {}
	if game_state == null or not is_finite(sekunden) or sekunden <= 0.0:
		return ergebnis
	if not game_state.has_method("sammelplatz_tiere") or not game_state.has_method("ressource_addieren"):
		return ergebnis
	var konf: Dictionary = konfiguration()
	for spot: Variant in konf.keys():
		var spot_id: String = str(spot)
		var tiere: Variant = game_state.sammelplatz_tiere(spot_id)
		var anzahl: int = 0
		if typeof(tiere) == TYPE_ARRAY:
			anzahl = (tiere as Array).size()
		var menge: float = ertrag(spot_id, anzahl, sekunden)
		if menge <= 0.0:
			continue
		var ressource: String = str((konf[spot_id] as Dictionary).get("ressource", ""))
		if ressource == "":
			continue
		game_state.ressource_addieren(ressource, menge)
		ergebnis[spot_id] = {"ressource": ressource, "menge": menge}
	return ergebnis


static func _datei_sammelplaetze() -> Dictionary:
	if not FileAccess.file_exists(RUNS_PFAD):
		return {}
	var datei: FileAccess = FileAccess.open(RUNS_PFAD, FileAccess.READ)
	if datei == null:
		return {}
	var inhalt: String = datei.get_as_text()
	datei.close()
	var roh: Variant = JSON.parse_string(inhalt)
	if typeof(roh) != TYPE_DICTIONARY:
		return {}
	var plaetze: Variant = (roh as Dictionary).get("sammelplaetze", {})
	if typeof(plaetze) != TYPE_DICTIONARY:
		return {}
	return plaetze
