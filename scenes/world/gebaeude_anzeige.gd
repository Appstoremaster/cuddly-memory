extends Node2D
## Zeigt ein Gebäude oder eine Deko aus dem Spielstand an (Agent 3).
##
## Grafik strikt austauschbar:
##   - Der Grafikpfad kommt aus data/gebaeude.json ("grafik") bzw. aus dem Fallback in
##     gebiet_layout.gd. Er zeigt auf eine Szene (.tscn) oder ein Deko-Skript (.gd).
##   - Interne Knoten der Art-Szenen werden nie angesprochen.
##   - Fehlt die Grafik, zeichnet diese Klasse einen klar als [PLATZHALTER] markierten Ersatz.
##   - Ursprung (0,0) = Fußpunkt (Bodenkontakt) der Grafik.

const FARBE_RAND: Color = Color("4b372b")
const FARBE_WAND: Color = Color("f6e8ca")
const FARBE_DACH: Color = Color("d67c5e")
const FARBE_WAND_STADT: Color = Color("e7d2b0")
const FARBE_DACH_STADT: Color = Color("c96e56")
const FARBE_DEKO: Color = Color("8ab774")
const FARBE_SCHATTEN: Color = Color(0.22, 0.16, 0.1, 0.16)

## Instanz-ID aus dem Spielstand (z. B. "farmhaus_1").
var instanz_id: String = ""
## Gebäudetyp aus data/gebaeude.json (z. B. "farmhaus").
var typ: String = ""
## Zusammengeführter Dateneintrag (Daten + Fallback).
var daten: Dictionary = {}
## Fußabdruck in Pixeln (Breite x Höhe) für Treffererkennung und Markierung.
var groesse: Vector2 = Vector2(160.0, 120.0)
## Eingehängte Grafik (null = Platzhalter wird gezeichnet).
var art_knoten: Node2D = null
## Zaun: Ursprung liegt am linken Ende statt in der Mitte.
var fusspunkt_links: bool = false
## Text für den Platzhalter-Dialog (nur Stadt-Dienste, sonst "").
var info_text: String = ""
## True, während das Objekt gezogen wird.
var ziehen_aktiv: bool = false


## Richtet die Anzeige ein. grafik_pfad ist der austauschbare Grafikpfad (Szene .tscn oder Skript .gd).
func einrichten(neue_instanz_id: String, neuer_typ: String, eintrag: Dictionary, grafik_pfad: String, neuer_info_text: String = "") -> void:
	instanz_id = neue_instanz_id
	typ = neuer_typ
	daten = eintrag
	info_text = neuer_info_text
	name = "Gebaeude_" + instanz_id
	fusspunkt_links = typ == "zaun"
	var groesse_daten: Variant = eintrag.get("groesse_px", [])
	if typeof(groesse_daten) == TYPE_ARRAY and (groesse_daten as Array).size() >= 2:
		var liste: Array = groesse_daten
		groesse = Vector2(float(liste[0]), float(liste[1]))
	art_knoten = _grafik_laden(grafik_pfad, eintrag)
	if art_knoten != null:
		art_knoten.name = "Grafik"
		add_child(art_knoten)
	queue_redraw()


func anzeigename() -> String:
	return str(daten.get("name", typ.capitalize()))


func kategorie() -> String:
	return str(daten.get("kategorie", ""))


## True, wenn der Punkt (globale Koordinaten) auf dem Fußabdruck des Objekts liegt.
func trifft(punkt: Vector2) -> bool:
	return _fuss_rechteck().has_point(to_local(punkt))


## Hebt das Objekt beim Ziehen leicht hervor (nur Darstellung).
func set_ziehen_aktiv(aktiv: bool) -> void:
	ziehen_aktiv = aktiv
	modulate = Color(1.06, 1.05, 1.0, 1.0) if aktiv else Color.WHITE
	queue_redraw()


## Fußabdruck in lokalen Koordinaten (Ursprung = Fußpunkt).
func _fuss_rechteck() -> Rect2:
	if fusspunkt_links:
		return Rect2(-12.0, -groesse.y, groesse.x + 20.0, groesse.y + 8.0)
	return Rect2(-groesse.x * 0.5, -groesse.y, groesse.x, groesse.y + 6.0)


func _grafik_laden(pfad: String, eintrag: Dictionary) -> Node2D:
	if pfad == "" or not ResourceLoader.exists(pfad):
		return null
	if pfad.ends_with(".tscn"):
		var szene: PackedScene = load(pfad) as PackedScene
		if szene == null:
			return null
		return szene.instantiate() as Node2D
	if pfad.ends_with(".gd"):
		var skript: Script = load(pfad) as Script
		if skript == null:
			return null
		var knoten: Node2D = Node2D.new()
		knoten.set_script(skript)
		_deko_eigenschaften_setzen(knoten, eintrag)
		return knoten
	return null


## Setzt Deko-Eigenschaften wie Variante/Größe, ohne Daten zu verändern.
## Varianten werden aus der Instanz-ID abgeleitet, damit gleiche Typen abwechslungsreich bleiben.
func _deko_eigenschaften_setzen(knoten: Node2D, eintrag: Dictionary) -> void:
	if _hat_eigenschaft(knoten, "variante"):
		var anzahl: int = 4 if (typ == "baum" or typ == "blumenbeet" or typ == "blumen") else 2
		knoten.set("variante", abs(hash(instanz_id)) % anzahl)
	if _hat_eigenschaft(knoten, "groesse") and not eintrag.has("groesse"):
		var wert: float = 1.0
		if typ == "baum" and (abs(hash(instanz_id)) % 3) == 0:
			wert = 0.86
		knoten.set("groesse", wert)
	if _hat_eigenschaft(knoten, "laenge") and typ == "zaun":
		knoten.set("laenge", maxf(100.0, groesse.x - 14.0))


func _hat_eigenschaft(objekt: Object, eigenschaft: String) -> bool:
	for eintrag: Dictionary in objekt.get_property_list():
		if str(eintrag.get("name", "")) == eigenschaft:
			return true
	return false


# --- Platzhalter-Zeichnung --------------------------------------------------

func _draw() -> void:
	if art_knoten == null:
		_zeichne_platzhalter()
	if ziehen_aktiv:
		_zeichne_zieh_ring()


func _zeichne_platzhalter() -> void:
	var font: Font = ThemeDB.fallback_font
	var mitte_x: float = groesse.x * 0.5 if fusspunkt_links else 0.0
	# Weicher Bodenschatten
	draw_colored_polygon(_ellipse(Vector2(mitte_x + 4.0, 2.0), groesse.x * 0.42, 15.0, 22), FARBE_SCHATTEN)
	if kategorie() == "deko":
		# Platzhalter-Busch für Deko ohne Grafik
		var mitte: Vector2 = Vector2(mitte_x, -groesse.y * 0.42)
		draw_colored_polygon(_ellipse(mitte, groesse.x * 0.42, groesse.y * 0.42, 24), FARBE_DEKO)
		draw_polyline(_ellipse_linie(mitte, groesse.x * 0.42, groesse.y * 0.42, 28), FARBE_RAND, 3.0, true)
	else:
		var stadt: bool = kategorie() == "stadt"
		var wand_farbe: Color = FARBE_WAND_STADT if stadt else FARBE_WAND
		var dach_farbe: Color = FARBE_DACH_STADT if stadt else FARBE_DACH
		var breite: float = groesse.x * 0.86
		var front_hoehe: float = groesse.y * 0.52
		var dach_hoehe: float = groesse.y * 0.44
		# Ursprung = Fußpunkt in der Mitte: Gebäude mittig um mitte_x zeichnen.
		var links: float = mitte_x - breite * 0.5
		var rechts: float = mitte_x + breite * 0.5
		# Frontfassade
		var wand: PackedVector2Array = PackedVector2Array([
			Vector2(links, -front_hoehe), Vector2(rechts, -front_hoehe),
			Vector2(rechts, 0.0), Vector2(links, 0.0),
		])
		draw_colored_polygon(wand, wand_farbe)
		draw_polyline(_geschlossen(wand), FARBE_RAND, 3.0, true)
		# Dachfläche über der Front (3/4-Ansicht: Dach + Front sichtbar)
		var dach: PackedVector2Array = PackedVector2Array([
			Vector2(links - 14.0, -front_hoehe), Vector2(links + 16.0, -front_hoehe - dach_hoehe),
			Vector2(rechts - 16.0, -front_hoehe - dach_hoehe), Vector2(rechts + 14.0, -front_hoehe),
		])
		draw_colored_polygon(dach, dach_farbe)
		draw_polyline(_geschlossen(dach), FARBE_RAND, 3.0, true)
		# Tür
		var tuer_breite: float = minf(52.0, breite * 0.24)
		var tuer: Rect2 = Rect2(mitte_x - tuer_breite * 0.5, -front_hoehe * 0.72, tuer_breite, front_hoehe * 0.72)
		draw_rect(tuer, Color("9c5a32"))
		draw_rect(tuer, FARBE_RAND, false, 2.6, true)
	# Beschriftung: Name + [PLATZHALTER] auf hellem Bändchen
	var text_name: String = anzeigename()
	var text_platzhalter: String = "[PLATZHALTER]"
	var groesse_name: Vector2 = font.get_string_size(text_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 18)
	var groesse_ph: Vector2 = font.get_string_size(text_platzhalter, HORIZONTAL_ALIGNMENT_LEFT, -1, 13)
	var text_y: float = -groesse.y * 0.48
	draw_rect(Rect2(mitte_x - groesse_name.x * 0.5 - 10.0, text_y - 18.0, groesse_name.x + 20.0, 42.0), Color(1.0, 0.97, 0.9, 0.8))
	draw_rect(Rect2(mitte_x - groesse_name.x * 0.5 - 10.0, text_y - 18.0, groesse_name.x + 20.0, 42.0), Color(0.48, 0.29, 0.16, 0.5), false, 1.6, true)
	draw_string(font, Vector2(mitte_x - groesse_name.x * 0.5, text_y), text_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, FARBE_RAND)
	draw_string(font, Vector2(mitte_x - groesse_ph.x * 0.5, text_y + 16.0), text_platzhalter, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.42, 0.3, 0.2, 0.9))


func _zeichne_zieh_ring() -> void:
	var mitte_x: float = groesse.x * 0.5 if fusspunkt_links else 0.0
	var mitte: Vector2 = Vector2(mitte_x, 0.0)
	draw_colored_polygon(_ellipse(mitte, groesse.x * 0.52, 20.0, 26), Color(1.0, 0.95, 0.7, 0.3))
	draw_polyline(_ellipse_linie(mitte, groesse.x * 0.52, 20.0, 30), Color(0.48, 0.29, 0.16, 0.75), 3.0, true)


# --- Geometrie-Helfer -------------------------------------------------------

func _ellipse(mitte: Vector2, rx: float, ry: float, segmente: int = 24) -> PackedVector2Array:
	var punkte: PackedVector2Array = PackedVector2Array()
	for i: int in segmente:
		var winkel: float = TAU * float(i) / float(segmente)
		punkte.append(mitte + Vector2(cos(winkel) * rx, sin(winkel) * ry))
	return punkte


func _ellipse_linie(mitte: Vector2, rx: float, ry: float, segmente: int = 28) -> PackedVector2Array:
	var punkte: PackedVector2Array = _ellipse(mitte, rx, ry, segmente)
	if punkte.size() > 0:
		punkte.append(punkte[0])
	return punkte


func _geschlossen(punkte: PackedVector2Array) -> PackedVector2Array:
	var kopie: PackedVector2Array = punkte.duplicate()
	if kopie.size() > 0:
		kopie.append(kopie[0])
	return kopie
