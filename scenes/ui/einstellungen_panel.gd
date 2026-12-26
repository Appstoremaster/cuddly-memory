extends "res://scenes/ui/welt_panel.gd"
class_name EinstellungenPanel
## Einstellungen-Panel mit Bereich „Tutorials“ (Runde 5, Agent 3).
## Zwei Reiter: Gebiete (9 Slots) und Mechaniken (min. 6 Slots, inkl. gebündelter
## Sammel-Übersicht Holzfällerlager / Erzmine / Steinbruch).
## Inhalte aus res://data/tutorials.json (Schema: data/schema/schema.md Abschnitt 12),
## mit Fallback (alle 15 Einträge), falls die Datei fehlt oder kaputt ist. Daten haben Vorrang.
## Minimaler Text in der Spielwelt: Erklärungen stehen hier, nicht in den Welt-Dialogen.
## Nur Controls/StyleBoxFlat; kein Polygon2D, kein _draw().

const TITEL: String = "Einstellungen"
const ABSCHNITT: String = "Tutorials"
const BREITE: float = 960.0
const GRUPPEN: Array[String] = ["gebiet", "mechanik"]
const GRUPPEN_TEXTE: Dictionary = {"gebiet": "Gebiete", "mechanik": "Mechaniken"}

## Fallback-Einträge (gleiche IDs/Titel wie data/tutorials.json), falls die Datei fehlt.
const FALLBACK_EINTRAEGE: Array[Dictionary] = [
	{
		"id": "gebiet_hof", "gruppe": "gebiet", "titel": "Hof",
		"text": "Zuhause im Zaun: Haus, Stall, Lager, Brunnen und Wege. Der F150 bringt dich in die Stadt, der Ostweg zur Kreuzung.",
		"schritte": [
			"Tiere antippen: Info-Panel mit Pflege, Arbeit und Accessoires.",
			"HUD-Knopf „Wege“: Wegkacheln im Hof legen, drehen und entfernen.",
			"Zauntor Osten führt zur Kreuzung; der Südweg ist noch ein Platzhalter.",
		],
	},
	{
		"id": "gebiet_stadt", "gruppe": "gebiet", "titel": "Stadt",
		"text": "Einkaufsstadt mit Rathaus, Ausstatter und Eierladen. Die F150 fährt rechts zurück zum Hof.",
		"schritte": [
			"Rathaus: Statistiken und Gilden folgen später.",
			"Ausstatter und Eierladen: Läden folgen später.",
			"Nordtor zum Kolosseum öffnet erst nach einem Besuch am Waldsee.",
			"Westweg ins Unbenannte Land, Südwestweg zum Waldsee.",
		],
	},
	{
		"id": "gebiet_kolosseum", "gruppe": "gebiet", "titel": "Kolosseum",
		"text": "Arena nördlich der Stadt. Der Kampfbetrieb folgt in einem späteren Ausbau.",
		"schritte": [
			"Erreichbar über das Nordtor der Stadt (nach Waldsee-Besuch).",
			"Zwei Speer-Wachen stehen an der Arena.",
			"Der Südweg führt zurück in die Stadt.",
		],
	},
	{
		"id": "gebiet_waldsee", "gruppe": "gebiet", "titel": "Waldsee",
		"text": "Waldgebiet mit großem See, kleinem Teich und Fluss im Südwesten. Ein Brunnen steht hier nicht.",
		"schritte": [
			"Angelplatz am See: Angeln folgt später.",
			"Zugang über den Südwestweg der Stadt.",
			"Tiere laufen im Waldstreifen nördlich des Sees.",
		],
	},
	{
		"id": "gebiet_kreuzung", "gruppe": "gebiet", "titel": "Kreuzung",
		"text": "Wald-Kreuzung mit kleinem Fluss und begehbarer Holzbrücke. Vier Wege führen in alle Richtungen.",
		"schritte": [
			"Westen: Hof. Osten: Waldlichtung. Süden: Ressourcenlager.",
			"Norden: Nordpfad (Platzhalter).",
			"Die Brücke ist begehbar und verbindet West- und Ostweg.",
		],
	},
	{
		"id": "gebiet_nordpfad", "gruppe": "gebiet", "titel": "Nordpfad",
		"text": "Ruhiger Waldweg nördlich der Kreuzung. Das Schild zeigt auf eine spätere Erweiterung.",
		"schritte": [
			"Der Weg endet an einer kleinen Lichtung.",
			"Der Südweg führt zurück zur Kreuzung.",
		],
	},
	{
		"id": "gebiet_sackgasse", "gruppe": "gebiet", "titel": "Ressourcenlager",
		"text": "Endgebiet im Süden der Kreuzung: Der Weg führt von Nordosten nach Südwesten.",
		"schritte": [
			"Holzfällerlager (links), Erzmine (Mitte oben), Steinbruch (unten rechts).",
			"Spot antippen: Bis zu 2 Tiere sammeln automatisch.",
			"Der Ausgang oben rechts führt zurück zur Kreuzung.",
		],
	},
	{
		"id": "gebiet_waldlichtung", "gruppe": "gebiet", "titel": "Waldlichtung",
		"text": "Lichtung in ewiger Dämmerung: Sonne am Horizont, großer Mond, Sterne. Hier starten Runs.",
		"schritte": [
			"Schild „Run“: Team (bis 5 Tiere) und Gebiet wählen, Run 4:00.",
			"Schild „Guide“: Mechanik-Kurzüberblick und Fortschritt.",
			"Lagerfeuer: kurzer Hinweis. Der Westweg führt zur Kreuzung.",
		],
	},
	{
		"id": "gebiet_westland", "gruppe": "gebiet", "titel": "Unbenanntes Land",
		"text": "Freies Wiesenland westlich der Stadt, noch ohne eigene Aufgaben.",
		"schritte": [
			"Name und Ausbau sind noch offen.",
			"Der Ostweg führt zurück in die Stadt.",
		],
	},
	{
		"id": "mechanik_tiere", "gruppe": "mechanik", "titel": "Tiere & Pflege",
		"text": "Tiere laufen frei im Gebiet. Tippe ein Tier an, um sein Info-Panel zu öffnen.",
		"schritte": [
			"Streicheln erhöht die Zuneigung.",
			"Füttern kostet 1 Futter und hebt die Zuneigung.",
			"Zustände: laufen, fressen, schlafen, spielen, arbeiten.",
		],
	},
	{
		"id": "mechanik_arbeit", "gruppe": "mechanik", "titel": "Arbeit",
		"text": "Im Info-Panel schickst du ein Tier zu einem Arbeitsort oder holst es zurück.",
		"schritte": [
			"Arbeitsort wählen und „Zur Arbeit schicken“.",
			"Mit „Zurück holen“ endet die Arbeit.",
			"Im Ressourcenlager sammeln Tiere an Sammel-Spots (siehe „Ressourcen sammeln“).",
		],
	},
	{
		"id": "mechanik_accessoires", "gruppe": "mechanik", "titel": "Ausrüstung (4 Slots)",
		"text": "Jedes Tier hat vier Accessoire-Slots: Kopf, Hals, Rücken und Pfote.",
		"schritte": [
			"Slot im Info-Panel wählen und ein Teil anlegen oder abnehmen.",
			"Jedes Teil bringt Vorteil und Nachteil.",
			"Tiere starten ohne Accessoire; die Tragegrafik ist ein Platzhalter.",
		],
	},
	{
		"id": "mechanik_wege", "gruppe": "mechanik", "titel": "Wege legen",
		"text": "Nur im Hof: Mit dem HUD-Knopf „Wege“ legst du Deko-Wegkacheln.",
		"schritte": [
			"Typ wählen (Gerade, Kurve, Kreuzung, Ende) und in den Hof tippen.",
			"Kachel ziehen verschiebt, „Drehen“ dreht um 90 Grad.",
			"„Entfernen“ löscht Kacheln; „Fertig“ schließt das Werkzeug.",
		],
	},
	{
		"id": "mechanik_runs", "gruppe": "mechanik", "titel": "Runs (4:00)",
		"text": "Runs startest du in der Waldlichtung am Schild „Run“.",
		"schritte": [
			"Bis zu 5 eigene Tiere wählen und ein Run-Gebiet aussuchen.",
			"Der Auto-Battler läuft 4 Minuten; Miniboss jeder 5., Boss jeder 10. Gegner.",
			"Beute und Punkte kommen in den Spielstand; „Aufgeben“ beendet früh.",
		],
	},
	{
		"id": "mechanik_sammeln", "gruppe": "mechanik", "titel": "Ressourcen sammeln",
		"text": "Im Ressourcenlager sammeln Tiere automatisch, solange das Spiel läuft. Tippe einen Spot an.",
		"schritte": [
			"Holzfällerlager – Holz: 2,0 pro Tier/Minute",
			"Erzmine – Erz: 1,5 pro Tier/Minute",
			"Steinbruch – Stein: 2,0 pro Tier/Minute",
			"Höchstens 2 Tiere je Spot, jedes Tier nur an einem Ort.",
		],
		"spots": ["holzfaellerlager", "erzmine", "steinbruch"],
	},
]

var _eintraege: Array[Dictionary] = []
var _aktueller_tab: String = "gebiet"
var _aktueller_slot: String = ""
var _tab_knoepfe: Dictionary = {}
var _slot_flow: HFlowContainer = null
var _slot_knoepfe: Dictionary = {}
var _inhalt_titel_label: Label = null
var _inhalt_text_label: Label = null
var _zeilen_box: VBoxContainer = null


func _ready() -> void:
	super._ready()
	layer = 24
	add_to_group("einstellungen_panel")


# --- Aufbau -----------------------------------------------------------------

func _inhalt_bauen(eltern: VBoxContainer) -> void:
	_spalte.add_theme_constant_override("separation", 10)
	_eintraege = _daten_laden()
	var abschnitt: Label = _text_label(ABSCHNITT, 21, false)
	abschnitt.name = "AbschnittTutorials"
	abschnitt.add_theme_color_override("font_color", FARBE_AKZENT)
	eltern.add_child(abschnitt)
	var tab_zeile: HBoxContainer = HBoxContainer.new()
	tab_zeile.name = "Tabs"
	tab_zeile.add_theme_constant_override("separation", 10)
	eltern.add_child(tab_zeile)
	for gruppe: String in GRUPPEN:
		var knopf: Button = _knopf_umschalter(str(GRUPPEN_TEXTE.get(gruppe, gruppe)), Vector2(190.0, 46.0))
		knopf.name = "Tab_" + gruppe
		knopf.pressed.connect(_bei_tab_gedrueckt.bind(gruppe))
		tab_zeile.add_child(knopf)
		_tab_knoepfe[gruppe] = knopf
	_slot_flow = HFlowContainer.new()
	_slot_flow.name = "Slots"
	_slot_flow.add_theme_constant_override("h_separation", 8)
	_slot_flow.add_theme_constant_override("v_separation", 8)
	eltern.add_child(_slot_flow)
	var kasten: PanelContainer = PanelContainer.new()
	kasten.name = "TutorialInhalt"
	kasten.mouse_filter = Control.MOUSE_FILTER_STOP
	kasten.custom_minimum_size = Vector2(0.0, 206.0)
	kasten.add_theme_stylebox_override("panel", _kasten_stil())
	eltern.add_child(kasten)
	var inhalt_spalte: VBoxContainer = VBoxContainer.new()
	inhalt_spalte.name = "InhaltSpalte"
	inhalt_spalte.add_theme_constant_override("separation", 6)
	kasten.add_child(inhalt_spalte)
	_inhalt_titel_label = _text_label("", 24, true)
	_inhalt_titel_label.name = "InhaltTitel"
	inhalt_spalte.add_child(_inhalt_titel_label)
	_inhalt_text_label = _text_label("", 18, true)
	_inhalt_text_label.name = "InhaltText"
	_inhalt_text_label.add_theme_color_override("font_color", FARBE_TEXT_WEICH)
	inhalt_spalte.add_child(_inhalt_text_label)
	_zeilen_box = VBoxContainer.new()
	_zeilen_box.name = "Zeilen"
	_zeilen_box.add_theme_constant_override("separation", 4)
	inhalt_spalte.add_child(_zeilen_box)
	var fertig: Button = _knopf("Schließen", Vector2(220.0, 54.0))
	fertig.name = "Fertig"
	fertig.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fertig.pressed.connect(schliessen)
	eltern.add_child(fertig)


func _kasten_stil() -> StyleBoxFlat:
	var stil: StyleBoxFlat = StyleBoxFlat.new()
	stil.bg_color = Color(1.0, 0.98, 0.92, 0.95)
	stil.border_color = Color(0.48, 0.29, 0.16, 0.55)
	stil.set_border_width_all(2)
	stil.set_corner_radius_all(14)
	stil.content_margin_left = 16.0
	stil.content_margin_right = 16.0
	stil.content_margin_top = 12.0
	stil.content_margin_bottom = 12.0
	return stil


# --- Daten ------------------------------------------------------------------

func _daten_laden() -> Array[Dictionary]:
	var ergebnis: Array[Dictionary] = []
	var roh: Array = Datenlader.liste("tutorials", "tutorials")
	for eintrag: Variant in roh:
		var sauber: Dictionary = _eintrag_saeubern(eintrag)
		if sauber.is_empty():
			continue
		var doppelt: bool = false
		for vorhanden: Dictionary in ergebnis:
			if str(vorhanden.get("id", "")) == str(sauber["id"]):
				doppelt = true
				break
		if not doppelt:
			ergebnis.append(sauber)
	if ergebnis.is_empty():
		for eintrag: Dictionary in FALLBACK_EINTRAEGE:
			ergebnis.append(eintrag.duplicate(true))
	return ergebnis


func _eintrag_saeubern(roh: Variant) -> Dictionary:
	if typeof(roh) != TYPE_DICTIONARY:
		return {}
	var daten: Dictionary = roh
	var id: String = str(daten.get("id", ""))
	var gruppe: String = str(daten.get("gruppe", ""))
	var titel: String = str(daten.get("titel", ""))
	var text: String = str(daten.get("text", ""))
	if id == "" or not GRUPPEN.has(gruppe) or titel == "" or text == "":
		return {}
	var schritte: Array = []
	var roh_schritte: Variant = daten.get("schritte", [])
	if typeof(roh_schritte) == TYPE_ARRAY:
		for schritt: Variant in roh_schritte:
			var zeile: String = str(schritt)
			if zeile != "":
				schritte.append(zeile)
	var spots: Array = []
	var roh_spots: Variant = daten.get("spots", [])
	if typeof(roh_spots) == TYPE_ARRAY:
		for spot: Variant in roh_spots:
			var spot_id: String = str(spot)
			if spot_id != "":
				spots.append(spot_id)
	var ergebnis: Dictionary = {
		"id": id,
		"gruppe": gruppe,
		"titel": titel,
		"text": text,
		"schritte": schritte,
	}
	if not spots.is_empty():
		ergebnis["spots"] = spots
	return ergebnis


func _bau_sicherstellen() -> void:
	if not _gebaut:
		_bauen()


func _eintrag_finden(slot_id: String) -> Dictionary:
	if slot_id == "":
		return {}
	_bau_sicherstellen()
	for eintrag: Dictionary in _eintraege:
		if str(eintrag.get("id", "")) == slot_id:
			return eintrag
	return {}


func _erster_slot(gruppe: String) -> String:
	for eintrag: Dictionary in _eintraege:
		if str(eintrag.get("gruppe", "")) == gruppe:
			return str(eintrag.get("id", ""))
	return ""


# --- Schnittstelle ----------------------------------------------------------

## Öffnet das Einstellungen-Panel. initial_slot wählt optional direkt einen Tutorial-Slot.
func oeffnen(initial_slot: String = "") -> void:
	_bau_sicherstellen()
	var start_slot: String = ""
	var start_tab: String = "gebiet"
	if initial_slot != "":
		var eintrag: Dictionary = _eintrag_finden(initial_slot)
		if not eintrag.is_empty():
			start_slot = initial_slot
			start_tab = str(eintrag.get("gruppe", "gebiet"))
	_aktueller_tab = start_tab
	if start_slot == "":
		start_slot = _erster_slot(start_tab)
	_aktueller_slot = start_slot
	_oeffnen_grundlegend(TITEL, BREITE)


func titel_text() -> String:
	return TITEL


func tabs() -> Array:
	return GRUPPEN.duplicate()


func tab_text(gruppe: String) -> String:
	return str(GRUPPEN_TEXTE.get(gruppe, ""))


func aktueller_tab() -> String:
	return _aktueller_tab


## Wechselt den Reiter ("gebiet" | "mechanik"). Unbekannte Reiter liefern false.
func tab_wechseln(gruppe: String) -> bool:
	if not GRUPPEN.has(gruppe):
		return false
	_bau_sicherstellen()
	_aktueller_tab = gruppe
	var eintrag: Dictionary = _eintrag_finden(_aktueller_slot)
	if eintrag.is_empty() or str(eintrag.get("gruppe", "")) != gruppe:
		_aktueller_slot = _erster_slot(gruppe)
	if ist_offen():
		_aktualisieren()
	return true


## Slot-IDs eines Reiters (ohne Gruppe: aktiver Reiter) in Datenreihenfolge.
func slots(gruppe: String = "") -> Array:
	_bau_sicherstellen()
	var ziel: String = gruppe if gruppe != "" else _aktueller_tab
	var ergebnis: Array = []
	for eintrag: Dictionary in _eintraege:
		if str(eintrag.get("gruppe", "")) == ziel:
			ergebnis.append(str(eintrag.get("id", "")))
	return ergebnis


func slot_titel(slot_id: String) -> String:
	var eintrag: Dictionary = _eintrag_finden(slot_id)
	return str(eintrag.get("titel", ""))


## Wählt einen Tutorial-Slot (wechselt bei Bedarf den Reiter). Unbekannt → false.
func slot_waehlen(slot_id: String) -> bool:
	var eintrag: Dictionary = _eintrag_finden(slot_id)
	if eintrag.is_empty():
		return false
	_aktueller_tab = str(eintrag.get("gruppe", "gebiet"))
	_aktueller_slot = slot_id
	if ist_offen():
		_aktualisieren()
	return true


func aktueller_slot() -> String:
	return _aktueller_slot


func inhalt_titel() -> String:
	var eintrag: Dictionary = _eintrag_finden(_aktueller_slot)
	return str(eintrag.get("titel", ""))


func inhalt_text() -> String:
	var eintrag: Dictionary = _eintrag_finden(_aktueller_slot)
	return str(eintrag.get("text", ""))


## Schritte des Slots; bei Sammel-Slots zusätzlich die Spot-Übersicht mit Raten aus data/runs.json.
func inhalt_zeilen() -> Array:
	var ergebnis: Array = []
	var eintrag: Dictionary = _eintrag_finden(_aktueller_slot)
	if eintrag.is_empty():
		return ergebnis
	var schritte: Variant = eintrag.get("schritte", [])
	if typeof(schritte) == TYPE_ARRAY:
		for schritt: Variant in schritte:
			ergebnis.append(str(schritt))
	var spots: Variant = eintrag.get("spots", [])
	if typeof(spots) == TYPE_ARRAY:
		for spot: Variant in spots:
			var spot_id: String = str(spot)
			var info: Dictionary = sammel_info(spot_id)
			if info.is_empty():
				continue
			var name: String = str(info.get("name", spot_id.capitalize()))
			if _zeilen_enthalten(ergebnis, name):
				# Daten-Schritte nennen den Spot schon (inkl. Rate) → keine Doppelzeile.
				continue
			var ressource: String = ressourcen_name(str(info.get("ressource", "")))
			var rate: float = sammel_ertrag_pro_minute(spot_id, 1)
			ergebnis.append("%s – %s: +%s pro Tier/Minute" % [name, ressource, komma1(rate)])
	return ergebnis


func anzahl() -> int:
	_bau_sicherstellen()
	return _eintraege.size()


func _zeilen_enthalten(zeilen: Array, text: String) -> bool:
	for zeile: Variant in zeilen:
		if str(zeile).contains(text):
			return true
	return false


# --- Aktionen ---------------------------------------------------------------

func _bei_tab_gedrueckt(gruppe: String) -> void:
	tab_wechseln(gruppe)


func _bei_slot_gedrueckt(slot_id: String) -> void:
	slot_waehlen(slot_id)


# --- Anzeige ----------------------------------------------------------------

func _aktualisieren() -> void:
	if not _gebaut or _slot_flow == null:
		return
	for gruppe: Variant in _tab_knoepfe.keys():
		var tab_knopf: Button = _tab_knoepfe[gruppe]
		tab_knopf.set_pressed_no_signal(str(gruppe) == _aktueller_tab)
	for kind: Node in _slot_flow.get_children():
		_slot_flow.remove_child(kind)
		kind.queue_free()
	_slot_knoepfe.clear()
	for slot_id: Variant in slots(_aktueller_tab):
		var id: String = str(slot_id)
		var knopf: Button = _knopf_umschalter(slot_titel(id), Vector2(0.0, 44.0))
		knopf.name = "Slot_" + id
		knopf.add_theme_font_size_override("font_size", 17)
		knopf.set_pressed_no_signal(id == _aktueller_slot)
		knopf.pressed.connect(_bei_slot_gedrueckt.bind(id))
		_slot_flow.add_child(knopf)
		_slot_knoepfe[id] = knopf
	var eintrag: Dictionary = _eintrag_finden(_aktueller_slot)
	if eintrag.is_empty() and _slot_flow.get_child_count() > 0:
		var erste: String = _erster_slot(_aktueller_tab)
		if erste != "":
			_aktueller_slot = erste
			eintrag = _eintrag_finden(_aktueller_slot)
			if _slot_knoepfe.has(erste):
				(_slot_knoepfe[erste] as Button).set_pressed_no_signal(true)
	_inhalt_titel_label.text = str(eintrag.get("titel", ""))
	_inhalt_text_label.text = str(eintrag.get("text", ""))
	_inhalt_text_label.visible = _inhalt_text_label.text != ""
	for kind: Node in _zeilen_box.get_children():
		_zeilen_box.remove_child(kind)
		kind.queue_free()
	for zeile: Variant in inhalt_zeilen():
		var label: Label = _text_label("• " + str(zeile), 17, true)
		_zeilen_box.add_child(label)
