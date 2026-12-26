extends "res://scenes/ui/welt_panel.gd"
class_name SammelPanel
## Sammel-Panel für die drei Ressourcen-Spots im Ressourcenlager (docs/welt_topologie.md 2.7).
## Max. 2 Tiere je Spot; jedes Tier sammelt nur an einem Ort (GameState.sammelplatz_tiere_setzen).
## Schnittstelle: docs/schnittstellen_runs.md 4.

const HINWEIS: String = "Wähle bis zu 2 Tiere. Sie sammeln automatisch – auch während du unterwegs bist."
const BREITE: float = 880.0

var _spot: String = ""
var _info_label: Label = null
var _ertrag_label: Label = null
var _tier_raster: GridContainer = null
var _hinweis_label: Label = null
var _tier_knoepfe: Dictionary = {}


func _inhalt_bauen(eltern: VBoxContainer) -> void:
	_info_label = _text_label(HINWEIS, 18, true)
	_info_label.name = "Hinweis"
	eltern.add_child(_info_label)
	_ertrag_label = _text_label("", 23)
	_ertrag_label.name = "Ertrag"
	_ertrag_label.add_theme_color_override("font_color", FARBE_AKZENT)
	eltern.add_child(_ertrag_label)
	_tier_raster = GridContainer.new()
	_tier_raster.name = "Tiere"
	_tier_raster.columns = 3
	_tier_raster.add_theme_constant_override("h_separation", 8)
	_tier_raster.add_theme_constant_override("v_separation", 8)
	eltern.add_child(_tier_raster)
	_hinweis_label = _text_label("", 18, true)
	_hinweis_label.name = "Meldung"
	_hinweis_label.add_theme_color_override("font_color", FARBE_AKZENT)
	eltern.add_child(_hinweis_label)
	var fertig: Button = _knopf("Fertig", Vector2(220.0, 54.0))
	fertig.name = "Fertig"
	fertig.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fertig.pressed.connect(schliessen)
	eltern.add_child(fertig)
	EventBus.sammelplaetze_geaendert.connect(_bei_sammelplaetze_geaendert)
	EventBus.tier_geaendert.connect(_bei_tier_geaendert)
	EventBus.spielstand_geladen.connect(_bei_sammelplaetze_geaendert)


## Öffnet das Panel für einen Spot (holzfaellerlager, erzmine, steinbruch).
func oeffnen(spot_id: String) -> void:
	if not GameState.SAMMELPLAETZE.has(spot_id):
		return
	_spot = spot_id
	if _hinweis_label != null:
		_hinweis_label.text = ""
	var info: Dictionary = sammel_info(spot_id)
	var titel: String = str(info.get("name", spot_id.capitalize()))
	_oeffnen_grundlegend(titel, BREITE)


func spot_id() -> String:
	return _spot


func gewaehlte_tiere() -> Array:
	if _spot == "":
		return []
	return GameState.sammelplatz_tiere(_spot)


## Schaltet ein Tier für diesen Spot um. true = sammelt jetzt hier; false = abgewählt oder abgelehnt
## (unbekanntes Tier, nicht im Besitz oder schon 2 Tiere an diesem Spot).
func tier_umschalten(tier_id: String) -> bool:
	if _spot == "" or tier_id == "":
		return false
	if not GameState.tier_besitzen(tier_id):
		return false
	var aktuell: Array = GameState.sammelplatz_tiere(_spot)
	if aktuell.has(tier_id):
		aktuell.erase(tier_id)
		_speichern(aktuell)
		_aktualisieren()
		_hinweis_setzen("")
		return false
	if aktuell.size() >= GameState.SAMMEL_MAX_TIERE:
		_hinweis_setzen("Hier sammeln höchstens %d Tiere. Wähle zuerst eines ab." % GameState.SAMMEL_MAX_TIERE)
		_aktualisieren()
		return false
	aktuell.append(tier_id)
	_speichern(aktuell)
	_aktualisieren()
	_hinweis_setzen("")
	return true


## Ertragszeile, z. B. „2 Tiere · +4,0/min Holz“.
func ertrag_text() -> String:
	if _spot == "":
		return ""
	var info: Dictionary = sammel_info(_spot)
	var ressource_id: String = str(info.get("ressource", ""))
	var ressource: String = ressourcen_name(ressource_id)
	var anzahl: int = GameState.sammelplatz_tiere(_spot).size()
	var rate: float = sammel_ertrag_pro_minute(_spot, anzahl)
	var tiere_text: String = "1 Tier" if anzahl == 1 else "%d Tiere" % anzahl
	return "%s · +%s/min %s" % [tiere_text, komma1(rate), ressource]


func _speichern(ids: Array) -> void:
	if _spot == "":
		return
	if GameState.sammelplatz_tiere_setzen(_spot, ids):
		if automatisch_speichern:
			SaveManager.speichern()


func _hinweis_setzen(text: String) -> void:
	if _hinweis_label != null:
		_hinweis_label.text = text


func _bei_geschlossen() -> void:
	_spot = ""
	if _hinweis_label != null:
		_hinweis_label.text = ""


func _aktualisieren() -> void:
	if not _gebaut or _ertrag_label == null:
		return
	if _spot == "":
		_ertrag_label.text = ""
		return
	var info: Dictionary = sammel_info(_spot)
	_titel_label.text = str(info.get("name", _spot.capitalize()))
	var gewaehlt: Array = GameState.sammelplatz_tiere(_spot)
	_ertrag_label.text = ertrag_text()
	var plaetze: Dictionary = GameState.sammelplaetze()
	# Tier-Knöpfe neu aufbauen (Roster kann sich ändern) und Zustände setzen.
	for kind: Node in _tier_raster.get_children():
		_tier_raster.remove_child(kind)
		kind.queue_free()
	_tier_knoepfe.clear()
	for tier_id: String in besessene_tier_ids():
		var anderer_ort: String = ""
		for spot: String in SPOT_REIHENFOLGE:
			if spot == _spot:
				continue
			var liste: Variant = plaetze.get(spot, [])
			if typeof(liste) == TYPE_ARRAY and (liste as Array).has(tier_id):
				anderer_ort = str((sammel_info(spot) as Dictionary).get("name", spot))
				break
		var text: String = tier_name(tier_id)
		if anderer_ort != "":
			text += " (%s)" % anderer_ort
		var knopf: Button = _knopf_umschalter(text, Vector2(270.0, 46.0))
		knopf.name = "Tier_" + tier_id
		knopf.tooltip_text = text
		knopf.set_pressed_no_signal(gewaehlt.has(tier_id))
		knopf.pressed.connect(_bei_tier_gedrueckt.bind(tier_id))
		_tier_raster.add_child(knopf)
		_tier_knoepfe[tier_id] = knopf


func _bei_tier_gedrueckt(tier_id: String) -> void:
	# Umschalter-Knopf hat sich selbst umgeschaltet; tier_umschalten setzt den echten Zustand.
	tier_umschalten(tier_id)


func _bei_sammelplaetze_geaendert() -> void:
	if ist_offen():
		_aktualisieren()


func _bei_tier_geaendert(_tier_id: String) -> void:
	if ist_offen():
		_aktualisieren()
