extends CanvasLayer
## Gemeinsame Basis der Runde-4-Panels (Guide, Run-Setup, Run, Sammeln).
## Schnittstelle: docs/schnittstellen_runs.md Abschnitt 4.
## Nur Control-Formen (StyleBoxFlat) und Text; kein Polygon2D, kein _draw().
## Panels sind modal: Hintergrund blockiert Taps, Schließen über X / Knopf / Escape / Android-Zurück.
## Run-/Sammel-Logik wird über die Skripte in res://scripts/runs/ geladen (Fallbacks, falls Datei fehlt).

signal geschlossen

const FARBE_PANEL: Color = Color(0.99, 0.95, 0.86, 0.97)
const FARBE_RAND: Color = Color("7a4a2c")
const FARBE_TEXT: Color = Color("4b372b")
const FARBE_TEXT_WEICH: Color = Color("7a5a44")
const FARBE_AKZENT: Color = Color("b0552f")
const FARBE_ABDUNKLUNG: Color = Color(0.16, 0.11, 0.07, 0.42)
const FARBE_KNOPF: Color = Color(0.99, 0.94, 0.82, 0.97)
const FARBE_KNOPF_HELL: Color = Color(1.0, 0.97, 0.88, 0.98)
const FARBE_KNOPF_DRUCK: Color = Color(0.94, 0.8, 0.56, 0.99)
const FARBE_GEWAEHLT: Color = Color(0.84, 0.93, 0.72, 0.99)
const FARBE_GEWAEHLT_RAND: Color = Color("4f7a3a")

const RUN_SKRIPT_PFAD: String = "res://scripts/runs/run_autobattler.gd"
const SAMMEL_SKRIPT_PFAD: String = "res://scripts/runs/sammel_logik.gd"
## Fallback, falls data/runs.json und das Run-Skript (noch) fehlen.
const RUN_GEBIETE_FALLBACK: Array[Dictionary] = [
	{"id": "waldlichtung", "name": "Waldlichtung", "beschreibung": "Ausgewogen."},
	{"id": "kreuzung", "name": "Wald-Kreuzung", "beschreibung": "Mehr Begegnungen, mehr Punkte."},
	{"id": "sackgasse", "name": "Ressourcenlager", "beschreibung": "Mehr Rohstoffe."},
]
const SAMMEL_FALLBACK: Dictionary = {
	"holzfaellerlager": {"name": "Holzfällerlager", "ressource": "holz", "ertrag_pro_tier_minute": 2.0},
	"erzmine": {"name": "Erzmine", "ressource": "erz", "ertrag_pro_tier_minute": 1.5},
	"steinbruch": {"name": "Steinbruch", "ressource": "stein", "ertrag_pro_tier_minute": 2.0},
}
const RESSOURCEN_NAMEN: Dictionary = {"holz": "Holz", "erz": "Erz", "stein": "Stein", "gold": "Gold"}
const SPOT_REIHENFOLGE: Array[String] = ["holzfaellerlager", "erzmine", "steinbruch"]

## In Prüfskripten abschaltbar (Welt-Layout reicht seinen Wert an die Panels durch).
var automatisch_speichern: bool = true
var _gebaut: bool = false
var _wurzel: Control = null
var _tafel: PanelContainer = null
var _titel_label: Label = null
var _spalte: VBoxContainer = null


func _ready() -> void:
	layer = 22
	_bauen()
	if _wurzel != null:
		_wurzel.visible = false


func _bauen() -> void:
	if _gebaut:
		return
	_gebaut = true
	_wurzel = Control.new()
	_wurzel.name = "Wurzel"
	_wurzel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_wurzel.mouse_filter = Control.MOUSE_FILTER_STOP
	_wurzel.visible = false
	add_child(_wurzel)
	var abdunklung: ColorRect = ColorRect.new()
	abdunklung.name = "Abdunklung"
	abdunklung.color = FARBE_ABDUNKLUNG
	abdunklung.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	abdunklung.mouse_filter = Control.MOUSE_FILTER_STOP
	abdunklung.gui_input.connect(_bei_abdunklung_eingabe)
	_wurzel.add_child(abdunklung)
	var mitte: CenterContainer = CenterContainer.new()
	mitte.name = "Mitte"
	mitte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mitte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wurzel.add_child(mitte)
	_tafel = PanelContainer.new()
	_tafel.name = "Tafel"
	_tafel.mouse_filter = Control.MOUSE_FILTER_STOP
	_tafel.add_theme_stylebox_override("panel", _panel_stil())
	mitte.add_child(_tafel)
	_spalte = VBoxContainer.new()
	_spalte.name = "Inhalt"
	_spalte.add_theme_constant_override("separation", 12)
	_tafel.add_child(_spalte)
	var kopf: HBoxContainer = HBoxContainer.new()
	kopf.name = "Kopf"
	kopf.add_theme_constant_override("separation", 10)
	_spalte.add_child(kopf)
	_titel_label = Label.new()
	_titel_label.name = "Titel"
	_titel_label.text = ""
	_titel_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_titel_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_titel_label.add_theme_font_size_override("font_size", 28)
	_titel_label.add_theme_color_override("font_color", FARBE_TEXT)
	kopf.add_child(_titel_label)
	var x_knopf: Button = _knopf("X", Vector2(52.0, 52.0))
	x_knopf.name = "SchliessenX"
	x_knopf.pressed.connect(_bei_schliessen_anfrage)
	kopf.add_child(x_knopf)
	_inhalt_bauen(_spalte)


## Von den Unterklassen gefüllt (Titel/Inhalt). Wird einmal beim Aufbau aufgerufen.
func _inhalt_bauen(_eltern: VBoxContainer) -> void:
	pass


## Von den Unterklassen gefüllt: Anzeige aus GameState/Battler aktualisieren.
func _aktualisieren() -> void:
	pass


## Wird nach dem Schließen aufgerufen (z. B. Auswahl zurücksetzen).
func _bei_geschlossen() -> void:
	pass


## Schließen über X, Escape oder Android-Zurück (von RunPanel überschreibbar).
func _bei_schliessen_anfrage() -> void:
	schliessen()


func _oeffnen_grundlegend(titel: String, breite: float, hoehe: float = 0.0) -> void:
	_bauen()
	_titel_label.text = titel
	_tafel.custom_minimum_size = Vector2(breite, hoehe)
	_wurzel.visible = true
	_wurzel.move_to_front()
	_aktualisieren()


func ist_offen() -> bool:
	return _gebaut and _wurzel != null and _wurzel.visible


func schliessen() -> void:
	if not ist_offen():
		return
	_wurzel.visible = false
	_bei_geschlossen()
	geschlossen.emit()


func _input(ereignis: InputEvent) -> void:
	if not ist_offen():
		return
	if ereignis is InputEventKey:
		var taste: InputEventKey = ereignis as InputEventKey
		if taste.pressed and not taste.echo and (taste.keycode == KEY_ESCAPE or taste.physical_keycode == KEY_ESCAPE):
			_bei_schliessen_anfrage()
			get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and ist_offen():
		_bei_schliessen_anfrage()


func _bei_abdunklung_eingabe(ereignis: InputEvent) -> void:
	if ereignis is InputEventMouseButton:
		var maus: InputEventMouseButton = ereignis as InputEventMouseButton
		if maus.pressed and maus.button_index == MOUSE_BUTTON_LEFT:
			_bei_schliessen_anfrage()
	elif ereignis is InputEventScreenTouch and (ereignis as InputEventScreenTouch).pressed:
		_bei_schliessen_anfrage()


# --- Bausteine --------------------------------------------------------------

func _text_label(text: String, groesse: int, wraps: bool = false) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", groesse)
	label.add_theme_color_override("font_color", FARBE_TEXT)
	if wraps:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label


## Normaler Knopf (48+ px hoch für Touch).
func _knopf(text: String, groesse: Vector2 = Vector2(0.0, 48.0)) -> Button:
	var knopf: Button = Button.new()
	knopf.text = text
	knopf.focus_mode = Control.FOCUS_NONE
	knopf.custom_minimum_size = groesse
	knopf.add_theme_font_size_override("font_size", 20)
	knopf.add_theme_color_override("font_color", FARBE_TEXT)
	knopf.add_theme_color_override("font_hover_color", FARBE_TEXT)
	knopf.add_theme_color_override("font_pressed_color", FARBE_TEXT)
	knopf.add_theme_color_override("font_hover_pressed_color", FARBE_TEXT)
	knopf.add_theme_color_override("font_disabled_color", Color(0.55, 0.47, 0.4, 0.7))
	knopf.add_theme_stylebox_override("normal", _knopf_stil(FARBE_KNOPF, FARBE_RAND))
	knopf.add_theme_stylebox_override("hover", _knopf_stil(FARBE_KNOPF_HELL, FARBE_RAND))
	knopf.add_theme_stylebox_override("pressed", _knopf_stil(FARBE_KNOPF_DRUCK, FARBE_RAND))
	knopf.add_theme_stylebox_override("hover_pressed", _knopf_stil(FARBE_KNOPF_DRUCK, FARBE_RAND))
	knopf.add_theme_stylebox_override("disabled", _knopf_stil(Color(0.9, 0.86, 0.78, 0.65), Color(0.6, 0.52, 0.44, 0.7)))
	knopf.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return knopf


## Umschalter-Knopf (Tier-/Gebietsauswahl): gedrückt = grün hervorgehoben.
func _knopf_umschalter(text: String, groesse: Vector2 = Vector2(0.0, 46.0)) -> Button:
	var knopf: Button = _knopf(text, groesse)
	knopf.toggle_mode = true
	knopf.add_theme_font_size_override("font_size", 18)
	knopf.add_theme_stylebox_override("pressed", _knopf_stil(FARBE_GEWAEHLT, FARBE_GEWAEHLT_RAND))
	knopf.add_theme_stylebox_override("hover_pressed", _knopf_stil(FARBE_GEWAEHLT, FARBE_GEWAEHLT_RAND))
	return knopf


func _panel_stil() -> StyleBoxFlat:
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = FARBE_PANEL
	stil.border_color = FARBE_RAND
	stil.set_border_width_all(4)
	stil.set_corner_radius_all(22)
	stil.content_margin_left = 26.0
	stil.content_margin_right = 26.0
	stil.content_margin_top = 20.0
	stil.content_margin_bottom = 20.0
	stil.shadow_color = Color(0.16, 0.11, 0.07, 0.32)
	stil.shadow_size = 12
	stil.shadow_offset = Vector2(0.0, 5.0)
	return stil


func _knopf_stil(hintergrund: Color, rand: Color) -> StyleBoxFlat:
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = hintergrund
	stil.border_color = rand
	stil.set_border_width_all(3)
	stil.set_corner_radius_all(14)
	stil.content_margin_left = 12.0
	stil.content_margin_right = 12.0
	stil.content_margin_top = 6.0
	stil.content_margin_bottom = 6.0
	return stil


# --- Geteilte Datenzugriffe (Runs/Sammeln) ----------------------------------

func lade_run_skript() -> Script:
	if not ResourceLoader.exists(RUN_SKRIPT_PFAD):
		return null
	var ressource: Resource = load(RUN_SKRIPT_PFAD)
	if ressource is Script:
		return ressource as Script
	return null


func lade_sammel_skript() -> Script:
	if not ResourceLoader.exists(SAMMEL_SKRIPT_PFAD):
		return null
	var ressource: Resource = load(SAMMEL_SKRIPT_PFAD)
	if ressource is Script:
		return ressource as Script
	return null


## Gebietsliste für Runs: aus RunAutobattler.gebiete(), sonst Fallback.
func run_gebiete() -> Array:
	var skript: Script = lade_run_skript()
	if skript != null:
		var liste: Variant = skript.call("gebiete")
		if typeof(liste) == TYPE_ARRAY and not (liste as Array).is_empty():
			return liste as Array
	var fb: Array = []
	for eintrag: Dictionary in RUN_GEBIETE_FALLBACK:
		fb.append(eintrag.duplicate(true))
	return fb


func run_gebiet_info(gebiet_id: String) -> Dictionary:
	var skript: Script = lade_run_skript()
	if skript != null:
		var info: Variant = skript.call("gebiet_info", gebiet_id)
		if typeof(info) == TYPE_DICTIONARY and not (info as Dictionary).is_empty():
			return info as Dictionary
	for eintrag: Dictionary in RUN_GEBIETE_FALLBACK:
		if str(eintrag.get("id", "")) == gebiet_id:
			return eintrag.duplicate(true)
	return {}


func run_format_zeit(sekunden: float) -> String:
	var skript: Script = lade_run_skript()
	if skript != null:
		var text: Variant = skript.call("format_zeit", sekunden)
		if typeof(text) == TYPE_STRING:
			return str(text)
	var gesamt: int = int(ceil(maxf(0.0, sekunden)))
	var minuten: int = int(floor(float(gesamt) / 60.0))
	return "%d:%02d" % [minuten, gesamt % 60]


func sammel_konfiguration() -> Dictionary:
	var skript: Script = lade_sammel_skript()
	if skript != null:
		var konf: Variant = skript.call("konfiguration")
		if typeof(konf) == TYPE_DICTIONARY and not (konf as Dictionary).is_empty():
			return konf as Dictionary
	return SAMMEL_FALLBACK.duplicate(true)


func sammel_info(spot_id: String) -> Dictionary:
	var skript: Script = lade_sammel_skript()
	if skript != null:
		var info: Variant = skript.call("spot_info", spot_id)
		if typeof(info) == TYPE_DICTIONARY:
			return info as Dictionary
	var konf: Dictionary = sammel_konfiguration()
	var eintrag: Variant = konf.get(spot_id, {})
	return (eintrag as Dictionary).duplicate(true) if typeof(eintrag) == TYPE_DICTIONARY else {}


func sammel_ertrag_pro_minute(spot_id: String, anzahl_tiere: int) -> float:
	var skript: Script = lade_sammel_skript()
	if skript != null:
		return float(skript.call("ertrag_pro_minute", spot_id, anzahl_tiere))
	if anzahl_tiere <= 0:
		return 0.0
	var info: Dictionary = sammel_info(spot_id)
	return float(info.get("ertrag_pro_tier_minute", 0.0)) * float(anzahl_tiere)


func ressourcen_name(ressource_id: String) -> String:
	return str(RESSOURCEN_NAMEN.get(ressource_id, ressource_id.capitalize()))


## Zahl mit einer Nachkommastelle und Komma (z. B. 4.0 -> "4,0").
func komma1(wert: float) -> String:
	return ("%.1f" % wert).replace(".", ",")


## Tiername: zuerst data/tiere.json, dann Spielstand-Eintrag, dann ID.
func tier_name(tier_id: String) -> String:
	var daten: Dictionary = Datenlader.eintrag("tiere", "tiere", tier_id)
	var name_wert: String = str(daten.get("name", ""))
	if name_wert != "":
		return name_wert
	var eintrag: Dictionary = GameState.tier_holen(tier_id)
	name_wert = str(eintrag.get("name", ""))
	if name_wert != "":
		return name_wert
	return tier_id.capitalize()


## IDs aller eigenen Tiere in stabiler Reihenfolge (Starttrio zuerst, dann alphabetisch).
func besessene_tier_ids() -> Array[String]:
	var ids: Array[String] = []
	for wert: Variant in GameState.alle_tiere():
		if typeof(wert) != TYPE_DICTIONARY:
			continue
		var id: String = str((wert as Dictionary).get("id", ""))
		if id != "" and not ids.has(id):
			ids.append(id)
	var reihenfolge: Array[String] = ["katze", "ziege", "ente"]
	var sortiert: Array[String] = []
	for id: String in reihenfolge:
		if ids.has(id):
			sortiert.append(id)
	var rest: Array[String] = []
	for id: String in ids:
		if not sortiert.has(id):
			rest.append(id)
	rest.sort()
	for id: String in rest:
		sortiert.append(id)
	return sortiert
