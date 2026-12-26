extends SceneTree
## Eigene Prüfung von Agent 3: Welt-Topologie, Kamera, Zaun, Wege, Tore, Wachen-Sperre, F150-Fahrt, HUD.
## Aufruf: godot --headless --path . --script res://scenes/world/pruefung_platzierung.gd
## Exit-Code 0 = alles grün, 1 = Fehler.
##
## Hinweis: Im --script-Modus startet Godot KEINE Autoloads. Dieses Skript hängt EventBus,
## GameState und SaveManager selbst unter root. Vorher einmal "--headless --path . --import"
## ausführen, damit der class_name-Cache für Zeitquelle und Datenlader existiert.

const TEST_PFAD: String = "user://test_agent3_platzierung.json"
const AUTOLOADS: Array[String] = ["EventBus", "GameState", "SaveManager"]

const ERWARTETE_GROESSEN: Dictionary = {
	"hof": Vector2(3200, 2000),
	"stadt": Vector2(3200, 1800),
	"kolosseum": Vector2(1600, 1000),
	"waldsee": Vector2(2400, 1400),
	"westland": Vector2(1920, 1080),
	"kreuzung": Vector2(1920, 1080),
	"nordpfad": Vector2(1920, 1080),
	"sackgasse": Vector2(1920, 1080),
	"waldlichtung": Vector2(1600, 1000),
}
## Ausgänge laut docs/welt_topologie.md (Runde 4): [seite, ziel, anker].
const AUSGAENGE_SOLL: Dictionary = {
	"hof": [["links", "stadt", Vector2(150, 1200)], ["rechts", "kreuzung", Vector2(3030, 1080)], ["unten", "", Vector2(1600, 1960)]],
	"stadt": [["links", "westland", Vector2(70, 960)], ["rechts", "hof", Vector2(3140, 1460)], ["unten", "waldsee", Vector2(880, 1720)], ["oben", "kolosseum", Vector2(1460, 100)]],
	"kolosseum": [["unten", "stadt", Vector2(800, 960)]],
	"waldsee": [["rechts", "stadt", Vector2(2220, 80)]],
	"westland": [["rechts", "stadt", Vector2(1840, 960)]],
	"kreuzung": [["links", "hof", Vector2(90, 600)], ["rechts", "waldlichtung", Vector2(1830, 600)], ["unten", "sackgasse", Vector2(900, 1010)], ["oben", "nordpfad", Vector2(900, 70)]],
	"nordpfad": [["unten", "kreuzung", Vector2(900, 1010)]],
	"sackgasse": [["rechts", "kreuzung", Vector2(1790, 70)]],
	"waldlichtung": [["links", "kreuzung", Vector2(90, 820)]],
}
const SPERRE_SOLL: String = "waldsee_besucht"
const HINWEIS_GESPERRT_SOLL: String = "Die Wachen kreuzen die Speere. Erst den Waldsee im Süden erkunden."
const KAMERA_START_SOLL: Dictionary = {
	"hof": Vector2(900, 1100),
	"stadt": Vector2(1600, 900),
	"waldsee": Vector2(1150, 760),
	"westland": Vector2(1200, 760),
	"kreuzung": Vector2(900, 560),
	"nordpfad": Vector2(900, 600),
	"sackgasse": Vector2(1000, 540),
	"waldlichtung": Vector2(800, 360),
}
## Runde 4: Standard-Inhalte laut docs/welt_topologie.md 2.7/2.8: [typ, x, y].
const SACKGASSE_SPOTS: Array = [
	["holzfaellerlager", 420.0, 560.0],
	["erzmine", 1120.0, 270.0],
	["steinbruch", 1560.0, 880.0],
]
const WALDLICHTUNG_STANDARD: Array = [
	["lagerfeuer", 800.0, 560.0],
	["schild_guide", 560.0, 640.0],
	["schild_run", 1040.0, 640.0],
]
const LAGERFEUER_TEXT_SOLL: String = "Lagerfeuer: Wärmt die Gruppe. Runs startest du am Schild ‚Run‘."
const NORDPFAD_TEXT_SOLL: String = "[PLATZHALTER] Nordpfad: Hier geht der Weg später weiter."
## Standard-Inhalte laut docs/welt_topologie.md 2.1/2.2/2.4/2.5: [typ, x, y].
const HOF_STANDARD: Array = [
	["farmhaus", 700.0, 1100.0], ["stall", 2420.0, 1100.0], ["lager", 1520.0, 990.0], ["brunnen", 1880.0, 1360.0],
	["heuballen", 1200.0, 1400.0], ["blumenbeet", 980.0, 1260.0], ["blumenbeet", 2680.0, 1420.0], ["baum", 460.0, 900.0],
	["baum", 2760.0, 880.0], ["baum", 1560.0, 860.0], ["busch", 620.0, 1520.0], ["stein", 2120.0, 1500.0],
]
const STADT_STANDARD: Array = [
	["rathaus", 1600.0, 1020.0], ["ausstatter", 880.0, 1180.0], ["eierladen", 2330.0, 1180.0],
	["baum", 360.0, 620.0], ["baum", 2820.0, 620.0], ["busch", 520.0, 760.0], ["busch", 2660.0, 820.0],
	["blumenbeet", 1280.0, 880.0], ["blumenbeet", 1920.0, 880.0],
]
const WALDSEE_STANDARD: Array = [
	["tanne", 260.0, 360.0], ["tanne", 560.0, 250.0], ["tanne", 900.0, 180.0], ["tanne", 1240.0, 160.0],
	["tanne", 1560.0, 130.0], ["tanne", 2240.0, 260.0], ["tanne", 2120.0, 440.0], ["tanne", 2260.0, 760.0],
	["tanne", 1700.0, 1160.0], ["tanne", 2180.0, 1200.0], ["tanne", 1420.0, 1260.0], ["tanne", 470.0, 560.0],
	["tanne", 760.0, 400.0], ["baum", 240.0, 520.0], ["busch", 1360.0, 560.0], ["busch", 2250.0, 900.0],
]
const WESTLAND_STANDARD: Array = [
	["baum", 420.0, 520.0], ["baum", 760.0, 380.0], ["baum", 1500.0, 520.0],
	["busch", 1240.0, 800.0], ["busch", 560.0, 920.0], ["stein", 860.0, 820.0], ["blumenbeet", 1180.0, 700.0],
]

var _fehler: Array[String] = []
var _pruefungen: int = 0


func _initialize() -> void:
	_autoloads_einrichten()
	process_frame.connect(_beim_ersten_frame, CONNECT_ONE_SHOT)


func _beim_ersten_frame() -> void:
	if _fehler.is_empty():
		await _alle_pruefungen()
	for meldung: String in _fehler:
		print("FEHLER: " + meldung)
	print("PRUEFUNG Agent 3: %d Prüfungen, %d Fehler" % [_pruefungen, _fehler.size()])
	if _fehler.is_empty():
		print("PRUEFUNG_PLATZIERUNG_OK %d" % _pruefungen)
		quit(0)
	else:
		print("PRUEFUNG_FEHLER %d" % _fehler.size())
		quit(1)


func _autoloads_einrichten() -> void:
	for name: String in AUTOLOADS:
		if root.get_node_or_null(NodePath(name)) != null:
			continue
		var pfad: String = "res://core/%s.gd" % name.to_snake_case()
		var skript: Script = load(pfad) as Script
		if skript == null:
			_fehler.append("Autoload-Skript nicht ladbar: " + pfad)
			continue
		var instanz: Variant = skript.new()
		if not (instanz is Node):
			_fehler.append("Autoload-Skript erbt nicht von Node: " + pfad)
			continue
		var knoten: Node = instanz as Node
		knoten.name = name
		root.add_child(knoten)


func _pruefe(bedingung: bool, meldung: String) -> void:
	_pruefungen += 1
	if not bedingung:
		_fehler.append(meldung)


# --- Prüfungen --------------------------------------------------------------

func _alle_pruefungen() -> void:
	var gs: Node = root.get_node_or_null("GameState")
	var sm: Node = root.get_node_or_null("SaveManager")
	if gs == null or sm == null:
		_fehler.append("Autoloads GameState/SaveManager nicht gefunden")
		return

	# --- 1. Szenen, Größen, Ausgänge, Sperre, keine Polygon-Grafik ---
	for gebiet: String in ERWARTETE_GROESSEN.keys():
		_pruefe(ResourceLoader.exists("res://scenes/world/%s.tscn" % gebiet), "Szene existiert: scenes/world/%s.tscn" % gebiet)
	_pruefe(_fallback_stimmt(), "GEBIETS_FALLBACK stimmt mit der Topologie-Doku überein (8 Gebiete, Anker, Sperre)")
	gs.neues_spiel()
	for gebiet: String in ERWARTETE_GROESSEN.keys():
		var layout: Node2D = await _layout_laden(gebiet)
		if layout == null:
			continue
		_pruefe(str(layout.get("gebiet_id")) == gebiet, "Gebiet-ID stimmt: " + gebiet)
		_pruefe(layout.gebiet_groesse().distance_to(ERWARTETE_GROESSEN[gebiet] as Vector2) <= 0.01, "Größe %s: ist %s" % [gebiet, str(layout.gebiet_groesse())])
		_pruefe(layout.hintergrund_knoten() != null and layout.hintergrund_knoten().texture != null, "Hintergrund-PNG geladen: " + gebiet)
		_pruefe(_ausgaenge_stimmen(layout.ausgaenge(), AUSGAENGE_SOLL[gebiet] as Array), "Ausgänge/Anker %s stimmen mit Topologie überein" % gebiet)
		if gebiet != "hof":
			for ausgang: Dictionary in layout.ausgaenge():
				_pruefe(str(ausgang.get("ziel", "")) != "", "Ausgang %s hat ein echtes Ziel (kein leerer Platzhalter)" % gebiet)
		if KAMERA_START_SOLL.has(gebiet):
			var start_soll: Vector2 = KAMERA_START_SOLL[gebiet] as Vector2
			# In der Headless-Prüfung ist das Sichtfeld anders (1280×1280) als im Fenster (1280×720):
			# deshalb Wunsch-Start laut Doku und geklemmte Kameraposition getrennt prüfen.
			_pruefe(layout._kamera_start().distance_to(start_soll) <= 0.01, "Kamera-Startwunsch %s: ist %s, soll %s" % [gebiet, str(layout._kamera_start()), str(start_soll)])
			_pruefe(layout.kamera_position().distance_to(layout._klemme_kamera(start_soll)) <= 0.5, "Kamera-Start %s (geklemmt): ist %s" % [gebiet, str(layout.kamera_position())])
		if gebiet == "stadt":
			var nord: Dictionary = _ausgang_finden(layout.ausgaenge(), "kolosseum")
			_pruefe(str(nord.get("sperre", "")) == SPERRE_SOLL, "Stadt-Nordtor hat die Sperre waldsee_besucht (ist '%s')" % str(nord.get("sperre", "")))
			_pruefe(str(nord.get("hinweis_gesperrt", "")) == HINWEIS_GESPERRT_SOLL, "Stadt-Nordtor hat den kurzen Hinweis (ist '%s')" % str(nord.get("hinweis_gesperrt", "")))
			for ausgang: Dictionary in layout.ausgaenge():
				if str(ausgang.get("ziel", "")) != "kolosseum":
					_pruefe(str(ausgang.get("sperre", "")) == "", "Stadt-Ausgang %s ist offen (keine Sperre)" % str(ausgang.get("ziel", "")))
		else:
			for ausgang: Dictionary in layout.ausgaenge():
				_pruefe(str(ausgang.get("sperre", "")) == "", "Ausgang %s/%s hat keine Sperre" % [gebiet, str(ausgang.get("ziel", ""))])
		_pruefe(_zaehle_polygonen(layout) == 0, "Keine Polygon2D/Line2D in %s" % gebiet)
		for geb: Dictionary in layout.gebaeude_liste_anzeige():
			_pruefe(geb["knoten"] is Sprite2D, "Gebäude %s ist Sprite2D" % str(geb.get("instanz_id", "")))
		await _layout_freigeben(layout)
	for alt: String in ["wildpfad", "lichtung", "bergwerk"]:
		_pruefe(not ResourceLoader.exists("res://scenes/world/%s.tscn" % alt), "Alte Szene entfernt: " + alt)
	_pruefe(ResourceLoader.exists("res://scenes/ui/hud.tscn"), "HUD-Szene existiert: scenes/ui/hud.tscn")
	for panel_datei: String in ["guide_panel.gd", "run_setup_panel.gd", "run_panel.gd", "sammel_panel.gd", "einstellungen_panel.gd"]:
		_pruefe(ResourceLoader.exists("res://scenes/ui/%s" % panel_datei), "Panel-Skript existiert: scenes/ui/" + panel_datei)
	_pruefe(_skripte_ohne_zeichenfunktion("res://scenes/world").is_empty(), "Kein func _draw( in scenes/world: %s" % str(_skripte_ohne_zeichenfunktion("res://scenes/world")))
	_pruefe(_skripte_ohne_zeichenfunktion("res://scenes/ui").is_empty(), "Kein func _draw( in scenes/ui: %s" % str(_skripte_ohne_zeichenfunktion("res://scenes/ui")))

	# --- 2. Hof: Standard, Zaun, Kamera, Gebäude ziehen (Maus) ---
	gs.neues_spiel()
	var hof: Node2D = await _layout_laden("hof")
	if hof == null:
		return
	_pruefe(hof.gebaeude_anzahl() == 12, "Standard-Hof hat 12 Gebäude/Deko (ist %d)" % hof.gebaeude_anzahl())
	_pruefe(_standard_positionen_stimmen(hof, HOF_STANDARD), "Standard-Hof steht an den Positionen der Topologie-Doku")
	var standard_ids: Array = ["farmhaus_1", "stall_1", "lager_1", "brunnen_1", "heuballen_1", "blumenbeet_1", "blumenbeet_2", "baum_1", "baum_2", "baum_3", "busch_1", "stein_1"]
	for i: int in HOF_STANDARD.size():
		var soll: Vector2 = Vector2(float(HOF_STANDARD[i][1]), float(HOF_STANDARD[i][2]))
		var ist: Vector2 = gs.gebaeude_position(str(standard_ids[i]))
		_pruefe(ist.distance_to(soll) <= 0.01, "Standard-Position %s: ist %s, soll %s" % [str(standard_ids[i]), str(ist), str(soll)])
		var knoten: Sprite2D = hof.gebaeude_knoten(str(standard_ids[i]))
		_pruefe(knoten != null and knoten is Sprite2D and knoten.texture != null, "Gebäude-Grafik geladen: " + str(standard_ids[i]))
		_pruefe(gebaeude_ist_spielbar(hof, str(standard_ids[i])), "Gebäude platzierbar im Hof: " + str(standard_ids[i]))
	# Zaun
	_pruefe(hof.zaun_anzahl() == 38, "Zaun hat 38 Segmente (14 + 12 + 12, mit Aussparungen an den Ausgängen), ist %d" % hof.zaun_anzahl())
	var zaun_ok: bool = true
	var zaun_frei: bool = true
	for seg: Sprite2D in hof.zaun_segmente():
		if seg.texture == null:
			zaun_ok = false
		for aussparung: Variant in hof.zaun_aussparungen():
			if _knoten_rechteck(seg).intersects(aussparung as Rect2):
				zaun_frei = false
	_pruefe(zaun_ok, "Alle Zaun-Segmente haben eine Textur")
	_pruefe(zaun_frei, "Zaun lässt die drei Ausgänge (Weststraße, Ostweg, Südweg) offen")
	var zaun_bild: Image = _bild_laden("res://assets/art/hof/zaun_segment.png")
	_pruefe(zaun_bild != null and zaun_bild.get_width() == 192 and zaun_bild.get_height() == 96, "Zaun-PNG ist 192×96")
	if zaun_bild != null:
		var max_alpha: float = _max_alpha(zaun_bild)
		_pruefe(max_alpha > 0.0 and max_alpha <= 0.6, "Zaun ist durchsichtig (max. Alpha %.2f ≤ 0,60)" % max_alpha)
	# Truck + Tore
	_pruefe(hof.truck_knoten() != null, "Ford F150 steht im Hof")
	if hof.truck_knoten() != null:
		_pruefe(hof.truck_knoten().position.distance_to(Vector2(150, 1200)) <= 0.01, "F150 geparkt bei (150, 1200): ist %s" % str(hof.truck_knoten().position))
		_pruefe(hof.truck_knoten().scale.x < 0.0, "F150 blickt im Hof nach Westen (gespiegelt)")
		_pruefe(hof.truck_knoten().texture != null, "F150-PNG geladen")
	_pruefe(hof.tor_knoten("stadt") == hof.truck_knoten(), "Ausgang Westen (Stadt) ist der F150")
	_pruefe(hof.tor_knoten("kreuzung") != null, "Tor Osten (Kreuzung) existiert")
	_pruefe(hof.tor_knoten("") != null, "Tor Süden (freier Platzhalterweg) existiert")
	# Kamera
	var kamera: Camera2D = hof.kamera_knoten()
	_pruefe(kamera != null and kamera.enabled, "Camera2D aktiv im Hof")
	if kamera != null:
		_pruefe(kamera.limit_left == 0 and kamera.limit_top == 0 and kamera.limit_right == 3200 and kamera.limit_bottom == 2000, "Kamera-Limits = Weltgröße 3200×2000")
	_pruefe(hof.kamera_position().distance_to(Vector2(900, 1100)) <= 0.01, "Kamera-Start (900, 1100): ist %s" % str(hof.kamera_position()))
	var sicht: Vector2 = hof._sicht_groesse()
	_pruefe(sicht.x >= 1280.0 and sicht.y >= 720.0, "Sichtgröße mindestens 1280×720: ist %s" % str(sicht))
	hof.kamera_setzen(Vector2(-5000, -5000))
	_pruefe(hof.kamera_position().distance_to(sicht * 0.5) <= 0.01, "Kamera klemmt oben links auf Sicht-Hälfte %s: ist %s" % [str(sicht * 0.5), str(hof.kamera_position())])
	hof.kamera_setzen(Vector2(99999, 99999))
	_pruefe(hof.kamera_position().distance_to(Vector2(3200, 2000) - sicht * 0.5) <= 0.01, "Kamera klemmt unten rechts auf Weltgröße − Sicht-Hälfte: ist %s" % str(hof.kamera_position()))
	hof.kamera_setzen(Vector2(900, 1100))
	# Kamera schwenken per Maus auf freier Fläche: (1300, 850) + (60, 40) → Kamera (840, 1060)
	await _maus_drag(hof, Vector2(1300, 850), Vector2(1360, 890))
	_pruefe(hof.kamera_position().distance_to(Vector2(840, 1060)) <= 0.5, "Ziehen auf freier Fläche schwenkt die Kamera: ist %s" % str(hof.kamera_position()))
	hof.kamera_setzen(Vector2(900, 1100))
	await _maus_drag(hof, Vector2(1300, 850), Vector2(6300, 5850))
	_pruefe(hof.kamera_position().distance_to(sicht * 0.5) <= 0.5, "Großer Zug wird auf Kamera-Limit geklemmt: ist %s" % str(hof.kamera_position()))
	hof.kamera_setzen(Vector2(900, 1100))
	# Gebäude ziehen (Maus): Farmhaus von (700, 1100) um (+200, +100) → (900, 1200)
	await _maus_drag(hof, Vector2(700, 950), Vector2(900, 1050))
	_pruefe(gs.gebaeude_position("farmhaus_1").distance_to(Vector2(900, 1200)) <= 0.5, "Farmhaus per Maus verschoben nach (900, 1200): ist %s" % str(gs.gebaeude_position("farmhaus_1")))
	_pruefe(hof.gebaeude_knoten("farmhaus_1").position.distance_to(Vector2(900, 1200)) <= 0.5, "Farmhaus-Sprite steht an der neuen Position")
	_pruefe(hof.kamera_position().distance_to(Vector2(900, 1100)) <= 0.5, "Gebäude-Ziehen schwenkt die Kamera nicht: ist %s" % str(hof.kamera_position()))
	_maus_tippen(hof, Vector2(900, 1050))
	_pruefe(gs.gebaeude_position("farmhaus_1").distance_to(Vector2(900, 1200)) <= 0.5, "Tippen auf das Farmhaus verschiebt nichts")
	await _maus_drag(hof, Vector2(2420, 1000), Vector2(4420, 3000))
	var stall_pos: Vector2 = gs.gebaeude_position("stall_1")
	_pruefe(stall_pos.distance_to(Vector2(2860, 1560)) <= 0.5, "Gebäude-Zug wird geklemmt auf (2860, 1560): ist %s" % str(stall_pos))
	await _layout_freigeben(hof)

	# --- 2b. Ziehen per Finger (Touch) ---
	gs.neues_spiel()
	var hof_touch: Node2D = await _layout_laden("hof")
	if hof_touch != null:
		await _touch_ziehen(hof_touch, Vector2(2420, 1000), Vector2(2300, 1060))
		var stall_touch: Vector2 = gs.gebaeude_position("stall_1")
		_pruefe(stall_touch.distance_to(Vector2(2300, 1160)) <= 0.5, "Stall per Touch verschoben nach (2300, 1160): ist %s" % str(stall_touch))
		_pruefe(hof_touch.kamera_position().distance_to(Vector2(900, 1100)) <= 0.5, "Touch-Ziehen auf Gebäude schwenkt die Kamera nicht")
		await _layout_freigeben(hof_touch)
	await create_timer(0.3).timeout

	# --- 3. Platzierbare Wege (Hay-Day-Prinzip) ---
	gs.neues_spiel()
	gs.weg_werkzeug_setzen(false, "", -1, false)
	var hof_w: Node2D = await _layout_laden("hof")
	if hof_w != null:
		gs.weg_werkzeug_setzen(true, "gerade", 0, false)
		_maus_tippen(hof_w, Vector2(1104, 952))  # Zelle (8,1)
		_pruefe(gs.wege_liste("hof").size() == 1, "Tippen legt Wegkachel an (ist %d)" % gs.wege_liste("hof").size())
		var liste: Array = gs.wege_liste("hof")
		var id1: String = str((liste[0] as Dictionary).get("instanz_id", "")) if liste.size() > 0 else ""
		_pruefe(id1.begins_with("gerade_"), "Weg-ID beginnt mit gerade_: " + id1)
		_pruefe(gs.weg_position(id1).distance_to(Vector2(1104, 952)) <= 0.01, "Wegkachel liegt auf der Rastermitte (1104, 952): ist %s" % str(gs.weg_position(id1)))
		_pruefe(gs.weg_rotation(id1) == 0, "Wegkachel Rotation 0")
		_pruefe(hof_w.wege_kacheln().has(id1), "Wegkachel als Sprite2D sichtbar")
		if hof_w.wege_kacheln().has(id1):
			var ks: Sprite2D = hof_w.wege_kacheln()[id1] as Sprite2D
			_pruefe(ks is Sprite2D and ks.texture != null, "Wegkachel nutzt PNG-Textur")
			_pruefe(ks.position.distance_to(Vector2(1104, 952)) <= 0.01, "Wegkachel-Sprite steht auf der Rastermitte")
		_maus_tippen(hof_w, Vector2(1104, 952))
		_pruefe(gs.wege_liste("hof").size() == 1, "Belegte Zelle nimmt keine zweite Kachel an")
		gs.weg_werkzeug_setzen(true, "kurve", 1, false)
		_maus_tippen(hof_w, Vector2(1200, 952))  # Zelle (9,1)
		_pruefe(gs.wege_liste("hof").size() == 2, "Zweite Wegkachel angelegt")
		var id2: String = ""
		for wert: Variant in gs.wege_liste("hof"):
			if str((wert as Dictionary).get("instanz_id", "")).begins_with("kurve_"):
				id2 = str((wert as Dictionary)["instanz_id"])
		_pruefe(id2 != "", "Kurven-Kachel vorhanden")
		_pruefe(gs.weg_rotation(id2) == 1, "Kurven-Kachel Rotation 1 (90°)")
		if hof_w.wege_kacheln().has(id2):
			_pruefe(is_equal_approx((hof_w.wege_kacheln()[id2] as Sprite2D).rotation_degrees, 90.0), "Kurven-Sprite ist um 90° gedreht")
		await _maus_drag(hof_w, Vector2(1104, 952), Vector2(1104, 1144))
		_pruefe(gs.weg_position(id1).distance_to(Vector2(1104, 1144)) <= 0.5, "Wegkachel per Ziehen verschoben nach (1104, 1144): ist %s" % str(gs.weg_position(id1)))
		_pruefe(hof_w.kamera_position().distance_to(Vector2(900, 1100)) <= 0.5, "Kachel-Ziehen schwenkt die Kamera nicht")
		await _maus_drag(hof_w, Vector2(1200, 952), Vector2(1104, 1144))
		_pruefe(gs.weg_position(id2).distance_to(Vector2(1200, 952)) <= 0.01, "Kachel bleibt bei belegter Zielzelle stehen")
		gs.weg_werkzeug_setzen(true, "gerade", 0, false)
		_maus_tippen(hof_w, Vector2(624, 952))  # Zelle (3,2) unter dem Farmhaus
		_pruefe(gs.wege_liste("hof").size() == 2, "Unter Gebäuden wird keine Wegkachel gelegt")
		_maus_tippen(hof_w, Vector2(1500, 1580))
		_pruefe(gs.wege_liste("hof").size() == 2, "Außerhalb des Wegerasters wird nichts gelegt")
		gs.weg_werkzeug_setzen(true, "", -1, true)
		_maus_tippen(hof_w, Vector2(1104, 1144))
		_pruefe(gs.wege_liste("hof").size() == 1, "Wegkachel per Entfernen-Modus gelöscht (ist %d)" % gs.wege_liste("hof").size())
		_pruefe(not hof_w.wege_kacheln().has(id1), "Gelöschte Wegkachel ist nicht mehr sichtbar")
		_pruefe(sm.speichern(TEST_PFAD), "Weg-Speichern: " + str(sm.letzter_fehler))
		gs.neues_spiel()
		_pruefe(gs.wege_liste("hof").is_empty(), "Neues Spiel hat keine Wege")
		_pruefe(sm.laden(TEST_PFAD), "Weg-Laden: " + str(sm.letzter_fehler))
		var nach_laden: Array = gs.wege_liste("hof")
		_pruefe(nach_laden.size() == 1, "Wegkachel bleibt nach Speichern/Laden erhalten (ist %d)" % nach_laden.size())
		_pruefe(gs.weg_position(id2).distance_to(Vector2(1200, 952)) <= 0.01, "Weg-Position bleibt nach Laden erhalten")
		_pruefe(gs.weg_rotation(id2) == 1, "Weg-Rotation bleibt nach Laden erhalten")
		await _layout_freigeben(hof_w)
		gs.gebiet_wechseln("hof")
		gs.weg_werkzeug_setzen(false, "", -1, false)
		var hof_w2: Node2D = await _layout_laden("hof")
		if hof_w2 != null:
			_pruefe(hof_w2.wege_kacheln().has(id2), "Wegkachel erscheint nach Neuladen der Hof-Szene wieder")
			if hof_w2.wege_kacheln().has(id2):
				var ks2: Sprite2D = hof_w2.wege_kacheln()[id2] as Sprite2D
				_pruefe(ks2.position.distance_to(Vector2(1200, 952)) <= 0.5, "Wegkachel-Sprite nach Neuladen an alter Position")
				_pruefe(is_equal_approx(ks2.rotation_degrees, 90.0), "Wegkachel-Sprite nach Neuladen mit 90°")
			_maus_tippen(hof_w2, Vector2(1104, 952))
			_pruefe(gs.wege_liste("hof").size() == 1, "Ohne Wege-Modus wird beim Tippen nichts gelegt")
			await _layout_freigeben(hof_w2)
		sm.loeschen(TEST_PFAD)

	# --- 4. Tore, Dialoge, HUD-Panel, F150-Fahrt Hof → Stadt ---
	gs.neues_spiel()
	gs.weg_werkzeug_setzen(false, "", -1, false)
	var hof2: Node2D = await _layout_laden("hof", 0.03)
	if hof2 == null:
		return
	_maus_tippen(hof2, Vector2(1600, 1920))
	_pruefe(hof2.dialog_ist_offen(), "Südweg (leeres Ziel) öffnet den Hinweis-Dialog")
	_pruefe(gs.aktuelles_gebiet() == "hof", "Südweg wechselt das Gebiet nicht")
	if hof2.dialog_ist_offen():
		hof2.dialog_schliessen()
		_pruefe(not hof2.dialog_ist_offen(), "Hinweis-Dialog lässt sich schließen")
	_maus_tippen(hof2, Vector2(3030, 1030))
	_pruefe(gs.aktuelles_gebiet() == "kreuzung", "Tor Osten wechselt zur Kreuzung (ist: %s)" % gs.aktuelles_gebiet())
	gs.gebiet_wechseln("hof")
	# HUD: Wege-Panel + Gebietsnamen (8 Gebiete)
	var hud: Control = _hud_laden()
	if hud != null:
		_pruefe(str(hud.call("_gebiets_name", "westland")) == "Unbenanntes Land", "HUD-Name für Westland ist 'Unbenanntes Land' (ist '%s')" % str(hud.call("_gebiets_name", "westland")))
		_pruefe(str(hud.call("_gebiets_name", "stadt")) == "Stadt", "HUD-Name für die Stadt ist 'Stadt'")
		_pruefe(str(hud.call("_gebiets_name", "waldsee")) == "Waldsee", "HUD-Name für den Waldsee ist 'Waldsee'")
		_pruefe(str(hud.call("_gebiets_name", "sackgasse")) == "Ressourcenlager", "HUD-Name für sackgasse ist 'Ressourcenlager' (ist '%s')" % str(hud.call("_gebiets_name", "sackgasse")))
		_pruefe(str(hud.call("_gebiets_name", "nordpfad")) == "Nordpfad", "HUD-Name für den Nordpfad ist 'Nordpfad' (ist '%s')" % str(hud.call("_gebiets_name", "nordpfad")))
		_pruefe(hud.wege_knopf() != null and hud.wege_knopf().visible, "HUD zeigt im Hof den Wege-Knopf")
		_pruefe(not hud.wege_panel_offen(), "Wege-Panel ist anfangs geschlossen")
		hud.wege_knopf().pressed.emit()
		_pruefe(hud.wege_panel_offen(), "Wege-Knopf öffnet das Panel")
		_pruefe(bool(gs.weg_werkzeug.get("aktiv", false)), "HUD aktiviert den Wege-Modus")
		_pruefe(str(gs.weg_werkzeug.get("typ", "")) == "gerade", "Standard-Wegtyp ist gerade")
		var kurve_knopf: Button = hud.find_child("WegTyp_kurve", true, false) as Button
		_pruefe(kurve_knopf != null and kurve_knopf.custom_minimum_size.y >= 48.0, "Typ-Knopf Kurve existiert (Touch-Ziel ≥ 48 px)")
		if kurve_knopf != null:
			kurve_knopf.pressed.emit()
			_pruefe(str(gs.weg_werkzeug.get("typ", "")) == "kurve", "Typ-Knopf setzt Wegtyp kurve")
		var drehen_knopf: Button = hud.find_child("WegDrehen", true, false) as Button
		if drehen_knopf != null:
			drehen_knopf.pressed.emit()
			_pruefe(int(gs.weg_werkzeug.get("rotation", -1)) == 1, "Drehen-Knopf erhöht die Rotation auf 1")
			_pruefe(str(gs.weg_werkzeug.get("typ", "")) == "kurve", "Drehen lässt den Wegtyp unverändert")
		var entfernen_knopf: Button = hud.find_child("WegEntfernen", true, false) as Button
		if entfernen_knopf != null:
			entfernen_knopf.pressed.emit()
			_pruefe(bool(gs.weg_werkzeug.get("entfernen", false)), "Entfernen-Knopf schaltet den Entfernen-Modus an")
		var fertig_knopf: Button = hud.find_child("WegFertig", true, false) as Button
		if fertig_knopf != null:
			fertig_knopf.pressed.emit()
		_pruefe(not hud.wege_panel_offen(), "Fertig-Knopf schließt das Wege-Panel")
		_pruefe(not bool(gs.weg_werkzeug.get("aktiv", false)), "Fertig beendet den Wege-Modus")
		hud.wege_knopf().pressed.emit()
		_pruefe(hud.wege_panel_offen(), "Wege-Panel erneut offen")
		gs.gebiet_wechseln("stadt")
		_pruefe(not hud.wege_panel_offen() and not hud.wege_knopf().visible, "In der Stadt ist das Wege-Panel zu und der Knopf verborgen")
		_pruefe(not bool(gs.weg_werkzeug.get("aktiv", false)), "Gebietswechsel beendet den Wege-Modus")
		gs.gebiet_wechseln("hof")
		root.remove_child(hud)
		hud.free()
	# F150 Hof → Stadt
	_maus_tippen(hof2, Vector2(150, 1150))
	_pruefe(hof2.ist_fahrt_aktiv(), "Tippen auf den F150 startet die Fahrt")
	var motor: AudioStreamPlayer = hof2.motor_spieler()
	_pruefe(motor != null and motor.stream is AudioStreamWAV, "Motorsound-Stream ist erzeugt")
	if motor != null and motor.stream is AudioStreamWAV:
		_pruefe((motor.stream as AudioStreamWAV).data.size() > 4000, "Motorsound enthält PCM-Daten")
	_pruefe(gs.aktuelles_gebiet() == "hof", "Gebiet wechselt erst nach der Fahrt")
	await create_timer(0.3).timeout
	_pruefe(gs.aktuelles_gebiet() == "stadt", "Nach der Fahrt: Gebiet ist Stadt (ist: %s)" % gs.aktuelles_gebiet())
	_pruefe(str(gs.letzte_ankunft) == "stadt_von_hof", "Ankunfts-Merker stadt_von_hof gesetzt: ist '%s'" % str(gs.letzte_ankunft))
	_pruefe(not hof2.ist_fahrt_aktiv(), "Fahrt ist beendet")
	if hof2.truck_knoten() != null:
		_pruefe(hof2.truck_knoten().position.x <= 150.0 - 500.0, "F150 ist nach links aus dem Bild gefahren (x=%.0f)" % hof2.truck_knoten().position.x)
	await _layout_freigeben(hof2)

	# --- 5. Stadt (Runde 3): Ankerpunkt, Kolosseum fern, gesperrter Nordweg ---
	var stadt: Node2D = await _layout_laden("stadt", 0.03)
	if stadt != null:
		_pruefe(str(gs.letzte_ankunft) == "", "Ankunfts-Merker in der Stadt verarbeitet")
		_pruefe(stadt.gebiet_groesse().distance_to(Vector2(3200, 1800)) <= 0.01, "Stadt ist 3200×1800 (deutlich größer als ein Screen)")
		_pruefe(stadt.gebaeude_anzahl() == STADT_STANDARD.size(), "Stadt hat %d Standard-Objekte (ist %d)" % [STADT_STANDARD.size(), stadt.gebaeude_anzahl()])
		_pruefe(_standard_positionen_stimmen(stadt, STADT_STANDARD), "Stadt-Standard (Rathaus mittig, Läden, Deko) steht laut Topologie-Doku")
		_pruefe(gs.gebaeude_position("rathaus_1").distance_to(Vector2(1600, 1020)) <= 0.01, "Rathaus steht mittig bei (1600, 1020): ist %s" % str(gs.gebaeude_position("rathaus_1")))
		_pruefe(gs.gebaeude_position("ausstatter_1").distance_to(Vector2(880, 1180)) <= 0.01, "Ausrüstungsladen steht bei (880, 1180): ist %s" % str(gs.gebaeude_position("ausstatter_1")))
		_pruefe(gs.gebaeude_position("eierladen_1").distance_to(Vector2(2330, 1180)) <= 0.01, "Eierladen steht bei (2330, 1180): ist %s" % str(gs.gebaeude_position("eierladen_1")))
		_pruefe(stadt.gebaeude_knoten("rathaus_1") != null and stadt.gebaeude_knoten("rathaus_1").texture != null, "Rathaus-Grafik geladen")
		var eier_knoten: Sprite2D = stadt.gebaeude_knoten("eierladen_1")
		_pruefe(eier_knoten != null and eier_knoten.texture != null and eier_knoten.texture.get_size().distance_to(Vector2(300, 340)) <= 0.01, "Eierladen nutzt die Eiform-PNG (300×340)")
		# Kolosseum im Hintergrund klein sichtbar
		var fern: Sprite2D = null
		for s: Sprite2D in stadt.statische_deko_knoten():
			if s.name == "Deko_kolosseum_fern":
				fern = s
		_pruefe(fern != null, "Kolosseum ist im Hintergrund der Stadt sichtbar (Deko_kolosseum_fern)")
		if fern != null:
			_pruefe(fern.position.distance_to(Vector2(1740, 330)) <= 0.01, "Kolosseum-Fernblick steht bei (1740, 330): ist %s" % str(fern.position))
			_pruefe(fern.texture != null and fern.texture.get_size().distance_to(Vector2(320, 190)) <= 0.01, "Kolosseum-Fernblick nutzt PNG 320×190")
			_pruefe(str(fern.get_meta("grafik_pfad", "")).ends_with("deko/kolosseum_fern.png"), "Kolosseum-Fernblick nutzt kolosseum_fern.png")
		# F150 an der Oststraße
		_pruefe(stadt.truck_knoten() != null, "F150 steht in der Stadt")
		if stadt.truck_knoten() != null:
			_pruefe(stadt.truck_knoten().position.distance_to(Vector2(2960, 1540)) <= 0.01, "F150 in der Stadt geparkt bei (2960, 1540): ist %s" % str(stadt.truck_knoten().position))
			_pruefe(stadt.truck_knoten().scale.x > 0.0, "F150 in der Stadt blickt nach Osten")
		_pruefe(stadt.tor_knoten("hof") == stadt.truck_knoten(), "Rückfahrt-Knopf (Hof) ist der F150")
		_pruefe(stadt.tor_knoten("kolosseum") != null, "Nordweg-Tor zum Kolosseum existiert")
		_pruefe(stadt.tor_knoten("waldsee") != null, "Südwest-Tor zum Waldsee existiert")
		_pruefe(stadt.tor_knoten("westland") != null, "Westtor zum Unbenannten Land existiert")
		_pruefe(stadt.tor_knoten("") == null, "Stadt hat kein Tor mit leerem Ziel mehr")
		# Rathaus: Dialog, nicht verschiebbar
		_maus_tippen(stadt, Vector2(1600, 900))
		_pruefe(stadt.dialog_ist_offen() and stadt.dialog_titel() == "Rathaus", "Tippen auf das Rathaus öffnet den Rathaus-Dialog (Titel: '%s')" % stadt.dialog_titel())
		if stadt.dialog_ist_offen():
			stadt.dialog_schliessen()
		var rathaus_pos: Vector2 = gs.gebaeude_position("rathaus_1")
		await _maus_drag(stadt, Vector2(1600, 900), Vector2(1700, 970))
		_pruefe(gs.gebaeude_position("rathaus_1").distance_to(rathaus_pos) <= 0.01, "Rathaus lässt sich nicht verschieben")
		# Nordweg gesperrt: gekreuzte Wachen blockieren
		_pruefe(not gs.fortschritt_erfuellt("waldsee_besucht"), "Frischer Spielstand: Waldsee noch nicht besucht")
		_pruefe(stadt.tor_gesperrt("kolosseum"), "Nordtor zum Kolosseum ist am Anfang gesperrt")
		_pruefe(not stadt.tor_gesperrt("waldsee") and not stadt.tor_gesperrt("westland") and not stadt.tor_gesperrt("hof"), "Westland, Waldsee und Hof sind offen")
		var wachen_gesperrt: Sprite2D = stadt.wachen_gekreuzt_knoten()
		_pruefe(wachen_gesperrt != null, "Wachen mit gekreuzten Speeren stehen am Nordweg")
		if wachen_gesperrt != null:
			_pruefe(wachen_gesperrt.position.distance_to(Vector2(1435, 430)) <= 0.01, "Gekreuzte Wachen stehen bei (1435, 430): ist %s" % str(wachen_gesperrt.position))
			_pruefe(wachen_gesperrt.texture != null and wachen_gesperrt.texture.get_size().distance_to(Vector2(240, 190)) <= 0.01, "Wachen-PNG 240×190 geladen")
			_pruefe(str(wachen_gesperrt.get_meta("grafik_pfad", "")).ends_with("deko/wachen_gekreuzt.png"), "Gekreuzte Wachen nutzen wachen_gekreuzt.png")
		_pruefe(stadt.wachen_knoten().size() == 1, "Gesperrt: genau die gekreuzten Wachen sind da (ist %d)" % stadt.wachen_knoten().size())
		_maus_tippen(stadt, Vector2(1435, 380))
		_pruefe(stadt.dialog_ist_offen(), "Tippen auf die Wachen öffnet den Hinweis")
		_pruefe(stadt.dialog_titel() == "Wachen am Nordweg", "Hinweis-Titel ist 'Wachen am Nordweg' (ist '%s')" % stadt.dialog_titel())
		_pruefe(stadt.dialog_text() == HINWEIS_GESPERRT_SOLL, "Hinweis ist der kurze Satz aus den Daten (ist '%s')" % stadt.dialog_text())
		_pruefe(gs.aktuelles_gebiet() == "stadt", "Wachen-Tipp wechselt das Gebiet nicht")
		if stadt.dialog_ist_offen():
			stadt.dialog_schliessen()
		_maus_tippen(stadt, Vector2(1460, 60))
		_pruefe(stadt.dialog_ist_offen() and stadt.dialog_text() == HINWEIS_GESPERRT_SOLL, "Gesperrtes Nordtor zeigt denselben kurzen Hinweis")
		_pruefe(gs.aktuelles_gebiet() == "stadt", "Gesperrtes Nordtor wechselt nicht zum Kolosseum")
		if stadt.dialog_ist_offen():
			stadt.dialog_schliessen()
		# Westtor: offen ins Unbenannte Land
		_maus_tippen(stadt, Vector2(70, 910))
		_pruefe(gs.aktuelles_gebiet() == "westland", "Westtor führt ins Unbenannte Land (ist: %s)" % gs.aktuelles_gebiet())
		await _layout_freigeben(stadt)

	# --- 5b. Westland (begehbarer Platzhalter) ---
	var westland: Node2D = await _layout_laden("westland")
	if westland != null:
		_pruefe(westland.gebiet_groesse().distance_to(Vector2(1920, 1080)) <= 0.01, "Westland ist 1920×1080")
		_pruefe(westland.gebaeude_anzahl() == WESTLAND_STANDARD.size(), "Westland hat %d Standard-Deko-Objekte (ist %d)" % [WESTLAND_STANDARD.size(), westland.gebaeude_anzahl()])
		_pruefe(_standard_positionen_stimmen(westland, WESTLAND_STANDARD), "Westland-Deko steht laut Topologie-Doku")
		_pruefe(westland.truck_knoten() == null, "Westland hat keinen F150")
		_pruefe(westland.aktionen().is_empty(), "Westland hat keine Aktionen (nur Platzhalter)")
		_pruefe(westland.tor_knoten("stadt") != null, "Westland hat das Tor zurück zur Stadt")
		_pruefe(westland.tor_knoten("stadt").position.distance_to(Vector2(1840, 960)) <= 0.01, "Westland-Tor steht bei (1840, 960)")
		_maus_tippen(westland, Vector2(1840, 910))
		_pruefe(gs.aktuelles_gebiet() == "stadt", "Westland → Stadt klappt (ist: %s)" % gs.aktuelles_gebiet())
		await _layout_freigeben(westland)

	# --- 5c. Waldsee: Besuch entsperrt das Nordtor; kein Brunnen ---
	gs.gebiet_wechseln("waldsee")
	_pruefe(gs.fortschritt_erfuellt("waldsee_besucht"), "Besuch des Waldsees setzt waldsee_besucht")
	var waldsee: Node2D = await _layout_laden("waldsee")
	if waldsee != null:
		_pruefe(waldsee.gebiet_groesse().distance_to(Vector2(2400, 1400)) <= 0.01, "Waldsee ist 2400×1400")
		_pruefe(waldsee.gebaeude_anzahl() == WALDSEE_STANDARD.size(), "Waldsee hat %d Standard-Bäume/-Büsche (ist %d)" % [WALDSEE_STANDARD.size(), waldsee.gebaeude_anzahl()])
		_pruefe(_standard_positionen_stimmen(waldsee, WALDSEE_STANDARD), "Waldsee-Wald steht laut Topologie-Doku")
		_pruefe(_zaehle_typ(waldsee, "tanne") == 13, "Waldsee hat 13 Tannen (ist %d)" % _zaehle_typ(waldsee, "tanne"))
		_pruefe(_zaehle_typ(waldsee, "brunnen") == 0, "Waldsee hat kein Brunnen-Gebäude")
		_pruefe(not _enthaelt_grafik(waldsee, "brunnen"), "Waldsee enthält kein Sprite mit brunnen.png")
		_pruefe(not _enthaelt_knotennamen(waldsee, "brunnen"), "Waldsee enthält keinen Knoten namens Brunnen")
		_pruefe(waldsee.aktionen().size() == 1, "Waldsee hat genau eine Aktion (Angelplatz, ist %d)" % waldsee.aktionen().size())
		if waldsee.aktionen().size() == 1:
			var akt: Dictionary = waldsee.aktionen()[0]
			_pruefe(str(akt.get("titel", "")) == "Angelplatz", "Waldsee-Aktion heißt Angelplatz (ist '%s')" % str(akt.get("titel", "")))
			_pruefe(not str(akt.get("text", "")).to_lower().contains("brunnen"), "Angelplatz-Text erwähnt keinen Brunnen")
			_pruefe(str(akt.get("text", "")).contains("Angelplatz am See"), "Angelplatz-Text beschreibt den See")
			var akt_knoten: Sprite2D = akt.get("knoten") as Sprite2D
			_pruefe(akt_knoten != null and akt_knoten.position.distance_to(Vector2(1120, 520)) <= 0.01, "Angelplatz steht bei (1120, 520): ist %s" % str(akt_knoten.position if akt_knoten != null else Vector2.ZERO))
			_pruefe(akt_knoten != null and akt_knoten.texture != null and akt_knoten.texture.get_size().distance_to(Vector2(140, 80)) <= 0.01, "Angelplatz nutzt PNG 140×80")
		_maus_tippen(waldsee, Vector2(1120, 480))
		_pruefe(waldsee.dialog_ist_offen() and waldsee.dialog_titel() == "Angelplatz", "Tippen auf den Angelplatz öffnet den Dialog 'Angelplatz'")
		if waldsee.dialog_ist_offen():
			waldsee.dialog_schliessen()
		_maus_tippen(waldsee, Vector2(2220, 40))
		_pruefe(gs.aktuelles_gebiet() == "stadt", "Waldsee → Stadt klappt (ist: %s)" % gs.aktuelles_gebiet())
		await _layout_freigeben(waldsee)

	# --- 5d. Stadt nach Waldsee-Besuch: Wachen treten zur Seite, Nordtor offen ---
	gs.gebiet_wechseln("stadt")
	var stadt_frei: Node2D = await _layout_laden("stadt")
	if stadt_frei != null:
		_pruefe(not stadt_frei.tor_gesperrt("kolosseum"), "Nordtor ist nach dem Waldsee-Besuch offen")
		_pruefe(stadt_frei.wachen_gekreuzt_knoten() == null, "Gekreuzte Wachen sind verschwunden")
		_pruefe(stadt_frei.wachen_knoten().size() == 2, "Zwei Speer-Wachen stehen seitlich des Weges (ist %d)" % stadt_frei.wachen_knoten().size())
		if stadt_frei.wachen_knoten().size() == 2:
			var w1: Sprite2D = stadt_frei.wachen_knoten()[0]
			var w2: Sprite2D = stadt_frei.wachen_knoten()[1]
			_pruefe(w1.position.distance_to(Vector2(1265, 430)) <= 0.01, "Freie Wache 1 bei (1265, 430): ist %s" % str(w1.position))
			_pruefe(w2.position.distance_to(Vector2(1555, 430)) <= 0.01, "Freie Wache 2 bei (1555, 430): ist %s" % str(w2.position))
			_pruefe(w1.texture != null and w1.texture.get_size().distance_to(Vector2(110, 180)) <= 0.01, "Freie Wachen nutzen speerwache.png (110×180)")
		_maus_tippen(stadt_frei, Vector2(1265, 380))
		_pruefe(stadt_frei.dialog_ist_offen() and stadt_frei.dialog_titel() == "Speer-Wachen", "Tippen auf eine freie Wache gibt einen kurzen Gruß")
		if stadt_frei.dialog_ist_offen():
			stadt_frei.dialog_schliessen()
		_maus_tippen(stadt_frei, Vector2(1460, 60))
		_pruefe(gs.aktuelles_gebiet() == "kolosseum", "Freies Nordtor führt zum Kolosseum (ist: %s)" % gs.aktuelles_gebiet())
		await _layout_freigeben(stadt_frei)

	# --- 5e. Kolosseum ---
	gs.gebiet_wechseln("kolosseum")
	var kolosseum: Node2D = await _layout_laden("kolosseum")
	if kolosseum != null:
		_pruefe(kolosseum.gebaeude_anzahl() == 1, "Kolosseum hat die Arena (ist %d)" % kolosseum.gebaeude_anzahl())
		_pruefe(gs.gebaeude_position("kolosseum_1").distance_to(Vector2(800, 560)) <= 0.01, "Arena bei (800, 560)")
		_pruefe(kolosseum.statische_deko_knoten().size() == 2, "Zwei Speer-Wachen stehen am Kolosseum (ist %d)" % kolosseum.statische_deko_knoten().size())
		if kolosseum.statische_deko_knoten().size() == 2:
			_pruefe(kolosseum.statische_deko_knoten()[0].position.distance_to(Vector2(660, 760)) <= 0.01, "Speer-Wache 1 bei (660, 760)")
			_pruefe(kolosseum.statische_deko_knoten()[1].position.distance_to(Vector2(940, 760)) <= 0.01, "Speer-Wache 2 bei (940, 760)")
			_pruefe(kolosseum.statische_deko_knoten()[0].texture != null, "Speer-Wachen-Grafik geladen")
		_maus_tippen(kolosseum, Vector2(800, 450))
		_pruefe(kolosseum.dialog_ist_offen(), "Tippen auf die Arena öffnet Dialog")
		if kolosseum.dialog_ist_offen():
			kolosseum.dialog_schliessen()
		_maus_tippen(kolosseum, Vector2(800, 920))
		_pruefe(gs.aktuelles_gebiet() == "stadt", "Kolosseum → Stadt klappt (ist: %s)" % gs.aktuelles_gebiet())
		await _layout_freigeben(kolosseum)

	# --- 5f. F150 Rückfahrt Stadt → Hof (Oststraße, nach rechts) ---
	gs.gebiet_wechseln("stadt")
	var stadt_ret: Node2D = await _layout_laden("stadt", 0.03)
	if stadt_ret != null:
		_maus_tippen(stadt_ret, Vector2(2960, 1480))
		_pruefe(stadt_ret.ist_fahrt_aktiv(), "Tippen auf den F150 (Stadt) startet die Rückfahrt nach rechts")
		await create_timer(0.3).timeout
		_pruefe(gs.aktuelles_gebiet() == "hof", "Nach der Rückfahrt: Gebiet ist Hof (ist: %s)" % gs.aktuelles_gebiet())
		_pruefe(str(gs.letzte_ankunft) == "hof_von_stadt", "Ankunfts-Merker hof_von_stadt gesetzt: ist '%s'" % str(gs.letzte_ankunft))
		if stadt_ret.truck_knoten() != null:
			_pruefe(stadt_ret.truck_knoten().position.x >= 2960.0 + 500.0, "F150 ist nach rechts aus dem Bild gefahren (x=%.0f)" % stadt_ret.truck_knoten().position.x)
		await _layout_freigeben(stadt_ret)

	# --- 6. Ankunft in Hof: F150 fährt von links ein ---
	var hof3: Node2D = await _layout_laden("hof", 0.03, false)
	if hof3 != null:
		_pruefe(hof3.ist_fahrt_aktiv(), "Einfahrt in den Hof startet automatisch")
		if hof3.truck_knoten() != null:
			_pruefe(absf(hof3.truck_knoten().position.x - (150.0 - 470.0)) <= 1.0, "F150 startet links außerhalb (x=%.0f)" % hof3.truck_knoten().position.x)
		_pruefe(hof3.motor_spieler() != null and hof3.motor_spieler().stream is AudioStreamWAV, "Einfahrt hat Motorsound")
		await create_timer(0.3).timeout
		_pruefe(not hof3.ist_fahrt_aktiv(), "Einfahrt ist beendet")
		_pruefe(str(gs.letzte_ankunft) == "", "Ankunfts-Merker nach Einfahrt geleert")
		if hof3.truck_knoten() != null:
			_pruefe(hof3.truck_knoten().position.distance_to(Vector2(150, 1200)) <= 0.5, "F150 steht nach Einfahrt bei (150, 1200): ist %s" % str(hof3.truck_knoten().position))
		await _layout_freigeben(hof3)

	# --- 7. Weitere Gebiete (Runde 4): Kreuzung, Nordpfad, Ressourcenlager, Waldlichtung ---
	gs.neues_spiel()
	gs.gebiet_wechseln("kreuzung")
	var kreuzung: Node2D = await _layout_laden("kreuzung")
	if kreuzung != null:
		_pruefe(kreuzung.truck_knoten() == null, "Kreuzung hat keinen F150")
		_pruefe(kreuzung.tor_knoten("hof") != null and kreuzung.tor_knoten("waldlichtung") != null, "Kreuzung hat Tore zu Hof und Waldlichtung")
		_pruefe(kreuzung.tor_knoten("sackgasse") != null and kreuzung.tor_knoten("sackgasse").position.distance_to(Vector2(900, 1010)) <= 0.01, "Kreuzung: Tor Süden (Ressourcenlager) bei (900, 1010)")
		_pruefe(kreuzung.tor_knoten("nordpfad") != null and kreuzung.tor_knoten("nordpfad").position.distance_to(Vector2(900, 70)) <= 0.01, "Kreuzung: Tor Norden (Nordpfad) bei (900, 70)")
		_pruefe(kreuzung.tor_knoten("") == null, "Kreuzung hat kein Tor mit leerem Ziel mehr")
		_pruefe(not kreuzung.tor_gesperrt("nordpfad") and not kreuzung.tor_gesperrt("sackgasse") and not kreuzung.tor_gesperrt("hof") and not kreuzung.tor_gesperrt("waldlichtung"), "Alle vier Kreuzungs-Tore sind offen")
		_pruefe(kreuzung.panel_ist_offen() == false and not kreuzung.run_laeuft(), "Kreuzung: keine Panels offen, kein Run aktiv")
		var bruecke: Sprite2D = null
		for s: Sprite2D in kreuzung.statische_deko_knoten():
			if str(s.get_meta("grafik_pfad", "")).ends_with("deko/bruecke.png"):
				bruecke = s
		_pruefe(bruecke != null, "Brücke (deko/bruecke.png) steht auf der Kreuzung")
		if bruecke != null:
			_pruefe(bruecke.position.distance_to(Vector2(1190, 700)) <= 0.01, "Brücke bei (1190, 700): ist %s" % str(bruecke.position))
			_pruefe(bruecke.texture != null and bruecke.texture.get_size().distance_to(Vector2(260, 200)) <= 0.01, "Brücken-PNG 260×200 geladen")
		_pruefe(kreuzung.statische_deko_knoten().size() == 16, "Kreuzung hat 16 Deko-Objekte (Brücke, 9 Tannen, 2 Bäume, 4 Büsche; ist %d)" % kreuzung.statische_deko_knoten().size())
		_maus_tippen(kreuzung, Vector2(1190, 620))
		_pruefe(not kreuzung.dialog_ist_offen() and gs.aktuelles_gebiet() == "kreuzung", "Brücke ist reine Deko (kein Dialog, kein Wechsel)")
		_maus_tippen(kreuzung, Vector2(900, 30))
		_pruefe(gs.aktuelles_gebiet() == "nordpfad", "Kreuzung → Nordpfad klappt (ist: %s)" % gs.aktuelles_gebiet())
		await _layout_freigeben(kreuzung)
	var nordpfad: Node2D = await _layout_laden("nordpfad")
	if nordpfad != null:
		_pruefe(nordpfad.gebiet_groesse().distance_to(Vector2(1920, 1080)) <= 0.01, "Nordpfad ist 1920×1080")
		_pruefe(nordpfad.gebaeude_anzahl() == 0, "Nordpfad hat keine Standard-Gebäude (nur Deko; ist %d)" % nordpfad.gebaeude_anzahl())
		_pruefe(nordpfad.statische_deko_knoten().size() == 13, "Nordpfad hat 13 Deko-Objekte (ist %d)" % nordpfad.statische_deko_knoten().size())
		_pruefe(nordpfad.aktionen().size() == 1, "Nordpfad hat genau eine Aktion (Platzhalter-Schild; ist %d)" % nordpfad.aktionen().size())
		if nordpfad.aktionen().size() == 1:
			var akt: Dictionary = nordpfad.aktionen()[0]
			_pruefe(str(akt.get("titel", "")) == "Nordpfad", "Nordpfad-Schild heißt 'Nordpfad' (ist '%s')" % str(akt.get("titel", "")))
			_pruefe(str(akt.get("text", "")) == NORDPFAD_TEXT_SOLL, "Nordpfad-Schild nutzt den Platzhalter-Text")
			var schild: Sprite2D = akt.get("knoten") as Sprite2D
			_pruefe(schild != null and schild.position.distance_to(Vector2(520, 430)) <= 0.01, "Nordpfad-Schild steht bei (520, 430)")
		_maus_tippen(nordpfad, Vector2(520, 370))
		_pruefe(nordpfad.dialog_ist_offen() and nordpfad.dialog_text() == NORDPFAD_TEXT_SOLL, "Nordpfad-Schild zeigt den Platzhalter-Dialog (ist '%s')" % nordpfad.dialog_text())
		if nordpfad.dialog_ist_offen():
			nordpfad.dialog_schliessen()
		_maus_tippen(nordpfad, Vector2(900, 960))
		_pruefe(gs.aktuelles_gebiet() == "kreuzung", "Nordpfad → Kreuzung klappt (ist: %s)" % gs.aktuelles_gebiet())
		await _layout_freigeben(nordpfad)
	gs.gebiet_wechseln("sackgasse")
	var sackgasse: Node2D = await _layout_laden("sackgasse")
	if sackgasse != null:
		_pruefe(sackgasse.gebaeude_anzahl() == 3, "Ressourcenlager hat 3 Sammel-Spots (ist %d)" % sackgasse.gebaeude_anzahl())
		_pruefe(_standard_positionen_stimmen(sackgasse, SACKGASSE_SPOTS), "Sammel-Spots stehen laut Topologie (Holzfällerlager links, Erzmine oben, Steinbruch unten rechts)")
		_pruefe(gs.gebaeude_position("holzfaellerlager_1").distance_to(Vector2(420, 560)) <= 0.01, "Holzfällerlager bei (420, 560)")
		_pruefe(gs.gebaeude_position("erzmine_1").distance_to(Vector2(1120, 270)) <= 0.01, "Erzmine bei (1120, 270)")
		_pruefe(gs.gebaeude_position("steinbruch_1").distance_to(Vector2(1560, 880)) <= 0.01, "Steinbruch bei (1560, 880)")
		_pruefe(sackgasse.statische_deko_knoten().size() == 9, "Ressourcenlager hat 9 Deko-Objekte (ist %d)" % sackgasse.statische_deko_knoten().size())
		_pruefe(sackgasse.tor_knoten("kreuzung") != null and sackgasse.tor_knoten("kreuzung").position.distance_to(Vector2(1790, 70)) <= 0.01, "Ausgang Kreuzung bei (1790, 70)")
		for spot: String in ["holzfaellerlager", "erzmine", "steinbruch"]:
			var lab: Variant = sackgasse.spot_labels().get(spot)
			_pruefe(lab is Label and (lab as Label).text == "0/2 Tiere", "Spot-Label %s zeigt '0/2 Tiere' (ist '%s')" % [spot, (lab as Label).text if lab is Label else "keins"])
		_maus_tippen(sackgasse, Vector2(420, 450))
		_pruefe(sackgasse.sammel_panel() != null and bool(sackgasse.sammel_panel().call("ist_offen")), "Tippen auf das Holzfällerlager öffnet das Sammel-Panel")
		sackgasse.sammel_panel().call("schliessen")
		_maus_tippen(sackgasse, Vector2(1790, 45))
		_pruefe(gs.aktuelles_gebiet() == "kreuzung", "Ressourcenlager → Kreuzung klappt (ist: %s)" % gs.aktuelles_gebiet())
		await _layout_freigeben(sackgasse)
	gs.gebiet_wechseln("waldlichtung")
	var waldlichtung: Node2D = await _layout_laden("waldlichtung")
	if waldlichtung != null:
		_pruefe(waldlichtung.gebaeude_anzahl() == 3, "Waldlichtung hat Lagerfeuer + 2 Schilder (ist %d)" % waldlichtung.gebaeude_anzahl())
		_pruefe(_standard_positionen_stimmen(waldlichtung, WALDLICHTUNG_STANDARD), "Lagerfeuer (800,560), Guide-Schild (560,640), Run-Schild (1040,640) stehen laut Topologie")
		_pruefe(gs.gebaeude_position("lagerfeuer_1").distance_to(Vector2(800, 560)) <= 0.01, "Lagerfeuer bei (800, 560)")
		_pruefe(gs.gebaeude_position("schild_guide_1").distance_to(Vector2(560, 640)) <= 0.01, "Guide-Schild bei (560, 640)")
		_pruefe(gs.gebaeude_position("schild_run_1").distance_to(Vector2(1040, 640)) <= 0.01, "Run-Schild bei (1040, 640)")
		_pruefe(_zaehle_typ(waldlichtung, "runstein") == 0 and not _enthaelt_grafik(waldlichtung, "runstein"), "Runstein wird in der Waldlichtung nicht mehr platziert")
		_pruefe(waldlichtung.statische_deko_knoten().size() == 8, "Waldlichtung hat 8 Deko-Objekte (ist %d)" % waldlichtung.statische_deko_knoten().size())
		await _layout_freigeben(waldlichtung)

	# --- 8. Runde 4: Guide-Panel, Run-Setup, 4:00-Run, Run-Sperre, Sammel-Panel ---
	gs.neues_spiel()
	for start_tier: String in ["katze", "ziege", "ente"]:
		gs.tier_hinzufuegen(start_tier)
	gs.gebiet_wechseln("waldlichtung")
	var wl2: Node2D = await _layout_laden("waldlichtung")
	if wl2 != null:
		var gp: Node = wl2.guide_panel()
		var rs: Node = wl2.run_setup_panel()
		var rp: Node = wl2.run_panel()
		_pruefe(gp != null and rs != null and rp != null, "Guide-, Run-Setup- und Run-Panel sind angelegt")
		# Guide-Schild
		_maus_tippen(wl2, Vector2(560, 540))
		_pruefe(gp != null and bool(gp.call("ist_offen")), "Tippen auf das Guide-Schild öffnet das Guide-Panel")
		_pruefe(wl2.panel_ist_offen(), "Layout meldet offenes Panel (modal)")
		if gp != null:
			var zeilen: Array = gp.call("text_zeilen")
			_pruefe(zeilen.size() >= 2 and zeilen.size() <= 5, "Guide: max. 4 Mechanik-Zeilen + 1 Fortschrittszeile (ist %d)" % zeilen.size())
			_pruefe(str(zeilen[zeilen.size() - 1]).contains("Gebiete 2/9"), "Guide-Fortschritt zeigt 'Gebiete 2/9' (Hof + Waldlichtung; ist '%s')" % str(zeilen[zeilen.size() - 1]))
			_pruefe(str(zeilen[zeilen.size() - 1]).contains("Runs 0"), "Guide-Fortschritt zeigt 'Runs 0'")
			_maus_tippen(wl2, Vector2(800, 480))
			_pruefe(bool(gp.call("ist_offen")) and not wl2.dialog_ist_offen(), "Offenes Panel blockiert Taps auf die Welt")
			gp.call("schliessen")
			_pruefe(not bool(gp.call("ist_offen")) and not wl2.panel_ist_offen(), "Guide-Panel lässt sich schließen")
		# Lagerfeuer
		_maus_tippen(wl2, Vector2(800, 480))
		_pruefe(wl2.dialog_ist_offen() and wl2.dialog_text() == LAGERFEUER_TEXT_SOLL, "Lagerfeuer zeigt den kurzen Hinweis (ist '%s')" % wl2.dialog_text())
		if wl2.dialog_ist_offen():
			wl2.dialog_schliessen()
		# Run-Schild → Setup
		_maus_tippen(wl2, Vector2(1040, 540))
		_pruefe(rs != null and bool(rs.call("ist_offen")), "Tippen auf das Run-Schild öffnet das Run-Setup")
		if rs != null and rp != null:
			_pruefe((rs.call("gewaehlte_tiere") as Array).size() == 3, "Run-Setup wählt das Starttrio vor (ist %d)" % (rs.call("gewaehlte_tiere") as Array).size())
			_pruefe(str(rs.call("gewaehltes_gebiet")) == "waldlichtung", "Run-Gebiet ist standardmäßig Waldlichtung (ist '%s')" % str(rs.call("gewaehltes_gebiet")))
			_pruefe(bool(rs.call("gebiet_waehlen", "kreuzung")) and str(rs.call("gewaehltes_gebiet")) == "kreuzung", "Gebietswahl wechselt zur Kreuzung")
			_pruefe(not bool(rs.call("gebiet_waehlen", "hof")), "Gebiet außerhalb der Run-Liste wird abgelehnt")
			_pruefe(bool(rs.call("gebiet_waehlen", "waldlichtung")), "Gebietswahl zurück zur Waldlichtung")
			# Weitere Tiere für die 5er-Grenze aus data/tiere.json holen und anlegen.
			var weitere: Array[String] = []
			for eintrag: Variant in Datenlader.liste("tiere", "tiere"):
				if typeof(eintrag) != TYPE_DICTIONARY:
					continue
				var tier_id: String = str((eintrag as Dictionary).get("id", ""))
				if tier_id == "" or gs.tier_besitzen(tier_id) or weitere.has(tier_id):
					continue
				weitere.append(tier_id)
				if weitere.size() >= 3:
					break
			_pruefe(weitere.size() >= 3, "data/tiere.json liefert genug weitere Tierarten für die 5er-Grenze")
			for tier_id: String in weitere:
				gs.tier_hinzufuegen(tier_id)
			if weitere.size() >= 3:
				_pruefe(bool(rs.call("tiere_umschalten", weitere[0])), "4. Tier ist wählbar")
				_pruefe(bool(rs.call("tiere_umschalten", weitere[1])), "5. Tier ist wählbar")
				_pruefe(not bool(rs.call("tiere_umschalten", weitere[2])), "6. Tier wird abgelehnt (max. 5)")
				_pruefe((rs.call("gewaehlte_tiere") as Array).size() == 5, "Run-Auswahl bleibt bei 5 Tieren (ist %d)" % (rs.call("gewaehlte_tiere") as Array).size())
			# Run starten
			_pruefe(bool(rs.call("run_starten")), "Run startet aus dem Setup")
			_pruefe(bool(rp.call("ist_offen")) and not bool(rs.call("ist_offen")), "Run-Panel offen, Setup geschlossen")
			_pruefe(str(rp.call("timer_text")) == "4:00", "Run-Timer startet bei 4:00 (ist '%s')" % str(rp.call("timer_text")))
			_pruefe(int(rp.call("runde")) == 1, "Run startet in Runde 1 (ist %d)" % int(rp.call("runde")))
			_pruefe(not bool(rp.call("ist_beendet")), "Run läuft nach dem Start")
			_pruefe(str(rp.call("ergebnis_text")) == "", "Vor dem Ende gibt es keinen Ergebnistext")
			_pruefe(wl2.run_laeuft(), "Layout erkennt laufenden Run")
			# Kein Gebietswechsel mitten im Run: Tor zeigt Hinweis.
			var ausgang_kreuzung: Dictionary = _ausgang_finden(wl2.ausgaenge(), "kreuzung")
			wl2._tor_getippt(ausgang_kreuzung)
			_pruefe(gs.aktuelles_gebiet() == "waldlichtung", "Während des Runs wechselt kein Tor das Gebiet")
			_pruefe(wl2.dialog_ist_offen() and wl2.dialog_titel() == "Run läuft", "Tor während des Runs zeigt den Hinweis 'Run läuft' (ist '%s')" % wl2.dialog_titel())
			if wl2.dialog_ist_offen():
				wl2.dialog_schliessen()
			# Run in 1-s-Schritten bis zum Ende durchrechnen (4:00 = 240 s).
			var schritte: int = 0
			while not bool(rp.call("ist_beendet")) and schritte < 300:
				rp.call("fortschritt", 1.0)
				schritte += 1
			_pruefe(bool(rp.call("ist_beendet")), "Run endet innerhalb von 300 s (Schritte: %d)" % schritte)
			_pruefe(schritte <= 240, "Run endet spätestens nach 4 Minuten (ist %d s)" % schritte)
			_pruefe(str(rp.call("ergebnis_text")).length() > 0, "Ergebnistext erscheint nach dem Run")
			var runs_stand: Dictionary = gs.runs_daten()
			_pruefe(int(runs_stand.get("gesamt", 0)) == 1, "Beendeter Run wird in GameState.runs eingetragen (ist %d)" % int(runs_stand.get("gesamt", 0)))
			_pruefe(int(runs_stand.get("beste_punkte", 0)) > 0, "Run liefert Punkte (beste: %d)" % int(runs_stand.get("beste_punkte", 0)))
			rp.call("schliessen")
			_pruefe(not bool(rp.call("ist_offen")) and not wl2.panel_ist_offen() and not wl2.run_laeuft(), "Run-Panel schließt nach dem Ende")
		await _layout_freigeben(wl2)

	# --- 8b. Sammel-Panel im Ressourcenlager ---
	gs.neues_spiel()
	for start_tier: String in ["katze", "ziege", "ente"]:
		gs.tier_hinzufuegen(start_tier)
	gs.gebiet_wechseln("sackgasse")
	var sl: Node2D = await _layout_laden("sackgasse")
	if sl != null:
		var sp: Node = sl.sammel_panel()
		_pruefe(sp != null and not bool(sp.call("ist_offen")), "Sammel-Panel vorhanden und zu")
		if sp != null:
			_maus_tippen(sl, Vector2(420, 450))
			_pruefe(bool(sp.call("ist_offen")), "Tippen auf das Holzfällerlager öffnet das Sammel-Panel")
			_pruefe(str(sp.call("spot_id")) == "holzfaellerlager", "Sammel-Panel kennt den Spot 'holzfaellerlager' (ist '%s')" % str(sp.call("spot_id")))
			_pruefe(str(sp.call("ertrag_text")).contains("0 Tiere") and str(sp.call("ertrag_text")).contains("/min Holz"), "Ertragszeile bei 0 Tieren: '%s'" % str(sp.call("ertrag_text")))
			_pruefe(bool(sp.call("tier_umschalten", "katze")), "Katze sammelt am Holzfällerlager")
			_pruefe(bool(sp.call("tier_umschalten", "ziege")), "Ziege sammelt am Holzfällerlager")
			_pruefe(not bool(sp.call("tier_umschalten", "ente")), "Drittes Tier am selben Spot wird abgelehnt")
			_pruefe((gs.sammelplatz_tiere("holzfaellerlager") as Array).size() == 2, "Max. 2 Tiere je Spot")
			_pruefe(str(sp.call("ertrag_text")) == "2 Tiere · +4,0/min Holz", "Ertrag Holzfällerlager: '%s' (soll '2 Tiere · +4,0/min Holz')" % str(sp.call("ertrag_text")))
			var label: Variant = sl.spot_labels().get("holzfaellerlager")
			_pruefe(label is Label and (label as Label).text == "2/2 Tiere", "In-World-Zeile Holzfällerlager zeigt '2/2 Tiere' (ist '%s')" % ((label as Label).text if label is Label else "keins"))
			sp.call("schliessen")
			_pruefe(not bool(sp.call("ist_offen")) and str(sp.call("spot_id")) == "", "Sammel-Panel schließt")
			# Tier wechselt den Spot: Erzmine
			_maus_tippen(sl, Vector2(1120, 150))
			_pruefe(bool(sp.call("ist_offen")) and str(sp.call("spot_id")) == "erzmine", "Erzmine öffnet das Sammel-Panel")
			_pruefe(bool(sp.call("tier_umschalten", "katze")), "Katze wechselt zur Erzmine")
			_pruefe(not (gs.sammelplatz_tiere("holzfaellerlager") as Array).has("katze"), "Katze sammelt nur an einem Ort (Holzfällerlager entfernt)")
			_pruefe(bool(sp.call("tier_umschalten", "ziege")), "Ziege wechselt zur Erzmine")
			_pruefe(not bool(sp.call("tier_umschalten", "ente")), "Drittes Tier an der Erzmine abgelehnt")
			_pruefe(str(sp.call("ertrag_text")) == "2 Tiere · +3,0/min Erz", "Ertrag Erzmine: '%s' (soll '2 Tiere · +3,0/min Erz')" % str(sp.call("ertrag_text")))
			sp.call("schliessen")
			var label_h: Variant = sl.spot_labels().get("holzfaellerlager")
			_pruefe(label_h is Label and (label_h as Label).text == "0/2 Tiere", "Label Holzfällerlager aktualisiert auf '0/2 Tiere' (ist '%s')" % ((label_h as Label).text if label_h is Label else "keins"))
			var label_m: Variant = sl.spot_labels().get("erzmine")
			_pruefe(label_m is Label and (label_m as Label).text == "2/2 Tiere", "Label Erzmine zeigt '2/2 Tiere' (ist '%s')" % ((label_m as Label).text if label_m is Label else "keins"))
		await _layout_freigeben(sl)

	# --- 9. Einstellungen-Panel mit Tutorials (Runde 5) ---
	gs.neues_spiel()
	var hud2: Control = _hud_laden()
	if hud2 != null:
		await process_frame
		var ek: Button = hud2.call("einstellungen_knopf") as Button
		_pruefe(ek != null, "HUD hat den Knopf 'Einstellungen'")
		_pruefe(ek != null and ek.visible, "Einstellungen-Knopf ist sichtbar")
		_pruefe(ek != null and ek.text == "Einstellungen", "Einstellungen-Knopf heißt 'Einstellungen'")
		_pruefe(ek != null and is_equal_approx(ek.offset_left, -376.0) and is_equal_approx(ek.offset_right, -188.0), "Einstellungen-Knopf sitzt links neben 'Zum Hof'/'Wege' (offsets -376..-188)")
		_pruefe(ek != null and is_equal_approx(ek.anchor_left, 1.0) and is_equal_approx(ek.anchor_right, 1.0), "Einstellungen-Knopf ist oben rechts verankert")
		_pruefe(ek != null and (ek.offset_bottom - ek.offset_top) >= 48.0, "Einstellungen-Knopf ist mindestens 48 px hoch")
		var ep: Node = hud2.call("einstellungen_panel")
		_pruefe(ep != null, "HUD hat ein Einstellungen-Panel")
		if ep != null and ek != null:
			_pruefe(is_equal_approx(float(ep.get("layer")), 24.0), "Einstellungen-Panel liegt über den Welt-Panels (Layer 24)")
			_pruefe(not bool(ep.call("ist_offen")), "Einstellungen-Panel ist anfangs geschlossen")
			ek.pressed.emit()
			_pruefe(bool(ep.call("ist_offen")), "Einstellungen-Knopf öffnet das Panel")
			_pruefe(str(ep.call("titel_text")) == "Einstellungen", "Panel-Titel ist 'Einstellungen' (ist '%s')" % str(ep.call("titel_text")))
			_pruefe(ep.call("tabs") == ["gebiet", "mechanik"], "Panel hat zwei Reiter (gebiet, mechanik)")
			_pruefe(str(ep.call("tab_text", "gebiet")) == "Gebiete" and str(ep.call("tab_text", "mechanik")) == "Mechaniken", "Reiter-Beschriftungen sind 'Gebiete' und 'Mechaniken'")
			_pruefe(str(ep.call("aktueller_tab")) == "gebiet", "Start-Reiter ist 'Gebiete'")
			var abschnitt_label: Label = ep.find_child("AbschnittTutorials", true, false) as Label
			_pruefe(abschnitt_label != null and abschnitt_label.text == "Tutorials", "Panel zeigt den Bereich 'Tutorials'")
			var gslots: Array = ep.call("slots", "gebiet")
			_pruefe(gslots.size() == 9, "Reiter Gebiete hat 9 Slots (ist %d)" % gslots.size())
			for gid: String in ["hof", "stadt", "kolosseum", "waldsee", "kreuzung", "nordpfad", "sackgasse", "waldlichtung", "westland"]:
				_pruefe(gslots.has("gebiet_" + gid), "Slot für Gebiet '%s' vorhanden (gebiet_%s)" % [gid, gid])
			var mslots: Array = ep.call("slots", "mechanik")
			_pruefe(mslots.size() >= 6, "Reiter Mechaniken hat mindestens 6 Slots (ist %d)" % mslots.size())
			for msid: String in ["mechanik_tiere", "mechanik_arbeit", "mechanik_accessoires", "mechanik_wege", "mechanik_runs", "mechanik_sammeln"]:
				_pruefe(mslots.has(msid), "Mechanik-Slot '%s' vorhanden" % msid)
			_pruefe((ep.call("slots") as Array).size() == 9, "slots() ohne Gruppe liefert den aktiven Reiter")
			_pruefe(int(ep.call("anzahl")) == 15, "Panel kennt 15 Tutorial-Einträge (9 Gebiete + 6 Mechaniken), ist %d" % int(ep.call("anzahl")))
			_pruefe(str(ep.call("aktueller_slot")) == "gebiet_hof", "Standard-Slot ist gebiet_hof (ist '%s')" % str(ep.call("aktueller_slot")))
			_pruefe(str(ep.call("inhalt_titel")) == "Hof", "Inhaltstitel beim Start ist 'Hof' (ist '%s')" % str(ep.call("inhalt_titel")))
			_pruefe(str(ep.call("inhalt_text")).length() > 10, "Tutorial-Text beim Start ist nicht leer")
			_pruefe(not (ep.call("inhalt_zeilen") as Array).is_empty(), "Tutorial-Schritte beim Start sind nicht leer")
			# Jeder der 15 Slots ist einzeln wählbar und hat Titel, Text und Schritte.
			var kaputt: Array = []
			for sid: String in gslots + mslots:
				if not bool(ep.call("slot_waehlen", sid)):
					kaputt.append(sid + " (nicht wählbar)")
					continue
				if str(ep.call("inhalt_titel")) == "" or str(ep.call("inhalt_text")) == "" or (ep.call("inhalt_zeilen") as Array).is_empty():
					kaputt.append(sid)
				if str(ep.call("slot_titel", sid)) == "":
					kaputt.append(sid + " (ohne Titel)")
			_pruefe(kaputt.is_empty(), "Alle 15 Tutorial-Slots sind wählbar und gefüllt (Probleme: %s)" % str(kaputt))
			# Gebündelte Sammel-Übersicht
			_pruefe(bool(ep.call("slot_waehlen", "mechanik_sammeln")), "Slot 'Ressourcen sammeln' ist wählbar")
			_pruefe(str(ep.call("aktueller_tab")) == "mechanik", "Slot-Wahl wechselt auf den Reiter Mechaniken")
			_pruefe(str(ep.call("inhalt_titel")).to_lower().contains("sammeln") or str(ep.call("inhalt_titel")).contains("Ressourcen"), "Sammel-Slot zeigt einen passenden Titel (ist '%s')" % str(ep.call("inhalt_titel")))
			var sammel_zeilen: String = "\n".join(ep.call("inhalt_zeilen"))
			_pruefe(sammel_zeilen.contains("Holzfällerlager"), "Sammel-Übersicht nennt das Holzfällerlager")
			_pruefe(sammel_zeilen.contains("Erzmine"), "Sammel-Übersicht nennt die Erzmine")
			_pruefe(sammel_zeilen.contains("Steinbruch"), "Sammel-Übersicht nennt den Steinbruch")
			_pruefe(sammel_zeilen.contains("2,0") and sammel_zeilen.contains("1,5"), "Sammel-Übersicht nennt die Raten 2,0 und 1,5")
			_pruefe(sammel_zeilen.to_lower().contains("tier") and sammel_zeilen.to_lower().contains("minute"), "Sammel-Übersicht nennt die Rate pro Tier und Minute")
			_pruefe(sammel_zeilen.contains("Holz") and sammel_zeilen.contains("Erz") and sammel_zeilen.contains("Stein"), "Sammel-Übersicht nennt Holz, Erz und Stein")
			_pruefe(not bool(ep.call("slot_waehlen", "gibt_es_nicht")), "Unbekannter Slot liefert false")
			_pruefe(str(ep.call("aktueller_slot")) == "mechanik_sammeln", "Unbekannter Slot ändert die Auswahl nicht")
			_pruefe(not bool(ep.call("tab_wechseln", "unbekannt")), "Unbekannter Reiter liefert false")
			_pruefe(bool(ep.call("tab_wechseln", "gebiet")), "Reiterwechsel zu Gebiete klappt")
			_pruefe(str(ep.call("aktueller_tab")) == "gebiet", "Nach Reiterwechsel ist Gebiete aktiv")
			_pruefe(str(ep.call("inhalt_titel")) != "" and (ep.call("inhalt_zeilen") as Array).size() > 0, "Nach Reiterwechsel ist ein Gebietstutorial geladen")
			# Welt-Taps blockiert, solange das Einstellungen-Panel offen ist
			var kr: Node2D = await _layout_laden("kreuzung")
			if kr != null:
				gs.gebiet_wechseln("kreuzung")
				_pruefe(kr.panel_ist_offen(), "Kreuzung meldet panel_ist_offen, solange Einstellungen offen sind")
				_maus_tippen(kr, Vector2(1830, 560))
				_pruefe(gs.aktuelles_gebiet() == "kreuzung", "Bei offenem Einstellungen-Panel wechselt ein Tor-Tipp das Gebiet nicht")
				_pruefe(not kr.dialog_ist_offen(), "Bei offenem Einstellungen-Panel öffnet kein Welt-Dialog")
				ep.call("schliessen")
				_pruefe(not bool(ep.call("ist_offen")), "Einstellungen-Panel schließt über schliessen()")
				_pruefe(not kr.panel_ist_offen(), "Nach dem Schließen ist die Welt nicht mehr blockiert")
				_maus_tippen(kr, Vector2(1830, 560))
				_pruefe(gs.aktuelles_gebiet() == "waldlichtung", "Nach dem Schließen führt der Tor-Tipp wieder zum Ziel (ist: %s)" % gs.aktuelles_gebiet())
				gs.gebiet_wechseln("hof")
				await _layout_freigeben(kr)
			# Entwickler-Argument --einstellungen=<slot>
			hud2.call("_einstellungen_starten", "mechanik_sammeln")
			_pruefe(bool(ep.call("ist_offen")) and str(ep.call("aktueller_slot")) == "mechanik_sammeln", "_einstellungen_starten öffnet das Panel direkt am Slot mechanik_sammeln")
			hud2.call("_einstellungen_starten", "1")
			_pruefe(bool(ep.call("ist_offen")) and str(ep.call("aktueller_slot")) == "gebiet_hof", "_einstellungen_starten mit '1' öffnet das Panel mit Standard-Slot")
			ep.call("schliessen")
			# Wege-Panel und Einstellungen schließen sich gegenseitig
			var wk: Button = hud2.call("wege_knopf") as Button
			wk.pressed.emit()
			_pruefe(bool(hud2.call("wege_panel_offen")), "Wege-Panel ist offen (Kombi-Test)")
			ek.pressed.emit()
			_pruefe(bool(ep.call("ist_offen")) and not bool(hud2.call("wege_panel_offen")), "Einstellungen öffnen schließt das Wege-Panel")
			wk.pressed.emit()
			_pruefe(not bool(ep.call("ist_offen")) and bool(hud2.call("wege_panel_offen")), "Wege-Knopf schließt die Einstellungen und öffnet das Wege-Panel")
			wk.pressed.emit()
			_pruefe(not bool(hud2.call("wege_panel_offen")), "Wege-Panel wieder geschlossen")
		root.remove_child(hud2)
		hud2.free()
		await process_frame

	# --- 9b. Minimaler In-World-Text (Runde 5) ---
	gs.neues_spiel()
	for text_gebiet: String in ["stadt", "kolosseum", "waldsee", "sackgasse", "nordpfad", "waldlichtung"]:
		var tl: Node2D = await _layout_laden(text_gebiet)
		if tl == null:
			continue
		for geb: Dictionary in tl.gebaeude_liste_anzeige():
			var d: String = str(geb.get("dialog", ""))
			if d != "":
				_pruefe(d.length() <= 80, "Kurzer Welt-Dialogtext in %s/%s (≤ 80 Zeichen, ist %d): '%s'" % [text_gebiet, str(geb.get("instanz_id", "")), d.length(), d])
		for akt: Dictionary in tl.aktionen():
			var at: String = str(akt.get("text", ""))
			if at != "":
				_pruefe(at.length() <= 80, "Kurzer Aktions-Text in %s (≤ 80 Zeichen, ist %d): '%s'" % [text_gebiet, at.length(), at])
		if text_gebiet == "waldsee":
			for akt2: Dictionary in tl.aktionen():
				if str(akt2.get("titel", "")) == "Angelplatz":
					_pruefe(str(akt2.get("text", "")).contains("Angelplatz am See"), "Angelplatz-Text nennt den See weiterhin ('%s')" % str(akt2.get("text", "")))
		if text_gebiet == "stadt":
			_maus_tippen(tl, Vector2(1600, 900))
			_pruefe(tl.dialog_ist_offen() and tl.dialog_titel() == "Rathaus", "Rathaus-Dialog öffnet weiterhin")
			if tl.dialog_ist_offen():
				_pruefe(tl.dialog_text().length() <= 80, "Rathaus-Dialogtext ist kurz (ist '%s')" % tl.dialog_text())
				tl.dialog_schliessen()
		await _layout_freigeben(tl)


# --- Hilfsfunktionen --------------------------------------------------------

func _ausgang_finden(liste: Array, ziel: String) -> Dictionary:
	for eintrag: Variant in liste:
		if typeof(eintrag) == TYPE_DICTIONARY and str((eintrag as Dictionary).get("ziel", "")) == ziel:
			return eintrag as Dictionary
	return {}


func _ausgaenge_stimmen(liste: Array, soll: Array) -> bool:
	if liste.size() != soll.size():
		return false
	for eintrag: Variant in soll:
		var s: Array = eintrag as Array
		var gefunden: bool = false
		for wert: Variant in liste:
			if typeof(wert) != TYPE_DICTIONARY:
				continue
			var ausgang: Dictionary = wert as Dictionary
			if str(ausgang.get("seite", "")) != str(s[0]) or str(ausgang.get("ziel", "")) != str(s[1]):
				continue
			var anker: Vector2 = Vector2.ZERO
			var anker_wert: Variant = ausgang.get("anker", [])
			if typeof(anker_wert) == TYPE_ARRAY and (anker_wert as Array).size() >= 2:
				anker = Vector2(float((anker_wert as Array)[0]), float((anker_wert as Array)[1]))
			if anker.distance_to(s[2] as Vector2) <= 0.01:
				gefunden = true
			break
		if not gefunden:
			return false
	return true


## Prüft den eingebauten Fallback (greift, wenn data/gebiete.json fehlt oder alt ist).
func _fallback_stimmt() -> bool:
	# Erst zur Laufzeit laden: im --script-Modus gibt es die Autoloads (EventBus usw.) erst danach.
	var skript: Script = load("res://scenes/world/gebiet_layout.gd") as Script
	if skript == null:
		return false
	var fb: Dictionary = skript.get_script_constant_map().get("GEBIETS_FALLBACK", {}) as Dictionary
	if fb.size() != ERWARTETE_GROESSEN.size():
		return false
	for gebiet: String in ERWARTETE_GROESSEN.keys():
		if not fb.has(gebiet):
			return false
		var eintrag: Dictionary = fb[gebiet] as Dictionary
		var groesse: Variant = eintrag.get("groesse_px", [])
		if typeof(groesse) != TYPE_ARRAY or (groesse as Array).size() < 2:
			return false
		if Vector2(float((groesse as Array)[0]), float((groesse as Array)[1])).distance_to(ERWARTETE_GROESSEN[gebiet] as Vector2) > 0.01:
			return false
		if not _ausgaenge_stimmen(eintrag.get("ausgaenge", []) as Array, AUSGAENGE_SOLL[gebiet] as Array):
			return false
	var nord: Dictionary = _ausgang_finden((fb["stadt"] as Dictionary).get("ausgaenge", []) as Array, "kolosseum")
	if str(nord.get("sperre", "")) != SPERRE_SOLL or str(nord.get("hinweis_gesperrt", "")) != HINWEIS_GESPERRT_SOLL:
		return false
	var stadt_fb: Dictionary = fb["stadt"] as Dictionary
	for wert: Variant in (stadt_fb.get("ausgaenge", []) as Array):
		if typeof(wert) != TYPE_DICTIONARY:
			return false
		var a: Dictionary = wert as Dictionary
		if str(a.get("ziel", "")) != "kolosseum" and str(a.get("sperre", "")) != "":
			return false
	return true


func _standard_positionen_stimmen(layout: Node2D, standard: Array) -> bool:
	var vorhanden: Array = []
	for geb: Dictionary in layout.gebaeude_liste_anzeige():
		vorhanden.append([str(geb.get("typ", "")), (geb.get("knoten") as Sprite2D).position])
	for eintrag: Variant in standard:
		var s: Array = eintrag as Array
		var typ: String = str(s[0])
		var soll: Vector2 = Vector2(float(s[1]), float(s[2]))
		var gefunden: bool = false
		for i: int in vorhanden.size():
			var eintrag2: Array = vorhanden[i] as Array
			if str(eintrag2[0]) == typ and (eintrag2[1] as Vector2).distance_to(soll) <= 0.01:
				vorhanden.remove_at(i)
				gefunden = true
				break
		if not gefunden:
			return false
	return vorhanden.is_empty()


func _zaehle_typ(layout: Node2D, typ: String) -> int:
	var anzahl: int = 0
	for geb: Dictionary in layout.gebaeude_liste_anzeige():
		if str(geb.get("typ", "")) == typ:
			anzahl += 1
	return anzahl


func _enthaelt_grafik(knoten: Node, teil: String) -> bool:
	var treffer: bool = false
	if knoten is Sprite2D:
		var s: Sprite2D = knoten as Sprite2D
		if str(s.get_meta("grafik_pfad", "")).to_lower().contains(teil):
			treffer = true
		if s.texture != null and s.texture.resource_path.to_lower().contains(teil):
			treffer = true
	for kind: Node in knoten.get_children():
		if _enthaelt_grafik(kind, teil):
			treffer = true
	return treffer


func _enthaelt_knotennamen(knoten: Node, teil: String) -> bool:
	var treffer: bool = knoten.name.to_lower().contains(teil)
	for kind: Node in knoten.get_children():
		if _enthaelt_knotennamen(kind, teil):
			treffer = true
	return treffer


func gebaeude_ist_spielbar(layout: Node2D, instanz_id: String) -> bool:
	for geb: Dictionary in layout.gebaeude_liste_anzeige():
		if str(geb.get("instanz_id", "")) == instanz_id:
			return bool(geb.get("platzierbar", false))
	return false


func _knoten_rechteck(s: Sprite2D) -> Rect2:
	var groesse: Vector2 = Vector2(192.0, 96.0)
	if s.has_meta("basis_groesse"):
		var wert: Variant = s.get_meta("basis_groesse")
		if typeof(wert) == TYPE_VECTOR2:
			groesse = wert as Vector2
	return Rect2(s.position.x - groesse.x * 0.5, s.position.y - groesse.y, groesse.x, groesse.y)


func _zaehle_polygonen(knoten: Node) -> int:
	var anzahl: int = 0
	if knoten is Polygon2D or knoten is Line2D:
		anzahl += 1
	for kind: Node in knoten.get_children():
		anzahl += _zaehle_polygonen(kind)
	return anzahl


func _skripte_ohne_zeichenfunktion(ordner: String) -> Array[String]:
	var funde: Array[String] = []
	var verzeichnis: DirAccess = DirAccess.open(ordner)
	if verzeichnis == null:
		return funde
	for datei: String in verzeichnis.get_files():
		if not datei.ends_with(".gd") or datei.begins_with("pruefung_"):
			continue
		var text: String = FileAccess.get_file_as_string(ordner + "/" + datei)
		if text.contains("func _draw("):
			funde.append(datei)
	return funde


func _bild_laden(pfad_res: String) -> Image:
	if not FileAccess.file_exists(pfad_res):
		return null
	return Image.load_from_file(ProjectSettings.globalize_path(pfad_res))


func _max_alpha(bild: Image) -> float:
	var groesste: float = 0.0
	for y: int in range(0, bild.get_height(), 2):
		for x: int in range(0, bild.get_width(), 2):
			groesste = maxf(groesste, bild.get_pixel(x, y).a)
	return groesste


func _layout_laden(gebiet_id: String, fahrt_dauer: float = 0.02, warte_auf_frame: bool = true) -> Node2D:
	var pfad: String = "res://scenes/world/%s.tscn" % gebiet_id
	if not ResourceLoader.exists(pfad):
		_fehler.append("Gebietsszene fehlt: " + pfad)
		return null
	var szene: PackedScene = load(pfad) as PackedScene
	if szene == null:
		_fehler.append("Gebietsszene nicht ladbar: " + pfad)
		return null
	var knoten: Node = szene.instantiate()
	if not (knoten is Node2D):
		_fehler.append("Gebietsszene ist kein Node2D: " + pfad)
		return null
	knoten.set("automatisch_speichern", false)
	knoten.set("fahrt_dauer_sekunden", fahrt_dauer)
	root.add_child(knoten)
	if warte_auf_frame:
		await process_frame
	return knoten as Node2D


func _layout_freigeben(layout: Node2D) -> void:
	if layout == null:
		return
	if layout.get_parent() != null:
		root.remove_child(layout)
	layout.free()
	await process_frame


func _hud_laden() -> Control:
	var pfad: String = "res://scenes/ui/hud.tscn"
	if not ResourceLoader.exists(pfad):
		_fehler.append("HUD-Szene fehlt: " + pfad)
		return null
	var szene: PackedScene = load(pfad) as PackedScene
	if szene == null:
		_fehler.append("HUD-Szene nicht ladbar: " + pfad)
		return null
	var hud: Control = szene.instantiate() as Control
	if hud == null:
		_fehler.append("HUD-Szene ist kein Control: " + pfad)
		return null
	root.add_child(hud)
	return hud


# --- Synthetische Eingabe-Ereignisse ----------------------------------------

func _maus_press(punkt: Vector2) -> InputEventMouseButton:
	var ereignis: InputEventMouseButton = InputEventMouseButton.new()
	ereignis.button_index = MOUSE_BUTTON_LEFT
	ereignis.pressed = true
	ereignis.position = punkt
	ereignis.global_position = punkt
	return ereignis


func _maus_release(punkt: Vector2) -> InputEventMouseButton:
	var ereignis: InputEventMouseButton = _maus_press(punkt)
	ereignis.pressed = false
	return ereignis


func _maus_motion(punkt: Vector2) -> InputEventMouseMotion:
	var ereignis: InputEventMouseMotion = InputEventMouseMotion.new()
	ereignis.position = punkt
	ereignis.global_position = punkt
	ereignis.button_mask = MOUSE_BUTTON_MASK_LEFT
	return ereignis


func _touch(index: int, gedrueckt: bool, punkt: Vector2) -> InputEventScreenTouch:
	var ereignis: InputEventScreenTouch = InputEventScreenTouch.new()
	ereignis.index = index
	ereignis.pressed = gedrueckt
	ereignis.position = punkt
	return ereignis


func _touch_drag(index: int, punkt: Vector2) -> InputEventScreenDrag:
	var ereignis: InputEventScreenDrag = InputEventScreenDrag.new()
	ereignis.index = index
	ereignis.position = punkt
	return ereignis


## Maus-Tipp auf einen Weltpunkt (Press + Release ohne Bewegung).
func _maus_tippen(layout: Node2D, welt: Vector2) -> void:
	var s: Vector2 = layout.bildschirm_position(welt)
	layout._unhandled_input(_maus_press(s))
	layout._unhandled_input(_maus_release(s))


## Maus-Ziehen von Weltpunkt A nach Weltpunkt B (Press, zwei Motion, Release).
func _maus_drag(layout: Node2D, von_welt: Vector2, nach_welt: Vector2) -> void:
	var a: Vector2 = layout.bildschirm_position(von_welt)
	var b: Vector2 = layout.bildschirm_position(nach_welt)
	layout._unhandled_input(_maus_press(a))
	layout._unhandled_input(_maus_motion(a.lerp(b, 0.5)))
	layout._unhandled_input(_maus_motion(b))
	layout._unhandled_input(_maus_release(b))
	await process_frame


## Touch-Ziehen von Weltpunkt A nach Weltpunkt B.
func _touch_ziehen(layout: Node2D, von_welt: Vector2, nach_welt: Vector2) -> void:
	var a: Vector2 = layout.bildschirm_position(von_welt)
	var b: Vector2 = layout.bildschirm_position(nach_welt)
	layout._unhandled_input(_touch(0, true, a))
	layout._unhandled_input(_touch_drag(0, a.lerp(b, 0.5)))
	layout._unhandled_input(_touch_drag(0, b))
	layout._unhandled_input(_touch(0, false, b))
	await process_frame
