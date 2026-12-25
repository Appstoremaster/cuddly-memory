extends SceneTree
## Eigene Prüfung von Agent 3: Gebäude ziehen, Position speichern und laden, Tore, Dialoge.
## Aufruf: godot --headless --path . --script res://scenes/world/pruefung_platzierung.gd
## Exit-Code 0 = alles grün, 1 = Fehler.
##
## Hinweis: Im --script-Modus startet Godot KEINE Autoloads. Dieses Skript hängt EventBus,
## GameState und SaveManager selbst unter root. Vorher einmal "--headless --path . --import"
## ausführen, damit der class_name-Cache für Zeitquelle und Datenlader existiert.

const TEST_PFAD: String = "user://test_agent3_platzierung.json"
const AUTOLOADS: Array[String] = ["EventBus", "GameState", "SaveManager"]

var _fehler: Array[String] = []
var _pruefungen: int = 0


func _initialize() -> void:
	_autoloads_einrichten()
	# Erster Frame: Erst dann sind die Szenen im Baum und _ready der Layouts ist gelaufen.
	process_frame.connect(_beim_ersten_frame, CONNECT_ONE_SHOT)


func _beim_ersten_frame() -> void:
	if _fehler.is_empty():
		_alle_pruefungen()
	for meldung: String in _fehler:
		print("FEHLER: " + meldung)
	print("PRUEFUNG Agent 3: %d Prüfungen, %d Fehler" % [_pruefungen, _fehler.size()])
	if _fehler.is_empty():
		print("PRUEFUNG_OK")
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


func _alle_pruefungen() -> void:
	# Autoloads werden als Knoten geholt (im --script-Modus sind die globalen Namen noch nicht aufgelöst).
	var gs: Node = root.get_node_or_null("GameState")
	var sm: Node = root.get_node_or_null("SaveManager")
	if gs == null or sm == null:
		_fehler.append("Autoloads GameState/SaveManager nicht gefunden")
		return
	# --- Hof: Standard-Inhalte ---
	gs.neues_spiel()
	var hof: Node2D = _layout_laden("hof")
	if hof == null:
		return
	_pruefe(hof.hintergrund_knoten() != null, "Hof nutzt die Hintergrund-Szene von Agent 2")
	_pruefe(gs.gebaeude_liste("hof").size() >= 12, "Standard-Hof angelegt (%d Gebäude/Deko)" % gs.gebaeude_liste("hof").size())
	_pruefe(hof.gebaeude_anzeige("farmhaus_1") != null, "Farmhaus wird angezeigt")
	_pruefe(hof.gebaeude_anzeige("stall_1") != null, "Stall wird angezeigt")
	_pruefe(hof.tor_knopf("wildpfad") != null, "Tor links (Wildpfad) existiert")
	_pruefe(hof.tor_knopf("stadt") != null, "Tor rechts (Stadt) existiert")
	_pruefe(hof.tor_knopf("lichtung") != null, "Tor unten (Lichtung) existiert")

	# --- Ziehen per Maus: Farmhaus von (300, 400) nach (520, 480) ---
	hof._unhandled_input(_mausereignis(true, Vector2(300.0, 330.0)))
	hof._unhandled_input(_mausereignis_motion(Vector2(360.0, 360.0)))
	hof._unhandled_input(_mausereignis_motion(Vector2(520.0, 480.0)))
	hof._unhandled_input(_mausereignis(false, Vector2(520.0, 480.0)))
	var pos: Vector2 = gs.gebaeude_position("farmhaus_1")
	_pruefe(pos.distance_to(Vector2(520.0, 480.0)) <= 0.01, "Farmhaus nach dem Ziehen bei (520, 480): ist %s" % str(pos))
	var anzeige_neu: Object = hof.gebaeude_anzeige("farmhaus_1")
	_pruefe(anzeige_neu != null, "Anzeige wurde nach dem Verschieben neu aufgebaut")
	if anzeige_neu != null:
		_pruefe((anzeige_neu as Node2D).position.distance_to(Vector2(520.0, 480.0)) <= 0.01, "Anzeige steht an der neuen Position")

	# --- Speichern und neu laden ---
	gs.ressource_addieren("holz", 7.0)
	_pruefe(sm.speichern(TEST_PFAD), "sm.speichern(TEST_PFAD): " + sm.letzter_fehler)
	gs.neues_spiel()
	_pruefe(gs.gebaeude_holen("farmhaus_1").is_empty(), "Neues Spiel hat kein Farmhaus mehr")
	_pruefe(sm.laden(TEST_PFAD), "sm.laden(TEST_PFAD): " + sm.letzter_fehler)
	var pos_nach_laden: Vector2 = gs.gebaeude_position("farmhaus_1")
	_pruefe(pos_nach_laden.distance_to(Vector2(520.0, 480.0)) <= 0.01, "Position bleibt nach Speichern/Laden erhalten: ist %s" % str(pos_nach_laden))
	_pruefe(is_equal_approx(gs.ressourcen_wert("holz"), 7.0), "Ressourcen bleiben erhalten")
	sm.loeschen(TEST_PFAD)

	# --- Tippen (ohne Ziehen) auf ein Hof-Gebäude verschiebt nichts ---
	hof._unhandled_input(_mausereignis(true, Vector2(1000.0, 330.0)))
	hof._unhandled_input(_mausereignis(false, Vector2(1000.0, 330.0)))
	_pruefe(gs.gebaeude_position("stall_1").distance_to(Vector2(1000.0, 400.0)) <= 0.01, "Tippen auf den Stall verschiebt nichts")

	# --- Ziehen per Finger (Touch) ---
	hof._unhandled_input(_touchereignis(0, true, Vector2(1000.0, 330.0)))
	hof._unhandled_input(_dragereignis(0, Vector2(900.0, 390.0)))
	hof._unhandled_input(_touchereignis(0, false, Vector2(900.0, 390.0)))
	var stall_pos: Vector2 = gs.gebaeude_position("stall_1")
	_pruefe(stall_pos.distance_to(Vector2(900.0, 390.0)) <= 0.01, "Stall per Touch verschoben: ist %s" % str(stall_pos))

	# --- Ziehen über den Rand hinaus wird begrenzt ---
	hof._unhandled_input(_mausereignis(true, Vector2(900.0, 320.0)))
	hof._unhandled_input(_mausereignis_motion(Vector2(10.0, 900.0)))
	hof._unhandled_input(_mausereignis(false, Vector2(10.0, 900.0)))
	var begrenzt: Vector2 = gs.gebaeude_position("stall_1")
	_pruefe(begrenzt.x >= 70.0 and begrenzt.y <= 690.0, "Ziehen wird auf das Spielfeld begrenzt: ist %s" % str(begrenzt))

	# --- Tor: Hof -> Wildpfad ---
	var tor_wildpfad: Button = hof.tor_knopf("wildpfad")
	if tor_wildpfad != null:
		tor_wildpfad.pressed.emit()
	_pruefe(gs.aktuelles_gebiet() == "wildpfad", "Tor links wechselt zum Wildpfad (ist: %s)" % gs.aktuelles_gebiet())
	root.remove_child(hof)
	hof.free()

	# --- Wildpfad: Rückweg zum Hof, Platzhalter-Aktion Brunnen ---
	var wildpfad: Node2D = _layout_laden("wildpfad")
	if wildpfad != null:
		_pruefe(wildpfad.tor_knopf("hof") != null, "Wildpfad hat einen Rückweg zum Hof")
		var tor_hof: Button = wildpfad.tor_knopf("hof")
		if tor_hof != null:
			tor_hof.pressed.emit()
		_pruefe(gs.aktuelles_gebiet() == "hof", "Rückweg zum Hof klappt (ist: %s)" % gs.aktuelles_gebiet())
		wildpfad._unhandled_input(_mausereignis(true, Vector2(420.0, 420.0)))
		wildpfad._unhandled_input(_mausereignis(false, Vector2(420.0, 420.0)))
		var dialog: Node = wildpfad.offener_dialog()
		_pruefe(dialog != null, "Brunnen öffnet einen Platzhalter-Dialog")
		if dialog != null:
			_pruefe(_dialog_sichtbar(dialog), "Brunnen-Dialog ist sichtbar")
			if dialog.has_method("schliessen"):
				dialog.call("schliessen")
				_pruefe(not _dialog_sichtbar(dialog), "Brunnen-Dialog lässt sich schließen")
		root.remove_child(wildpfad)
		wildpfad.free()

	# --- Stadt: Standard-Dienste, Tippen öffnet Dialog ---
	gs.neues_spiel()
	gs.gebiet_wechseln("stadt")
	var stadt: Node2D = _layout_laden("stadt")
	if stadt != null:
		_pruefe(stadt.gebaeude_anzahl() == 4, "Stadt hat 4 Standard-Dienste (ist: %d)" % stadt.gebaeude_anzahl())
		_pruefe(stadt.gebaeude_anzeige("rathaus_1") != null, "Rathaus wird angezeigt")
		_pruefe(stadt.tor_knopf("hof") != null, "Stadt hat einen Rückweg zum Hof")
		stadt._unhandled_input(_mausereignis(true, Vector2(238.0, 380.0)))
		stadt._unhandled_input(_mausereignis(false, Vector2(238.0, 380.0)))
		var stadt_dialog: Node = stadt.offener_dialog()
		_pruefe(stadt_dialog != null and _dialog_sichtbar(stadt_dialog), "Tippen auf das Rathaus öffnet den Platzhalter-Dialog")
		_pruefe(gs.gebaeude_position("rathaus_1").distance_to(Vector2(238.0, 452.0)) <= 0.01, "Tippen verschiebt das Rathaus nicht")
		if stadt_dialog != null and stadt_dialog.has_method("schliessen"):
			stadt_dialog.call("schliessen")
		root.remove_child(stadt)
		stadt.free()

	# --- Alle Szenen vorhanden ---
	for gebiet: String in ["hof", "wildpfad", "lichtung", "bergwerk", "stadt"]:
		_pruefe(ResourceLoader.exists("res://scenes/world/%s.tscn" % gebiet), "Szene existiert: scenes/world/%s.tscn" % gebiet)
	_pruefe(ResourceLoader.exists("res://scenes/ui/hud.tscn"), "HUD-Szene existiert: scenes/ui/hud.tscn")


func _dialog_sichtbar(dialog: Node) -> bool:
	# Panels können CanvasLayer sein (z. B. das Platzhalter-Panel von Agent 4) oder ein CanvasItem.
	if dialog.has_method("ist_offen"):
		var offen: Variant = dialog.call("ist_offen")
		if typeof(offen) == TYPE_BOOL:
			return bool(offen)
	if dialog is CanvasItem:
		return (dialog as CanvasItem).is_visible_in_tree()
	for kind: Node in dialog.get_children():
		if kind is CanvasItem and (kind as CanvasItem).is_visible_in_tree():
			return true
	return false


func _layout_laden(gebiet_id: String) -> Node2D:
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
	root.add_child(knoten)
	return knoten as Node2D


# --- Synthetische Eingabe-Ereignisse ----------------------------------------

func _mausereignis(gedrueckt: bool, punkt: Vector2) -> InputEventMouseButton:
	var ereignis: InputEventMouseButton = InputEventMouseButton.new()
	ereignis.button_index = MOUSE_BUTTON_LEFT
	ereignis.pressed = gedrueckt
	ereignis.position = punkt
	ereignis.global_position = punkt
	return ereignis


func _mausereignis_motion(punkt: Vector2) -> InputEventMouseMotion:
	var ereignis: InputEventMouseMotion = InputEventMouseMotion.new()
	ereignis.position = punkt
	ereignis.global_position = punkt
	return ereignis


func _touchereignis(index: int, gedrueckt: bool, punkt: Vector2) -> InputEventScreenTouch:
	var ereignis: InputEventScreenTouch = InputEventScreenTouch.new()
	ereignis.index = index
	ereignis.pressed = gedrueckt
	ereignis.position = punkt
	return ereignis


func _dragereignis(index: int, punkt: Vector2) -> InputEventScreenDrag:
	var ereignis: InputEventScreenDrag = InputEventScreenDrag.new()
	ereignis.index = index
	ereignis.position = punkt
	return ereignis
