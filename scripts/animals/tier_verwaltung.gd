extends Node2D
## Zeigt alle Tiere im aktuellen Gebiet (Agent 4).
## Agent 3 hängt diese Szene (res://scenes/animals/tier_verwaltung.tscn) in jede Gebietsszene innerhalb
## des Y-Sort-Bereichs ein. Sie:
## - legt je Tierart aus GameState.alle_tiere() einen Tier-Knoten an (res://scenes/animals/tier.tscn),
##   der ein PNG-Platzhalter-Sprite zeigt (res://assets/art/tiere/<tier_id>.png, 1:1 ueberschreibbar),
## - zeigt arbeitende Tiere an ihrem Arbeitsort (Gebiet oder Gebäudetyp aus "arbeitsort"),
## - öffnet beim Antippen eines Tieres das Info-Panel (res://scenes/animals/info_panel.tscn),
## - aktualisiert sich bei EventBus.gebiet_gewechselt / tier_geaendert / tier_hinzugefuegt /
##   spielstand_geladen / gebaeude_geaendert.
## Grafik: nur Sprite2D mit PNG-Platzhaltern, keine Polygon2D-/Vektor-Grafik, keine Rigs.

const TierSkript = preload("res://scripts/animals/tier.gd")
const TierDaten = preload("res://scripts/animals/tier_daten.gd")
const TIER_SZENE: String = "res://scenes/animals/tier.tscn"
const INFO_PANEL_SZENE: String = "res://scenes/animals/info_panel.tscn"
## Schutz vor doppelter Verarbeitung: Touch erzeugt (Projekt-Einstellung) zusätzlich Mausereignisse.
const TOUCH_SCHUTZ_MS: int = 250

var _tiere: Dictionary = {}
var _panel: CanvasLayer = null
var _letzter_touch_ms: int = -100000
var _neu_aufbau_geplant: bool = false


func _ready() -> void:
	y_sort_enabled = true
	EventBus.gebiet_gewechselt.connect(_bei_gebiet_gewechselt)
	EventBus.tier_geaendert.connect(_bei_tier_geaendert)
	EventBus.tier_hinzugefuegt.connect(_bei_tier_geaendert)
	EventBus.spielstand_geladen.connect(_bei_spielstand_geladen)
	EventBus.gebaeude_geaendert.connect(_bei_gebaeude_geaendert)
	neu_aufbauen()


# --- Öffentliche Schnittstelle (auch für Vorschau und Prüfungen) ------------

## Öffnet das Info-Panel für ein Tier.
func tafel_oeffnen(tier_id: String) -> void:
	if not GameState.tier_besitzen(tier_id):
		return
	_panel_anlegen()
	if _panel != null and is_instance_valid(_panel) and _panel.has_method("oeffnen"):
		_panel.call("oeffnen", tier_id)


## Liefert den Tier-Knoten zu einer ID (null, wenn das Tier nicht im aktuellen Gebiet ist).
func tier_knoten(tier_id: String) -> Node2D:
	if _tiere.has(tier_id):
		var knoten: Variant = _tiere[tier_id]
		if is_instance_valid(knoten):
			return knoten as Node2D
	return null


## Anzahl der gerade angezeigten Tiere.
func tier_anzahl() -> int:
	var anzahl: int = 0
	for wert: Variant in _tiere.values():
		if is_instance_valid(wert):
			anzahl += 1
	return anzahl


## Alle angezeigten Tier-IDs im aktuellen Gebiet.
func tier_ids() -> Array[String]:
	var ergebnis: Array[String] = []
	for id: Variant in _tiere.keys():
		if is_instance_valid(_tiere[id]):
			ergebnis.append(str(id))
	return ergebnis


func info_panel() -> CanvasLayer:
	if _panel != null and is_instance_valid(_panel):
		return _panel
	return null


## Baut alle Tier-Knoten neu auf (z. B. nach Gebietswechsel oder Laden).
func neu_aufbauen() -> void:
	_neu_aufbau_geplant = false
	if not is_inside_tree():
		return
	for id: Variant in _tiere.keys():
		_knoten_entfernen(str(id))
	for kind: Node in get_children():
		if kind.name.begins_with("Tier_"):
			remove_child(kind)
			kind.queue_free()
	for wert: Variant in GameState.alle_tiere():
		if typeof(wert) != TYPE_DICTIONARY:
			continue
		var tier_id: String = str((wert as Dictionary).get("id", ""))
		if tier_id == "":
			continue
		_bei_tier_geaendert(tier_id)


# --- Signale -----------------------------------------------------------------

func _bei_gebiet_gewechselt(_gebiet_id: String) -> void:
	# Main tauscht die Gebietsszene; nicht während des Signals neu aufbauen.
	if _neu_aufbau_geplant:
		return
	_neu_aufbau_geplant = true
	call_deferred("_verzoegert_neu_aufbauen")


func _verzoegert_neu_aufbauen() -> void:
	if is_inside_tree():
		neu_aufbauen()


func _bei_spielstand_geladen() -> void:
	neu_aufbauen()
	_panel_aktualisieren("")


func _bei_gebaeude_geaendert(_instanz_id: String) -> void:
	# Arbeitet ein Tier an einem Gebäude, kann sich sein Arbeitsplatz verschoben haben.
	if not is_inside_tree():
		return
	for id: Variant in _tiere.keys():
		var knoten: Variant = _tiere[id]
		if is_instance_valid(knoten) and bool((knoten as Node).get("arbeit_aktiv")):
			_bei_tier_geaendert(str(id))


func _bei_tier_geaendert(tier_id: String) -> void:
	if not is_inside_tree():
		return
	if not GameState.tier_besitzen(tier_id):
		_knoten_entfernen(tier_id)
		_panel_aktualisieren(tier_id)
		return
	var spielstand: Dictionary = GameState.tier_holen(tier_id)
	if str(spielstand.get("id", "")) == "":
		spielstand = spielstand.duplicate(true)
		spielstand["id"] = tier_id
	var standort: Dictionary = _standort(spielstand)
	if not bool(standort["sichtbar"]):
		_knoten_entfernen(tier_id)
		_panel_aktualisieren(tier_id)
		return
	var gebiet: String = str(standort["gebiet"])
	var arbeit: bool = bool(standort["arbeit"])
	var platz: Vector2 = standort["position"]
	var knoten: Node2D = tier_knoten(tier_id)
	if knoten == null:
		_tiere.erase(tier_id)
		knoten = _knoten_anlegen(tier_id, spielstand, gebiet, arbeit, platz)
		if knoten == null:
			return
		_tiere[tier_id] = knoten
	else:
		var war_arbeit: bool = bool(knoten.get("arbeit_aktiv"))
		var alter_platz_wert: Variant = knoten.get("arbeitsplatz")
		var alter_platz: Vector2 = alter_platz_wert if typeof(alter_platz_wert) == TYPE_VECTOR2 else Vector2.ZERO
		var muss_neu: bool = arbeit != war_arbeit
		if arbeit and not muss_neu and platz.distance_to(alter_platz) > 0.5:
			muss_neu = true
		if str(knoten.get("angezeigtes_gebiet")) != gebiet:
			muss_neu = true
		if muss_neu:
			knoten.call("setze_aufstellung", gebiet, arbeit, platz, platz)
		knoten.call("aktualisieren", spielstand)
	_panel_aktualisieren(tier_id)


# --- Aufbau der Tier-Knoten --------------------------------------------------

func _knoten_anlegen(tier_id: String, spielstand: Dictionary, gebiet: String, arbeit: bool, platz: Vector2) -> Node2D:
	if not ResourceLoader.exists(TIER_SZENE):
		push_error("Tierverwaltung: Tier-Szene fehlt: " + TIER_SZENE)
		return null
	var ressource: Resource = load(TIER_SZENE)
	if not (ressource is PackedScene):
		push_error("Tierverwaltung: Tier-Szene ist keine PackedScene: " + TIER_SZENE)
		return null
	var knoten: Node2D = (ressource as PackedScene).instantiate() as Node2D
	if knoten == null:
		return null
	knoten.name = "Tier_" + tier_id
	var steckbrief: Dictionary = TierDaten.steckbrief(tier_id)
	knoten.call("einrichten", tier_id, spielstand, steckbrief, gebiet, arbeit, platz, platz)
	knoten.position = platz
	add_child(knoten)
	return knoten


func _knoten_entfernen(tier_id: String) -> void:
	if not _tiere.has(tier_id):
		return
	var knoten: Variant = _tiere[tier_id]
	_tiere.erase(tier_id)
	if is_instance_valid(knoten):
		var als_knoten: Node = knoten as Node
		if als_knoten.get_parent() != null:
			als_knoten.get_parent().remove_child(als_knoten)
		als_knoten.queue_free()


# --- Standort-Berechnung -----------------------------------------------------

## Liefert: sichtbar (im aktuellen Gebiet?), gebiet, position (Fußpunkt), arbeit.
func _standort(spielstand: Dictionary) -> Dictionary:
	var aktuelles: String = GameState.aktuelles_gebiet()
	var heim: String = str(spielstand.get("gebiet", "hof"))
	if not TierSkript.GEBIET_IDS.has(heim):
		heim = "hof"
	var beschaeftigung: String = str(spielstand.get("beschaeftigung", "frei"))
	var ort: String = str(spielstand.get("arbeitsort", ""))
	if beschaeftigung == "arbeit" and ort != "":
		var gebiet: String = heim
		var platz: Vector2 = Vector2.ZERO
		if TierSkript.GEBIET_IDS.has(ort):
			gebiet = ort
			platz = _arbeitsplatz_gebiet(gebiet)
		else:
			var gebaeude: Dictionary = _erstes_gebaeude(ort)
			if not gebaeude.is_empty():
				var gebiet_wert: String = str(gebaeude.get("gebiet", heim))
				gebiet = gebiet_wert if TierSkript.GEBIET_IDS.has(gebiet_wert) else heim
				platz = GameState.gebaeude_position(str(gebaeude.get("instanz_id", ""))) + TierSkript.ARBEITSPLATZ_GEBAEUDE_VERSATZ
			else:
				platz = _arbeitsplatz_gebiet(gebiet)
		platz = _begrenzen(gebiet, platz)
		return {"sichtbar": gebiet == aktuelles, "gebiet": gebiet, "position": platz, "arbeit": true}
	var frei: Vector2 = _begrenzen(heim, _lese_position(spielstand, heim))
	return {"sichtbar": heim == aktuelles, "gebiet": heim, "position": frei, "arbeit": false}


func _lese_position(spielstand: Dictionary, gebiet: String) -> Vector2:
	var wert: Variant = spielstand.get("position", [])
	if typeof(wert) == TYPE_ARRAY and (wert as Array).size() >= 2:
		return Vector2(float((wert as Array)[0]), float((wert as Array)[1]))
	return grenzen_mitte(gebiet)


func _arbeitsplatz_gebiet(gebiet: String) -> Vector2:
	var wert: Variant = TierSkript.ARBEITSPLATZ_GEBIET.get(gebiet, null)
	if typeof(wert) == TYPE_VECTOR2:
		return wert
	return grenzen_mitte(gebiet)


func _begrenzen(gebiet: String, platz: Vector2) -> Vector2:
	var g: Rect2 = TierSkript.grenzen_fuer(gebiet)
	return Vector2(clampf(platz.x, g.position.x, g.end.x), clampf(platz.y, g.position.y, g.end.y))


func grenzen_mitte(gebiet: String) -> Vector2:
	var g: Rect2 = TierSkript.grenzen_fuer(gebiet)
	return g.get_center()


func _erstes_gebaeude(typ: String) -> Dictionary:
	for wert: Variant in GameState.gebaeude_liste():
		if typeof(wert) == TYPE_DICTIONARY and str((wert as Dictionary).get("typ", "")) == typ:
			return wert as Dictionary
	return {}


# --- Info-Panel --------------------------------------------------------------

func _panel_anlegen() -> void:
	if _panel != null and is_instance_valid(_panel):
		return
	if not ResourceLoader.exists(INFO_PANEL_SZENE):
		push_error("Tierverwaltung: Info-Panel fehlt: " + INFO_PANEL_SZENE)
		return
	var ressource: Resource = load(INFO_PANEL_SZENE)
	if not (ressource is PackedScene):
		return
	_panel = (ressource as PackedScene).instantiate() as CanvasLayer
	if _panel == null:
		return
	_panel.name = "InfoPanel"
	_panel.visible = false
	if _panel.has_signal("interaktion"):
		_panel.connect("interaktion", Callable(self, "_bei_interaktion"))
	add_child(_panel)


func _panel_aktualisieren(tier_id: String) -> void:
	if _panel != null and is_instance_valid(_panel) and _panel.has_method("bei_tier_geaendert"):
		_panel.call("bei_tier_geaendert", tier_id)


func _bei_interaktion(tier_id: String, text: String) -> void:
	var knoten: Node2D = tier_knoten(tier_id)
	if knoten != null and knoten.has_method("reaktion_spielen"):
		knoten.call("reaktion_spielen", text)


# --- Eingabe: Tier antippen --------------------------------------------------

func _unhandled_input(ereignis: InputEvent) -> void:
	if not is_inside_tree() or _tiere.is_empty():
		return
	var punkt: Vector2 = Vector2.ZERO
	var ist_press: bool = false
	if ereignis is InputEventMouseButton:
		var mb: InputEventMouseButton = ereignis as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed and not _ist_touch_nachlaeufer():
			punkt = mb.position
			ist_press = true
	elif ereignis is InputEventScreenTouch:
		var st: InputEventScreenTouch = ereignis as InputEventScreenTouch
		_letzter_touch_ms = Time.get_ticks_msec()
		if st.index == 0 and st.pressed:
			punkt = st.position
			ist_press = true
	if not ist_press:
		return
	var treffer: String = _treffer(punkt)
	if treffer == "":
		return
	tafel_oeffnen(treffer)
	get_viewport().set_input_as_handled()


func _ist_touch_nachlaeufer() -> bool:
	return Time.get_ticks_msec() - _letzter_touch_ms < TOUCH_SCHUTZ_MS


## Triff das vorderste Tier (größtes y), dessen Trefferfläche den Punkt enthält.
func _treffer(punkt: Vector2) -> String:
	var beste_id: String = ""
	var beste_y: float = -INF
	for id: Variant in _tiere.keys():
		var knoten: Variant = _tiere[id]
		if not is_instance_valid(knoten):
			continue
		var als_knoten: Node2D = knoten as Node2D
		var mitte: Vector2 = als_knoten.call("treffer_mitte_global")
		var radius: float = float(als_knoten.call("treffer_radius"))
		if punkt.distance_to(mitte) <= radius and als_knoten.position.y > beste_y:
			beste_y = als_knoten.position.y
			beste_id = str(id)
	return beste_id
