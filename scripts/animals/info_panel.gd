extends CanvasLayer
## Info-Panel eines Tieres (Agent 4): Name, Level, Zuneigung, Rolle, Beschäftigung, Beschreibung,
## Passive, Arbeitsort-Auswahl, Streicheln/Füttern und Accessoires über vier Plätze (Kopf, Hals, Rücken, Pfote).
## Schnittstelle: oeffnen(tier_id), schliessen(), bei_tier_geaendert(tier_id),
## Signale: interaktion(tier_id, text), geschlossen.
## Wird von res://scenes/animals/tier_verwaltung.tscn erzeugt und aus GameState + Daten gefüllt.
## Grafik strikt austauschbar: Accessoires nur über IDs aus data/accessoires.json.

signal interaktion(tier_id: String, text: String)
signal geschlossen

const TierDaten = preload("res://scripts/animals/tier_daten.gd")

const FARBE_PANEL: Color = Color("fcf3e2")
const FARBE_RAND: Color = Color("7a4a2c")
const FARBE_TEXT: Color = Color("4b372b")
const FARBE_TEXT_WEICH: Color = Color("7a5a44")
const FARBE_AKZENT: Color = Color("c8553d")
const FARBE_KNOPF: Color = Color("f3d9a6")
const FARBE_KNOPF_HELL: Color = Color("f9e8c4")
const FARBE_KNOPF_AKZENT: Color = Color("e29070")
const FARBE_ABDUNKLUNG: Color = Color(0.16, 0.11, 0.07, 0.4)
const SLOT_REIHENFOLGE: Array[String] = ["kopf", "hals", "ruecken", "pfote"]
const ARBEITSORTE: Array[String] = ["hof", "stadt", "kolosseum", "waldsee", "kreuzung", "sackgasse", "waldlichtung", "westland"]
const FLEISSIGE_TEXTE: Array[String] = ["%s ist fleißig bei der Arbeit!", "%s werkelt fröhlich vor sich hin."]

var _tier_id: String = ""
var _gebaut: bool = false
var _wurzel: Control = null
var _name_label: Label = null
var _rolle_label: Label = null
var _zuneigung_label: Label = null
var _zuneigung_balken: ProgressBar = null
var _beschaeftigung_label: Label = null
var _beschreibung_label: Label = null
var _arbeit_label: Label = null
var _passive_label: Label = null
var _ort_wahl: OptionButton = null
var _arbeit_knopf: Button = null
var _streicheln_knopf: Button = null
var _fuettern_knopf: Button = null
var _slot_wahl: Dictionary = {}
var _slot_info: Dictionary = {}
var _meldung_label: Label = null
var _schliessen_knopf: Button = null


func _ready() -> void:
	layer = 30
	_bauen()
	if _wurzel != null:
		_wurzel.visible = false


## Öffnet das Panel für ein Tier.
func oeffnen(tier_id: String) -> void:
	_bauen()
	_tier_id = tier_id
	_meldung_setzen("")
	_refresh()
	if _wurzel != null:
		_wurzel.visible = _tier_id != ""
	# Die CanvasLayer selbst muss sichtbar sein, sonst bleibt die Wurzel unsichtbar.
	visible = _wurzel != null and _wurzel.visible


func schliessen() -> void:
	if not _gebaut or _wurzel == null or not _wurzel.visible:
		return
	_wurzel.visible = false
	visible = false
	geschlossen.emit()


## Wird von der Tierverwaltung bei EventBus.tier_geaendert gerufen (tier_id "" = alle).
func bei_tier_geaendert(tier_id: String) -> void:
	if not _gebaut or _wurzel == null or not _wurzel.visible:
		return
	if _tier_id == "" or tier_id == "" or tier_id == _tier_id:
		_refresh()


## Nur für Prüfungen/Vorschau: ID des angezeigten Tieres ("" wenn geschlossen).
func angezeigtes_tier() -> String:
	if _wurzel != null and _wurzel.visible:
		return _tier_id
	return ""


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


# --- Aufbau der Oberfläche ---------------------------------------------------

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
	panel.custom_minimum_size = Vector2(1100.0, 0.0)
	panel.add_theme_stylebox_override("panel", _panel_stil())
	mitte.add_child(panel)
	var rand: MarginContainer = MarginContainer.new()
	rand.add_theme_constant_override("margin_left", 28)
	rand.add_theme_constant_override("margin_right", 28)
	rand.add_theme_constant_override("margin_top", 18)
	rand.add_theme_constant_override("margin_bottom", 20)
	panel.add_child(rand)
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 7)
	rand.add_child(vbox)

	# Kopfzeile: Name + Schließen
	var kopf: HBoxContainer = HBoxContainer.new()
	kopf.add_theme_constant_override("separation", 12)
	vbox.add_child(kopf)
	_name_label = _label("", 32, FARBE_TEXT)
	_name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kopf.add_child(_name_label)
	_schliessen_knopf = _knopf("✕", false)
	_schliessen_knopf.name = "Schliessen"
	_schliessen_knopf.custom_minimum_size = Vector2(52.0, 52.0)
	_schliessen_knopf.add_theme_font_size_override("font_size", 24)
	_schliessen_knopf.pressed.connect(schliessen)
	kopf.add_child(_schliessen_knopf)
	# Alles unter der Kopfzeile liegt in einem Scroll-Bereich mit fester Höhe:
	# So bleibt die Tafel immer im Bild (auch bei längeren Texten) und der X-Knopf ist nie abgeschnitten.
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.name = "InhaltScroll"
	scroll.custom_minimum_size = Vector2(1044.0, 584.0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	var inhalt: VBoxContainer = VBoxContainer.new()
	inhalt.name = "Inhalt"
	inhalt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inhalt.add_theme_constant_override("separation", 7)
	scroll.add_child(inhalt)
	vbox = inhalt
	_rolle_label = _label("", 19, FARBE_TEXT_WEICH)
	vbox.add_child(_rolle_label)

	# Zuneigung
	var zuneigung_zeile: HBoxContainer = HBoxContainer.new()
	zuneigung_zeile.add_theme_constant_override("separation", 12)
	vbox.add_child(zuneigung_zeile)
	_zuneigung_label = _label("Zuneigung", 19, FARBE_TEXT)
	_zuneigung_label.custom_minimum_size = Vector2(200.0, 0.0)
	zuneigung_zeile.add_child(_zuneigung_label)
	_zuneigung_balken = ProgressBar.new()
	_zuneigung_balken.min_value = 0.0
	_zuneigung_balken.max_value = 100.0
	_zuneigung_balken.value = 0.0
	_zuneigung_balken.show_percentage = false
	_zuneigung_balken.custom_minimum_size = Vector2(0.0, 18.0)
	_zuneigung_balken.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_zuneigung_balken.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_zuneigung_balken.add_theme_stylebox_override("background", _balken_stil(Color("e8d6b8")))
	_zuneigung_balken.add_theme_stylebox_override("fill", _balken_stil(Color("e2a35c")))
	zuneigung_zeile.add_child(_zuneigung_balken)

	_beschaeftigung_label = _label("", 19, FARBE_TEXT)
	vbox.add_child(_beschaeftigung_label)
	# Automatisch umbrechende Texte brauchen eine feste Mindestbreite, sonst berechnet
	# der Container die Höhe anfangs mit Breite 0 (Tafel würde meterhoch).
	_beschreibung_label = _label("", 19, FARBE_TEXT)
	_beschreibung_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_beschreibung_label.custom_minimum_size = Vector2(1000.0, 0.0)
	vbox.add_child(_beschreibung_label)
	_arbeit_label = _label("", 18, FARBE_TEXT_WEICH)
	_arbeit_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_arbeit_label.custom_minimum_size = Vector2(1000.0, 0.0)
	vbox.add_child(_arbeit_label)
	_passive_label = _label("", 18, FARBE_TEXT_WEICH)
	_passive_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_passive_label.custom_minimum_size = Vector2(1000.0, 0.0)
	vbox.add_child(_passive_label)

	# Arbeitsort + Zur Arbeit schicken / Zurück holen
	var arbeit_zeile: HBoxContainer = HBoxContainer.new()
	arbeit_zeile.add_theme_constant_override("separation", 10)
	vbox.add_child(arbeit_zeile)
	var ort_label: Label = _label("Arbeitsort:", 19, FARBE_TEXT)
	arbeit_zeile.add_child(ort_label)
	_ort_wahl = OptionButton.new()
	_ort_wahl.name = "ArbeitsortWahl"
	_option_stil(_ort_wahl)
	_ort_wahl.custom_minimum_size = Vector2(210.0, 50.0)
	arbeit_zeile.add_child(_ort_wahl)
	_arbeit_knopf = _knopf("Zur Arbeit schicken", true)
	_arbeit_knopf.name = "ArbeitKnopf"
	_arbeit_knopf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_arbeit_knopf.pressed.connect(_bei_arbeit_gedrueckt)
	arbeit_zeile.add_child(_arbeit_knopf)

	# Interaktion: Streicheln, Füttern
	var aktion_zeile: HBoxContainer = HBoxContainer.new()
	aktion_zeile.add_theme_constant_override("separation", 12)
	vbox.add_child(aktion_zeile)
	_streicheln_knopf = _knopf("Streicheln ♥", false)
	_streicheln_knopf.name = "StreichelnKnopf"
	_streicheln_knopf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_streicheln_knopf.pressed.connect(_bei_streicheln)
	aktion_zeile.add_child(_streicheln_knopf)
	_fuettern_knopf = _knopf("Füttern (1 Futter)", false)
	_fuettern_knopf.name = "FuetternKnopf"
	_fuettern_knopf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fuettern_knopf.pressed.connect(_bei_fuettern)
	aktion_zeile.add_child(_fuettern_knopf)

	# Accessoires: vier Socket-Spalten (Kopf, Hals, Rücken, Pfote)
	var acc_titel: Label = _label("Accessoires (Kopf, Hals, Rücken, Pfote)", 20, FARBE_TEXT)
	vbox.add_child(acc_titel)
	var acc_zeile: HBoxContainer = HBoxContainer.new()
	acc_zeile.add_theme_constant_override("separation", 12)
	acc_zeile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(acc_zeile)
	for slot: String in SLOT_REIHENFOLGE:
		var spalte: VBoxContainer = VBoxContainer.new()
		spalte.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		spalte.add_theme_constant_override("separation", 4)
		acc_zeile.add_child(spalte)
		var slot_label: Label = _label(str(TierDaten.SLOT_NAMEN.get(slot, slot)), 19, FARBE_TEXT)
		spalte.add_child(slot_label)
		var wahl: OptionButton = OptionButton.new()
		wahl.name = "SlotWahl_" + slot
		_option_stil(wahl)
		wahl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wahl.item_selected.connect(_bei_slot_gewaehlt.bind(slot))
		spalte.add_child(wahl)
		_slot_wahl[slot] = wahl
		var info: Label = _label("", 16, FARBE_TEXT_WEICH)
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.custom_minimum_size = Vector2(240.0, 72.0)
		spalte.add_child(info)
		_slot_info[slot] = info

	_meldung_label = _label("", 19, FARBE_AKZENT)
	_meldung_label.name = "Meldung"
	_meldung_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_meldung_label.custom_minimum_size = Vector2(1000.0, 0.0)
	vbox.add_child(_meldung_label)


# --- Aktionen ----------------------------------------------------------------

func _bei_abdunklung_eingabe(eingabe: InputEvent) -> void:
	if eingabe is InputEventMouseButton:
		var mb: InputEventMouseButton = eingabe as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			schliessen()
	elif eingabe is InputEventScreenTouch:
		var st: InputEventScreenTouch = eingabe as InputEventScreenTouch
		if st.pressed:
			schliessen()


func _bei_streicheln() -> void:
	if _tier_id == "":
		return
	var spielstand: Dictionary = GameState.tier_holen(_tier_id)
	if spielstand.is_empty():
		schliessen()
		return
	var anzeigename: String = TierDaten.anzeigename(_tier_id, TierDaten.steckbrief(_tier_id))
	var maximum: int = TierDaten.zuneigung_max()
	var vorher: int = clampi(int(spielstand.get("zuneigung", 0)), 0, maximum)
	var plus: int = TierDaten.zuneigung_pro_streicheln()
	var nachher: int = mini(maximum, vorher + plus)
	if nachher == vorher:
		_meldung_setzen("%s mag dich schon sehr!" % anzeigename)
	else:
		GameState.tier_status_setzen(_tier_id, "zuneigung", nachher)
		var dazu: int = nachher - vorher
		_meldung_setzen("%s freut sich! (+%d Zuneigung)" % [anzeigename, dazu])
		interaktion.emit(_tier_id, "+%d" % dazu)
	_refresh()


func _bei_fuettern() -> void:
	if _tier_id == "":
		return
	var spielstand: Dictionary = GameState.tier_holen(_tier_id)
	if spielstand.is_empty():
		schliessen()
		return
	if not GameState.ressource_abbuchen("futter", 1.0):
		_meldung_setzen("Zu wenig Futter.")
		EventBus.hinweis.emit("Zu wenig Futter")
		_refresh()
		return
	var anzeigename: String = TierDaten.anzeigename(_tier_id, TierDaten.steckbrief(_tier_id))
	var maximum: int = TierDaten.zuneigung_max()
	var vorher: int = clampi(int(spielstand.get("zuneigung", 0)), 0, maximum)
	var plus: int = TierDaten.zuneigung_pro_fuettern()
	var nachher: int = mini(maximum, vorher + plus)
	GameState.tier_status_setzen(_tier_id, "zuneigung", nachher)
	var dazu: int = nachher - vorher
	_meldung_setzen("%s ist satt und zufrieden. (+%d Zuneigung)" % [anzeigename, dazu])
	interaktion.emit(_tier_id, "Lecker! +%d" % dazu)
	_refresh()


func _bei_arbeit_gedrueckt() -> void:
	if _tier_id == "":
		return
	var spielstand: Dictionary = GameState.tier_holen(_tier_id)
	if spielstand.is_empty():
		schliessen()
		return
	var anzeigename: String = TierDaten.anzeigename(_tier_id, TierDaten.steckbrief(_tier_id))
	var arbeit_aktiv: bool = str(spielstand.get("beschaeftigung", "frei")) == "arbeit"
	if arbeit_aktiv:
		GameState.tier_arbeit_setzen(_tier_id, "")
		_meldung_setzen("%s arbeitet nicht mehr und kommt zurück." % anzeigename)
	else:
		var ort: String = ""
		var index: int = _ort_wahl.selected
		if index >= 0:
			ort = str(_ort_wahl.get_item_metadata(index))
		if ort == "":
			ort = GameState.aktuelles_gebiet()
		GameState.tier_arbeit_setzen(_tier_id, ort)
		_meldung_setzen("%s arbeitet jetzt: %s." % [anzeigename, TierDaten.ort_name(ort)])
	_refresh()


func _bei_slot_gewaehlt(index: int, slot: String) -> void:
	if _tier_id == "":
		return
	var wahl: Variant = _slot_wahl.get(slot, null)
	if not (wahl is OptionButton):
		return
	var option: OptionButton = wahl as OptionButton
	if index < 0 or index >= option.item_count:
		return
	var id: String = str(option.get_item_metadata(index))
	var slot_name: String = str(TierDaten.SLOT_NAMEN.get(slot, slot))
	var ok: bool = GameState.accessoire_anlegen(_tier_id, slot, id)
	if ok:
		if id == "":
			_meldung_setzen("Accessoire abgenommen (%s)." % slot_name)
		else:
			_meldung_setzen("%s angelegt (%s)." % [option.get_item_text(index), slot_name])
	else:
		_meldung_setzen("Accessoire konnte nicht angelegt werden.")
	_refresh()


func _meldung_setzen(text: String) -> void:
	if _meldung_label != null:
		_meldung_label.text = text


# --- Anzeige aktualisieren ---------------------------------------------------

func _refresh() -> void:
	if not _gebaut or _tier_id == "":
		return
	var spielstand: Dictionary = GameState.tier_holen(_tier_id)
	if spielstand.is_empty():
		schliessen()
		return
	var steckbrief: Dictionary = TierDaten.steckbrief(_tier_id)
	var anzeigename: String = TierDaten.anzeigename(_tier_id, steckbrief)
	var level: int = int(spielstand.get("level", 1))
	_name_label.text = "%s  ·  Level %d" % [anzeigename, level]
	var rolle: String = str(steckbrief.get("rolle", ""))
	if rolle == "":
		_rolle_label.text = "Rolle: noch keine Daten eingetragen"
	else:
		_rolle_label.text = "Rolle: %s   ·   Seltenheit: %s" % [TierDaten.rolle_text(rolle), TierDaten.seltenheit_text(str(steckbrief.get("seltenheit", "")))]
	var maximum: int = TierDaten.zuneigung_max()
	var zuneigung: int = clampi(int(spielstand.get("zuneigung", 0)), 0, maximum)
	_zuneigung_label.text = "Zuneigung: %d / %d" % [zuneigung, maximum]
	_zuneigung_balken.max_value = float(maxi(1, maximum))
	_zuneigung_balken.value = float(zuneigung)
	_beschaeftigung_label.text = "Beschäftigung: " + _beschaeftigung_text(spielstand)
	_beschreibung_label.text = TierDaten.beschreibung(steckbrief)
	_arbeit_label.text = _arbeit_text(steckbrief)
	_passive_label.text = _passive_text(steckbrief)
	_arbeitsorte_aufbauen(spielstand, steckbrief)
	_accessoires_aufbauen(spielstand)


func _arbeitsorte_aufbauen(spielstand: Dictionary, steckbrief: Dictionary) -> void:
	_ort_wahl.clear()
	var daten_arbeit: Dictionary = TierDaten.arbeit(steckbrief)
	var standard_ort: String = str(daten_arbeit.get("arbeitsort", ""))
	var orte: Array[String] = []
	if ARBEITSORTE.has(standard_ort):
		orte.append(standard_ort)
	for ort: String in ARBEITSORTE:
		if not orte.has(ort):
			orte.append(ort)
	var aktueller_ort: String = str(spielstand.get("arbeitsort", ""))
	var aktuelles_gebiet: String = GameState.aktuelles_gebiet()
	var auswahl: int = 0
	for i: int in orte.size():
		var ort: String = orte[i]
		_ort_wahl.add_item(TierDaten.ort_name(ort))
		_ort_wahl.set_item_metadata(i, ort)
		if aktueller_ort != "":
			if ort == aktueller_ort:
				auswahl = i
		elif standard_ort != "":
			if ort == standard_ort:
				auswahl = i
		elif ort == aktuelles_gebiet:
			auswahl = i
	_ort_wahl.select(auswahl)
	var arbeit_aktiv: bool = str(spielstand.get("beschaeftigung", "frei")) == "arbeit"
	_ort_wahl.disabled = arbeit_aktiv
	_arbeit_knopf.text = "Zurück holen" if arbeit_aktiv else "Zur Arbeit schicken"


func _accessoires_aufbauen(spielstand: Dictionary) -> void:
	var accessoires: Variant = spielstand.get("accessoires", {})
	if typeof(accessoires) != TYPE_DICTIONARY:
		accessoires = {}
	for slot: String in SLOT_REIHENFOLGE:
		var wahl_wert: Variant = _slot_wahl.get(slot, null)
		var info_wert: Variant = _slot_info.get(slot, null)
		if not (wahl_wert is OptionButton) or not (info_wert is Label):
			continue
		var wahl: OptionButton = wahl_wert as OptionButton
		var info: Label = info_wert as Label
		var aktuell: String = str((accessoires as Dictionary).get(slot, ""))
		wahl.clear()
		wahl.add_item("— leer —")
		wahl.set_item_metadata(0, "")
		var auswahl: int = 0
		var eintraege: Array = TierDaten.accessoires_fuer_slot(slot)
		for i: int in eintraege.size():
			var daten: Variant = eintraege[i]
			if typeof(daten) != TYPE_DICTIONARY:
				continue
			var id: String = str((daten as Dictionary).get("id", ""))
			var name: String = str((daten as Dictionary).get("name", id))
			wahl.add_item(name)
			wahl.set_item_metadata(wahl.item_count - 1, id)
			if id == aktuell:
				auswahl = wahl.item_count - 1
		wahl.select(auswahl)
		wahl.disabled = eintraege.is_empty() and aktuell == ""
		info.text = _accessoire_info(aktuell)


# --- Texte aus den Daten -----------------------------------------------------

func _beschaeftigung_text(spielstand: Dictionary) -> String:
	var ort: String = str(spielstand.get("arbeitsort", ""))
	if str(spielstand.get("beschaeftigung", "frei")) == "arbeit" and ort != "":
		return "Arbeitet (%s)" % TierDaten.ort_name(ort)
	return "Frei im %s" % TierDaten.gebiet_name(GameState.aktuelles_gebiet())


func _arbeit_text(steckbrief: Dictionary) -> String:
	var daten: Dictionary = TierDaten.arbeit(steckbrief)
	if daten.is_empty():
		return "Arbeit: keine Arbeit eingetragen."
	var ressource: String = str(daten.get("ressource", ""))
	var ort: String = str(daten.get("arbeitsort", ""))
	var menge: float = float(daten.get("menge_pro_minute", 0.0))
	return "Arbeit: %s (%.1f pro Minute, Ort: %s)" % [TierDaten.item_name(ressource), menge, TierDaten.ort_name(ort)]


func _passive_text(steckbrief: Dictionary) -> String:
	var liste: Array = TierDaten.passives(steckbrief)
	var teile: Array[String] = []
	for wert: Variant in liste:
		if typeof(wert) != TYPE_DICTIONARY:
			continue
		var daten: Dictionary = wert
		var stufe: int = int(daten.get("stufe", 0))
		var name: String = str(daten.get("name", daten.get("id", "?")))
		var text: String = str(daten.get("beschreibung", ""))
		if text != "":
			teile.append("Stufe %d: %s (%s)" % [stufe, name, text])
		else:
			teile.append("Stufe %d: %s" % [stufe, name])
	if teile.is_empty():
		return "Passive: noch keine Daten eingetragen."
	return "Passive: " + " · ".join(teile)


func _accessoire_info(id: String) -> String:
	if id == "":
		return "Kein Accessoire gewählt."
	var daten: Dictionary = TierDaten.listeneintrag(id)
	if daten.is_empty():
		return "%s: noch keine Daten eingetragen (Grafik als [PLATZHALTER])." % TierDaten.schoener_name(id)
	var name: String = str(daten.get("name", id))
	var grafik: String = str(daten.get("grafik", ""))
	var zusatz: String = ""
	if grafik == "" or not ResourceLoader.exists(grafik):
		zusatz = " (Grafik als [PLATZHALTER])"
	var vorteil: String = str(daten.get("vorteil", "—"))
	var nachteil: String = str(daten.get("nachteil", "—"))
	return "%s%s\n+ %s\n− %s" % [name, zusatz, vorteil, nachteil]


# --- Stile -------------------------------------------------------------------

func _panel_stil() -> StyleBoxFlat:
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = FARBE_PANEL
	stil.border_color = FARBE_RAND
	stil.set_border_width_all(4)
	stil.set_corner_radius_all(22)
	stil.shadow_color = Color(0.15, 0.1, 0.06, 0.35)
	stil.shadow_size = 10
	stil.shadow_offset = Vector2(0.0, 5.0)
	return stil


func _balken_stil(farbe: Color) -> StyleBoxFlat:
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = farbe
	stil.border_color = FARBE_RAND
	stil.set_border_width_all(2)
	stil.set_corner_radius_all(9)
	return stil


func _knopf_stil(hintergrund: Color, rand: Color) -> StyleBoxFlat:
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = hintergrund
	stil.border_color = rand
	stil.set_border_width_all(3)
	stil.set_corner_radius_all(14)
	stil.content_margin_left = 14.0
	stil.content_margin_right = 14.0
	stil.content_margin_top = 8.0
	stil.content_margin_bottom = 8.0
	stil.shadow_color = Color(0.2, 0.14, 0.08, 0.2)
	stil.shadow_size = 3
	stil.shadow_offset = Vector2(0.0, 2.0)
	return stil


func _knopf(text: String, akzent: bool) -> Button:
	var knopf: Button = Button.new()
	knopf.text = text
	knopf.custom_minimum_size = Vector2(0.0, 52.0)
	knopf.add_theme_font_size_override("font_size", 20)
	var basis: Color = FARBE_KNOPF_AKZENT if akzent else FARBE_KNOPF
	var textfarbe: Color = Color("fff6e6") if akzent else FARBE_TEXT
	knopf.add_theme_stylebox_override("normal", _knopf_stil(basis, FARBE_RAND))
	knopf.add_theme_stylebox_override("hover", _knopf_stil(basis.lightened(0.12), FARBE_RAND))
	knopf.add_theme_stylebox_override("pressed", _knopf_stil(basis.darkened(0.1), FARBE_RAND))
	knopf.add_theme_stylebox_override("focus", _knopf_stil(basis.lightened(0.18), FARBE_RAND))
	knopf.add_theme_stylebox_override("disabled", _knopf_stil(Color(0.85, 0.8, 0.72), Color(0.6, 0.5, 0.42)))
	knopf.add_theme_color_override("font_color", textfarbe)
	knopf.add_theme_color_override("font_hover_color", textfarbe)
	knopf.add_theme_color_override("font_pressed_color", textfarbe)
	knopf.add_theme_color_override("font_focus_color", textfarbe)
	knopf.add_theme_color_override("font_disabled_color", Color(0.45, 0.38, 0.32))
	return knopf


func _option_stil(option: OptionButton) -> void:
	option.custom_minimum_size = Vector2(0.0, 50.0)
	option.add_theme_font_size_override("font_size", 19)
	option.add_theme_stylebox_override("normal", _knopf_stil(FARBE_KNOPF, FARBE_RAND))
	option.add_theme_stylebox_override("hover", _knopf_stil(FARBE_KNOPF_HELL, FARBE_RAND))
	option.add_theme_stylebox_override("pressed", _knopf_stil(FARBE_KNOPF.darkened(0.08), FARBE_RAND))
	option.add_theme_stylebox_override("focus", _knopf_stil(FARBE_KNOPF_HELL, FARBE_RAND))
	option.add_theme_stylebox_override("disabled", _knopf_stil(Color(0.85, 0.8, 0.72), Color(0.6, 0.5, 0.42)))
	option.add_theme_color_override("font_color", FARBE_TEXT)
	option.add_theme_color_override("font_hover_color", FARBE_TEXT)
	option.add_theme_color_override("font_pressed_color", FARBE_TEXT)
	option.add_theme_color_override("font_focus_color", FARBE_TEXT)
	option.add_theme_color_override("font_disabled_color", Color(0.45, 0.38, 0.32))


func _label(text: String, groesse: int, farbe: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", groesse)
	label.add_theme_color_override("font_color", farbe)
	return label
