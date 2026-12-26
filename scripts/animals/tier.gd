extends Node2D
## Ein Tier im Gebiet (Agent 4): Darstellung als Sprite2D, Zustandsmaschine und Reaktionen.
## - Grafik strikt austauschbar: PNG-Platzhalter unter res://assets/art/tiere/<tier_id>.png
##   (sonst tier_platzhalter.png). Der Nutzer ueberschreibt die PNGs spaeter 1:1.
## - KEINE Polygon2D-/Vektor-Grafik und KEINE Skelett-Rigs. Tiere bleiben reine Tiere:
##   keine Default-Accessoires, keine eingebauten Huete.
## - Accessoires: Platzhalter-Sprite res://assets/art/accessoires/platzhalter.png an
##   Slot-Positionen (Kopf, Hals, Ruecken, Pfote), nur wenn der Spielstand eines traegt.
## - Fluechtige Zustaende (Laufen, Stehen, Fressen, Schlafen, Spielen) leben nur in der Darstellung.
##   Arbeit kommt aus dem Spielstand (beschaeftigung == "arbeit", arbeitsort).
## - Ursprung (0,0) = Fusspunkt. Blickrichtung rechts, Spiegeln ueber scale.x der Haltung.

const TierDaten = preload("res://scripts/animals/tier_daten.gd")

enum Zustand { STEHEN, LAUFEN, FRESSEN, SCHLAFEN, SPIELEN, ARBEITEN }

## Gebiete laut docs/welt_topologie.md.
const GEBIET_IDS: Array[String] = ["hof", "stadt", "kolosseum", "waldsee", "kreuzung", "sackgasse", "waldlichtung", "westland"]
## Erlaubte Laufbereiche je Gebiet (Fusspunkt). Hof: innerhalb des Zauns (Topologie-Doku 2.1).
## Stadt (3200x1800): Streifen suedlich der Gebaeude (Rathaus/Läden enden bei y 1180); Waldsee (2400x1400):
## Wald- und Uferstreifen noerdlich des grossen Sees (See ab y ca. 550); Westland: Wiese noerdlich des Weges.
const LAUF_BEREICHE: Dictionary = {
	"hof": Rect2(300.0, 800.0, 2600.0, 780.0),
	"stadt": Rect2(360.0, 1300.0, 2280.0, 200.0),
	"kolosseum": Rect2(260.0, 720.0, 1080.0, 180.0),
	"waldsee": Rect2(240.0, 260.0, 1950.0, 280.0),
	"kreuzung": Rect2(160.0, 760.0, 700.0, 240.0),
	"sackgasse": Rect2(220.0, 200.0, 1500.0, 760.0),
	"waldlichtung": Rect2(260.0, 660.0, 1080.0, 260.0),
	"westland": Rect2(260.0, 360.0, 1400.0, 520.0),
}
## Platzhalter-Arbeitsplaetze je Gebiet (Fusspunkt), jeweils innerhalb des Laufbereichs.
const ARBEITSPLATZ_GEBIET: Dictionary = {
	"hof": Vector2(1560.0, 1250.0),
	"stadt": Vector2(1280.0, 1400.0),
	"kolosseum": Vector2(800.0, 820.0),
	"waldsee": Vector2(1300.0, 500.0),
	"kreuzung": Vector2(760.0, 820.0),
	"sackgasse": Vector2(1140.0, 700.0),
	"waldlichtung": Vector2(800.0, 760.0),
	"westland": Vector2(960.0, 600.0),
}
## Versatz unterhalb eines Gebaeudes, wenn der Arbeitsort ein Gebaeudetyp ist.
const ARBEITSPLATZ_GEBAEUDE_VERSATZ: Vector2 = Vector2(0.0, 64.0)

## PNG-Pfade (austauschbare Platzhalter, 1:1 ueberschreibbar).
const TIER_BILDER_PFAD: String = "res://assets/art/tiere/"
const TIER_BILD_STANDARD: String = "res://assets/art/tiere/tier_platzhalter.png"
const SCHATTEN_BILD: String = "res://assets/art/tiere/schatten.png"
const HINWEIS_BILD_PRAEFIX: String = "res://assets/art/tiere/hinweis_"
const ACCESSOIRE_PLATZHALTER: String = "res://assets/art/accessoires/platzhalter.png"

const ZUSTAND_NAMEN: Array[String] = ["stehen", "laufen", "fressen", "schlafen", "spielen", "arbeiten"]
const HINWEIS_ZUSTAENDE: Array[String] = ["fressen", "schlafen", "spielen", "arbeiten"]
const HINWEIS_GROESSE: float = 36.0
## Anteil der Bildbreite/-hoehe fuer die Accessoire-Position (relativ zum Fusspunkt, y negativ = oben).
const ACCESSOIRE_OFFSET_ANTEIL: Dictionary = {
	"kopf": Vector2(0.0, -0.90),
	"hals": Vector2(0.0, -0.66),
	"ruecken": Vector2(0.0, -0.58),
	"pfote": Vector2(0.0, -0.06),
}
const ACCESSOIRE_FARBEN: Array = [
	Color("e8c56a"), Color("c96e56"), Color("8fbf7f"), Color("8fb6d6"), Color("d9a06b"), Color("b9a0e8"),
]
const TIER_FARBEN: Dictionary = {
	"katze": Color("e59a4a"),
	"ziege": Color("d8cdb8"),
	"ente": Color("f3d36b"),
	"frosch": Color("7fb069"),
}
const FARBE_TEXT: Color = Color("4b372b")
const LAUF_TEMPO: float = 72.0
## Laufweite um den Heimatplatz (Fusspunkt). Gross genug, dass sich Tiere im grossen Hof verteilen.
const LAUF_WEITE: float = 190.0
const ZUSTAND_DAUER: Dictionary = {
	Zustand.STEHEN: Vector2(1.2, 2.2),
	Zustand.FRESSEN: Vector2(3.8, 5.5),
	Zustand.SCHLAFEN: Vector2(4.5, 6.5),
	Zustand.SPIELEN: Vector2(3.0, 4.6),
}

var tier_id: String = ""
var eintrag: Dictionary = {}
var steckbrief: Dictionary = {}
var angezeigtes_gebiet: String = "hof"
var arbeit_aktiv: bool = false
var arbeitsplatz: Vector2 = Vector2.ZERO

var _haltung: Node2D = null
var _sprite: Sprite2D = null
var _schatten_sprite: Sprite2D = null
var _hinweis_sprite: Sprite2D = null
var _bild_breite: float = 120.0
var _bild_hoehe: float = 110.0
var _treffer_mitte: Vector2 = Vector2(0.0, -55.0)
var _treffer_radius: float = 70.0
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
		# Vorschau/Test: Szene direkt geladen, ohne einrichten() von aussen.
		var start: Vector2 = grenzen_mitte("hof")
		einrichten("katze", {"id": "katze", "zustand": "laufen", "accessoires": {}}, TierDaten.steckbrief("katze"), "hof", false, start, start)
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
	arbeitsplatz = _begrenzen(p_gebiet, p_arbeitsplatz)
	_eingerichtet = true
	position = arbeitsplatz if p_arbeit else _begrenzen(p_gebiet, p_frei_position)
	_rng.seed = hash(tier_id) + 7919


## Uebernimmt geaenderte Spielstandsdaten (Zuneigung, Arbeit, Accessoires) ohne den Laufzustand zu stoeren.
func aktualisieren(neuer_eintrag: Dictionary) -> void:
	eintrag = neuer_eintrag.duplicate(true)
	_accessoires_anwenden()


## Stellt das Tier neu auf (Gebiet, Arbeit an/aus, Arbeitsplatz) - z. B. nach "Zur Arbeit schicken".
func setze_aufstellung(gebiet: String, arbeit: bool, ort_position: Vector2, frei_position: Vector2) -> void:
	angezeigtes_gebiet = gebiet
	var war_arbeit: bool = arbeit_aktiv
	arbeit_aktiv = arbeit
	arbeitsplatz = _begrenzen(gebiet, ort_position)
	_heim = _begrenzen(gebiet, frei_position)
	if arbeit_aktiv:
		position = arbeitsplatz
		_zustand = Zustand.ARBEITEN
		_zustand_zeit = 0.0
		_hinweis_aktualisieren()
	elif war_arbeit:
		# Zurueck aus der Arbeit: am gewohnten Platz weiterlaufen.
		position = _heim
		_ziel = _heim
		_zustand_starten_mit(Zustand.STEHEN)
		_naechste_beschaeftigung()
	else:
		position = _begrenzen(gebiet, position)


## Startzustand aus dem Spielstand ("zustand") bzw. Arbeit.
func zustand_starten() -> void:
	if arbeit_aktiv:
		position = arbeitsplatz
		_heim = _begrenzen(angezeigtes_gebiet, position)
		_zustand = Zustand.ARBEITEN
		_zustand_zeit = 0.0
		_hinweis_aktualisieren()
		return
	position = _begrenzen(angezeigtes_gebiet, position)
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


## Setzt einen Zustand ueber seinen Namen (fuer Vorschau, Pruefungen und Info-Panel).
func zustand_setzen(zustand_name: String) -> void:
	var index: int = ZUSTAND_NAMEN.find(zustand_name)
	if index < 0:
		return
	if index == Zustand.ARBEITEN:
		_zustand = Zustand.ARBEITEN
		_zustand_zeit = 0.0
		_hinweis_aktualisieren()
		return
	_zustand_starten_mit(index)


func zustand_name() -> String:
	return ZUSTAND_NAMEN[_zustand]


func hinweis_sichtbar() -> bool:
	return _hinweis_sprite != null and _hinweis_sprite.visible


func hinweis_textur_pfad() -> String:
	if _hinweis_sprite == null or _hinweis_sprite.texture == null:
		return ""
	return _hinweis_sprite.texture.resource_path


func accessoire_anzahl() -> int:
	return _accessoire_knoten.size()


## Globaler Mittelpunkt der Trefferflaeche (fuer Antippen in der Tierverwaltung).
func treffer_mitte_global() -> Vector2:
	return global_position + _treffer_mitte


func treffer_radius() -> float:
	return _treffer_radius


## Kurze Reaktion (z. B. "+2" nach Streicheln/Fuettern) als aufsteigender Text.
func reaktion_spielen(text: String) -> void:
	var label: Label = Label.new()
	label.name = "Reaktion"
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 26)
	label.add_theme_color_override("font_color", FARBE_TEXT)
	label.add_theme_color_override("font_outline_color", Color("fff6e6"))
	label.add_theme_constant_override("outline_size", 5)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.size = Vector2(240.0, 40.0)
	label.z_index = 10
	add_child(label)
	_schwebe_texte.append({
		"text": text,
		"label": label,
		"alter": 0.0,
		"dauer": 1.6,
		"start": Vector2(0.0, -_bild_hoehe - 34.0),
		"groesse": 26,
	})
	_react_zeit = 1.2
	if text.begins_with("Lecker") and not arbeit_aktiv:
		_zustand_starten_mit(Zustand.FRESSEN)


## Erlaubter Laufbereich eines Gebiets (statisch, ohne Szene testbar).
static func grenzen_fuer(gebiet: String) -> Rect2:
	var wert: Variant = LAUF_BEREICHE.get(gebiet, LAUF_BEREICHE["hof"])
	if typeof(wert) == TYPE_RECT2:
		return wert
	return LAUF_BEREICHE["hof"]


static func grenzen_mitte(gebiet: String) -> Vector2:
	return grenzen_fuer(gebiet).get_center()


# --- Aufbau (nur Sprite2D) ----------------------------------------------------

func _aufbauen() -> void:
	var tier_textur: Texture2D = _textur_laden(TIER_BILDER_PFAD + tier_id + ".png")
	_platzhalter = false
	if tier_textur == null:
		tier_textur = _textur_laden(TIER_BILD_STANDARD)
	if tier_textur == null:
		tier_textur = _fallback_textur(120, 100, _tier_farbe())
		_platzhalter = true
	_bild_breite = float(tier_textur.get_width())
	_bild_hoehe = float(tier_textur.get_height())
	_treffer_mitte = Vector2(0.0, -_bild_hoehe * 0.5)
	_treffer_radius = clampf(_bild_breite * 0.55, 58.0, 95.0)

	# Weicher Bodenschatten (eigenes Sprite2D-Bild, wenn vorhanden).
	var schatten_textur: Texture2D = _textur_laden(SCHATTEN_BILD)
	if schatten_textur != null:
		_schatten_sprite = Sprite2D.new()
		_schatten_sprite.name = "Schatten"
		_schatten_sprite.texture = schatten_textur
		_schatten_sprite.centered = true
		_schatten_sprite.position = Vector2(0.0, -4.0)
		_schatten_sprite.scale = Vector2(clampf(_bild_breite / 150.0, 0.6, 1.0), 0.9)
		add_child(_schatten_sprite)

	# Haltung: traegt Bild, Accessoires und alle Bewegungen (Spiegeln ueber scale.x).
	_haltung = Node2D.new()
	_haltung.name = "Haltung"
	add_child(_haltung)
	_sprite = Sprite2D.new()
	_sprite.name = "Bild"
	_sprite.texture = tier_textur
	_sprite.centered = false
	_sprite.position = Vector2(-_bild_breite * 0.5, -_bild_hoehe)
	_haltung.add_child(_sprite)

	# Zustands-Hinweis ueber dem Kopf (nur bei Fressen/Schlafen/Spielen/Arbeiten sichtbar).
	_hinweis_sprite = Sprite2D.new()
	_hinweis_sprite.name = "Hinweis"
	_hinweis_sprite.centered = true
	_hinweis_sprite.position = Vector2(0.0, -_bild_hoehe - 18.0)
	_hinweis_sprite.visible = false
	_hinweis_sprite.z_index = 5
	add_child(_hinweis_sprite)

	_accessoire_signatur = ""
	_accessoires_anwenden()


## Laedt nur Texturen unter res://; fehlt die Datei, gibt es null.
func _textur_laden(pfad: String) -> Texture2D:
	if pfad == "" or not pfad.begins_with("res://") or not ResourceLoader.exists(pfad):
		return null
	var ressource: Resource = load(pfad)
	if ressource is Texture2D:
		return ressource as Texture2D
	return null


## Einfache Rechteck-Textur als Notfall-Platzhalter, wenn keine PNG-Datei da ist (kein Polygon2D).
func _fallback_textur(breite: int, hoehe: int, farbe: Color) -> Texture2D:
	var bild: Image = Image.create(breite, hoehe, false, Image.FORMAT_RGBA8)
	bild.fill(Color(0.0, 0.0, 0.0, 0.0))
	var rand: Color = farbe.darkened(0.35)
	bild.fill_rect(Rect2i(6, 6, breite - 12, hoehe - 12), farbe)
	bild.fill_rect(Rect2i(6, 6, breite - 12, 6), rand)
	bild.fill_rect(Rect2i(6, hoehe - 12, breite - 12, 6), rand)
	bild.fill_rect(Rect2i(6, 6, 6, hoehe - 12), rand)
	bild.fill_rect(Rect2i(breite - 12, 6, 6, hoehe - 12), rand)
	return ImageTexture.create_from_image(bild)


func _tier_farbe() -> Color:
	var wert: Variant = TIER_FARBEN.get(tier_id, Color("d9a06b"))
	if typeof(wert) == TYPE_COLOR:
		return wert
	return Color("d9a06b")


# --- Accessoires (Slot-Sprites, keine Vektor-Grafik) -------------------------

## Legt ein Accessoire in einen Slot (oder entfernt es mit "") und zeigt den PNG-Platzhalter.
func accessoire_anlegen(slot: String, accessoire_id: String) -> bool:
	if not GameState.ACCESSOIRE_SLOTS.has(slot):
		return false
	if accessoire_id != "" and not GameState.accessoire_ist_bekannt(accessoire_id):
		return false
	var accessoires: Variant = eintrag.get("accessoires", {})
	if typeof(accessoires) != TYPE_DICTIONARY:
		accessoires = {}
		eintrag["accessoires"] = accessoires
	(accessoires as Dictionary)[slot] = accessoire_id
	_accessoires_anwenden()
	return true


func _accessoires_anwenden() -> void:
	var accessoires: Variant = eintrag.get("accessoires", {})
	if typeof(accessoires) != TYPE_DICTIONARY:
		accessoires = {}
	var signatur: String = ""
	for slot: String in GameState.ACCESSOIRE_SLOTS:
		signatur += "%s=%s;" % [slot, str((accessoires as Dictionary).get(slot, ""))]
	if signatur == _accessoire_signatur:
		return
	_accessoire_signatur = signatur
	for knoten: Node in _accessoire_knoten:
		if is_instance_valid(knoten):
			if knoten.get_parent() != null:
				knoten.get_parent().remove_child(knoten)
			knoten.queue_free()
	_accessoire_knoten.clear()
	if _haltung == null:
		return
	for slot: String in GameState.ACCESSOIRE_SLOTS:
		var id: String = str((accessoires as Dictionary).get(slot, ""))
		if id == "":
			continue
		var sprite: Sprite2D = _accessoire_sprite_erzeugen(id, slot)
		_haltung.add_child(sprite)
		_accessoire_knoten.append(sprite)


func _accessoire_sprite_erzeugen(id: String, slot: String) -> Sprite2D:
	var daten: Dictionary = TierDaten.listeneintrag(id)
	var grafik: String = str(daten.get("grafik", ""))
	var textur: Texture2D = _textur_laden(grafik)
	var ist_platzhalter: bool = textur == null
	if textur == null:
		textur = _textur_laden(ACCESSOIRE_PLATZHALTER)
	if textur == null:
		textur = _fallback_textur(64, 64, _accessoire_farbe(id))
	var sprite: Sprite2D = Sprite2D.new()
	sprite.name = "Accessoire_%s_%s" % [slot, id]
	sprite.texture = textur
	sprite.centered = true
	var anteil_wert: Variant = ACCESSOIRE_OFFSET_ANTEIL.get(slot, Vector2(0.0, -0.85))
	var anteil: Vector2 = anteil_wert if typeof(anteil_wert) == TYPE_VECTOR2 else Vector2(0.0, -0.85)
	sprite.position = Vector2(anteil.x * _bild_breite, anteil.y * _bild_hoehe)
	var faktor: float = clampf(_bild_hoehe / 170.0, 0.45, 0.8)
	sprite.scale = Vector2(faktor, faktor)
	if ist_platzhalter:
		sprite.modulate = _accessoire_farbe(id).lightened(0.1)
	return sprite


func _accessoire_farbe(id: String) -> Color:
	var index: int = absi(hash(id)) % ACCESSOIRE_FARBEN.size()
	var wert: Variant = ACCESSOIRE_FARBEN[index]
	if typeof(wert) == TYPE_COLOR:
		return wert
	return Color("e8c56a")


# --- Zustandsmaschine und Bewegung -------------------------------------------

func _process(delta: float) -> void:
	if not _eingerichtet:
		return
	_anim_zeit += delta
	_react_zeit = maxf(0.0, _react_zeit - delta)
	_schwebe_texte_aktualisieren(delta)
	if arbeit_aktiv:
		if _zustand != Zustand.ARBEITEN:
			_zustand = Zustand.ARBEITEN
			_zustand_zeit = 0.0
			_hinweis_aktualisieren()
	else:
		_freier_ablauf(delta)
	# Immer im erlaubten Laufbereich halten (auch nach Setzen von aussen).
	var g: Rect2 = grenzen_fuer(angezeigtes_gebiet)
	position = Vector2(clampf(position.x, g.position.x, g.end.x), clampf(position.y, g.position.y, g.end.y))
	_haltung_setzen()


func _freier_ablauf(delta: float) -> void:
	match _zustand:
		Zustand.LAUFEN:
			var dx: float = _ziel.x - position.x
			var schritt: float = LAUF_TEMPO * delta
			# Ankunft auch bei grossen Zeitschritten sicher erkennen (kein Pendeln ums Ziel).
			if absf(dx) <= maxf(3.0, schritt):
				position.x = _ziel.x
				_zustand_starten_mit(Zustand.STEHEN)
			else:
				_richtung = 1.0 if dx > 0.0 else -1.0
				position.x += _richtung * schritt
				var g: Rect2 = grenzen_fuer(angezeigtes_gebiet)
				position.x = clampf(position.x, g.position.x, g.end.x)
		Zustand.STEHEN, Zustand.FRESSEN, Zustand.SCHLAFEN, Zustand.SPIELEN:
			_zustand_zeit -= delta
			if _zustand_zeit <= 0.0:
				if _zustand == Zustand.STEHEN:
					_naechste_beschaeftigung()
				else:
					_zustand_starten_mit(Zustand.STEHEN)
		_:
			_zustand_starten_mit(Zustand.STEHEN)


## Waehlt die naechste Taetigkeit im Hof (gewichtet): laufen, stehen, fressen, schlafen, spielen.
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
	_hinweis_aktualisieren()


func _neues_ziel() -> void:
	var g: Rect2 = grenzen_fuer(angezeigtes_gebiet)
	var neues_x: float = clampf(_heim.x + _rng.randf_range(-LAUF_WEITE, LAUF_WEITE), g.position.x, g.end.x)
	if absf(neues_x - position.x) < 18.0:
		var ausweich: float = LAUF_WEITE if position.x <= _heim.x else -LAUF_WEITE
		neues_x = clampf(position.x + ausweich, g.position.x, g.end.x)
	_ziel = Vector2(neues_x, position.y)
	_zustand = Zustand.LAUFEN
	_hinweis_aktualisieren()


# --- Zustands-Hinweis (PNG-Sprite) -------------------------------------------

func _hinweis_aktualisieren() -> void:
	if _hinweis_sprite == null:
		return
	var zustand_name_aktuell: String = ZUSTAND_NAMEN[_zustand]
	if not HINWEIS_ZUSTAENDE.has(zustand_name_aktuell):
		_hinweis_sprite.visible = false
		return
	var textur: Texture2D = _textur_laden(HINWEIS_BILD_PRAEFIX + zustand_name_aktuell + ".png")
	if textur == null:
		# Ohne PNG kein Hinweis (keine Ersatz-Vektorgrafik).
		_hinweis_sprite.visible = false
		return
	_hinweis_sprite.texture = textur
	var faktor: float = HINWEIS_GROESSE / maxf(1.0, float(textur.get_width()))
	_hinweis_sprite.scale = Vector2(faktor, faktor)
	_hinweis_sprite.position = Vector2(0.0, -_bild_hoehe - 18.0)
	_hinweis_sprite.visible = true


# --- Prozedurale Bewegung auf dem Sprite2D -----------------------------------

## Grundhaltung je Zustand: kleines Huepfen, Atmen, Kippen, Schlaf-Flachheit.
func _haltung_setzen() -> void:
	if _haltung == null:
		return
	var r: float = _richtung
	var versatz: Vector2 = Vector2.ZERO
	var drehung: float = 0.0
	var skala_x: float = 1.0
	var skala_y: float = 1.0
	var t: float = _anim_zeit
	match _zustand:
		Zustand.STEHEN:
			skala_y = 1.0 + sin(t * 2.2) * 0.02
		Zustand.LAUFEN:
			versatz.y = -absf(sin(t * 7.5)) * 4.0
			drehung = r * sin(t * 7.5) * 0.05
		Zustand.FRESSEN:
			versatz.y = 3.0 + absf(sin(t * 7.0)) * 1.8
			drehung = r * (0.09 + sin(t * 7.0) * 0.03)
			skala_y = 0.95
		Zustand.SCHLAFEN:
			skala_y = 0.82 + sin(t * 1.6) * 0.015
			drehung = r * 0.05
			versatz.y = 2.0
		Zustand.SPIELEN:
			versatz.y = -absf(sin(t * 7.0)) * 14.0
			drehung = r * sin(t * 7.0) * 0.06
		Zustand.ARBEITEN:
			versatz.x = r * sin(t * 5.6) * 2.4
			versatz.y = absf(sin(t * 5.6)) * 1.6
			drehung = r * sin(t * 5.6) * 0.05
		_:
			pass
	if _react_zeit > 0.0 and _zustand != Zustand.ARBEITEN:
		versatz.y -= absf(sin((1.2 - _react_zeit) * PI * 2.2)) * 7.0
	_haltung.scale = Vector2(r * skala_x, skala_y)
	_haltung.position = versatz
	_haltung.rotation = drehung


# --- Aufsteigende Rueckmeldungstexte -----------------------------------------

func _schwebe_texte_aktualisieren(delta: float) -> void:
	for i: int in range(_schwebe_texte.size() - 1, -1, -1):
		var eintrag_text: Dictionary = _schwebe_texte[i]
		eintrag_text["alter"] = float(eintrag_text.get("alter", 0.0)) + delta
		var alter: float = float(eintrag_text["alter"])
		var dauer: float = maxf(0.01, float(eintrag_text.get("dauer", 1.6)))
		var label_wert: Variant = eintrag_text.get("label", null)
		if alter >= dauer:
			if typeof(label_wert) == TYPE_OBJECT and is_instance_valid(label_wert):
				(label_wert as Label).queue_free()
			_schwebe_texte.remove_at(i)
			continue
		if typeof(label_wert) == TYPE_OBJECT and is_instance_valid(label_wert):
			var label: Label = label_wert as Label
			var fortschritt: float = clampf(alter / dauer, 0.0, 1.0)
			var start_wert: Variant = eintrag_text.get("start", Vector2(0.0, -_bild_hoehe - 34.0))
			var start: Vector2 = start_wert if typeof(start_wert) == TYPE_VECTOR2 else Vector2(0.0, -_bild_hoehe - 34.0)
			var pos: Vector2 = start + Vector2(0.0, -28.0 * fortschritt)
			label.position = pos + Vector2(-120.0, -20.0)
			label.modulate.a = 1.0 - maxf(0.0, fortschritt - 0.6) / 0.4


func _begrenzen(gebiet: String, platz: Vector2) -> Vector2:
	var g: Rect2 = grenzen_fuer(gebiet)
	return Vector2(clampf(platz.x, g.position.x, g.end.x), clampf(platz.y, g.position.y, g.end.y))
