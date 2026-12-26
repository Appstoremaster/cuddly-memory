extends "res://scenes/ui/welt_panel.gd"
class_name RunSetupPanel
## Schild 2 in der Waldlichtung: Run-Setup (bis 5 Tiere + Gebietswahl, Start des 4:00-Runs).
## Schnittstelle: docs/schnittstellen_runs.md 4.

const TITEL: String = "Run-Setup"
const BREITE: float = 880.0
const HINWEIS: String = "Wähle 1–5 Tiere (%d/5) und ein Gebiet. Der Auto-Kampf läuft 4 Minuten."

## Wird vom Welt-Layout gesetzt (RunPanel-Instanz mit starten(tier_ids, gebiet_id)).
var run_panel: Node = null

var _auswahl: Array[String] = []
var _gebiet: String = ""
var _vorauswahl_getroffen: bool = false
var _info_label: Label = null
var _tier_raster: GridContainer = null
var _gebiet_reihe: HBoxContainer = null
var _hinweis_label: Label = null
var _start_knopf: Button = null


func _inhalt_bauen(eltern: VBoxContainer) -> void:
	_info_label = _text_label(HINWEIS % 0, 18, true)
	_info_label.name = "Hinweis"
	eltern.add_child(_info_label)
	_tier_raster = GridContainer.new()
	_tier_raster.name = "Tiere"
	_tier_raster.columns = 4
	_tier_raster.add_theme_constant_override("h_separation", 8)
	_tier_raster.add_theme_constant_override("v_separation", 8)
	eltern.add_child(_tier_raster)
	_hinweis_label = _text_label("", 18, true)
	_hinweis_label.name = "Meldung"
	_hinweis_label.add_theme_color_override("font_color", FARBE_AKZENT)
	eltern.add_child(_hinweis_label)
	var gebiet_titel: Label = _text_label("Gebiet", 20)
	gebiet_titel.add_theme_color_override("font_color", FARBE_TEXT_WEICH)
	eltern.add_child(gebiet_titel)
	_gebiet_reihe = HBoxContainer.new()
	_gebiet_reihe.name = "Gebiete"
	_gebiet_reihe.add_theme_constant_override("separation", 8)
	eltern.add_child(_gebiet_reihe)
	_start_knopf = _knopf("Run starten (4:00)", Vector2(320.0, 58.0))
	_start_knopf.name = "RunStarten"
	_start_knopf.add_theme_font_size_override("font_size", 22)
	_start_knopf.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_start_knopf.pressed.connect(_bei_start_gedrueckt)
	eltern.add_child(_start_knopf)
	var schliessen_knopf: Button = _knopf("Schließen", Vector2(200.0, 48.0))
	schliessen_knopf.name = "Schliessen"
	schliessen_knopf.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	schliessen_knopf.pressed.connect(schliessen)
	eltern.add_child(schliessen_knopf)


## Öffnet das Run-Setup (beim ersten Öffnen: Starttrio bzw. erste 5 eigene Tiere vorausgewählt).
func oeffnen() -> void:
	_bauen()
	_vorauswahl_treffen()
	if _gebiet == "" or not _gebiet_gueltig(_gebiet):
		var gebiete: Array = run_gebiete()
		var start: String = "waldlichtung"
		if not _gebiet_gueltig(start) and not gebiete.is_empty():
			start = str((gebiete[0] as Dictionary).get("id", ""))
		_gebiet = start
	if _hinweis_label != null:
		_hinweis_label.text = ""
	_oeffnen_grundlegend(TITEL, BREITE)


func _vorauswahl_treffen() -> void:
	if _vorauswahl_getroffen:
		return
	_vorauswahl_getroffen = true
	_auswahl.clear()
	for tier_id: String in besessene_tier_ids():
		if _auswahl.size() >= GameState.RUN_MAX_TIERE:
			break
		_auswahl.append(tier_id)


func _gebiet_gueltig(gebiet_id: String) -> bool:
	for eintrag: Variant in run_gebiete():
		if typeof(eintrag) == TYPE_DICTIONARY and str((eintrag as Dictionary).get("id", "")) == gebiet_id:
			return true
	return false


func gewaehlte_tiere() -> Array:
	return _auswahl.duplicate()


func gewaehltes_gebiet() -> String:
	return _gebiet


## Schaltet ein eigenes Tier in die Auswahl. true = jetzt gewählt; 6. Tier wird abgelehnt.
func tiere_umschalten(tier_id: String) -> bool:
	if not GameState.tier_besitzen(tier_id):
		return false
	if _auswahl.has(tier_id):
		_auswahl.erase(tier_id)
		_hinweis_setzen("")
		_aktualisieren()
		return false
	if _auswahl.size() >= GameState.RUN_MAX_TIERE:
		_hinweis_setzen("Maximal %d Tiere für einen Run." % GameState.RUN_MAX_TIERE)
		_aktualisieren()
		return false
	_auswahl.append(tier_id)
	_hinweis_setzen("")
	_aktualisieren()
	return true


func gebiet_waehlen(gebiet_id: String) -> bool:
	if not _gebiet_gueltig(gebiet_id):
		return false
	_gebiet = gebiet_id
	_aktualisieren()
	return true


## Startet den Run über das RunPanel. true = Run läuft, Setup ist geschlossen.
func run_starten() -> bool:
	if _auswahl.is_empty():
		_hinweis_setzen("Wähle mindestens 1 Tier.")
		_aktualisieren()
		return false
	if _gebiet == "" or not _gebiet_gueltig(_gebiet):
		_hinweis_setzen("Wähle ein Gebiet.")
		_aktualisieren()
		return false
	if run_panel == null or not is_instance_valid(run_panel) or not run_panel.has_method("starten"):
		_hinweis_setzen("Run-Start ist gerade nicht möglich.")
		_aktualisieren()
		return false
	var ok: bool = bool(run_panel.call("starten", _auswahl.duplicate(), _gebiet))
	if ok:
		schliessen()
	return ok


func _bei_start_gedrueckt() -> void:
	run_starten()


func _hinweis_setzen(text: String) -> void:
	if _hinweis_label != null:
		_hinweis_label.text = text


func _bei_geschlossen() -> void:
	_hinweis_setzen("")


func _aktualisieren() -> void:
	if not _gebaut or _tier_raster == null:
		return
	if _info_label != null:
		_info_label.text = HINWEIS % _auswahl.size()
	# Tier-Knöpfe (nur eigene Tiere, max. 5 wählbar).
	for kind: Node in _tier_raster.get_children():
		_tier_raster.remove_child(kind)
		kind.queue_free()
	for tier_id: String in besessene_tier_ids():
		var text: String = tier_name(tier_id)
		if _auswahl.has(tier_id):
			text += " ✓"
		var knopf: Button = _knopf_umschalter(text, Vector2(200.0, 46.0))
		knopf.name = "Tier_" + tier_id
		knopf.set_pressed_no_signal(_auswahl.has(tier_id))
		knopf.pressed.connect(_bei_tier_gedrueckt.bind(tier_id))
		_tier_raster.add_child(knopf)
	# Gebiets-Knöpfe aus RunAutobattler.gebiete().
	for kind: Node in _gebiet_reihe.get_children():
		_gebiet_reihe.remove_child(kind)
		kind.queue_free()
	for eintrag: Variant in run_gebiete():
		if typeof(eintrag) != TYPE_DICTIONARY:
			continue
		var daten: Dictionary = eintrag as Dictionary
		var gid: String = str(daten.get("id", ""))
		if gid == "":
			continue
		var knopf: Button = _knopf_umschalter(str(daten.get("name", gid.capitalize())), Vector2(250.0, 50.0))
		knopf.name = "Gebiet_" + gid
		knopf.tooltip_text = str(daten.get("beschreibung", ""))
		knopf.set_pressed_no_signal(gid == _gebiet)
		knopf.pressed.connect(_bei_gebiet_gedrueckt.bind(gid))
		_gebiet_reihe.add_child(knopf)
	if _start_knopf != null:
		_start_knopf.disabled = _auswahl.is_empty()


func _bei_tier_gedrueckt(tier_id: String) -> void:
	tiere_umschalten(tier_id)


func _bei_gebiet_gedrueckt(gebiet_id: String) -> void:
	gebiet_waehlen(gebiet_id)
