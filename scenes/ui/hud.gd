extends Control
## HUD für Farming Fighters (Agent 3): Ressourcenleiste, Gebietsname, Hinweis-Einblendung
## und Knopf "Zum Hof". Wird von Main in die Ui-Ebene geladen (res://scenes/ui/hud.tscn).
## Nur UI-Formen (StyleBoxFlat) und Text, Farben aus docs/stil_leitfaden.md.
## Wurzellayout mit Ankern, damit auch breite Bildschirme (Stretch "expand") sauber sitzen.

const FARBE_PANEL: Color = Color(0.99, 0.95, 0.86, 0.95)
const FARBE_RAND: Color = Color("7a4a2c")
const FARBE_TEXT: Color = Color("4b372b")
const FARBE_AKZENT: Color = Color("d67c5e")

const GEBIETS_NAMEN: Dictionary = {
	"hof": "Hof",
	"wildpfad": "Wildpfad",
	"lichtung": "Wildfahrtlichtung",
	"bergwerk": "Bergwerk",
	"stadt": "Stadt",
}

## Rückfall-Ressourcen, falls data/items.json (noch) fehlt. Daten haben immer Vorrang.
const RESSOURCEN_FALLBACK: Array[Dictionary] = [
	{"id": "stein", "name": "Stein", "farbe": Color("9aa0a6")},
	{"id": "holz", "name": "Holz", "farbe": Color("a86b3d")},
	{"id": "erz", "name": "Erz", "farbe": Color("7088a8")},
	{"id": "gold", "name": "Gold", "farbe": Color("e8b84a")},
	{"id": "futter", "name": "Futter", "farbe": Color("7dad66")},
]
const RESSOURCEN_FARBEN: Dictionary = {
	"stein": Color("9aa0a6"),
	"holz": Color("a86b3d"),
	"erz": Color("7088a8"),
	"gold": Color("e8b84a"),
	"futter": Color("7dad66"),
}
const MAX_RESSOURCEN: int = 8
const HINWEIS_DAUER_SEK: float = 2.8

var _ressourcen_labels: Dictionary = {}
var _ressourcen_leiste: PanelContainer = null
var _gebiet_label: Label = null
var _hof_knopf: Button = null
var _hinweis_panel: PanelContainer = null
var _hinweis_label: Label = null
var _hinweis_tween: Tween = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ressourcenleiste_bauen()
	_hof_knopf_bauen()
	_hinweis_bauen()
	EventBus.ressourcen_geaendert.connect(_bei_ressource_geaendert)
	EventBus.gebiet_gewechselt.connect(_bei_gebiet_gewechselt)
	EventBus.hinweis.connect(_bei_hinweis)
	EventBus.spielstand_geladen.connect(_alles_aktualisieren)
	_alles_aktualisieren()


# --- Aufbau -----------------------------------------------------------------

func _ressourcenleiste_bauen() -> void:
	_ressourcen_leiste = PanelContainer.new()
	_ressourcen_leiste.name = "Ressourcenleiste"
	_ressourcen_leiste.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ressourcen_leiste.add_theme_stylebox_override("panel", _panel_stil())
	_ressourcen_leiste.anchor_left = 0.0
	_ressourcen_leiste.anchor_top = 0.0
	_ressourcen_leiste.anchor_right = 0.0
	_ressourcen_leiste.anchor_bottom = 0.0
	_ressourcen_leiste.offset_left = 14.0
	_ressourcen_leiste.offset_top = 10.0
	_ressourcen_leiste.offset_right = 14.0
	_ressourcen_leiste.offset_bottom = 10.0
	add_child(_ressourcen_leiste)
	var reihe: HBoxContainer = HBoxContainer.new()
	reihe.name = "Inhalt"
	reihe.add_theme_constant_override("separation", 12)
	reihe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ressourcen_leiste.add_child(reihe)
	# Gebietsname links in der Leiste (kein Überlappen mit der Bildmitte)
	_gebiet_label = Label.new()
	_gebiet_label.name = "Gebietsname"
	_gebiet_label.text = "Hof"
	_gebiet_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_gebiet_label.add_theme_font_size_override("font_size", 23)
	_gebiet_label.add_theme_color_override("font_color", FARBE_TEXT)
	_gebiet_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reihe.add_child(_gebiet_label)
	var trenner: ColorRect = ColorRect.new()
	trenner.name = "Trenner"
	trenner.color = Color(0.48, 0.29, 0.16, 0.3)
	trenner.custom_minimum_size = Vector2(2.0, 26.0)
	trenner.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	trenner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reihe.add_child(trenner)
	for eintrag: Dictionary in _ressourcen_liste():
		var chip: HBoxContainer = HBoxContainer.new()
		chip.name = "Chip_" + str(eintrag["id"])
		chip.add_theme_constant_override("separation", 6)
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var punkt: Panel = Panel.new()
		punkt.name = "Punkt"
		punkt.custom_minimum_size = Vector2(15.0, 15.0)
		punkt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		punkt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		punkt.add_theme_stylebox_override("panel", _punkt_stil(eintrag.get("farbe", Color("a86b3d"))))
		chip.add_child(punkt)
		var name_label: Label = Label.new()
		name_label.name = "Name"
		name_label.text = str(eintrag.get("name", str(eintrag["id"])))
		name_label.add_theme_font_size_override("font_size", 17)
		name_label.add_theme_color_override("font_color", Color(0.42, 0.31, 0.22, 0.95))
		name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.add_child(name_label)
		var wert_label: Label = Label.new()
		wert_label.name = "Wert"
		wert_label.text = "0"
		wert_label.add_theme_font_size_override("font_size", 19)
		wert_label.add_theme_color_override("font_color", FARBE_TEXT)
		wert_label.custom_minimum_size = Vector2(20.0, 0.0)
		wert_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.add_child(wert_label)
		reihe.add_child(chip)
		_ressourcen_labels[str(eintrag["id"])] = wert_label


func _hof_knopf_bauen() -> void:
	_hof_knopf = Button.new()
	_hof_knopf.name = "ZumHof"
	_hof_knopf.text = "Zum Hof"
	_hof_knopf.focus_mode = Control.FOCUS_NONE
	_hof_knopf.add_theme_font_size_override("font_size", 22)
	_hof_knopf.add_theme_color_override("font_color", FARBE_TEXT)
	_hof_knopf.add_theme_color_override("font_hover_color", FARBE_TEXT)
	_hof_knopf.add_theme_color_override("font_pressed_color", FARBE_TEXT)
	_hof_knopf.add_theme_stylebox_override("normal", _knopf_stil(Color(0.99, 0.94, 0.82, 0.97)))
	_hof_knopf.add_theme_stylebox_override("hover", _knopf_stil(Color(1.0, 0.97, 0.88, 0.98)))
	_hof_knopf.add_theme_stylebox_override("pressed", _knopf_stil(Color(0.94, 0.86, 0.7, 0.98)))
	_hof_knopf.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_hof_knopf.anchor_left = 1.0
	_hof_knopf.anchor_right = 1.0
	_hof_knopf.anchor_top = 0.0
	_hof_knopf.anchor_bottom = 0.0
	_hof_knopf.offset_left = -176.0
	_hof_knopf.offset_right = -14.0
	_hof_knopf.offset_top = 10.0
	_hof_knopf.offset_bottom = 66.0
	_hof_knopf.pressed.connect(_bei_hof_gedrueckt)
	add_child(_hof_knopf)


func _hinweis_bauen() -> void:
	_hinweis_panel = PanelContainer.new()
	_hinweis_panel.name = "Hinweis"
	_hinweis_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hinweis_panel.add_theme_stylebox_override("panel", _panel_stil())
	_hinweis_panel.anchor_left = 0.5
	_hinweis_panel.anchor_right = 0.5
	_hinweis_panel.anchor_top = 1.0
	_hinweis_panel.anchor_bottom = 1.0
	_hinweis_panel.offset_left = -400.0
	_hinweis_panel.offset_right = 400.0
	_hinweis_panel.offset_top = -70.0
	_hinweis_panel.offset_bottom = -14.0
	_hinweis_panel.visible = false
	add_child(_hinweis_panel)
	_hinweis_label = Label.new()
	_hinweis_label.name = "Text"
	_hinweis_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hinweis_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hinweis_label.clip_text = true
	_hinweis_label.add_theme_font_size_override("font_size", 21)
	_hinweis_label.add_theme_color_override("font_color", FARBE_TEXT)
	_hinweis_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hinweis_panel.add_child(_hinweis_label)


# --- Daten und Signale ------------------------------------------------------

## Ressourcenliste: aus data/items.json (Kategorie ressource/waehrung), sonst Fallback.
func _ressourcen_liste() -> Array[Dictionary]:
	var ergebnis: Array[Dictionary] = []
	var basis_ids: Array[String] = ["stein", "holz", "erz", "gold", "futter"]
	var aus_daten: Array = Datenlader.liste("items", "items")
	var gefunden: Dictionary = {}
	for eintrag: Variant in aus_daten:
		if typeof(eintrag) != TYPE_DICTIONARY:
			continue
		var daten: Dictionary = eintrag
		var kategorie: String = str(daten.get("kategorie", ""))
		var id: String = str(daten.get("id", ""))
		# Futter ist im Schema eine Basis-Ressource und wird trotz Kategorie "verbrauch" angezeigt.
		if kategorie != "ressource" and kategorie != "waehrung" and id != "futter":
			continue
		if id == "" or gefunden.has(id):
			continue
		gefunden[id] = true
		ergebnis.append({
			"id": id,
			"name": str(daten.get("name", id.capitalize())),
			"farbe": RESSOURCEN_FARBEN.get(id, Color("b58a5a")),
		})
	if ergebnis.is_empty():
		for eintrag: Dictionary in RESSOURCEN_FALLBACK:
			ergebnis.append(eintrag.duplicate())
		return ergebnis
	# Basis-Ressourcen zuerst, in fester Reihenfolge; der Rest bleibt hinten.
	var sortiert: Array[Dictionary] = []
	for id: String in basis_ids:
		for eintrag: Dictionary in ergebnis:
			if str(eintrag["id"]) == id:
				sortiert.append(eintrag)
				break
	for eintrag: Dictionary in ergebnis:
		if not basis_ids.has(str(eintrag["id"])):
			sortiert.append(eintrag)
	if sortiert.size() > MAX_RESSOURCEN:
		sortiert.resize(MAX_RESSOURCEN)
	return sortiert


func _bei_ressource_geaendert(ressource_id: String, neuer_wert: float) -> void:
	if _ressourcen_labels.has(ressource_id):
		var label: Label = _ressourcen_labels[ressource_id]
		label.text = _formatiere_zahl(neuer_wert)


func _bei_gebiet_gewechselt(_gebiet_id: String) -> void:
	_alles_aktualisieren()


func _bei_hinweis(text: String) -> void:
	if _hinweis_panel == null or _hinweis_label == null:
		return
	_hinweis_label.text = text
	_hinweis_panel.visible = true
	_hinweis_panel.modulate = Color(1, 1, 1, 0)
	if _hinweis_tween != null and _hinweis_tween.is_valid():
		_hinweis_tween.kill()
	_hinweis_tween = create_tween()
	_hinweis_tween.tween_property(_hinweis_panel, "modulate:a", 1.0, 0.15)
	_hinweis_tween.tween_interval(HINWEIS_DAUER_SEK)
	_hinweis_tween.tween_property(_hinweis_panel, "modulate:a", 0.0, 0.4)
	_hinweis_tween.tween_callback(_hinweis_ausblenden)


func _hinweis_ausblenden() -> void:
	if _hinweis_panel != null:
		_hinweis_panel.visible = false


func _bei_hof_gedrueckt() -> void:
	if not GameState.gebiet_wechseln("hof"):
		EventBus.hinweis.emit("Der Wechsel zum Hof ist gerade nicht möglich.")


func _alles_aktualisieren() -> void:
	for id: Variant in _ressourcen_labels.keys():
		var label: Label = _ressourcen_labels[id]
		label.text = _formatiere_zahl(GameState.ressourcen_wert(str(id)))
	var gebiet: String = GameState.aktuelles_gebiet()
	var name: String = _gebiets_name(gebiet)
	if _gebiet_label != null:
		_gebiet_label.text = name
	if _hof_knopf != null:
		_hof_knopf.visible = gebiet != "hof"


func _gebiets_name(id: String) -> String:
	var eintrag: Dictionary = Datenlader.eintrag("gebiete", "gebiete", id)
	if not eintrag.is_empty() and str(eintrag.get("name", "")) != "":
		return str(eintrag["name"])
	return str(GEBIETS_NAMEN.get(id, id.capitalize()))


# --- Formatierung und Stile -------------------------------------------------

## Lesbare Zahlen: ganze Zahlen ohne Komma, große Werte kurz (12,4 k / 1,2 Mio.).
func _formatiere_zahl(wert: float) -> String:
	var text: String = ""
	if absf(wert) >= 1000000.0:
		text = "%.1f Mio." % (wert / 1000000.0)
	elif absf(wert) >= 10000.0:
		text = "%.1f k" % (wert / 1000.0)
	elif is_equal_approx(wert, roundf(wert)):
		text = str(int(roundf(wert)))
	else:
		text = "%.1f" % wert
	return text.replace(".", ",")


func _panel_stil(kompakt: bool = false) -> StyleBoxFlat:
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = FARBE_PANEL
	stil.border_color = FARBE_RAND
	stil.set_border_width_all(3)
	stil.set_corner_radius_all(18)
	stil.content_margin_left = 14.0 if not kompakt else 12.0
	stil.content_margin_right = 14.0 if not kompakt else 12.0
	stil.content_margin_top = 7.0
	stil.content_margin_bottom = 7.0
	stil.shadow_color = Color(0.2, 0.14, 0.08, 0.22)
	stil.shadow_size = 4
	stil.shadow_offset = Vector2(0.0, 2.0)
	return stil


func _knopf_stil(hintergrund: Color) -> StyleBoxFlat:
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = hintergrund
	stil.border_color = FARBE_RAND
	stil.set_border_width_all(3)
	stil.set_corner_radius_all(16)
	stil.content_margin_left = 14.0
	stil.content_margin_right = 14.0
	stil.content_margin_top = 8.0
	stil.content_margin_bottom = 8.0
	stil.shadow_color = Color(0.2, 0.14, 0.08, 0.22)
	stil.shadow_size = 4
	stil.shadow_offset = Vector2(0.0, 2.0)
	return stil


func _punkt_stil(farbe: Color) -> StyleBoxFlat:
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = farbe
	stil.border_color = Color(farbe.darkened(0.35), 1.0)
	stil.set_border_width_all(2)
	stil.set_corner_radius_all(9)
	return stil
