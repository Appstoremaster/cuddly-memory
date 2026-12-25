extends RefCounted
## Helfer für Skelett-Rigs (Agent 2): Polygon2D-Körperteile mit Line2D-Kontur an Bones hängen.

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")


## Hängt ein gefülltes Polygon (Polygon2D) mit Konturlinie (Line2D als Kind) an einen Bone.
static func teil(bone: Bone2D, punkte: PackedVector2Array, fuellung: Color, kontur: Color = CZ.KONTUR, breite: float = 3.0, name: String = "") -> Polygon2D:
	var poly: Polygon2D = Polygon2D.new()
	if name != "":
		poly.name = name
	poly.polygon = punkte
	poly.color = fuellung
	if breite > 0.0 and kontur.a > 0.0:
		var linie: Line2D = Line2D.new()
		linie.name = "Kontur"
		linie.points = punkte
		linie.closed = true
		linie.default_color = kontur
		linie.width = breite
		linie.antialiased = true
		linie.joint_mode = Line2D.LINE_JOINT_ROUND
		linie.begin_cap_mode = Line2D.LINE_CAP_ROUND
		linie.end_cap_mode = Line2D.LINE_CAP_ROUND
		poly.add_child(linie)
	bone.add_child(poly)
	return poly


## Farbe ohne Kontur (Glanz, Streifen, Schattierungen).
static func fleck(bone: Bone2D, punkte: PackedVector2Array, fuellung: Color, name: String = "") -> Polygon2D:
	return teil(bone, punkte, fuellung, Color(0, 0, 0, 0), 0.0, name)


## Offene Konturlinie direkt am Bone (z. B. Mund, Schnurrhaare).
static func linie(bone: Bone2D, punkte: PackedVector2Array, farbe: Color = CZ.KONTUR, breite: float = 2.0) -> Line2D:
	var linie_knoten: Line2D = Line2D.new()
	linie_knoten.points = punkte
	linie_knoten.default_color = farbe
	linie_knoten.width = breite
	linie_knoten.antialiased = true
	linie_knoten.joint_mode = Line2D.LINE_JOINT_ROUND
	linie_knoten.begin_cap_mode = Line2D.LINE_CAP_ROUND
	linie_knoten.end_cap_mode = Line2D.LINE_CAP_ROUND
	bone.add_child(linie_knoten)
	return linie_knoten


## Verschiebt alle Punkte um einen Versatz (für Koordinaten aus der Tier-Mitte).
static func verschoben(punkte: PackedVector2Array, versatz: Vector2) -> PackedVector2Array:
	var ergebnis: PackedVector2Array = PackedVector2Array()
	for punkt: Vector2 in punkte:
		ergebnis.append(punkt + versatz)
	return ergebnis
