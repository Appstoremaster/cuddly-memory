extends Node2D
## Vorschau- und Prüfszene für Agent 4 (Tiere, Info-Panel, Accessoires, Arbeitszustand).
## Nicht Teil des Spiels. Sie zeigt dieselben Bausteine wie ein Gebiet: Hof-Hintergrund,
## Y-sortierte Welt mit Tierverwaltung und Info-Panel.
## Aufruf:
##   godot --path . --resolution 1280x720 -- --szene=res://scenes/animals/vorschau_tiere.tscn --modus=panel --screenshot=/tmp/x.png --frames=45
## Modi (--modus=...): "panel" (Standard: drei Tiere + Info-Panel der Katze mit Strohhut),
##   "arbeit" (Katze arbeitet im Hof, ohne Panel), "accessoires" (echtes + Platzhalter-Accessoires).
## Die Testdaten leben nur im Speicher: Main lädt bei --szene keinen Spielstand und speichert nicht.

const TIER_VERWALTUNG_SZENE: String = "res://scenes/animals/tier_verwaltung.tscn"
const DIENST_PANEL_SZENE: String = "res://scenes/animals/platzhalter_panel.tscn"
const HINTERGRUND_SZENE: String = "res://assets/art/hof/hof_hintergrund.tscn"
const STROHHUT_ID: String = "strohhut"

var _verwaltung: Node2D = null
var _modus: String = "panel"


func _ready() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--modus="):
			_modus = argument.substr(8)
	GameState.neues_spiel()
	_hintergrund_anlegen()
	_tiere_vorbereiten()
	var welt: Node2D = Node2D.new()
	welt.name = "Welt"
	welt.y_sort_enabled = true
	add_child(welt)
	var ressource: Resource = load(TIER_VERWALTUNG_SZENE)
	_verwaltung = (ressource as PackedScene).instantiate() as Node2D
	_verwaltung.name = "Tierverwaltung"
	welt.add_child(_verwaltung)
	if _modus == "panel":
		_verwaltung.call("tafel_oeffnen", "katze")
	elif _modus == "dienst":
		_dienst_panel_oeffnen()


## Zeigt das Platzhalter-Panel (wie es Agent 3 für Stadt-Dienste öffnet) für die Vorschau.
func _dienst_panel_oeffnen() -> void:
	if not ResourceLoader.exists(DIENST_PANEL_SZENE):
		return
	var res: Resource = load(DIENST_PANEL_SZENE)
	if not (res is PackedScene):
		return
	var panel: CanvasLayer = (res as PackedScene).instantiate() as CanvasLayer
	panel.name = "PlatzhalterPanel"
	add_child(panel)
	panel.call("oeffnen", "Eierladen", "[PLATZHALTER] Hier gibt es später Starter-Eier, Zubehör, Verbesserungen und den Brutkasten-Service.")


func _hintergrund_anlegen() -> void:
	if ResourceLoader.exists(HINTERGRUND_SZENE):
		var res: Resource = load(HINTERGRUND_SZENE)
		if res is PackedScene:
			var hintergrund: Node = (res as PackedScene).instantiate()
			if hintergrund is Node2D:
				(hintergrund as Node2D).z_index = -10
			add_child(hintergrund)
			return
	# Fallback ohne Art-Szene: schlichter warmer Hintergrund
	var flaeche: ColorRect = ColorRect.new()
	flaeche.color = Color("bcd892")
	flaeche.position = Vector2(-2000.0, -2000.0)
	flaeche.size = Vector2(6000.0, 4000.0)
	add_child(flaeche)


func _tiere_vorbereiten() -> void:
	# Ziege und Ente zum Startbestand (Katze kommt aus GameState.neues_spiel()).
	GameState.tier_hinzufuegen("ziege", {"position": [770.0, 528.0], "gebiet": "hof"})
	GameState.tier_hinzufuegen("ente", {"position": [1000.0, 618.0], "gebiet": "hof"})
	GameState.tier_status_setzen("katze", "position", [430.0, 540.0])
	GameState.tier_status_setzen("katze", "zuneigung", 14)
	GameState.ressource_addieren("futter", 3.0)
	GameState.ressource_addieren("holz", 12.0)
	match _modus:
		"arbeit":
			GameState.tier_arbeit_setzen("katze", "hof")
		"accessoires":
			_accessoire_setzen("katze", "kopf", _accessoire_id_fuer_slot("kopf", STROHHUT_ID))
			_accessoire_setzen("ziege", "ruecken", _accessoire_id_fuer_slot("ruecken", ""))
			_accessoire_setzen("ente", "pfote", _accessoire_id_fuer_slot("pfote", ""))
		_:
			_accessoire_setzen("katze", "kopf", _accessoire_id_fuer_slot("kopf", STROHHUT_ID))


## Nimmt die bevorzugte ID, wenn sie gültig ist, sonst das erste Accessoire aus data/accessoires.json
## für diesen Slot. Ist die Datendatei leer, wird eine Platzhalter-ID genutzt (nur für die Vorschau).
func _accessoire_id_fuer_slot(slot: String, bevorzugt: String) -> String:
	if bevorzugt != "" and GameState.accessoire_ist_bekannt(bevorzugt):
		return bevorzugt
	var liste: Array = Datenlader.liste("accessoires", "accessoires")
	if liste.is_empty():
		return "platzhalter_" + slot
	# Haupt-Slot bevorzugen, Ausweich-Slot nur als Rückfall (so zeigt die Vorschau möglichst
	# verschiedene Accessoires auf den drei Tieren).
	for wert: Variant in liste:
		if typeof(wert) == TYPE_DICTIONARY and str((wert as Dictionary).get("slot", "")) == slot:
			return str((wert as Dictionary).get("id", ""))
	for wert: Variant in liste:
		if typeof(wert) == TYPE_DICTIONARY and str((wert as Dictionary).get("slot_ausweich", "")) == slot:
			return str((wert as Dictionary).get("id", ""))
	return ""


func _accessoire_setzen(tier_id: String, slot: String, accessoire_id: String) -> void:
	if accessoire_id == "":
		return
	var ok: bool = GameState.accessoire_anlegen(tier_id, slot, accessoire_id)
	if not ok:
		push_warning("Vorschau: Accessoire %s für %s (%s) konnte nicht angelegt werden." % [accessoire_id, tier_id, slot])


## Zugriff für Prüfungen.
func verwaltung() -> Node2D:
	return _verwaltung
