extends Node
## Hauptszene und Gebiets-Router (Agent 1).
## Aufgaben:
## - Spielstand laden oder neu starten
## - Gebiet anzeigen: res://scenes/world/<gebiet>.tscn, sonst grauer Platzhalter
## - HUD anzeigen: res://scenes/ui/hud.tscn, sonst einfache Platzhalter-Navigation
## - Speichern bei Pause/Beenden, Offline-Zeit bei Resume
## - Testhilfen über Startargumente (nach "--"):
##     --gebiet=stadt            startet in einem Gebiet
##     --szene=res://...         lädt nur diese Szene (z. B. Stiltest), ohne Spielstand
##     --screenshot=<pfad.png>   speichert nach --frames=N Bildern einen Screenshot und beendet
##     --frames=N                Anzahl Bilder bis zum Screenshot (Standard 20)
##     --bleiben                 nicht beenden nach dem Screenshot

## Gebiets-Szenen laut docs/welt_topologie.md.
const GEBIETS_SZENEN: Dictionary = {
	"hof": "res://scenes/world/hof.tscn",
	"stadt": "res://scenes/world/stadt.tscn",
	"kolosseum": "res://scenes/world/kolosseum.tscn",
	"waldsee": "res://scenes/world/waldsee.tscn",
	"kreuzung": "res://scenes/world/kreuzung.tscn",
	"sackgasse": "res://scenes/world/sackgasse.tscn",
	"nordpfad": "res://scenes/world/nordpfad.tscn",
	"waldlichtung": "res://scenes/world/waldlichtung.tscn",
	"westland": "res://scenes/world/westland.tscn",
}
const GEBIETS_NAMEN: Dictionary = {
	"hof": "Hof",
	"stadt": "Stadt",
	"kolosseum": "Kolosseum",
	"waldsee": "Waldsee",
	"kreuzung": "Kreuzung",
	"nordpfad": "Nordpfad",
	"sackgasse": "Ressourcenlager",
	"waldlichtung": "Waldlichtung",
	"westland": "Unbenanntes Land",
}
const HUD_SZENE: String = "res://scenes/ui/hud.tscn"
const AUTOSAVE_SEKUNDEN: float = 30.0
const SANDBOX_GEBIETE: Array[String] = ["hof", "stadt", "kolosseum", "waldsee", "kreuzung", "nordpfad", "sackgasse", "waldlichtung", "westland"]
## Idle-Sammelplaetze (Runde 4): Erträge werden im Hintergrund jede Sekunde gutgeschrieben.
const SammelLogik = preload("res://scripts/runs/sammel_logik.gd")
const SAMMEL_TAKT_SEKUNDEN: float = 1.0
var _sammel_puffer: float = 0.0

@onready var welt: Node2D = $Welt
@onready var ui_ebene: CanvasLayer = $UiEbene
@onready var autosave_timer: Timer = $AutosaveTimer

var _gebiet_knoten: Node = null
var _hud_knoten: Node = null
var _nur_einzel_szene: bool = false
var _screenshot_pfad: String = ""
var _screenshot_nach_frames: int = -1
var _screenshot_danach_beenden: bool = true
var _frames_gezaehlt: int = 0


func _ready() -> void:
	var argumente: Dictionary = _start_argumente()
	_screenshot_pfad = str(argumente.get("screenshot", ""))
	_screenshot_danach_beenden = not argumente.has("bleiben")
	if argumente.has("screenshot"):
		_screenshot_nach_frames = int(str(argumente.get("frames", "20")))
	EventBus.gebiet_gewechselt.connect(_bei_gebiet_gewechselt)
	if argumente.has("szene"):
		_nur_einzel_szene = true
		_lade_einzel_szene(str(argumente["szene"]))
		return
	var frisches_spiel: bool = false
	if SaveManager.laden():
		if GameState.letzter_offline_gewinn_sekunden > 0:
			EventBus.hinweis.emit("Willkommen zurück! Offline-Zeit: %d s" % GameState.letzter_offline_gewinn_sekunden)
	else:
		GameState.neues_spiel()
		frisches_spiel = true
	# Prototyp: Starttrio (Katze, Ziege, Ente) und Startvorräte aus data/kurven.json ergänzen.
	GameState.prototyp_start_anwenden(frisches_spiel)
	var start_gebiet: String = str(argumente.get("gebiet", ""))
	if start_gebiet != "":
		GameState.gebiet_wechseln(start_gebiet)
	_hud_anlegen()
	_gebiet_anzeigen(GameState.aktuelles_gebiet())
	autosave_timer.wait_time = AUTOSAVE_SEKUNDEN
	autosave_timer.timeout.connect(_autosave)
	autosave_timer.start()


func _process(delta: float) -> void:
	# Sammelplaetze (Runde 4): Tiere sammeln im Hintergrund automatisch (nur im normalen Spiel).
	if not _nur_einzel_szene:
		_sammel_puffer += delta
		if _sammel_puffer >= SAMMEL_TAKT_SEKUNDEN:
			var schritt: float = _sammel_puffer
			_sammel_puffer = 0.0
			SammelLogik.anwenden(GameState, schritt)
	if _screenshot_nach_frames < 0:
		return
	_frames_gezaehlt += 1
	if _frames_gezaehlt < _screenshot_nach_frames:
		return
	_screenshot_nach_frames = -1
	await RenderingServer.frame_post_draw
	var bild: Image = get_viewport().get_texture().get_image()
	if bild == null:
		push_error("Main: Screenshot fehlgeschlagen (kein Bild).")
	else:
		var ordner: String = _screenshot_pfad.get_base_dir()
		if ordner != "" and not DirAccess.dir_exists_absolute(ordner):
			DirAccess.make_dir_recursive_absolute(ordner)
		var fehler: int = bild.save_png(_screenshot_pfad)
		if fehler != OK:
			push_error("Main: Screenshot nicht speicherbar: %s (Fehler %d)" % [_screenshot_pfad, fehler])
		else:
			print("SCREENSHOT_OK " + _screenshot_pfad)
	if _screenshot_danach_beenden:
		get_tree().quit()


## Desktop: Escape verhält sich wie die Android-Zurück-Taste (Panel schließen, sonst zurück in den Hof).
func _unhandled_input(event: InputEvent) -> void:
	if _nur_einzel_szene or _ist_modal_offen():
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if GameState.aktuelles_gebiet() != "hof":
			get_viewport().set_input_as_handled()
			gebiet_wechseln("hof")


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			if not _nur_einzel_szene:
				SaveManager.speichern()
		NOTIFICATION_APPLICATION_RESUMED:
			if not _nur_einzel_szene:
				_bei_resume()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			# Android-Zurück-Taste: offene Panels schließen sich selbst (sie sind Kinder von Main und
			# bekommen die Nachricht nach Main). Ist ein Panel offen, darf Main nicht zusätzlich
			# das Gebiet wechseln. Sonst: vom Gebiet zurück in den Hof, nicht beenden.
			if _nur_einzel_szene or _ist_modal_offen():
				return
			if GameState.aktuelles_gebiet() != "hof":
				GameState.gebiet_wechseln("hof")
		NOTIFICATION_WM_CLOSE_REQUEST:
			if not _nur_einzel_szene:
				SaveManager.speichern()
			get_tree().quit()


# --- Schnittstelle für andere Agenten ---------------------------------------

## Wechselt das Gebiet über den GameState (löst gebiet_gewechselt aus).
func gebiet_wechseln(gebiet_id: String) -> bool:
	return GameState.gebiet_wechseln(gebiet_id)


## Zeigt direkt ein Gebiet an, ohne den GameState zu ändern (z. B. Vorschau).
func zeige_gebiet(gebiet_id: String) -> void:
	_gebiet_anzeigen(gebiet_id)


func aktueller_gebiet_knoten() -> Node:
	return _gebiet_knoten


func hud_knoten() -> Node:
	return _hud_knoten


# --- Intern -----------------------------------------------------------------

func _bei_gebiet_gewechselt(gebiet_id: String) -> void:
	if not _nur_einzel_szene:
		SaveManager.speichern()
	_gebiet_anzeigen(gebiet_id)


func _gebiet_anzeigen(gebiet_id: String) -> void:
	if _gebiet_knoten != null and is_instance_valid(_gebiet_knoten):
		_gebiet_knoten.queue_free()
		_gebiet_knoten = null
	var pfad: String = str(GEBIETS_SZENEN.get(gebiet_id, ""))
	var szene: PackedScene = null
	if pfad != "" and ResourceLoader.exists(pfad):
		szene = load(pfad) as PackedScene
	if szene != null:
		_gebiet_knoten = szene.instantiate()
	else:
		_gebiet_knoten = _platzhalter_gebiet(gebiet_id)
	_gebiet_knoten.name = "Gebiet_" + gebiet_id
	welt.add_child(_gebiet_knoten)


func _hud_anlegen() -> void:
	if _hud_knoten != null and is_instance_valid(_hud_knoten):
		return
	if ResourceLoader.exists(HUD_SZENE):
		var szene: PackedScene = load(HUD_SZENE) as PackedScene
		if szene != null:
			_hud_knoten = szene.instantiate()
			ui_ebene.add_child(_hud_knoten)
			return
	_hud_knoten = _platzhalter_navigation()
	ui_ebene.add_child(_hud_knoten)


func _platzhalter_gebiet(gebiet_id: String) -> Node2D:
	var wurzel: Node2D = Node2D.new()
	wurzel.name = "PlatzhalterGebiet"
	var hintergrund: ColorRect = ColorRect.new()
	hintergrund.name = "Hintergrund"
	hintergrund.color = Color(0.86, 0.82, 0.72)
	hintergrund.position = Vector2(-2000.0, -2000.0)
	hintergrund.size = Vector2(6000.0, 4000.0)
	wurzel.add_child(hintergrund)
	var beschriftung: Label = Label.new()
	beschriftung.name = "Beschriftung"
	beschriftung.text = "[PLATZHALTER]\nGebiet: %s" % str(GEBIETS_NAMEN.get(gebiet_id, gebiet_id))
	beschriftung.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	beschriftung.position = Vector2(390.0, 280.0)
	beschriftung.size = Vector2(500.0, 120.0)
	beschriftung.add_theme_font_size_override("font_size", 36)
	beschriftung.add_theme_color_override("font_color", Color(0.25, 0.2, 0.15))
	wurzel.add_child(beschriftung)
	return wurzel


func _platzhalter_navigation() -> Node:
	var leiste: PanelContainer = PanelContainer.new()
	leiste.name = "PlatzhalterNavigation"
	leiste.position = Vector2(16.0, 640.0)
	leiste.size = Vector2(1248.0, 64.0)
	var reihe: HBoxContainer = HBoxContainer.new()
	reihe.name = "Knoepfe"
	reihe.alignment = BoxContainer.ALIGNMENT_CENTER
	reihe.add_theme_constant_override("separation", 12)
	leiste.add_child(reihe)
	for gebiet_id: String in SANDBOX_GEBIETE:
		var knopf: Button = Button.new()
		knopf.name = "Knopf_" + gebiet_id
		knopf.text = str(GEBIETS_NAMEN.get(gebiet_id, gebiet_id))
		knopf.custom_minimum_size = Vector2(190.0, 48.0)
		knopf.add_theme_font_size_override("font_size", 20)
		knopf.pressed.connect(gebiet_wechseln.bind(gebiet_id))
		reihe.add_child(knopf)
	return leiste


func _lade_einzel_szene(pfad: String) -> void:
	if pfad == "" or not ResourceLoader.exists(pfad):
		push_error("Main: Szene nicht gefunden: " + pfad)
		return
	var szene: PackedScene = load(pfad) as PackedScene
	if szene == null:
		push_error("Main: Szene nicht ladbar: " + pfad)
		return
	_gebiet_knoten = szene.instantiate()
	_gebiet_knoten.name = "EinzelSzene"
	welt.add_child(_gebiet_knoten)


func _autosave() -> void:
	if _nur_einzel_szene:
		return
	SaveManager.speichern()


## True, wenn ein Panel im Baum offen ist (Knoten mit Methode ist_offen() liefert true).
func _ist_modal_offen() -> bool:
	return _knoten_ist_offen(self)


func _knoten_ist_offen(knoten: Node) -> bool:
	if knoten.has_method("ist_offen"):
		var offen: Variant = knoten.call("ist_offen")
		if typeof(offen) == TYPE_BOOL and bool(offen):
			return true
	for kind: Node in knoten.get_children():
		if _knoten_ist_offen(kind):
			return true
	return false


func _bei_resume() -> void:
	var jetzt: int = Zeitquelle.jetzt_utc()
	var zuletzt: int = int(GameState.daten.get("zuletzt_gesehen_utc", jetzt))
	var marke: int = int(GameState.daten.get("uhr_marke_utc", zuletzt))
	var ergebnis: Dictionary = Zeitquelle.offline_berechnen(jetzt, zuletzt, marke)
	var sekunden: int = int(ergebnis["sekunden"])
	if sekunden > 0:
		var neue_marke: int = int(ergebnis["neue_marke_utc"])
		GameState.daten["uhr_marke_utc"] = neue_marke
		GameState.daten["zuletzt_gesehen_utc"] = maxi(zuletzt, neue_marke)
		GameState.offline_gutschreiben(sekunden)
		EventBus.hinweis.emit("Willkommen zurück! Offline-Zeit: %d s" % sekunden)


func _start_argumente() -> Dictionary:
	var ergebnis: Dictionary = {}
	for argument: String in OS.get_cmdline_user_args():
		if not argument.begins_with("--"):
			continue
		var text: String = argument.substr(2)
		var trenner: int = text.find("=")
		if trenner >= 0:
			ergebnis[text.substr(0, trenner)] = text.substr(trenner + 1)
		else:
			ergebnis[text] = "1"
	return ergebnis
