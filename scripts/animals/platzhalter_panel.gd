extends CanvasLayer
## Platzhalter-Panel für Stadt-Dienste und tiefe Mechanik (Agent 4).
## Schnittstelle: oeffnen(titel: String, text: String), schliessen(); Signal geschlossen.
## Agent 3 nutzt dieses Panel für Rathaus, Eierladen, Ausstatter, Kolosseum und Brutkasten.
## Inhalte sind klar als [PLATZHALTER] gekennzeichnet; Texte kommen von außen (z. B. aus data/gebaeude.json).
## Schließt über "Schließen", X, Klick auf den Hintergrund, ESC und Android-Zurück-Taste.

signal geschlossen

const FARBE_PANEL: Color = Color("fcf3e2")
const FARBE_RAND: Color = Color("7a4a2c")
const FARBE_TEXT: Color = Color("4b372b")
const FARBE_TEXT_WEICH: Color = Color("7a5a44")
const FARBE_AKZENT: Color = Color("c8553d")
const FARBE_KNOPF: Color = Color("f3d9a6")
const FARBE_KNOPF_HELL: Color = Color("f9e8c4")
const FARBE_ABDUNKLUNG: Color = Color(0.16, 0.11, 0.07, 0.42)

var _gebaut: bool = false
var _wurzel: Control = null
var _titel_label: Label = null
var _text_label: Label = null


func _ready() -> void:
	layer = 25
	_bauen()
	if _wurzel != null:
		_wurzel.visible = false


## Öffnet den Dialog mit Titel und Text (kann mehrfach aufgerufen werden).
func oeffnen(titel: String, text: String) -> void:
	_bauen()
	_titel_label.text = titel
	_text_label.text = text
	_wurzel.visible = true


func schliessen() -> void:
	if not _gebaut or _wurzel == null or not _wurzel.visible:
		return
	_wurzel.visible = false
	geschlossen.emit()


func ist_offen() -> bool:
	return _gebaut and _wurzel != null and _wurzel.visible


func _input(event: InputEvent) -> void:
	if not ist_offen():
		return
	if event is InputEventKey:
		var taste: InputEventKey = event as InputEventKey
		if taste.pressed and not taste.echo and (taste.keycode == KEY_ESCAPE or taste.physical_keycode == KEY_ESCAPE):
			schliessen()
			get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and ist_offen():
		schliessen()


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
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "Tafel"
	panel.custom_minimum_size = Vector2(720.0, 0.0)
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = FARBE_PANEL
	stil.border_color = FARBE_RAND
	stil.set_border_width_all(4)
	stil.set_corner_radius_all(22)
	stil.shadow_color = Color(0.15, 0.1, 0.06, 0.35)
	stil.shadow_size = 10
	stil.shadow_offset = Vector2(0.0, 5.0)
	panel.add_theme_stylebox_override("panel", stil)
	mitte.add_child(panel)
	var rand: MarginContainer = MarginContainer.new()
	rand.add_theme_constant_override("margin_left", 30)
	rand.add_theme_constant_override("margin_right", 30)
	rand.add_theme_constant_override("margin_top", 22)
	rand.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(rand)
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	rand.add_child(vbox)

	var kopf: HBoxContainer = HBoxContainer.new()
	kopf.add_theme_constant_override("separation", 12)
	vbox.add_child(kopf)
	_titel_label = _label("", 32, FARBE_TEXT)
	_titel_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kopf.add_child(_titel_label)
	var schliessen_x: Button = _knopf("✕", false)
	schliessen_x.name = "SchliessenX"
	schliessen_x.custom_minimum_size = Vector2(52.0, 52.0)
	schliessen_x.add_theme_font_size_override("font_size", 24)
	schliessen_x.pressed.connect(schliessen)
	kopf.add_child(schliessen_x)

	var marke: Label = _label("[PLATZHALTER]", 20, FARBE_AKZENT)
	vbox.add_child(marke)
	_text_label = _label("", 22, FARBE_TEXT_WEICH)
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.custom_minimum_size = Vector2(620.0, 92.0)
	vbox.add_child(_text_label)

	var knopf_zeile: HBoxContainer = HBoxContainer.new()
	knopf_zeile.alignment = BoxContainer.ALIGNMENT_END
	vbox.add_child(knopf_zeile)
	var schliessen_knopf: Button = _knopf("Schließen", true)
	schliessen_knopf.name = "Schliessen"
	schliessen_knopf.custom_minimum_size = Vector2(200.0, 54.0)
	schliessen_knopf.pressed.connect(_bei_schliessen_gedrueckt)
	knopf_zeile.add_child(schliessen_knopf)


func _bei_schliessen_gedrueckt() -> void:
	schliessen()


func _bei_abdunklung_eingabe(eingabe: InputEvent) -> void:
	if eingabe is InputEventMouseButton:
		var mb: InputEventMouseButton = eingabe as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			schliessen()
	elif eingabe is InputEventScreenTouch:
		var st: InputEventScreenTouch = eingabe as InputEventScreenTouch
		if st.pressed:
			schliessen()


func _knopf(text: String, akzent: bool) -> Button:
	var knopf: Button = Button.new()
	knopf.text = text
	knopf.custom_minimum_size = Vector2(0.0, 52.0)
	knopf.add_theme_font_size_override("font_size", 20)
	var basis: Color = Color("e29070") if akzent else FARBE_KNOPF
	var textfarbe: Color = Color("fff6e6") if akzent else FARBE_TEXT
	knopf.add_theme_stylebox_override("normal", _knopf_stil(basis))
	knopf.add_theme_stylebox_override("hover", _knopf_stil(basis.lightened(0.12)))
	knopf.add_theme_stylebox_override("pressed", _knopf_stil(basis.darkened(0.1)))
	knopf.add_theme_stylebox_override("focus", _knopf_stil(FARBE_KNOPF_HELL))
	knopf.add_theme_color_override("font_color", textfarbe)
	knopf.add_theme_color_override("font_hover_color", textfarbe)
	knopf.add_theme_color_override("font_pressed_color", textfarbe)
	knopf.add_theme_color_override("font_focus_color", textfarbe)
	return knopf


func _knopf_stil(hintergrund: Color) -> StyleBoxFlat:
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = hintergrund
	stil.border_color = FARBE_RAND
	stil.set_border_width_all(3)
	stil.set_corner_radius_all(14)
	stil.content_margin_left = 14.0
	stil.content_margin_right = 14.0
	stil.content_margin_top = 8.0
	stil.content_margin_bottom = 8.0
	return stil


func _label(text: String, groesse: int, farbe: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", groesse)
	label.add_theme_color_override("font_color", farbe)
	return label
