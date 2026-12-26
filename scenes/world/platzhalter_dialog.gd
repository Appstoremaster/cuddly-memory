extends Control
## Eigener Platzhalter-Dialog (Fallback, Agent 3).
## Wird genutzt, wenn das Platzhalter-Panel von Agent 4 (res://scenes/animals/platzhalter_panel.tscn)
## fehlt. Schnittstelle: oeffnen(titel, text), schliessen(), Signal geschlossen.
## Blockiert Eingaben darunter (Modal), schließt über "Schließen" oder Klick auf den Hintergrund.

signal geschlossen

const FARBE_PANEL: Color = Color(0.99, 0.95, 0.86, 0.97)
const FARBE_RAND: Color = Color("7a4a2c")
const FARBE_TEXT: Color = Color("4b372b")
const FARBE_ABDUNKLUNG: Color = Color(0.16, 0.11, 0.07, 0.42)

var _titel_label: Label
var _text_label: Label
var _schliessen_knopf: Button
var _gebaut: bool = false


func _ready() -> void:
	_bauen()


## Öffnet den Dialog mit Titel und Text.
func oeffnen(titel: String, text: String) -> void:
	_bauen()
	_titel_label.text = titel
	_text_label.text = text
	visible = true
	move_to_front()


## True, wenn der Dialog gerade offen ist (für Main: Zurück-Taste nicht als Gebietswechsel deuten).
func ist_offen() -> bool:
	return visible


## Schließt den Dialog.
func schliessen() -> void:
	if not visible:
		return
	visible = false
	geschlossen.emit()


func _bauen() -> void:
	if _gebaut:
		return
	_gebaut = true
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var abdunklung: ColorRect = ColorRect.new()
	abdunklung.name = "Abdunklung"
	abdunklung.color = FARBE_ABDUNKLUNG
	abdunklung.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	abdunklung.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(abdunklung)
	abdunklung.gui_input.connect(_bei_abdunklung_eingabe)
	var mitte: CenterContainer = CenterContainer.new()
	mitte.name = "Mitte"
	mitte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mitte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(mitte)
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "Panel"
	panel.custom_minimum_size = Vector2(620.0, 0.0)
	panel.add_theme_stylebox_override("panel", _panel_stil())
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	mitte.add_child(panel)
	var spalte: VBoxContainer = VBoxContainer.new()
	spalte.name = "Inhalt"
	spalte.add_theme_constant_override("separation", 16)
	panel.add_child(spalte)
	_titel_label = Label.new()
	_titel_label.name = "Titel"
	_titel_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titel_label.add_theme_font_size_override("font_size", 30)
	_titel_label.add_theme_color_override("font_color", FARBE_TEXT)
	spalte.add_child(_titel_label)
	_text_label = Label.new()
	_text_label.name = "Text"
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text_label.add_theme_font_size_override("font_size", 22)
	_text_label.add_theme_color_override("font_color", FARBE_TEXT)
	_text_label.custom_minimum_size = Vector2(560.0, 0.0)
	spalte.add_child(_text_label)
	_schliessen_knopf = Button.new()
	_schliessen_knopf.name = "Schliessen"
	_schliessen_knopf.text = "Schließen"
	_schliessen_knopf.focus_mode = Control.FOCUS_NONE
	_schliessen_knopf.custom_minimum_size = Vector2(240.0, 58.0)
	_schliessen_knopf.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_schliessen_knopf.add_theme_font_size_override("font_size", 24)
	_schliessen_knopf.add_theme_color_override("font_color", FARBE_TEXT)
	_schliessen_knopf.add_theme_color_override("font_hover_color", FARBE_TEXT)
	_schliessen_knopf.add_theme_color_override("font_pressed_color", FARBE_TEXT)
	_schliessen_knopf.add_theme_stylebox_override("normal", _knopf_stil(Color(0.99, 0.9, 0.74, 1.0)))
	_schliessen_knopf.add_theme_stylebox_override("hover", _knopf_stil(Color(1.0, 0.94, 0.82, 1.0)))
	_schliessen_knopf.add_theme_stylebox_override("pressed", _knopf_stil(Color(0.94, 0.82, 0.62, 1.0)))
	_schliessen_knopf.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_schliessen_knopf.pressed.connect(schliessen)
	spalte.add_child(_schliessen_knopf)


func _bei_abdunklung_eingabe(ereignis: InputEvent) -> void:
	if ereignis is InputEventMouseButton and (ereignis as InputEventMouseButton).pressed:
		if (ereignis as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			schliessen()
	elif ereignis is InputEventScreenTouch and (ereignis as InputEventScreenTouch).pressed:
		schliessen()


func _panel_stil() -> StyleBoxFlat:
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = FARBE_PANEL
	stil.border_color = FARBE_RAND
	stil.set_border_width_all(4)
	stil.set_corner_radius_all(22)
	stil.content_margin_left = 28.0
	stil.content_margin_right = 28.0
	stil.content_margin_top = 24.0
	stil.content_margin_bottom = 24.0
	stil.shadow_color = Color(0.16, 0.11, 0.07, 0.32)
	stil.shadow_size = 12
	stil.shadow_offset = Vector2(0.0, 5.0)
	return stil


func _knopf_stil(hintergrund: Color) -> StyleBoxFlat:
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = hintergrund
	stil.border_color = FARBE_RAND
	stil.set_border_width_all(3)
	stil.set_corner_radius_all(16)
	stil.content_margin_left = 18.0
	stil.content_margin_right = 18.0
	stil.content_margin_top = 10.0
	stil.content_margin_bottom = 10.0
	return stil
