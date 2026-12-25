extends Node2D
## Ein Tier im Gebiet (Agent 4): Darstellung, Zustandsmaschine und Reaktionen.
## - Grafik strikt austauschbar: Rig-Szene NUR über "rig" aus data/tiere.json und nur über die
##   Rig-Schnittstelle (zustand_setzen, socket, accessoire_anlegen, socket_namen). Fehlt das Rig,
##   zeichnet diese Datei einen klar markierten [PLATZHALTER].
## - Accessoires nur über IDs aus data/accessoires.json; deren Grafik kommt aus "grafik".
##   Fehlt die Grafik, wird ein markierter [PLATZHALTER] als Kind am Socket-Bone befestigt.
## - Flüchtige Zustände (Laufen, Stehen, Fressen, Schlafen, Spielen) leben nur in der Darstellung.
##   Arbeit kommt aus dem Spielstand (beschaeftigung == "arbeit", arbeitsort).
## - Ursprung (0,0) = Fußpunkt zwischen den Pfoten. Schauen nach rechts, Spiegeln über scale.x.

const TierDaten = preload("res://scripts/animals/tier_daten.gd")
const PlatzhalterAccessoire = preload("res://scripts/animals/platzhalter_accessoire.gd")
const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")

enum Zustand { STEHEN, LAUFEN, FRESSEN, SCHLAFEN, SPIELEN, ARBEITEN }

const GEBIET_IDS: Array[String] = ["hof", "wildpfad", "lichtung", "bergwerk", "stadt"]
## Erlaubte Laufbereiche je Gebiet (Fußpunkt). Hof: unterhalb der Gebäude, vor dem Teich.
const GRENZEN: Dictionary = {
	"hof": Rect2(170.0, 476.0, 900.0, 150.0),
	"wildpfad": Rect2(250.0, 480.0, 780.0, 140.0),
	"lichtung": Rect2(250.0, 480.0, 780.0, 140.0),
	"bergwerk": Rect2(250.0, 500.0, 780.0, 120.0),
	"stadt": Rect2(160.0, 540.0, 960.0, 100.0),
}
## Platzhalter-Arbeitsplätze je Gebiet, wenn der Arbeitsort ein Gebiet ist.
const ARBEITSPLATZ_GEBIET: Dictionary = {
	"hof": Vector2(600.0, 512.0),
	"wildpfad": Vector2(660.0, 540.0),
	"lichtung": Vector2(640.0, 560.0),
	"bergwerk": Vector2(640.0, 590.0),
	"stadt": Vector2(620.0, 590.0),
}
## Versatz unterhalb eines Gebäudes, wenn der Arbeitsort ein Gebäudetyp ist.
const ARBEITSPLATZ_GEBAEUDE_VERSATZ: Vector2 = Vector2(0.0, 64.0)
## Darstellung je Tierart (Grafik bleibt über die Rig-Szene austauschbar, das sind nur Rahmendaten).
const RIG_SKALIERUNG: Dictionary = {"katze": 1.12, "ziege": 1.0, "ente": 1.0}
const SCHATTEN: Dictionary = {"katze": Vector2(52.0, 15.0), "ziege": Vector2(56.0, 17.0), "ente": Vector2(38.0, 11.0)}
const TREFFER_MITTE: Dictionary = {"katze": Vector2(0.0, -60.0), "ziege": Vector2(0.0, -64.0), "ente": Vector2(0.0, -36.0)}
const TREFFER_RADIUS: Dictionary = {"katze": 82.0, "ziege": 86.0, "ente": 70.0}
const FARBE_TEXT: Color = Color("4b372b")
const LAUF_TEMPO: float = 72.0
## Laufweite um den Heimatplatz (Fußpunkt). Groß genug, dass sich Tiere im Hof verteilen
## und ihre Zustände (Fressen/Schlafen/Spielen) nicht dauernd von anderen verdeckt werden.
const LAUF_WEITE: float = 150.0
const ZUSTAND_DAUER: Dictionary = {
	Zustand.STEHEN: Vector2(1.2, 2.2),
	Zustand.FRESSEN: Vector2(3.8, 5.5),
	Zustand.SCHLAFEN: Vector2(4.5, 6.5),
	Zustand.SPIELEN: Vector2(3.0, 4.6),
}
## Accessoire-Platzierung: Socket-Anker ist Standard; Offset/Rotation/Skalierung je Tier und Slot
## sind die dokumentierte Daten-Ausnahme (Rig-Bones haben je Tier andere Kopf-/Rückenhöhen).
const ACCESSOIRE_PLATZIERUNG: Dictionary = {
	"katze": {
		"kopf": {"offset": Vector2(0.0, -7.0), "rotation": -7.0, "skala": Vector2(0.95, 0.95)},
		"ruecken": {"offset": Vector2(0.0, -2.0), "rotation": 0.0, "skala": Vector2(0.92, 0.92)},
		"pfote": {"offset": Vector2(2.0, 0.0), "rotation": 0.0, "skala": Vector2(0.8, 0.8)},
	},
	"ziege": {
		"kopf": {"offset": Vector2(0.0, -3.0), "rotation": -5.0, "skala": Vector2(0.84, 0.84)},
		"ruecken": {"offset": Vector2(0.0, -2.0), "rotation": 0.0, "skala": Vector2(0.92, 0.92)},
		"pfote": {"offset": Vector2(2.0, 0.0), "rotation": 0.0, "skala": Vector2(0.8, 0.8)},
	},
	"ente": {
		"kopf": {"offset": Vector2(0.0, -1.0), "rotation": -4.0, "skala": Vector2(0.5, 0.5)},
		"ruecken": {"offset": Vector2(0.0, 0.0), "rotation": 0.0, "skala": Vector2(0.5, 0.5)},
		"pfote": {"offset": Vector2(1.0, 0.0), "rotation": 0.0, "skala": Vector2(0.55, 0.55)},
	},
}
const ACCESSOIRE_PLATZIERUNG_STANDARD: Dictionary = {
	"kopf": {"offset": Vector2(0.0, -4.0), "rotation": -5.0, "skala": Vector2(0.8, 0.8)},
	"ruecken": {"offset": Vector2(0.0, -2.0), "rotation": 0.0, "skala": Vector2(0.9, 0.9)},
	"pfote": {"offset": Vector2(1.0, 0.0), "rotation": 0.0, "skala": Vector2(0.7, 0.7)},
}
const ACCESSOIRE_FARBEN: Array = [
	Color("e8c56a"), Color("c96e56"), Color("8fbf7f"), Color("8fb6d6"), Color("d9a06b"), Color("b9a0e8"),
]

var tier_id: String = ""
var eintrag: Dictionary = {}
var steckbrief: Dictionary = {}
var angezeigtes_gebiet: String = "hof"
var arbeit_aktiv: bool = false
var arbeitsplatz: Vector2 = Vector2.ZERO

var _rig: Node2D = null
var _rig_basis: float = 1.0
var _schatten: Vector2 = Vector2(50.0, 14.0)
var _treffer_mitte: Vector2 = Vector2(0.0, -58.0)
var _treffer_radius: float = 78.0
var _zustand: int = Zustand.STEHEN
var _zustand_zeit: float = 2.0
var _ziel: Vector2 = Vector2.ZERO
var _heim: Vector2 = Vector2.ZERO
var _richtung: float = 1.0
var _anim_zeit: float = 0.0
var _react_zeit: float = 0.0
var _platzhalter: bool = false
var _accessoire_signatur: String = ""
var _accessoire_knoten: Array[Node] = []
var _schwebe_texte: Array[Dictionary] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _eingerichtet: bool = false


func _ready() -> void:
	if not _eingerichtet:
		# Vorschau/Test: Szene direkt geladen, ohne einrichten() von außen.
		var standard: Dictionary = GameState.tier_holen("katze")
		if standard.is_empty():
			standard = {"id": "katze", "zustand": "laufen", "accessoires": {}}
		einrichten("katze", standard, TierDaten.steckbrief("katze"), "hof", false, Vector2(560.0, 520.0), Vector2(560.0, 520.0))
	_aufbauen()
	zustand_starten()


## Wird von der Tierverwaltung vor add_child() aufgerufen.
func einrichten(
	p_tier_id: String,
	p_eintrag: Dictionary,
	p_steckbrief: Dictionary,
	p_gebiet: String,
	p_arbeit: bool,
	p_arbeitsplatz: Vector2,
	p_frei_position: Vector2
) -> void:
	tier_id = p_tier_id
	eintrag = p_eintrag.duplicate(true)
	steckbrief = p_steckbrief
	angezeigtes_gebiet = p_gebiet
	arbeit_aktiv = p_arbeit
	arbeitsplatz = p_arbeitsplatz
	_eingerichtet = true
	position = p_arbeitsplatz if p_arbeit else p_frei_position
	_rng.seed = hash(tier_id) + 7919


## Übernimmt geänderte Spielstandsdaten (Zuneigung, Arbeit, Accessoires) ohne den Laufzustand zu stören.
func aktualisieren(neuer_eintrag: Dictionary) -> void:
	eintrag = neuer_eintrag.duplicate(true)
	_accessoires_anwenden()


## Stellt das Tier neu auf (Gebiet, Arbeit an/aus, Arbeitsplatz) – z. B. nach "Zur Arbeit schicken".
func setze_aufstellung(gebiet: String, arbeit: bool, ort_position: Vector2, frei_position: Vector2) -> void:
	angezeigtes_gebiet = gebiet
	var war_arbeit: bool = arbeit_aktiv
	arbeit_aktiv = arbeit
	arbeitsplatz = ort_position
	if arbeit_aktiv:
		position = arbeitsplatz
		_heim = arbeitsplatz
		_zustand = Zustand.ARBEITEN
		_zustand_zeit = 0.0
		_rig_animation("stehen")
	elif war_arbeit:
		# Zurück aus der Arbeit: am gewohnten Platz weiterlaufen.
		position = frei_position
		_heim = frei_position
		_ziel = frei_position
		_zustand_starten_mit(Zustand.STEHEN)
		_naechste_beschaeftigung()


## Startzustand aus dem Spielstand ("zustand") bzw. Arbeit.
func zustand_starten() -> void:
	if arbeit_aktiv:
		position = arbeitsplatz
		_heim = arbeitsplatz
		_zustand = Zustand.ARBEITEN
		_zustand_zeit = 0.0
		_rig_animation("stehen")
		return
	_heim = position
	var start: String = str(eintrag.get("zustand", "laufen"))
	match start:
		"fressen":
			_zustand_starten_mit(Zustand.FRESSEN)
		"schlafen":
			_zustand_starten_mit(Zustand.SCHLAFEN)
		"spielen":
			_zustand_starten_mit(Zustand.SPIELEN)
		_:
			_neues_ziel()


## Globaler Mittelpunkt der Trefferfläche (für Antippen in der Tierverwaltung).
func treffer_mitte_global() -> Vector2:
	return global_position + _treffer_mitte


func treffer_radius() -> float:
	return _treffer_radius


## Kurze Reaktion (z. B. "+2" nach Streicheln/Füttern).
func reaktion_spielen(text: String) -> void:
	_schwebe_texte.append({
		"text": text,
		"alter": 0.0,
		"dauer": 1.6,
		"start": Vector2(0.0, _treffer_mitte.y - 30.0),
		"groesse": 26,
	})
	_react_zeit = 1.2
	if text.begins_with("Lecker") and not arbeit_aktiv:
		_zustand_starten_mit(Zustand.FRESSEN)
	queue_redraw()


## Erlaubter Laufbereich eines Gebiets (statisch, ohne Szene testbar).
static func grenzen_fuer(gebiet: String) -> Rect2:
	var ergebnis: Rect2 = GRENZEN["hof"]
	if GRENZEN.has(gebiet):
		var wert: Variant = GRENZEN[gebiet]
		if typeof(wert) == TYPE_RECT2:
			ergebnis = wert
	return ergebnis


# --- Aufbau ------------------------------------------------------------------

func _aufbauen() -> void:
	_rig_basis = float(RIG_SKALIERUNG.get(tier_id, 1.0))
	var schatten_wert: Variant = SCHATTEN.get(tier_id, Vector2(50.0, 14.0))
	if typeof(schatten_wert) == TYPE_VECTOR2:
		_schatten = schatten_wert
	var mitte_wert: Variant = TREFFER_MITTE.get(tier_id, Vector2(0.0, -58.0))
	if typeof(mitte_wert) == TYPE_VECTOR2:
		_treffer_mitte = mitte_wert
	_treffer_radius = float(TREFFER_RADIUS.get(tier_id, 78.0))
	var rig_pfad: String = TierDaten.rig_pfad(steckbrief)
	var szene: PackedScene = _szene_laden(rig_pfad)
	if szene != null:
		_rig = szene.instantiate() as Node2D
		if _rig != null:
			_rig.name = "Rig"
			add_child(_rig)
			_rig.scale = Vector2(_rig_basis, _rig_basis)
	if _rig == null:
		_platzhalter = true
	_accessoires_anwenden()


## Lädt nur Szenen unter res:// (Rig-/Accessoire-Pfade kommen aus den Datendateien).
func _szene_laden(pfad: String) -> PackedScene:
	if pfad == "" or not pfad.begins_with("res://") or not ResourceLoader.exists(pfad):
		return null
	var ressource: Resource = load(pfad)
	if ressource is PackedScene:
		return ressource as PackedScene
	return null


# --- Accessoires (Socket-Anker) ---------------------------------------------

func _accessoires_anwenden() -> void:
	var accessoires: Variant = eintrag.get("accessoires", {})
	if typeof(accessoires) != TYPE_DICTIONARY:
		accessoires = {}
	var signatur: String = ""
	for slot: String in GameState.ACCESSOIRE_SLOTS:
		signatur += "%s=%s;" % [slot, str(accessoires.get(slot, ""))]
	if signatur == _accessoire_signatur and _accessoire_signatur != "":
		return
	_accessoire_signatur = signatur
	for knoten: Node in _accessoire_knoten:
		if is_instance_valid(knoten):
			if knoten.get_parent() != null:
				knoten.get_parent().remove_child(knoten)
			knoten.queue_free()
	_accessoire_knoten.clear()
	if _rig == null or not _rig.has_method("accessoire_anlegen"):
		return
	for slot: String in GameState.ACCESSOIRE_SLOTS:
		var id: String = str(accessoires.get(slot, ""))
		if id == "":
			continue
		var daten: Dictionary = TierDaten.listeneintrag(id)
		var ziel_slot: String = slot
		if not _hat_socket(ziel_slot):
			var ausweich: String = str(daten.get("slot_ausweich", ""))
			if ausweich != "" and _hat_socket(ausweich):
				ziel_slot = ausweich
			else:
				push_warning("Tier %s: Slot %s hat keinen Socket, Accessoire %s wird übersprungen." % [tier_id, slot, id])
				continue
		var knoten: Node2D = _accessoire_erzeugen(id, daten, ziel_slot)
		if knoten == null:
			continue
		var platz: Dictionary = _platzierung(ziel_slot)
		var platz_offset: Variant = platz.get("offset", Vector2.ZERO)
		if typeof(platz_offset) != TYPE_VECTOR2:
			platz_offset = Vector2.ZERO
		var platz_skala: Variant = platz.get("skala", Vector2.ONE)
		if typeof(platz_skala) != TYPE_VECTOR2:
			# Zahlenwert = gleichmäßige Skalierung in beide Richtungen
			var faktor: float = float(platz_skala) if (typeof(platz_skala) == TYPE_FLOAT or typeof(platz_skala) == TYPE_INT) else 1.0
			platz_skala = Vector2(faktor, faktor)
		var erfolg: Variant = _rig.call(
			"accessoire_anlegen",
			ziel_slot,
			knoten,
			platz_offset,
			float(platz.get("rotation", 0.0)),
			platz_skala
		)
		if bool(erfolg):
			knoten.name = "Accessoire_%s_%s" % [ziel_slot, id]
			_accessoire_knoten.append(knoten)
		else:
			knoten.queue_free()
			push_warning("Tier %s: Accessoire %s konnte nicht am Socket %s befestigt werden." % [tier_id, id, ziel_slot])


func _hat_socket(slot: String) -> bool:
	if _rig == null or not _rig.has_method("socket"):
		return false
	if _rig.has_method("socket_namen"):
		var namen: Variant = _rig.call("socket_namen")
		if typeof(namen) == TYPE_ARRAY:
			return (namen as Array).has("socket_" + slot)
	return _rig.call("socket", "socket_" + slot) != null


## Accessoire-Knoten: echte Szene aus "grafik" (data/accessoires.json) oder markierter Platzhalter.
func _accessoire_erzeugen(id: String, daten: Dictionary, slot: String) -> Node2D:
	var grafik: String = str(daten.get("grafik", ""))
	var szene: PackedScene = _szene_laden(grafik)
	if szene != null:
		var knoten: Node = szene.instantiate()
		if knoten is Node2D:
			return knoten as Node2D
		knoten.free()
	# [PLATZHALTER]: eigene Vektorform, bis eine echte Accessoire-Szene unter "grafik" steht.
	var platzhalter: Node2D = PlatzhalterAccessoire.new()
	platzhalter.set("slot", slot)
	var farbe: Color = _accessoire_farbe(id)
	platzhalter.set("farbe", farbe)
	platzhalter.set("akzent", farbe.darkened(0.35))
	return platzhalter


func _accessoire_farbe(id: String) -> Color:
	var index: int = absi(hash(id)) % ACCESSOIRE_FARBEN.size()
	var wert: Variant = ACCESSOIRE_FARBEN[index]
	if typeof(wert) == TYPE_COLOR:
		return wert
	return Color("e8c56a")


func _platzierung(slot: String) -> Dictionary:
	var je_tier: Variant = ACCESSOIRE_PLATZIERUNG.get(tier_id, {})
	if typeof(je_tier) == TYPE_DICTIONARY and (je_tier as Dictionary).has(slot):
		var wert: Variant = (je_tier as Dictionary)[slot]
		if typeof(wert) == TYPE_DICTIONARY:
			return wert
	var standard: Variant = ACCESSOIRE_PLATZIERUNG_STANDARD.get(slot, ACCESSOIRE_PLATZIERUNG_STANDARD["kopf"])
	if typeof(standard) == TYPE_DICTIONARY:
		return standard
	return {"offset": Vector2.ZERO, "rotation": 0.0, "skala": Vector2.ONE}


# --- Zustandsmaschine und Bewegung -------------------------------------------

func _process(delta: float) -> void:
	if not _eingerichtet:
		return
	_anim_zeit += delta
	_react_zeit = maxf(0.0, _react_zeit - delta)
	_schwebe_texte_aktualisieren(delta)
	if arbeit_aktiv:
		_zustand = Zustand.ARBEITEN
	else:
		_freier_ablauf(delta)
	_rig_haltung_setzen()
	queue_redraw()


func _freier_ablauf(delta: float) -> void:
	match _zustand:
		Zustand.LAUFEN:
			var dx: float = _ziel.x - position.x
			if absf(dx) <= 3.0:
				position.x = _ziel.x
				_zustand_starten_mit(Zustand.STEHEN)
			else:
				_richtung = 1.0 if dx > 0.0 else -1.0
				position.x += _richtung * LAUF_TEMPO * delta
				_rig_animation("laufen")
		Zustand.STEHEN, Zustand.FRESSEN, Zustand.SCHLAFEN, Zustand.SPIELEN:
			_zustand_zeit -= delta
			if _zustand_zeit <= 0.0:
				if _zustand == Zustand.STEHEN:
					_naechste_beschaeftigung()
				else:
					_zustand_starten_mit(Zustand.STEHEN)
		_:
			_zustand_starten_mit(Zustand.STEHEN)


## Wählt die nächste Tätigkeit im Hof (gewichtet): laufen, stehen, fressen, schlafen, spielen.
func _naechste_beschaeftigung() -> void:
	var wert: float = _rng.randf()
	if wert < 0.42:
		_neues_ziel()
	elif wert < 0.58:
		_zustand_starten_mit(Zustand.STEHEN)
	elif wert < 0.76:
		_zustand_starten_mit(Zustand.FRESSEN)
	elif wert < 0.86:
		_zustand_starten_mit(Zustand.SCHLAFEN)
	else:
		_zustand_starten_mit(Zustand.SPIELEN)


func _zustand_starten_mit(zustand: int) -> void:
	_zustand = zustand
	var spanne_wert: Variant = ZUSTAND_DAUER.get(zustand, Vector2(2.0, 3.0))
	var spanne: Vector2 = spanne_wert if typeof(spanne_wert) == TYPE_VECTOR2 else Vector2(2.0, 3.0)
	_zustand_zeit = _rng.randf_range(spanne.x, spanne.y)
	_rig_animation("stehen")


func _neues_ziel() -> void:
	var g: Rect2 = grenzen_fuer(angezeigtes_gebiet)
	var neues_x: float = clampf(_heim.x + _rng.randf_range(-LAUF_WEITE, LAUF_WEITE), g.position.x, g.end.x)
	if absf(neues_x - position.x) < 18.0:
		var ausweich: float = LAUF_WEITE if position.x <= _heim.x else -LAUF_WEITE
		neues_x = clampf(position.x + ausweich, g.position.x, g.end.x)
	_ziel = Vector2(neues_x, position.y)
	_zustand = Zustand.LAUFEN
	_rig_animation("laufen")


func _rig_animation(zustand: String) -> void:
	if _rig != null and _rig.has_method("zustand_setzen"):
		_rig.call("zustand_setzen", zustand)


## Grundhaltung des Rigs je Zustand (kleine Platzhalter-Bewegungen zusätzlich zur Rig-Animation).
func _rig_haltung_setzen() -> void:
	if _rig == null:
		return
	var r: float = _richtung
	_rig.scale = Vector2(r * _rig_basis, _rig_basis)
	var versatz: Vector2 = Vector2.ZERO
	var drehung: float = 0.0
	var t: float = _anim_zeit
	match _zustand:
		Zustand.FRESSEN:
			versatz.y = absf(sin(t * 8.0)) * 1.6
			drehung = r * sin(t * 8.0) * 0.035
		Zustand.SCHLAFEN:
			drehung = r * 0.055
			versatz.y = 1.0
		Zustand.SPIELEN:
			versatz.y = -absf(sin(t * 7.0)) * 13.0
		Zustand.ARBEITEN:
			versatz.x = r * sin(t * 5.6) * 2.2
			versatz.y = absf(sin(t * 5.6)) * 1.4
			drehung = r * sin(t * 5.6) * 0.045
		_:
			pass
	if _react_zeit > 0.0 and _zustand != Zustand.ARBEITEN:
		versatz.y -= absf(sin((1.2 - _react_zeit) * PI * 2.2)) * 7.0
	_rig.position = versatz
	_rig.rotation = drehung


func _schwebe_texte_aktualisieren(delta: float) -> void:
	for i: int in range(_schwebe_texte.size() - 1, -1, -1):
		var eintrag_text: Dictionary = _schwebe_texte[i]
		eintrag_text["alter"] = float(eintrag_text.get("alter", 0.0)) + delta
		if float(eintrag_text["alter"]) >= float(eintrag_text.get("dauer", 1.6)):
			_schwebe_texte.remove_at(i)


# --- Zeichnen (Schatten, Platzhalter-Rig, Zustands-Hinweise, Reaktionen) ---

func _draw() -> void:
	# Weicher Schatten am Fußpunkt (unter dem Rig, weil _draw vor den Kindern läuft).
	CZ.zeichne_schatten(self, Vector2(0.0, 2.0), _schatten.x, _schatten.y, 0.95)
	if _platzhalter:
		_platzhalter_zeichnen()
	match _zustand:
		Zustand.FRESSEN:
			_fressen_zeichnen()
		Zustand.SCHLAFEN:
			_schlafen_zeichnen()
		Zustand.SPIELEN:
			_spielen_zeichnen()
		Zustand.ARBEITEN:
			_arbeiten_zeichnen()
		_:
			pass
	if _react_zeit > 0.0:
		_reaktion_zeichnen()
	_schwebe_texte_zeichnen()


## [PLATZHALTER]-Tier, wenn kein Rig eingetragen oder vorhanden ist.
func _platzhalter_zeichnen() -> void:
	var farbe: Color = _accessoire_farbe(tier_id)
	var d: float = _richtung
	CZ.zeichne(self, CZ.ellipse_punkte(Vector2(-4.0 * d, -34.0), 40.0, 28.0, 28), farbe, CZ.KONTUR, 3.0)
	CZ.zeichne(self, CZ.ellipse_punkte(Vector2(30.0 * d, -62.0), 24.0, 22.0, 24), farbe.lightened(0.12), CZ.KONTUR, 3.0)
	CZ.zeichne(self, CZ.ellipse_punkte(Vector2(36.0 * d, -58.0), 7.0, 8.0, 16), Color("33221a"), CZ.KONTUR, 1.4)
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(40.0 * d, -49.0), 10.0, 7.0, 16), Color("fdf2df"))
	for bein_x: float in [-25.0, -5.0, 14.0, 30.0]:
		CZ.zeichne(self, CZ.ellipse_punkte(Vector2(bein_x * d, -8.0), 8.0, 12.0, 14), farbe.darkened(0.1), CZ.KONTUR, 2.6)
	CZ.zeichne(self, CZ.ellipse_punkte(Vector2(-44.0 * d, -46.0), 14.0, 8.0, 16, d * 0.6), farbe.darkened(0.08), CZ.KONTUR, 2.6)
	var font: Font = ThemeDB.fallback_font
	draw_string(font, Vector2(-90.0, -104.0), "[PLATZHALTER]", HORIZONTAL_ALIGNMENT_CENTER, 180.0, 18, Color("b65a3c"))
	draw_string(font, Vector2(-90.0, -84.0), TierDaten.anzeigename(tier_id, steckbrief), HORIZONTAL_ALIGNMENT_CENTER, 180.0, 20, FARBE_TEXT)


## Fressen: Futterschale vor dem Tier (einfache Vektorform, austauschbar).
func _fressen_zeichnen() -> void:
	var zentrum: Vector2 = Vector2(_richtung * 46.0, -2.0)
	CZ.zeichne(self, CZ.ellipse_punkte(zentrum, 22.0, 8.0, 22), Color("d67c5e"), CZ.KONTUR, 2.6)
	CZ.zeichne(self, CZ.ellipse_punkte(zentrum + Vector2(0.0, -5.0), 18.0, 5.0, 18), Color("f2c36b"), CZ.KONTUR, 2.0)
	CZ.fleck_polygon(self, CZ.ellipse_punkte(zentrum + Vector2(-4.0, -6.0), 3.5, 2.0, 10), Color("8c5a2b"))
	CZ.fleck_polygon(self, CZ.ellipse_punkte(zentrum + Vector2(4.0, -5.4), 2.8, 1.7, 10), Color("8c5a2b"))


## Schlafen: aufsteigende "Z"-Buchstaben über dem Kopf.
func _schlafen_zeichnen() -> void:
	var font: Font = ThemeDB.fallback_font
	for i: int in 3:
		var phase: float = fmod(_anim_zeit * 0.45 + float(i) * 0.33, 1.0)
		var groesse: int = 18 + i * 6
		var x: float = _richtung * (18.0 + float(i) * 16.0)
		var y: float = -98.0 - float(i) * 16.0 - phase * 12.0
		var alpha: float = clampf(1.0 - phase, 0.0, 1.0)
		draw_string(font, Vector2(x - 20.0, y), "Z", HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, Color(0.29, 0.22, 0.17, alpha))


## Spielen: hüpfender Ball.
func _spielen_zeichnen() -> void:
	var d: float = _richtung
	var t: float = _anim_zeit
	var ball_x: float = d * (56.0 + sin(t * 3.2) * 20.0)
	var ball_y: float = -absf(sin(t * 7.0 + 1.3)) * 18.0 - 8.0
	CZ.zeichne_schatten(self, Vector2(ball_x, 0.0), 12.0, 4.0, 0.7)
	CZ.zeichne(self, CZ.ellipse_punkte(Vector2(ball_x, ball_y), 10.0, 10.0, 18), Color("f6d866"), CZ.KONTUR, 2.4)
	CZ.zeichne(self, CZ.ellipse_punkte(Vector2(ball_x, ball_y), 10.0, 3.2, 14), Color("c8553d"), CZ.KONTUR, 1.6)
	CZ.zeichne_glanz(self, Vector2(ball_x - 3.0, ball_y - 4.0), 3.0, 2.0, 0.45)


## Arbeiten: Platzhalter-Werkzeug (Spitzhacke) mit Schwung und Staubwölkchen.
func _arbeiten_zeichnen() -> void:
	var d: float = _richtung
	var t: float = _anim_zeit
	var hub: float = sin(t * 5.6 - 0.6)
	# Werkzeug etwas vor dem Tier (wird in _draw vor dem Rig gezeichnet, darum frei stehen lassen)
	var griff_unten: Vector2 = Vector2(d * 76.0, -12.0)
	var griff_oben: Vector2 = griff_unten + Vector2(d * (6.0 + hub * 3.0), -42.0 - hub * 8.0)
	CZ.zeichne_linie(self, PackedVector2Array([griff_unten, griff_oben]), Color("8a5a34"), 6.0)
	CZ.zeichne_linie(self, PackedVector2Array([griff_unten, griff_oben]), CZ.KONTUR, 1.8)
	var kopf_mitte: Vector2 = griff_oben
	var kopf_punkte: PackedVector2Array = PackedVector2Array([
		kopf_mitte + Vector2(-16.0 * d, 4.0), kopf_mitte + Vector2(0.0, -6.0),
		kopf_mitte + Vector2(16.0 * d, 4.0), kopf_mitte + Vector2(0.0, 2.0),
	])
	CZ.zeichne(self, kopf_punkte, Color("b8b2a8"), CZ.KONTUR, 2.4)
	for i: int in 3:
		var phase: float = fmod(t * 0.8 + float(i) * 0.33, 1.0)
		var staub_mitte: Vector2 = Vector2(d * (84.0 + phase * 26.0), -4.0 - phase * 10.0)
		CZ.fleck_polygon(self, CZ.ellipse_punkte(staub_mitte, 7.0 * (1.0 - phase * 0.4), 4.5, 12), Color(0.78, 0.72, 0.6, 0.55 * (1.0 - phase)))


## Reaktion auf Streicheln/Füttern: zwei kleine Herzen steigen auf.
func _reaktion_zeichnen() -> void:
	var fortschritt: float = 1.0 - clampf(_react_zeit / 1.2, 0.0, 1.0)
	var mitte: Vector2 = Vector2(_richtung * 12.0, _treffer_mitte.y - 44.0 - fortschritt * 18.0)
	var alpha: float = 1.0 - fortschritt * 0.7
	_herz_zeichnen(mitte + Vector2(-10.0, 0.0), 8.0, Color(0.9, 0.42, 0.45, alpha))
	_herz_zeichnen(mitte + Vector2(10.0, -10.0 - fortschritt * 6.0), 6.0, Color(0.95, 0.55, 0.55, alpha))


func _herz_zeichnen(mitte: Vector2, groesse: float, farbe: Color) -> void:
	draw_colored_polygon(CZ.ellipse_punkte(mitte + Vector2(-groesse * 0.5, 0.0), groesse * 0.55, groesse * 0.55, 14), farbe)
	draw_colored_polygon(CZ.ellipse_punkte(mitte + Vector2(groesse * 0.5, 0.0), groesse * 0.55, groesse * 0.55, 14), farbe)
	draw_colored_polygon(PackedVector2Array([
		mitte + Vector2(-groesse * 1.0, groesse * 0.25), mitte + Vector2(groesse * 1.0, groesse * 0.25), mitte + Vector2(0.0, groesse * 1.25),
	]), farbe)


## Aufsteigende Rückmeldungstexte (z. B. "+2", "Lecker! +5").
func _schwebe_texte_zeichnen() -> void:
	var font: Font = ThemeDB.fallback_font
	for text_daten: Dictionary in _schwebe_texte:
		var alter: float = float(text_daten.get("alter", 0.0))
		var dauer: float = maxf(0.01, float(text_daten.get("dauer", 1.6)))
		var fortschritt: float = clampf(alter / dauer, 0.0, 1.0)
		var start_wert: Variant = text_daten.get("start", Vector2(0.0, -108.0))
		var start: Vector2 = start_wert if typeof(start_wert) == TYPE_VECTOR2 else Vector2(0.0, -108.0)
		var pos: Vector2 = start + Vector2(0.0, -28.0 * fortschritt)
		var alpha: float = 1.0 - maxf(0.0, fortschritt - 0.6) / 0.4
		var groesse: int = int(text_daten.get("groesse", 26))
		draw_string(font, pos + Vector2(-110.0, 0.0), str(text_daten.get("text", "")), HORIZONTAL_ALIGNMENT_CENTER, 220.0, groesse, Color(0.42, 0.25, 0.14, alpha))
