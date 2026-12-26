extends Node2D
## Vorschau- und Pruefszene fuer Agent 4 (Tiere, Info-Panel, Accessoires, Arbeitszustand).
## Nicht Teil des Spiels. Sie zeigt dieselben Bausteine wie ein Gebiet: Hof-Hintergrund-PNG,
## Y-sortierte Welt mit Tierverwaltung und Info-Panel. Keine Rigs, keine Polygon2D-Grafik.
## Aufruf:
##   godot --path . --resolution 1280x720 -- --szene=res://scenes/animals/vorschau_tiere.tscn --modus=panel --screenshot=build/agent4/x.png --frames=45
## Modi (--modus=...):
##   "panel" (Standard: drei reine Tiere + Info-Panel der Katze, ohne Accessoires),
##   "arbeit" (Katze arbeitet im Hof), "accessoires" (echte + Platzhalter-Accessoires),
##   "zustaende" (Katze frisst, Ziege schlaeft, Ente spielt), "dienst" (Platzhalter-Panel).
## Die Testdaten leben nur im Speicher: Main laedt bei --szene keinen Spielstand und speichert nicht.

const TIER_VERWALTUNG_SZENE: String = "res://scenes/animals/tier_verwaltung.tscn"
const DIENST_PANEL_SZENE: String = "res://scenes/animals/platzhalter_panel.tscn"
const HOF_BILD: String = "res://assets/art/hintergrund/hof.png"
const KAMERA_ZIEL: Vector2 = Vector2(1000.0, 1120.0)
const KATZE_POS: Vector2 = Vector2(640.0, 1320.0)
const ZIEGE_POS: Vector2 = Vector2(900.0, 1400.0)
const ENTE_POS: Vector2 = Vector2(1160.0, 1280.0)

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
		call_deferred("_panel_oeffnen")
	elif _modus == "dienst":
		_dienst_panel_oeffnen()
	elif _modus == "zustaende":
		call_deferred("_zustaende_setzen")


func _panel_oeffnen() -> void:
	if _verwaltung != null:
		_verwaltung.call("tafel_oeffnen", "katze")


## Zeigt die drei Zustands-Bilder Fressen, Schlafen, Spielen fuer einen Screenshot.
func _zustaende_setzen() -> void:
	await get_tree().process_frame
	if _verwaltung == null:
		return
	var katze: Node = _verwaltung.call("tier_knoten", "katze")
	var ziege: Node = _verwaltung.call("tier_knoten", "ziege")
	var ente: Node = _verwaltung.call("tier_knoten", "ente")
	if katze != null:
		katze.call("zustand_setzen", "fressen")
	if ziege != null:
		ziege.call("zustand_setzen", "schlafen")
	if ente != null:
		ente.call("zustand_setzen", "spielen")


## Zeigt das Platzhalter-Panel (wie es Agent 3 fuer Stadt-Dienste oeffnet) fuer die Vorschau.
func _dienst_panel_oeffnen() -> void:
	if not ResourceLoader.exists(DIENST_PANEL_SZENE):
		return
	var res: Resource = load(DIENST_PANEL_SZENE)
	if not (res is PackedScene):
		return
	var panel: CanvasLayer = (res as PackedScene).instantiate() as CanvasLayer
	panel.name = "PlatzhalterPanel"
	add_child(panel)
	panel.call("oeffnen", "Eierladen", "[PLATZHALTER] Hier gibt es spaeter Starter-Eier, Zubehoer, Verbesserungen und den Brutkasten-Service.")


func _hintergrund_anlegen() -> void:
	# Fallback-Flaeche (Wiese), immer vorhanden.
	var flaeche: ColorRect = ColorRect.new()
	flaeche.name = "Wiese"
	flaeche.color = Color("b7d48a")
	flaeche.position = Vector2(-2000.0, -2000.0)
	flaeche.size = Vector2(7000.0, 5000.0)
	flaeche.z_index = -20
	add_child(flaeche)
	# Hof-Hintergrund als Sprite2D-PNG (1:1 ueberschreibbar), Ausschnitt per Kamera.
	if ResourceLoader.exists(HOF_BILD):
		var res: Resource = load(HOF_BILD)
		if res is Texture2D:
			var hintergrund: Sprite2D = Sprite2D.new()
			hintergrund.name = "Hintergrund"
			hintergrund.texture = res as Texture2D
			hintergrund.centered = false
			hintergrund.position = Vector2.ZERO
			hintergrund.z_index = -10
			add_child(hintergrund)
	var kamera: Camera2D = Camera2D.new()
	kamera.name = "Kamera"
	kamera.position = KAMERA_ZIEL
	kamera.enabled = true
	add_child(kamera)


func _tiere_vorbereiten() -> void:
	# Reine Tiere ohne Accessoires; Positionen im sichtbaren Hof-Ausschnitt.
	GameState.tier_status_setzen("katze", "position", [KATZE_POS.x, KATZE_POS.y])
	GameState.tier_status_setzen("katze", "zuneigung", 14)
	GameState.tier_hinzufuegen("ziege", {"position": [ZIEGE_POS.x, ZIEGE_POS.y], "gebiet": "hof"})
	GameState.tier_hinzufuegen("ente", {"position": [ENTE_POS.x, ENTE_POS.y], "gebiet": "hof"})
	GameState.ressource_addieren("futter", 3.0)
	GameState.ressource_addieren("holz", 12.0)
	match _modus:
		"arbeit":
			GameState.tier_arbeit_setzen("katze", "hof")
		"accessoires":
			_accessoire_setzen("katze", "kopf", _accessoire_id_fuer_slot("kopf"))
			_accessoire_setzen("ziege", "ruecken", _accessoire_id_fuer_slot("ruecken"))
			_accessoire_setzen("ente", "pfote", _accessoire_id_fuer_slot("pfote"))
		_:
			pass


## Erstes Accessoire aus data/accessoires.json fuer diesen Slot (Haupt-Slot bevorzugt).
func _accessoire_id_fuer_slot(slot: String) -> String:
	var liste: Array = Datenlader.liste("accessoires", "accessoires")
	if liste.is_empty():
		return "platzhalter_" + slot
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
		push_warning("Vorschau: Accessoire %s fuer %s (%s) konnte nicht angelegt werden." % [accessoire_id, tier_id, slot])


## Zugriff fuer Pruefungen.
func verwaltung() -> Node2D:
	return _verwaltung
