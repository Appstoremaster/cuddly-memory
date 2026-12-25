extends Node2D
## Basis-Layout für alle Gebiete (Agent 3: Welt, Gebäude-Platzierung, Ausgänge).
##
## Aufbau (Grafik strikt austauschbar):
##   - Hintergrund: eigene Hof-Szene von Agent 2 (res://assets/art/hof/hof_hintergrund.tscn)
##     oder eine klar markierte [PLATZHALTER]-Bühne (Vektorflächen in dieser Datei).
##   - Welt (Y-sortiert nach Fußpunkt): Gebäude/Deko aus GameState.gebaeude_liste(gebiet_id).
##     Grafik NUR über "grafik" aus data/gebaeude.json (Fallback GEBAEUDE_FALLBACK, wenn Daten fehlen).
##   - Tore: aus data/gebiete.json (Fallback GEBIETS_FALLBACK), antippbar, gesperrt = Hinweis.
##   - Platzhalter-Aktionen (Brunnen, Frösche, Run-Start, Stolleneingang): markierte Formen + Dialog.
##   - Tiere: optionale Tierverwaltung von Agent 4 (res://scenes/animals/tier_verwaltung.tscn).
##   - Ziehen: Gebäude/Deko per Maus oder Finger verschieben; Position über
##     GameState.gebaeude_verschieben + SaveManager.speichern.
##
## Startargumente von Main: --gebiet=<id>, --screenshot=<pfad> --frames=N.

const GebaeudeAnzeige = preload("res://scenes/world/gebaeude_anzeige.gd")
const PlatzhalterDialog = preload("res://scenes/world/platzhalter_dialog.gd")
const ZielMarkierung = preload("res://scenes/world/ziel_markierung.gd")

const HOF_HINTERGRUND_SZENE: String = "res://assets/art/hof/hof_hintergrund.tscn"
const TIER_VERWALTUNG_SZENE: String = "res://scenes/animals/tier_verwaltung.tscn"
const PLATZHALTER_PANEL_SZENE: String = "res://scenes/animals/platzhalter_panel.tscn"

## Erlaubter Bereich für Fußpunkte beim Ziehen (X 70..1210, Y 300..690).
const SPIELFELD: Rect2 = Rect2(70.0, 300.0, 1140.0, 390.0)
## Ab dieser Bewegung (Pixel) beginnt das Ziehen; darunter gilt der Druck als Tipp.
const ZIEH_SCHWELLE: float = 9.0
## Schutz vor doppelter Verarbeitung: Touch erzeugt (Projekt-Einstellung) zusätzlich Mausereignisse.
const TOUCH_SCHUTZ_MS: int = 250

const FARBE_RAND: Color = Color("4b372b")
const FARBE_TEXT: Color = Color("4b372b")
const FARBE_PLATZHALTER_SCHATTEN: Color = Color(0.22, 0.16, 0.1, 0.16)

## Gebiet-ID dieses Layouts: "hof", "wildpfad", "lichtung", "bergwerk" oder "stadt".
@export var gebiet_id: String = "hof"
## Nach dem Verschieben sofort speichern (in Prüfskripten abschaltbar).
@export var automatisch_speichern: bool = true

## Rückfall-Daten, falls data/gebiete.json (noch) fehlt. Daten haben immer Vorrang.
const GEBIETS_FALLBACK: Dictionary = {
	"hof": {
		"name": "Hof",
		"ausgaenge": [
			{"seite": "links", "ziel": "wildpfad", "label": "Wildpfad", "quest": ""},
			{"seite": "rechts", "ziel": "stadt", "label": "Stadt", "quest": ""},
			{"seite": "unten", "ziel": "lichtung", "label": "Lichtung", "quest": ""},
		],
	},
	"wildpfad": {
		"name": "Wildpfad",
		"ausgaenge": [{"seite": "oben", "ziel": "hof", "label": "Zum Hof", "quest": ""}],
	},
	"lichtung": {
		"name": "Wildfahrtlichtung",
		"ausgaenge": [{"seite": "oben", "ziel": "hof", "label": "Zum Hof", "quest": ""}],
	},
	"bergwerk": {
		"name": "Bergwerk",
		"ausgaenge": [{"seite": "oben", "ziel": "hof", "label": "Zum Hof", "quest": ""}],
	},
	"stadt": {
		"name": "Stadt",
		"ausgaenge": [{"seite": "oben", "ziel": "hof", "label": "Zum Hof", "quest": ""}],
	},
}

## Rückfall-Gebäude, falls data/gebaeude.json (noch) fehlt oder Felder leer sind.
## Grafikpfade zeigen auf die bestehenden Bausteine aus docs/stil_leitfaden.md.
const GEBAEUDE_FALLBACK: Dictionary = {
	"farmhaus": {"name": "Farmhaus", "kategorie": "haus", "gebiet": "hof", "platzierbar": true, "groesse_px": [360, 280], "grafik": "res://assets/art/gebaeude/farmhaus.tscn"},
	"stall": {"name": "Stall", "kategorie": "stall", "gebiet": "hof", "platzierbar": true, "groesse_px": [330, 290], "grafik": "res://assets/art/gebaeude/stall.tscn"},
	"baum": {"name": "Baum", "kategorie": "deko", "gebiet": "hof", "platzierbar": true, "groesse_px": [230, 230], "grafik": "res://assets/art/deko/baum_comic.gd"},
	"busch": {"name": "Busch", "kategorie": "deko", "gebiet": "hof", "platzierbar": true, "groesse_px": [110, 55], "grafik": "res://assets/art/deko/busch_comic.gd"},
	"zaun": {"name": "Zaun", "kategorie": "deko", "gebiet": "hof", "platzierbar": true, "groesse_px": [150, 70], "grafik": "res://assets/art/deko/zaun_comic.gd"},
	"blumenbeet": {"name": "Blumenbeet", "kategorie": "deko", "gebiet": "hof", "platzierbar": true, "groesse_px": [54, 50], "grafik": "res://assets/art/deko/blumen_comic.gd"},
	"stein": {"name": "Stein", "kategorie": "deko", "gebiet": "hof", "platzierbar": true, "groesse_px": [52, 38], "grafik": "res://assets/art/deko/stein_comic.gd"},
	"heuballen": {"name": "Heuballen", "kategorie": "deko", "gebiet": "hof", "platzierbar": true, "groesse_px": [108, 66], "grafik": "res://assets/art/deko/heuballen_comic.gd"},
	"rathaus": {"name": "Rathaus", "kategorie": "stadt", "gebiet": "stadt", "platzierbar": false, "groesse_px": [240, 220], "grafik": ""},
	"eierladen": {"name": "Eierladen", "kategorie": "stadt", "gebiet": "stadt", "platzierbar": false, "groesse_px": [210, 190], "grafik": ""},
	"ausstatter": {"name": "Ausstatter", "kategorie": "stadt", "gebiet": "stadt", "platzierbar": false, "groesse_px": [210, 190], "grafik": ""},
	"kolosseum": {"name": "Kolosseum", "kategorie": "stadt", "gebiet": "stadt", "platzierbar": false, "groesse_px": [260, 220], "grafik": ""},
}

## Standard-Hof beim ersten Start (nur wenn der Spielstand für den Hof leer ist).
const STANDARD_HOF: Array[Dictionary] = [
	{"typ": "farmhaus", "position": Vector2(300.0, 400.0)},
	{"typ": "stall", "position": Vector2(1000.0, 400.0)},
	{"typ": "baum", "position": Vector2(58.0, 392.0)},
	{"typ": "baum", "position": Vector2(656.0, 304.0)},
	{"typ": "baum", "position": Vector2(1242.0, 330.0)},
	{"typ": "zaun", "position": Vector2(472.0, 446.0)},
	{"typ": "heuballen", "position": Vector2(894.0, 440.0)},
	{"typ": "busch", "position": Vector2(168.0, 676.0)},
	{"typ": "blumenbeet", "position": Vector2(530.0, 404.0)},
	{"typ": "blumenbeet", "position": Vector2(236.0, 602.0)},
	{"typ": "stein", "position": Vector2(466.0, 604.0)},
	{"typ": "stein", "position": Vector2(942.0, 544.0)},
]

## Stadt-Dienste: Platzhalter-Texte für den Dialog (Titel kommt aus data/gebaeude.json).
const DIENST_TEXTE: Dictionary = {
	"rathaus": "[PLATZHALTER] Rathaus: Hier siehst du später deine Statistiken. Gilden folgen in einem späteren Ausbau.",
	"eierladen": "[PLATZHALTER] Eierladen: Hier gibt es später Starter-Eier, Zubehör, Verbesserungen und den Brutkasten-Service.",
	"ausstatter": "[PLATZHALTER] Ausstatter: Hier stellst du später aus Materialien Ausrüstung her (materialbasiert).",
	"kolosseum": "[PLATZHALTER] Kolosseum: Teamwahl und Kämpfe 1 gegen mehrere mit Quest-Aufstieg. Deutlich schwerer als Dungeons, nur manuell, kein Zeitlimit. Belohnung: Gold.",
}
const STADT_REIHENFOLGE: Array[String] = ["rathaus", "eierladen", "ausstatter", "kolosseum"]
const STADT_POSITIONEN: Dictionary = {
	"rathaus": Vector2(238.0, 452.0),
	"eierladen": Vector2(484.0, 486.0),
	"ausstatter": Vector2(756.0, 486.0),
	"kolosseum": Vector2(1048.0, 448.0),
}

## Platzhalter-Aktionen der Arbeits- und Naturgebiete (antippbar, öffnen einen Dialog).
const AKTIONEN: Dictionary = {
	"wildpfad": [
		{"id": "brunnen", "titel": "Brunnen", "form": "brunnen", "rect": Rect2(330, 340, 190, 160),
			"text": "[PLATZHALTER] Brunnen: Hier angelst du später. Beim Angeln sind Eier möglich."},
		{"id": "froesche", "titel": "Frösche", "form": "froesche", "rect": Rect2(760, 500, 220, 110),
			"text": "[PLATZHALTER] Frösche: quak! Sie sitzen später am Wildpfad und geben Hinweise."},
	],
	"lichtung": [
		{"id": "run_start", "titel": "Start der Runs", "form": "run_start", "rect": Rect2(470, 320, 340, 190),
			"text": "[PLATZHALTER] Start der Runs: Bis zu 5 Tiere, 3 Minuten Zeitlimit (später optional 4 Minuten), Miniboss jede 5. Runde, Boss jede 10. Runde."},
	],
	"bergwerk": [
		{"id": "stollen", "titel": "Bergwerk", "form": "stollen", "rect": Rect2(480, 300, 320, 220),
			"text": "[PLATZHALTER] Bergwerk: Arbeitsort für Tiere (z. B. Erz schürfen). Arbeitsanimationen folgen mit Agent 4."},
	],
}

# --- Zustand ----------------------------------------------------------------

var _datum_gebiet: Dictionary = {}
var _ausgaenge: Array[Dictionary] = []
var _hintergrund_knoten: Node2D = null
var _hintergrund_api: Object = null
var _welt: Node2D = null
var _tor_ebene: Node2D = null
var _ziel_markierung: ZielMarkierung = null
var _gebaeude_anzeigen: Dictionary = {}
var _tor_knopf_je_ziel: Dictionary = {}

# Ziehen
var _gezogen: GebaeudeAnzeige = null
var _ziehen_instanz: String = ""
var _ziehen_punkt_start: Vector2 = Vector2.ZERO
var _ziehen_bewegt: bool = false
var _letzter_touch_ms: int = -10000

# Dialog
var _dialog_ebene: CanvasLayer = null
var _dialog: Node = null


# --- Aufbau -----------------------------------------------------------------

func _ready() -> void:
	add_to_group("gebiet_layout")
	_datum_gebiet = _gebiet_daten_eintrag(gebiet_id)
	_ausgaenge = _gebiet_ausgaenge()
	# Standard-Gebäude nur beim ersten Start anlegen (Spielstand leer).
	if gebiet_id == "hof":
		_standard_hof_anlegen()
	elif gebiet_id == "stadt":
		_standard_stadt_anlegen()
	_hintergrund_anlegen()
	_welt = Node2D.new()
	_welt.name = "Welt"
	_welt.y_sort_enabled = true
	add_child(_welt)
	_tor_ebene = Node2D.new()
	_tor_ebene.name = "Tore"
	add_child(_tor_ebene)
	_ziel_markierung = ZielMarkierung.new()
	_ziel_markierung.name = "ZielMarkierung"
	_ziel_markierung.visible = false
	_ziel_markierung.z_index = 60
	add_child(_ziel_markierung)
	_gebaeude_neu_aufbauen()
	_tiere_einbinden()
	_tore_neu_aufbauen()
	EventBus.gebaeude_geaendert.connect(_bei_gebaeude_geaendert)
	EventBus.spielstand_geladen.connect(_bei_spielstand_geladen)
	queue_redraw()


func _hintergrund_anlegen() -> void:
	# Hof: eigene, wiederverwendbare Hintergrund-Szene von Agent 2 (Fußpunkt-Regel, 1280x720).
	# Andere Gebiete: markierte Platzhalter-Bühne aus _draw(). Später einfach eigene Szenen hier einsetzen.
	if gebiet_id != "hof" or not ResourceLoader.exists(HOF_HINTERGRUND_SZENE):
		return
	var szene: PackedScene = load(HOF_HINTERGRUND_SZENE) as PackedScene
	if szene == null:
		return
	var knoten: Node2D = szene.instantiate() as Node2D
	if knoten == null:
		return
	knoten.name = "Hintergrund"
	knoten.z_index = -10
	add_child(knoten)
	_hintergrund_knoten = knoten
	if knoten.has_method("ausgang_position"):
		_hintergrund_api = knoten


func _tiere_einbinden() -> void:
	# Agent 4 liefert die Tierverwaltung als Node2D; sie kommt in den Y-Sort-Bereich.
	if _welt == null or not ResourceLoader.exists(TIER_VERWALTUNG_SZENE):
		return
	var szene: PackedScene = load(TIER_VERWALTUNG_SZENE) as PackedScene
	if szene == null:
		return
	var knoten: Node = szene.instantiate()
	if knoten == null:
		return
	if knoten is Node2D:
		(knoten as Node2D).name = "Tierverwaltung"
	_welt.add_child(knoten)


# --- Standard-Inhalte -------------------------------------------------------

func _standard_hof_anlegen() -> void:
	if not GameState.gebaeude_liste("hof").is_empty():
		return
	for eintrag: Dictionary in STANDARD_HOF:
		GameState.gebaeude_hinzufuegen(str(eintrag["typ"]), "hof", eintrag["position"])


func _standard_stadt_anlegen() -> void:
	if not GameState.gebaeude_liste("stadt").is_empty():
		return
	for typ: String in STADT_REIHENFOLGE:
		var position: Vector2 = STADT_POSITIONEN.get(typ, Vector2(640.0, 470.0))
		GameState.gebaeude_hinzufuegen(typ, "stadt", position)


# --- Datenzugriff (Daten haben Vorrang, Fallback nur bei Lücken) ------------

func _gebiet_daten_eintrag(id: String) -> Dictionary:
	for eintrag: Variant in Datenlader.liste("gebiete", "gebiete"):
		if typeof(eintrag) == TYPE_DICTIONARY and str((eintrag as Dictionary).get("id", "")) == id:
			return eintrag as Dictionary
	return {}


func _gebiets_name(id: String) -> String:
	var eintrag: Dictionary = _gebiet_daten_eintrag(id)
	if not eintrag.is_empty() and str(eintrag.get("name", "")) != "":
		return str(eintrag["name"])
	var fb: Dictionary = GEBIETS_FALLBACK.get(id, {})
	return str(fb.get("name", id.capitalize()))


func _gebiet_ausgaenge() -> Array[Dictionary]:
	var liste: Array[Dictionary] = []
	var aus_daten: Variant = _datum_gebiet.get("ausgaenge", [])
	if typeof(aus_daten) == TYPE_ARRAY and not (aus_daten as Array).is_empty():
		for eintrag: Variant in aus_daten:
			if typeof(eintrag) != TYPE_DICTIONARY:
				continue
			var daten: Dictionary = eintrag
			var ziel: String = str(daten.get("ziel", "")).strip_edges()
			if ziel == "":
				continue
			liste.append({
				"seite": str(daten.get("seite", "tor")),
				"ziel": ziel,
				"label": str(daten.get("label", _gebiets_name(ziel))),
				"quest": str(daten.get("quest", "")),
			})
	else:
		var fb: Dictionary = GEBIETS_FALLBACK.get(gebiet_id, {})
		for eintrag: Variant in fb.get("ausgaenge", []):
			if typeof(eintrag) == TYPE_DICTIONARY:
				liste.append((eintrag as Dictionary).duplicate())
	# Rückweg zum Hof: jede Nicht-Hof-Szene braucht einen Ausgang zum Hof.
	if gebiet_id != "hof":
		var hat_hof: bool = false
		for eintrag: Dictionary in liste:
			if str(eintrag.get("ziel", "")) == "hof":
				hat_hof = true
				break
		if not hat_hof:
			liste.append({"seite": "oben", "ziel": "hof", "label": "Zum Hof", "quest": ""})
	return liste


## Zusammengeführter Gebäude-Datensatz: Daten haben Vorrang, Fallback füllt Lücken.
func _gebaeude_eintrag(typ: String) -> Dictionary:
	var fb: Dictionary = GEBAEUDE_FALLBACK.get(typ, {})
	var daten: Dictionary = Datenlader.eintrag("gebaeude", "gebaeude", typ)
	if daten.is_empty():
		if not fb.is_empty():
			return fb.duplicate(true)
		return {"name": typ.capitalize(), "kategorie": "deko", "groesse_px": [140, 120], "grafik": ""}
	var zusammen: Dictionary = daten.duplicate(true)
	for schluessel: Variant in fb.keys():
		var ersetzen: bool = not zusammen.has(schluessel)
		if not ersetzen:
			var wert: Variant = zusammen[schluessel]
			if typeof(wert) == TYPE_NIL:
				ersetzen = true
			elif typeof(wert) == TYPE_STRING and str(wert) == "":
				ersetzen = true
		if ersetzen:
			zusammen[schluessel] = fb[schluessel]
	return zusammen


func _dienst_text(typ: String, daten: Dictionary) -> String:
	if DIENST_TEXTE.has(typ):
		return str(DIENST_TEXTE[typ])
	if str(daten.get("kategorie", "")) == "stadt" or str(daten.get("gebiet", "")) == "stadt":
		return "[PLATZHALTER] %s: Dieser Stadt-Dienst kommt später." % str(daten.get("name", typ))
	return ""


# --- Gebäude anzeigen, neu aufbauen -----------------------------------------

func _gebaeude_neu_aufbauen() -> void:
	if _welt == null:
		return
	_drag_abbrechen()
	for kind: Node in _welt.get_children():
		if kind.is_in_group("gebaeude_anzeige"):
			_welt.remove_child(kind)
			kind.queue_free()
	_gebaeude_anzeigen.clear()
	for eintrag: Variant in GameState.gebaeude_liste(gebiet_id):
		if typeof(eintrag) != TYPE_DICTIONARY:
			continue
		var daten_eintrag: Dictionary = eintrag
		var instanz_id: String = str(daten_eintrag.get("instanz_id", ""))
		var typ: String = str(daten_eintrag.get("typ", ""))
		if instanz_id == "" or typ == "":
			continue
		var daten: Dictionary = _gebaeude_eintrag(typ)
		var anzeige: GebaeudeAnzeige = GebaeudeAnzeige.new()
		anzeige.einrichten(instanz_id, typ, daten, str(daten.get("grafik", "")), _dienst_text(typ, daten))
		anzeige.position = GameState.gebaeude_position(instanz_id)
		anzeige.add_to_group("gebaeude_anzeige")
		_welt.add_child(anzeige)
		_gebaeude_anzeigen[instanz_id] = anzeige


func _bei_gebaeude_geaendert(_instanz_id: String) -> void:
	if _gezogen != null:
		return
	_gebaeude_neu_aufbauen()


func _bei_spielstand_geladen() -> void:
	if _gezogen != null:
		return
	_gebaeude_neu_aufbauen()
	_tore_neu_aufbauen()


# --- Tore -------------------------------------------------------------------

func _tor_gesperrt(eintrag: Dictionary) -> bool:
	var quest: String = str(eintrag.get("quest", ""))
	if quest != "" and not GameState.quest_abgeschlossen(quest):
		return true
	var ziel: String = str(eintrag.get("ziel", ""))
	if not GameState.ist_gebiet_freigeschaltet(ziel):
		return true
	var ziel_daten: Dictionary = _gebiet_daten_eintrag(ziel)
	var freischaltung: Variant = ziel_daten.get("freischaltung", {})
	if typeof(freischaltung) == TYPE_DICTIONARY:
		var fq: String = str((freischaltung as Dictionary).get("quest", ""))
		if fq != "" and not GameState.quest_abgeschlossen(fq):
			return true
	return false


func _tore_neu_aufbauen() -> void:
	if _tor_ebene == null:
		return
	for kind: Node in _tor_ebene.get_children():
		_tor_ebene.remove_child(kind)
		kind.queue_free()
	_tor_knopf_je_ziel.clear()
	for eintrag: Dictionary in _ausgaenge:
		var knopf: Button = _tor_knopf_bauen(eintrag)
		_tor_ebene.add_child(knopf)
		_tor_knopf_je_ziel[str(eintrag.get("ziel", ""))] = knopf


func _tor_knopf_bauen(eintrag: Dictionary) -> Button:
	var seite: String = str(eintrag.get("seite", "tor"))
	var ziel: String = str(eintrag.get("ziel", ""))
	var label: String = str(eintrag.get("label", _gebiets_name(ziel)))
	var gesperrt: bool = _tor_gesperrt(eintrag)
	var beschriftung: String = label
	match seite:
		"links": beschriftung = "← " + label
		"rechts": beschriftung = label + " →"
		"unten": beschriftung = "↓ " + label
		"oben": beschriftung = "↑ " + label
	if gesperrt:
		beschriftung += " (gesperrt)"
	var knopf: Button = Button.new()
	knopf.name = "Tor_" + ziel
	knopf.text = beschriftung
	knopf.focus_mode = Control.FOCUS_NONE
	knopf.mouse_filter = Control.MOUSE_FILTER_STOP
	knopf.add_theme_font_size_override("font_size", 21)
	knopf.add_theme_color_override("font_color", FARBE_TEXT if not gesperrt else Color("6f6254"))
	knopf.add_theme_color_override("font_hover_color", FARBE_TEXT)
	knopf.add_theme_color_override("font_pressed_color", FARBE_TEXT)
	var rand: Color = FARBE_RAND if not gesperrt else Color("a3917c")
	knopf.add_theme_stylebox_override("normal", _knopf_stil(Color(0.99, 0.94, 0.82, 0.96) if not gesperrt else Color(0.9, 0.86, 0.78, 0.94), rand))
	knopf.add_theme_stylebox_override("hover", _knopf_stil(Color(1.0, 0.97, 0.88, 0.98), FARBE_RAND))
	knopf.add_theme_stylebox_override("pressed", _knopf_stil(Color(0.94, 0.86, 0.7, 0.98), FARBE_RAND))
	knopf.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var groesse: Vector2 = Vector2(242.0, 58.0)
	knopf.size = groesse
	knopf.custom_minimum_size = groesse
	match seite:
		"links":
			var p_links: Vector2 = _ausgang_position("links")
			knopf.position = Vector2(12.0, clampf(p_links.y - 30.0, 130.0, 620.0))
		"rechts":
			var p_rechts: Vector2 = _ausgang_position("rechts")
			knopf.position = Vector2(1268.0 - groesse.x, clampf(p_rechts.y - 30.0, 130.0, 620.0))
		"unten":
			var p_unten: Vector2 = _ausgang_position("unten")
			knopf.position = Vector2(clampf(p_unten.x - groesse.x * 0.5, 20.0, 1260.0 - groesse.x), 594.0)
		"oben":
			knopf.position = Vector2(640.0 - groesse.x * 0.5, 72.0)
		_:
			knopf.position = Vector2(640.0 - groesse.x * 0.5, 540.0)
	knopf.pressed.connect(_bei_tor_gedrueckt.bind(eintrag))
	return knopf


func _bei_tor_gedrueckt(eintrag: Dictionary) -> void:
	var ziel: String = str(eintrag.get("ziel", ""))
	var label: String = str(eintrag.get("label", _gebiets_name(ziel)))
	var quest: String = str(eintrag.get("quest", ""))
	if quest != "" and not GameState.quest_abgeschlossen(quest):
		EventBus.hinweis.emit("Noch gesperrt: %s braucht die Quest „%s“." % [label, quest])
		return
	if not GameState.ist_gebiet_freigeschaltet(ziel):
		EventBus.hinweis.emit("%s ist noch nicht freigeschaltet." % label)
		return
	var ziel_daten: Dictionary = _gebiet_daten_eintrag(ziel)
	var freischaltung: Variant = ziel_daten.get("freischaltung", {})
	if typeof(freischaltung) == TYPE_DICTIONARY:
		var fq: String = str((freischaltung as Dictionary).get("quest", ""))
		if fq != "" and not GameState.quest_abgeschlossen(fq):
			EventBus.hinweis.emit("Noch gesperrt: %s braucht die Quest „%s“." % [label, fq])
			return
	if not GameState.gebiet_wechseln(ziel):
		EventBus.hinweis.emit("Gebietswechsel nicht möglich.")


## Position eines Ausgangs: bevorzugt aus dem Hintergrund (Agent 2), sonst Standardwerte.
func _ausgang_position(seite: String) -> Vector2:
	if _hintergrund_api != null and _hintergrund_api.has_method("ausgang_position"):
		var p: Variant = _hintergrund_api.call("ausgang_position", seite)
		if typeof(p) == TYPE_VECTOR2 and (p as Vector2) != Vector2.ZERO:
			return p as Vector2
	match seite:
		"links": return Vector2(0.0, 505.0)
		"rechts": return Vector2(1280.0, 520.0)
		"unten": return Vector2(640.0, 720.0)
		"oben": return Vector2(640.0, 160.0)
		_: return Vector2(640.0, 600.0)


func _knopf_stil(hintergrund: Color, rand: Color) -> StyleBoxFlat:
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = hintergrund
	stil.border_color = rand
	stil.set_border_width_all(3)
	stil.set_corner_radius_all(16)
	stil.content_margin_left = 12.0
	stil.content_margin_right = 12.0
	stil.content_margin_top = 8.0
	stil.content_margin_bottom = 8.0
	stil.shadow_color = Color(0.2, 0.14, 0.08, 0.22)
	stil.shadow_size = 4
	stil.shadow_offset = Vector2(0.0, 2.0)
	return stil


# --- Dialoge (Stadt-Dienste, Platzhalter-Aktionen) -------------------------

func _dialog_oeffnen(titel: String, text: String) -> void:
	if _dialog_ebene == null:
		_dialog_ebene = CanvasLayer.new()
		_dialog_ebene.name = "DialogEbene"
		_dialog_ebene.layer = 20
		add_child(_dialog_ebene)
	# 1) Platzhalter-Panel von Agent 4 nutzen, wenn es existiert und die Schnittstelle hat.
	if ResourceLoader.exists(PLATZHALTER_PANEL_SZENE):
		if _dialog == null or not is_instance_valid(_dialog):
			var szene: PackedScene = load(PLATZHALTER_PANEL_SZENE) as PackedScene
			if szene != null:
				var panel: Node = szene.instantiate()
				if panel != null and panel.has_method("oeffnen"):
					_dialog_ebene.add_child(panel)
					_dialog = panel
				elif panel != null:
					panel.free()
		if _dialog != null and is_instance_valid(_dialog) and _dialog.has_method("oeffnen"):
			_dialog.call("oeffnen", titel, text)
			return
	# 2) Eigener Fallback-Dialog
	if _dialog == null or not is_instance_valid(_dialog) or not (_dialog is PlatzhalterDialog):
		if _dialog != null and is_instance_valid(_dialog):
			_dialog.queue_free()
		var dialog: PlatzhalterDialog = PlatzhalterDialog.new()
		dialog.name = "PlatzhalterDialog"
		_dialog_ebene.add_child(dialog)
		dialog.geschlossen.connect(_bei_dialog_geschlossen)
		_dialog = dialog
	(_dialog as PlatzhalterDialog).oeffnen(titel, text)


func _bei_dialog_geschlossen() -> void:
	_dialog = null


func _dienst_oeffnen(anzeige: GebaeudeAnzeige) -> void:
	_dialog_oeffnen(anzeige.anzeigename(), anzeige.info_text)


# --- Eingabe: Ziehen und Antippen -------------------------------------------

func _unhandled_input(ereignis: InputEvent) -> void:
	if _welt == null:
		return
	if ereignis is InputEventMouseButton:
		var mb: InputEventMouseButton = ereignis as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if _ist_touch_nachlaeufer():
			return
		if mb.pressed:
			if _ziehen_starten(mb.position):
				_eingabe_verbrauchen()
		else:
			_ziehen_beenden(mb.position)
	elif ereignis is InputEventMouseMotion:
		if _gezogen != null and not _ist_touch_nachlaeufer():
			_ziehen_bewegen((ereignis as InputEventMouseMotion).position)
	elif ereignis is InputEventScreenTouch:
		var st: InputEventScreenTouch = ereignis as InputEventScreenTouch
		if st.index != 0:
			return
		_letzter_touch_ms = Time.get_ticks_msec()
		if st.pressed:
			if _ziehen_starten(st.position):
				_eingabe_verbrauchen()
		else:
			_ziehen_beenden(st.position)
	elif ereignis is InputEventScreenDrag:
		var sd: InputEventScreenDrag = ereignis as InputEventScreenDrag
		if sd.index == 0 and _gezogen != null:
			_ziehen_bewegen(sd.position)


## Markiert das Ereignis als verbraucht, damit es nicht weiterläuft (z. B. zu Tieren darunter).
func _eingabe_verbrauchen() -> void:
	var viewport: Viewport = get_viewport()
	if viewport != null:
		viewport.set_input_as_handled()


## True, wenn gerade ein Touch-Ereignis lief und jetzt das emulierte Mausereignis kommt.
func _ist_touch_nachlaeufer() -> bool:
	return Time.get_ticks_msec() - _letzter_touch_ms < TOUCH_SCHUTZ_MS


## Verarbeitet einen Druck. Gibt true zurück, wenn das Ereignis verbraucht wurde.
func _ziehen_starten(punkt: Vector2) -> bool:
	if _gezogen != null:
		return true
	# Von oben nach unten prüfen: der größte y-Wert liegt in der Y-Sortierung vorn.
	var treffer: GebaeudeAnzeige = null
	var treffer_id: String = ""
	for instanz_id: Variant in _gebaeude_anzeigen.keys():
		var anzeige: GebaeudeAnzeige = _gebaeude_anzeigen[instanz_id]
		if not is_instance_valid(anzeige):
			continue
		if anzeige.trifft(punkt):
			if treffer == null or anzeige.position.y >= treffer.position.y:
				treffer = anzeige
				treffer_id = str(instanz_id)
	if treffer != null:
		_gezogen = treffer
		_ziehen_instanz = treffer_id
		_ziehen_punkt_start = punkt
		_ziehen_bewegt = false
		return true
	# Platzhalter-Aktionen (Brunnen, Frösche, Run-Start, Stollen) öffnen sofort ihren Dialog.
	var aktion: Dictionary = _aktion_treffer(punkt)
	if not aktion.is_empty():
		_dialog_oeffnen(str(aktion.get("titel", "")), str(aktion.get("text", "")))
		return true
	return false


func _ziehen_bewegen(punkt: Vector2) -> void:
	if _gezogen == null or not is_instance_valid(_gezogen):
		return
	if not _ziehen_bewegt:
		if punkt.distance_to(_ziehen_punkt_start) < ZIEH_SCHWELLE:
			return
		_ziehen_bewegt = true
		_gezogen.set_ziehen_aktiv(true)
		if _ziel_markierung != null:
			_ziel_markierung.visible = true
	var ziel: Vector2 = _position_begrenzen(punkt)
	_gezogen.position = ziel
	if _ziel_markierung != null:
		_ziel_markierung.position = ziel
		_ziel_markierung.queue_redraw()


func _ziehen_beenden(punkt: Vector2) -> void:
	if _gezogen == null:
		return
	# Zuerst Bewegung nachziehen, falls der Zeiger ohne Motion-Ereignis sprang.
	if not _ziehen_bewegt and punkt.distance_to(_ziehen_punkt_start) >= ZIEH_SCHWELLE:
		_ziehen_bewegen(punkt)
	var anzeige: GebaeudeAnzeige = _gezogen
	var instanz_id: String = _ziehen_instanz
	var bewegt: bool = _ziehen_bewegt
	var neue_position: Vector2 = anzeige.position
	_gezogen = null
	_ziehen_instanz = ""
	_ziehen_bewegt = false
	if _ziel_markierung != null:
		_ziel_markierung.visible = false
	if not is_instance_valid(anzeige):
		return
	anzeige.set_ziehen_aktiv(false)
	if not bewegt:
		# Tipp ohne Ziehen: Stadt-Dienst öffnet seinen Platzhalter-Dialog, sonst nichts.
		if anzeige.info_text != "":
			_dienst_oeffnen(anzeige)
		return
	if not GameState.gebaeude_verschieben(instanz_id, neue_position):
		return
	# Das Signal gebaeude_geaendert hat die Anzeige bereits neu aufgebaut (siehe _bei_gebaeude_geaendert).
	if automatisch_speichern:
		SaveManager.speichern()
	EventBus.hinweis.emit("Verschoben – Position gespeichert.")


func _drag_abbrechen() -> void:
	if _gezogen != null and is_instance_valid(_gezogen):
		_gezogen.set_ziehen_aktiv(false)
	_gezogen = null
	_ziehen_instanz = ""
	_ziehen_bewegt = false
	if _ziel_markierung != null:
		_ziel_markierung.visible = false


## Begrenzt einen Fußpunkt auf den erlaubten Spielfeldbereich.
func _position_begrenzen(punkt: Vector2) -> Vector2:
	return Vector2(
		clampf(punkt.x, SPIELFELD.position.x, SPIELFELD.end.x),
		clampf(punkt.y, SPIELFELD.position.y, SPIELFELD.end.y)
	)


func _aktion_treffer(punkt: Vector2) -> Dictionary:
	for aktion: Variant in AKTIONEN.get(gebiet_id, []):
		if typeof(aktion) != TYPE_DICTIONARY:
			continue
		var a: Dictionary = aktion
		var rechteck: Rect2 = a["rect"]
		if rechteck.has_point(punkt):
			return a
	return {}


# --- Abfragen für andere Skripte und Prüfungen ------------------------------

func gebaeude_anzeige(instanz_id: String) -> GebaeudeAnzeige:
	if not _gebaeude_anzeigen.has(instanz_id):
		return null
	return _gebaeude_anzeigen[instanz_id] as GebaeudeAnzeige


func gebaeude_anzahl() -> int:
	return _gebaeude_anzeigen.size()


func tor_knopf(ziel: String) -> Button:
	if not _tor_knopf_je_ziel.has(ziel):
		return null
	return _tor_knopf_je_ziel[ziel] as Button


func hintergrund_knoten() -> Node2D:
	return _hintergrund_knoten


func offener_dialog() -> Node:
	if _dialog != null and is_instance_valid(_dialog):
		return _dialog
	return null


# --- Zeichnen: Platzhalter-Bühne und Platzhalter-Formen ---------------------

func _draw() -> void:
	if _hintergrund_knoten != null:
		return
	# Andere Gebiete (oder Hof ohne Hintergrund-Grafik): markierte Platzhalter-Bühne.
	_zeichne_buehne()
	if gebiet_id != "hof":
		_zeichne_platzhalter_formen()


func _zeichne_buehne() -> void:
	# Weite Flächen, damit auch breite Bildschirme (Stretch "expand") gefüllt sind.
	draw_rect(Rect2(-900.0, -20.0, 3080.0, 240.0), Color("d3e6ee"))
	draw_rect(Rect2(-900.0, 110.0, 3080.0, 120.0), Color("eef2df"))
	draw_colored_polygon(_ellipse_punkte(Vector2(180.0, 196.0), 620.0, 96.0, 40), Color("c8dcc0"))
	draw_colored_polygon(_ellipse_punkte(Vector2(1080.0, 204.0), 640.0, 92.0, 40), Color("c8dcc0"))
	draw_colored_polygon(_ellipse_punkte(Vector2(620.0, 226.0), 780.0, 84.0, 44), Color("b3cfa6"))
	draw_rect(Rect2(-900.0, 214.0, 3080.0, 560.0), Color("c8da97"))
	draw_rect(Rect2(-900.0, 430.0, 3080.0, 340.0), Color("a9c983"))
	draw_colored_polygon(_ellipse_punkte(Vector2(300.0, 560.0), 360.0, 130.0, 40), Color(1.0, 0.96, 0.72, 0.14))
	draw_colored_polygon(_ellipse_punkte(Vector2(960.0, 400.0), 320.0, 110.0, 40), Color(1.0, 0.96, 0.72, 0.1))
	# Wege von der Mitte zu den Ausgängen
	for eintrag: Dictionary in _ausgaenge:
		var seite: String = str(eintrag.get("seite", "tor"))
		var ziel_pos: Vector2 = _ausgang_position(seite)
		var start: Vector2 = Vector2(640.0, 556.0)
		var ende: Vector2 = Vector2(clampf(ziel_pos.x, -80.0, 1360.0), clampf(ziel_pos.y, 180.0, 770.0))
		if ende.distance_to(start) < 60.0:
			ende = Vector2(640.0, 180.0)
		var kontrolle: Vector2 = Vector2(lerpf(start.x, ende.x, 0.45), lerpf(start.y, ende.y, 0.78) + 34.0)
		var punkte: PackedVector2Array = _bezier_punkte(start, kontrolle, ende, 18)
		draw_colored_polygon(_band(punkte, 86.0), Color("e5d5b3"))
		draw_colored_polygon(_band(punkte, 58.0), Color(1.0, 0.97, 0.86, 0.26))
	# Kennzeichnung als Platzhalter-Bühne
	var text: String = "[PLATZHALTER] Bühne: %s" % _gebiets_name(gebiet_id)
	draw_string(ThemeDB.fallback_font, Vector2(24.0, 106.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.3, 0.22, 0.16, 0.72))


func _zeichne_platzhalter_formen() -> void:
	for aktion: Variant in AKTIONEN.get(gebiet_id, []):
		if typeof(aktion) != TYPE_DICTIONARY:
			continue
		var a: Dictionary = aktion
		var r: Rect2 = a["rect"]
		match str(a.get("form", "")):
			"brunnen": _zeichne_brunnen(r)
			"froesche": _zeichne_froesche(r)
			"run_start": _zeichne_run_start(r)
			"stollen": _zeichne_stollen(r)
		_text_zentriert(Vector2(r.position.x + r.size.x * 0.5, r.position.y + r.size.y + 18.0), "[PLATZHALTER]", 14, Color(0.32, 0.24, 0.18, 0.85))


func _zeichne_brunnen(r: Rect2) -> void:
	var basis: Vector2 = Vector2(r.position.x + r.size.x * 0.5, r.position.y + r.size.y - 30.0)
	draw_colored_polygon(_ellipse_punkte(basis + Vector2(10.0, 6.0), 66.0, 20.0, 26), FARBE_PLATZHALTER_SCHATTEN)
	var koerper: PackedVector2Array = PackedVector2Array([
		Vector2(basis.x - 52.0, basis.y - 54.0), Vector2(basis.x + 52.0, basis.y - 54.0),
		Vector2(basis.x + 56.0, basis.y), Vector2(basis.x - 56.0, basis.y),
	])
	_form(koerper, Color("b6ada0"))
	_form(_ellipse_punkte(Vector2(basis.x, basis.y - 54.0), 52.0, 16.0, 24), Color("9a9184"), FARBE_RAND, 2.6)
	draw_colored_polygon(_ellipse_punkte(Vector2(basis.x, basis.y - 54.0), 40.0, 11.0, 22), Color("7fc0da"))
	for seite: float in [-44.0, 44.0]:
		var pfosten: Rect2 = Rect2(basis.x + seite - 5.0, basis.y - 134.0, 10.0, 82.0)
		draw_rect(pfosten, Color("a86b3d"))
		draw_rect(pfosten, FARBE_RAND, false, 2.2, true)
	var dach: PackedVector2Array = PackedVector2Array([
		Vector2(basis.x - 66.0, basis.y - 126.0), Vector2(basis.x - 30.0, basis.y - 162.0),
		Vector2(basis.x + 30.0, basis.y - 162.0), Vector2(basis.x + 66.0, basis.y - 126.0),
	])
	_form(dach, Color("c96e56"))


func _zeichne_froesche(r: Rect2) -> void:
	var basis: Vector2 = Vector2(r.position.x, r.position.y + r.size.y - 30.0)
	for i: int in 3:
		var p: Vector2 = basis + Vector2(36.0 + float(i) * 68.0, -float(i % 2) * 10.0)
		_form(_ellipse_punkte(p + Vector2(0.0, 4.0), 30.0, 9.0, 18), Color("7ab274"), Color("47663f"), 2.2)
		_form(_ellipse_punkte(p + Vector2(0.0, -8.0), 18.0, 12.5, 18), Color("8fc46a"), FARBE_RAND, 2.4)
		for auge: float in [-8.0, 8.0]:
			draw_circle(p + Vector2(auge, -20.0), 5.5, Color("fdf6e0"))
			draw_circle(p + Vector2(auge, -20.0), 5.5, FARBE_RAND, false, 2.0, true)
			draw_circle(p + Vector2(auge + 1.0, -20.0), 2.2, Color("33221a"))


func _zeichne_run_start(r: Rect2) -> void:
	var mitte: Vector2 = Vector2(r.position.x + r.size.x * 0.5, r.position.y + r.size.y - 44.0)
	draw_colored_polygon(_ellipse_punkte(mitte + Vector2(0.0, 10.0), 132.0, 40.0, 30), FARBE_PLATZHALTER_SCHATTEN)
	_form(_ellipse_punkte(mitte, 120.0, 38.0, 30), Color("e5d5b3"))
	_form(_ellipse_punkte(mitte, 78.0, 24.0, 26), Color("f6e8ca"), Color("c3a980"), 2.4)
	for seite: float in [-86.0, 86.0]:
		var pfosten: Rect2 = Rect2(mitte.x + seite - 8.0, mitte.y - 150.0, 16.0, 150.0)
		draw_rect(pfosten, Color("b97a45"))
		draw_rect(pfosten, FARBE_RAND, false, 2.8, true)
	var balken: Rect2 = Rect2(mitte.x - 98.0, mitte.y - 166.0, 196.0, 20.0)
	draw_rect(balken, Color("c58b52"))
	draw_rect(balken, FARBE_RAND, false, 2.8, true)
	var fahne: PackedVector2Array = PackedVector2Array([
		Vector2(mitte.x, mitte.y - 166.0), Vector2(mitte.x, mitte.y - 206.0), Vector2(mitte.x + 46.0, mitte.y - 186.0),
	])
	_form(fahne, Color("d67c5e"), FARBE_RAND, 2.6)


func _zeichne_stollen(r: Rect2) -> void:
	var mitte: Vector2 = Vector2(r.position.x + r.size.x * 0.5, r.position.y + r.size.y - 16.0)
	draw_colored_polygon(_ellipse_punkte(mitte + Vector2(0.0, 2.0), 150.0, 24.0, 26), FARBE_PLATZHALTER_SCHATTEN)
	var berg: PackedVector2Array = PackedVector2Array([
		Vector2(mitte.x - 150.0, mitte.y), Vector2(mitte.x - 66.0, mitte.y - 150.0),
		Vector2(mitte.x + 8.0, mitte.y - 196.0), Vector2(mitte.x + 84.0, mitte.y - 132.0), Vector2(mitte.x + 150.0, mitte.y),
	])
	_form(berg, Color("aaa49b"))
	var bogen: PackedVector2Array = PackedVector2Array([Vector2(mitte.x - 46.0, mitte.y)])
	for i: int in 13:
		var winkel: float = PI + PI * float(i) / 12.0
		bogen.append(Vector2(mitte.x + cos(winkel) * 46.0, mitte.y - 62.0 + sin(winkel) * 62.0))
	bogen.append(Vector2(mitte.x + 46.0, mitte.y))
	_form(bogen, Color("4b372b"))
	for seite: float in [-34.0, 34.0]:
		var stempel: Rect2 = Rect2(mitte.x + seite - 7.0, mitte.y - 96.0, 14.0, 96.0)
		draw_rect(stempel, Color("b97a45"))
		draw_rect(stempel, FARBE_RAND, false, 2.4, true)
	var quer: Rect2 = Rect2(mitte.x - 46.0, mitte.y - 104.0, 92.0, 16.0)
	draw_rect(quer, Color("c58b52"))
	draw_rect(quer, FARBE_RAND, false, 2.4, true)


# --- Zeichen-Helfer ---------------------------------------------------------

func _form(punkte: PackedVector2Array, fuell: Color, kontur: Color = FARBE_RAND, breite: float = 3.0) -> void:
	if punkte.size() < 3:
		return
	draw_colored_polygon(punkte, fuell)
	if breite > 0.0:
		var linie: PackedVector2Array = punkte.duplicate()
		linie.append(linie[0])
		draw_polyline(linie, kontur, breite, true)


func _ellipse_punkte(mitte: Vector2, rx: float, ry: float, segmente: int = 28) -> PackedVector2Array:
	var punkte: PackedVector2Array = PackedVector2Array()
	for i: int in segmente:
		var winkel: float = TAU * float(i) / float(segmente)
		punkte.append(mitte + Vector2(cos(winkel) * rx, sin(winkel) * ry))
	return punkte


func _bezier_punkte(start: Vector2, kontrolle: Vector2, ende: Vector2, schritte: int = 16) -> PackedVector2Array:
	var punkte: PackedVector2Array = PackedVector2Array()
	for i: int in schritte + 1:
		var t: float = float(i) / float(schritte)
		var u: float = 1.0 - t
		punkte.append(start * (u * u) + kontrolle * (2.0 * u * t) + ende * (t * t))
	return punkte


## Breites Band entlang einer Punktfolge (einfache Normalenverschiebung).
func _band(punkte: PackedVector2Array, breite: float) -> PackedVector2Array:
	var links: PackedVector2Array = PackedVector2Array()
	var rechts: PackedVector2Array = PackedVector2Array()
	var halb: float = breite * 0.5
	for i: int in punkte.size():
		var vorher: Vector2 = punkte[maxi(i - 1, 0)]
		var nachher: Vector2 = punkte[mini(i + 1, punkte.size() - 1)]
		var richtung: Vector2 = (nachher - vorher)
		if richtung.length() < 0.001:
			richtung = Vector2.DOWN
		richtung = richtung.normalized()
		var normal: Vector2 = Vector2(-richtung.y, richtung.x)
		links.append(punkte[i] + normal * halb)
		rechts.append(punkte[i] - normal * halb)
	rechts.reverse()
	links.append_array(rechts)
	return links


func _text_zentriert(mitte_unten: Vector2, text: String, groesse: int, farbe: Color) -> void:
	var font: Font = ThemeDB.fallback_font
	var masse: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse)
	draw_string(font, Vector2(mitte_unten.x - masse.x * 0.5, mitte_unten.y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, farbe)
