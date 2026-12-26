extends SceneTree
## Eigene Prüfung von Agent 3: Welt-Topologie, Kamera, Zaun, Wege, Tore, F150-Fahrt, HUD-Panel.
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
	"stadt": Vector2(2560, 1440),
	"kolosseum": Vector2(1600, 1000),
	"waldsee": Vector2(1920, 1080),
	"kreuzung": Vector2(1920, 1080),
	"sackgasse": Vector2(1920, 1080),
	"waldlichtung": Vector2(1600, 1000),
}
## Ausgänge laut docs/welt_topologie.md: [seite, ziel, anker].
const AUSGAENGE_SOLL: Dictionary = {
	"hof": [["links", "stadt", Vector2(150, 1200)], ["rechts", "kreuzung", Vector2(3030, 1080)], ["unten", "", Vector2(1600, 1960)]],
	"stadt": [["oben", "kolosseum", Vector2(1260, 80)], ["links", "", Vector2(60, 900)], ["unten", "waldsee", Vector2(480, 1360)], ["rechts", "hof", Vector2(2500, 1180)]],
	"kolosseum": [["unten", "stadt", Vector2(800, 960)]],
	"waldsee": [["rechts", "stadt", Vector2(1780, 120)]],
	"kreuzung": [["links", "hof", Vector2(90, 600)], ["rechts", "waldlichtung", Vector2(1830, 600)], ["unten", "sackgasse", Vector2(900, 1010)], ["oben", "", Vector2(900, 70)]],
	"sackgasse": [["rechts", "kreuzung", Vector2(1760, 90)]],
	"waldlichtung": [["links", "kreuzung", Vector2(90, 820)]],
}
## Standard-Hof laut docs/welt_topologie.md 2.1: [typ, x, y].
const HOF_STANDARD: Array = [
	["farmhaus", 700.0, 1100.0], ["stall", 2420.0, 1100.0], ["lager", 1520.0, 990.0], ["brunnen", 1880.0, 1360.0],
	["heuballen", 1200.0, 1400.0], ["blumenbeet", 980.0, 1260.0], ["blumenbeet", 2680.0, 1420.0], ["baum", 460.0, 900.0],
	["baum", 2760.0, 880.0], ["baum", 1560.0, 860.0], ["busch", 620.0, 1520.0], ["stein", 2120.0, 1500.0],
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
	# --- 1. Szenen, Größen, Ausgänge, keine Polygon-Grafik ---
	for gebiet: String in ERWARTETE_GROESSEN.keys():
		_pruefe(ResourceLoader.exists("res://scenes/world/%s.tscn" % gebiet), "Szene existiert: scenes/world/%s.tscn" % gebiet)
	gs.neues_spiel()
	for gebiet: String in ERWARTETE_GROESSEN.keys():
		var layout: Node2D = await _layout_laden(gebiet)
		if layout == null:
			continue
		_pruefe(str(layout.get("gebiet_id")) == gebiet, "Gebiet-ID stimmt: " + gebiet)
		_pruefe(layout.gebiet_groesse().distance_to(ERWARTETE_GROESSEN[gebiet] as Vector2) <= 0.01, "Größe %s: ist %s" % [gebiet, str(layout.gebiet_groesse())])
		_pruefe(layout.hintergrund_knoten() != null and layout.hintergrund_knoten().texture != null, "Hintergrund-PNG geladen: " + gebiet)
		_pruefe(_ausgaenge_stimmen(layout, AUSGAENGE_SOLL[gebiet] as Array), "Ausgänge/Anker %s stimmen mit Topologie überein" % gebiet)
		_pruefe(_zaehle_polygonen(layout) == 0, "Keine Polygon2D/Line2D in %s" % gebiet)
		for geb: Dictionary in layout.gebaeude_liste_anzeige():
			_pruefe(geb["knoten"] is Sprite2D, "Gebäude %s ist Sprite2D" % str(geb.get("instanz_id", "")))
		await _layout_freigeben(layout)
	for alt: String in ["wildpfad", "lichtung", "bergwerk"]:
		_pruefe(not ResourceLoader.exists("res://scenes/world/%s.tscn" % alt), "Alte Szene entfernt: " + alt)
	_pruefe(ResourceLoader.exists("res://scenes/ui/hud.tscn"), "HUD-Szene existiert: scenes/ui/hud.tscn")
	_pruefe(_skripte_ohne_zeichenfunktion("res://scenes/world").is_empty(), "Kein func _draw( in scenes/world: %s" % str(_skripte_ohne_zeichenfunktion("res://scenes/world")))
	_pruefe(_skripte_ohne_zeichenfunktion("res://scenes/ui").is_empty(), "Kein func _draw( in scenes/ui: %s" % str(_skripte_ohne_zeichenfunktion("res://scenes/ui")))

	# --- 2. Hof: Standard, Zaun, Kamera, Gebäude ziehen (Maus) ---
	gs.neues_spiel()
	var hof: Node2D = await _layout_laden("hof")
	if hof == null:
		return
	_pruefe(hof.gebaeude_anzahl() == 12, "Standard-Hof hat 12 Gebäude/Deko (ist %d)" % hof.gebaeude_anzahl())
	for eintrag: Array in HOF_STANDARD:
		var typ: String = str(eintrag[0])
		var zaehler: int = 0
		for geb: Dictionary in hof.gebaeude_liste_anzeige():
			if str(geb["typ"]) == typ:
				zaehler += 1
		_pruefe(zaehler >= 1, "Standard-Hof enthält " + typ)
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
	# Kamera bleibt auch bei großem Zug im Weltbereich
	hof.kamera_setzen(Vector2(900, 1100))
	await _maus_drag(hof, Vector2(1300, 850), Vector2(6300, 5850))
	_pruefe(hof.kamera_position().distance_to(sicht * 0.5) <= 0.5, "Großer Zug wird auf Kamera-Limit geklemmt: ist %s" % str(hof.kamera_position()))
	hof.kamera_setzen(Vector2(900, 1100))
	# Gebäude ziehen (Maus): Farmhaus von (700, 1100) um (+200, +100) → (900, 1200)
	await _maus_drag(hof, Vector2(700, 950), Vector2(900, 1050))
	_pruefe(gs.gebaeude_position("farmhaus_1").distance_to(Vector2(900, 1200)) <= 0.5, "Farmhaus per Maus verschoben nach (900, 1200): ist %s" % str(gs.gebaeude_position("farmhaus_1")))
	_pruefe(hof.gebaeude_knoten("farmhaus_1").position.distance_to(Vector2(900, 1200)) <= 0.5, "Farmhaus-Sprite steht an der neuen Position")
	_pruefe(hof.kamera_position().distance_to(Vector2(900, 1100)) <= 0.5, "Gebäude-Ziehen schwenkt die Kamera nicht: ist %s" % str(hof.kamera_position()))
	# Tippen verschiebt nichts
	_maus_tippen(hof, Vector2(900, 1050))
	_pruefe(gs.gebaeude_position("farmhaus_1").distance_to(Vector2(900, 1200)) <= 0.5, "Tippen auf das Farmhaus verschiebt nichts")
	# Ziehen über den Rand hinaus wird auf den Hofbereich geklemmt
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
		# Belegte Zelle: kein zweites Stück
		_maus_tippen(hof_w, Vector2(1104, 952))
		_pruefe(gs.wege_liste("hof").size() == 1, "Belegte Zelle nimmt keine zweite Kachel an")
		# Zweite Kachel, Kurve, gedreht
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
		# Kachel verschieben: id1 von (8,1) nach (8,3) = (1104, 1144)
		await _maus_drag(hof_w, Vector2(1104, 952), Vector2(1104, 1144))
		_pruefe(gs.weg_position(id1).distance_to(Vector2(1104, 1144)) <= 0.5, "Wegkachel per Ziehen verschoben nach (1104, 1144): ist %s" % str(gs.weg_position(id1)))
		_pruefe(hof_w.kamera_position().distance_to(Vector2(900, 1100)) <= 0.5, "Kachel-Ziehen schwenkt die Kamera nicht")
		# Verschieben auf belegte Zelle schlägt fehl
		await _maus_drag(hof_w, Vector2(1200, 952), Vector2(1104, 1144))
		_pruefe(gs.weg_position(id2).distance_to(Vector2(1200, 952)) <= 0.01, "Kachel bleibt bei belegter Zielzelle stehen")
		# Zelle unter Gebäude: kein Legen
		gs.weg_werkzeug_setzen(true, "gerade", 0, false)
		_maus_tippen(hof_w, Vector2(624, 952))  # Zelle (3,2) unter dem Farmhaus
		_pruefe(gs.wege_liste("hof").size() == 2, "Unter Gebäuden wird keine Wegkachel gelegt")
		# Außerhalb des Rasters: kein Legen
		_maus_tippen(hof_w, Vector2(1500, 1580))
		_pruefe(gs.wege_liste("hof").size() == 2, "Außerhalb des Wegerasters wird nichts gelegt")
		# Entfernen
		gs.weg_werkzeug_setzen(true, "", -1, true)
		_maus_tippen(hof_w, Vector2(1104, 1144))
		_pruefe(gs.wege_liste("hof").size() == 1, "Wegkachel per Entfernen-Modus gelöscht (ist %d)" % gs.wege_liste("hof").size())
		_pruefe(not hof_w.wege_kacheln().has(id1), "Gelöschte Wegkachel ist nicht mehr sichtbar")
		# Speichern / Laden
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
			# Ohne Werkzeug-Modus wird beim Tippen nichts gelegt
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
	# Tor mit leerem Ziel öffnet Hinweis
	_maus_tippen(hof2, Vector2(1600, 1920))
	_pruefe(hof2.dialog_ist_offen(), "Südweg (leeres Ziel) öffnet den Hinweis-Dialog")
	_pruefe(gs.aktuelles_gebiet() == "hof", "Südweg wechselt das Gebiet nicht")
	if hof2.dialog_ist_offen():
		hof2.dialog_schliessen()
		_pruefe(not hof2.dialog_ist_offen(), "Hinweis-Dialog lässt sich schließen")
	# Tor Osten → Kreuzung
	_maus_tippen(hof2, Vector2(3030, 1030))
	_pruefe(gs.aktuelles_gebiet() == "kreuzung", "Tor Osten wechselt zur Kreuzung (ist: %s)" % gs.aktuelles_gebiet())
	gs.gebiet_wechseln("hof")
	# HUD: Wege-Panel
	var hud: Control = _hud_laden()
	if hud != null:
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
		# Gebietswechsel blendet das Panel aus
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

	# --- 5. Stadt ---
	gs.gebiet_wechseln("stadt")
	var stadt: Node2D = await _layout_laden("stadt", 0.03)
	if stadt != null:
		_pruefe(str(gs.letzte_ankunft) == "", "Ankunfts-Merker in der Stadt verarbeitet")
		_pruefe(stadt.gebaeude_anzahl() == 3, "Stadt hat 3 feste Gebäude (ist %d)" % stadt.gebaeude_anzahl())
		_pruefe(gs.gebaeude_position("rathaus_1").distance_to(Vector2(1280, 620)) <= 0.01, "Rathaus steht mittig bei (1280, 620): ist %s" % str(gs.gebaeude_position("rathaus_1")))
		_pruefe(gs.gebaeude_position("ausstatter_1").distance_to(Vector2(640, 760)) <= 0.01, "Ausrüstungsladen steht bei (640, 760)")
		_pruefe(gs.gebaeude_position("eierladen_1").distance_to(Vector2(1900, 760)) <= 0.01, "Eierladen steht bei (1900, 760)")
		_pruefe(stadt.gebaeude_knoten("rathaus_1") != null and stadt.gebaeude_knoten("rathaus_1").texture != null, "Rathaus-Grafik geladen")
		_pruefe(stadt.truck_knoten() != null, "F150 steht in der Stadt")
		if stadt.truck_knoten() != null:
			_pruefe(stadt.truck_knoten().position.distance_to(Vector2(2330, 1260)) <= 0.01, "F150 in der Stadt geparkt bei (2330, 1260): ist %s" % str(stadt.truck_knoten().position))
			_pruefe(stadt.truck_knoten().scale.x > 0.0, "F150 in der Stadt blickt nach Osten")
		_pruefe(stadt.tor_knoten("hof") == stadt.truck_knoten(), "Rückfahrt-Knopf (Hof) ist der F150")
		_pruefe(stadt.tor_knoten("kolosseum") != null, "Nordweg-Tor zum Kolosseum existiert")
		_pruefe(stadt.tor_knoten("waldsee") != null, "Südweg-Tor zum Waldsee existiert")
		_pruefe(stadt.tor_knoten("") != null, "Westtor (offen) existiert")
		# Rathaus antippen → Dialog, nicht verschiebbar
		_maus_tippen(stadt, Vector2(1280, 450))
		_pruefe(stadt.dialog_ist_offen(), "Tippen auf das Rathaus öffnet den Platzhalter-Dialog")
		if stadt.dialog_ist_offen():
			stadt.dialog_schliessen()
		var rathaus_pos: Vector2 = gs.gebaeude_position("rathaus_1")
		await _maus_drag(stadt, Vector2(1280, 450), Vector2(1380, 520))
		_pruefe(gs.gebaeude_position("rathaus_1").distance_to(rathaus_pos) <= 0.01, "Rathaus lässt sich nicht verschieben")
		# Westtor
		_maus_tippen(stadt, Vector2(60, 850))
		_pruefe(stadt.dialog_ist_offen(), "Westtor öffnet den Hinweis-Dialog")
		_pruefe(gs.aktuelles_gebiet() == "stadt", "Westtor wechselt das Gebiet nicht")
		if stadt.dialog_ist_offen():
			stadt.dialog_schliessen()
		# F150 Stadt → Hof
		_maus_tippen(stadt, Vector2(2330, 1200))
		_pruefe(stadt.ist_fahrt_aktiv(), "Tippen auf den F150 (Stadt) startet die Rückfahrt")
		await create_timer(0.3).timeout
		_pruefe(gs.aktuelles_gebiet() == "hof", "Nach der Rückfahrt: Gebiet ist Hof (ist: %s)" % gs.aktuelles_gebiet())
		_pruefe(str(gs.letzte_ankunft) == "hof_von_stadt", "Ankunfts-Merker hof_von_stadt gesetzt: ist '%s'" % str(gs.letzte_ankunft))
		if stadt.truck_knoten() != null:
			_pruefe(stadt.truck_knoten().position.x >= 2330.0 + 500.0, "F150 ist nach rechts aus dem Bild gefahren (x=%.0f)" % stadt.truck_knoten().position.x)
		await _layout_freigeben(stadt)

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

	# --- 7. Weitere Gebiete ---
	gs.neues_spiel()
	gs.gebiet_wechseln("kreuzung")
	var kreuzung: Node2D = await _layout_laden("kreuzung")
	if kreuzung != null:
		_pruefe(kreuzung.truck_knoten() == null, "Kreuzung hat keinen F150")
		_maus_tippen(kreuzung, Vector2(900, 30))
		_pruefe(kreuzung.dialog_ist_offen(), "Nordpfad (leeres Ziel) öffnet Hinweis-Dialog an der Kreuzung")
		if kreuzung.dialog_ist_offen():
			kreuzung.dialog_schliessen()
		_maus_tippen(kreuzung, Vector2(90, 550))
		_pruefe(gs.aktuelles_gebiet() == "hof", "Kreuzung → Hof klappt (ist: %s)" % gs.aktuelles_gebiet())
		await _layout_freigeben(kreuzung)
	gs.gebiet_wechseln("sackgasse")
	var sackgasse: Node2D = await _layout_laden("sackgasse")
	if sackgasse != null:
		_pruefe(sackgasse.gebaeude_anzahl() == 3, "Waldlager hat 3 Arbeitsorte (ist %d)" % sackgasse.gebaeude_anzahl())
		_pruefe(gs.gebaeude_position("holzfaellerlager_1").distance_to(Vector2(1400, 330)) <= 0.01, "Holzfällerlager bei (1400, 330)")
		_pruefe(gs.gebaeude_position("erzmine_1").distance_to(Vector2(980, 600)) <= 0.01, "Erzmine bei (980, 600)")
		_pruefe(gs.gebaeude_position("steinbruch_1").distance_to(Vector2(560, 860)) <= 0.01, "Steinbruch bei (560, 860)")
		_maus_tippen(sackgasse, Vector2(1400, 200))
		_pruefe(sackgasse.dialog_ist_offen(), "Tippen auf das Holzfällerlager öffnet Dialog")
		if sackgasse.dialog_ist_offen():
			sackgasse.dialog_schliessen()
		_maus_tippen(sackgasse, Vector2(1760, 45))
		_pruefe(gs.aktuelles_gebiet() == "kreuzung", "Waldlager → Kreuzung klappt (ist: %s)" % gs.aktuelles_gebiet())
		await _layout_freigeben(sackgasse)
	gs.gebiet_wechseln("waldlichtung")
	var waldlichtung: Node2D = await _layout_laden("waldlichtung")
	if waldlichtung != null:
		_pruefe(gs.gebaeude_position("runstein_1").distance_to(Vector2(800, 620)) <= 0.01, "Runstein bei (800, 620)")
		_maus_tippen(waldlichtung, Vector2(800, 560))
		_pruefe(waldlichtung.dialog_ist_offen(), "Tippen auf den Runstein öffnet Dialog")
		if waldlichtung.dialog_ist_offen():
			waldlichtung.dialog_schliessen()
		await _layout_freigeben(waldlichtung)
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
	gs.gebiet_wechseln("waldsee")
	var waldsee: Node2D = await _layout_laden("waldsee")
	if waldsee != null:
		_pruefe(waldsee.gebaeude_anzahl() == 0, "Waldsee hat keine Gebäude (nur Landschaft)")
		_pruefe(waldsee.aktionen().size() == 1, "Waldsee hat die Aktion Angelplatz")
		_maus_tippen(waldsee, Vector2(820, 420))
		_pruefe(waldsee.dialog_ist_offen(), "Tippen auf den Angelplatz öffnet Dialog")
		if waldsee.dialog_ist_offen():
			waldsee.dialog_schliessen()
		_maus_tippen(waldsee, Vector2(1780, 85))
		_pruefe(gs.aktuelles_gebiet() == "stadt", "Waldsee → Stadt klappt (ist: %s)" % gs.aktuelles_gebiet())
		await _layout_freigeben(waldsee)


# --- Hilfsfunktionen --------------------------------------------------------

func _ausgaenge_stimmen(layout: Node2D, soll: Array) -> bool:
	var liste: Array[Dictionary] = layout.ausgaenge()
	if liste.size() != soll.size():
		return false
	for eintrag: Variant in soll:
		var s: Array = eintrag as Array
		var gefunden: bool = false
		for ausgang: Dictionary in liste:
			if str(ausgang.get("seite", "")) == str(s[0]) and str(ausgang.get("ziel", "")) == str(s[1]):
				var anker: Vector2 = Vector2.ZERO
				var wert: Variant = ausgang.get("anker", [])
				if typeof(wert) == TYPE_ARRAY and (wert as Array).size() >= 2:
					anker = Vector2(float((wert as Array)[0]), float((wert as Array)[1]))
				if anker.distance_to(s[2] as Vector2) <= 0.01:
					gefunden = true
				break
		if not gefunden:
			return false
	return true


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
