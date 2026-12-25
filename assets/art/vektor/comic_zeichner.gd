extends RefCounted
## Vektor-Comic-Helfer für Farming Fighters (Agent 2, Stiltest).
## Alle Funktionen sind statisch. Formen werden als PackedVector2Array erzeugt
## und mit Füllung plus weicher dunkler Kontur gezeichnet (glatte Linien, warme Farben).

const KONTUR: Color = Color("4b372b")
const KONTUR_BREITE: float = 3.1
const KONTUR_PFLANZE: Color = Color("47663f")
const KONTUR_BREITE_PFLANZE: float = 2.9


## Geschlossene Ellipse (runde Dinge in 3/4-Ansicht flach halten: ry ≈ 0,35–0,5 × rx).
static func ellipse_punkte(mittel: Vector2, rx: float, ry: float, schritte: int = 32, drehung: float = 0.0) -> PackedVector2Array:
	var punkte: PackedVector2Array = PackedVector2Array()
	var anzahl: int = maxi(8, schritte)
	for i: int in anzahl:
		var winkel: float = TAU * float(i) / float(anzahl)
		var punkt: Vector2 = Vector2(cos(winkel) * rx, sin(winkel) * ry)
		if not is_zero_approx(drehung):
			punkt = punkt.rotated(drehung)
		punkte.append(mittel + punkt)
	return punkte


## Weiche, leicht unregelmäßige Ellipse (für Baumkronen, Büsche, Wolkenschatten).
## variante_phase verschiebt die Wellen, staerke = Stärke der Unregelmäßigkeit (0.05–0.18).
static func organische_punkte(mittel: Vector2, rx: float, ry: float, schritte: int = 28, variante_phase: float = 0.0, staerke: float = 0.1, drehung: float = 0.0) -> PackedVector2Array:
	var punkte: PackedVector2Array = PackedVector2Array()
	var anzahl: int = maxi(12, schritte)
	for i: int in anzahl:
		var winkel: float = TAU * float(i) / float(anzahl)
		var welle: float = 1.0 + staerke * sin(winkel * 3.0 + variante_phase) + staerke * 0.55 * sin(winkel * 5.0 + variante_phase * 2.3)
		var punkt: Vector2 = Vector2(cos(winkel) * rx * welle, sin(winkel) * ry * welle)
		if not is_zero_approx(drehung):
			punkt = punkt.rotated(drehung)
		punkte.append(mittel + punkt)
	return punkte


## Offener Bogen (Start- und Endwinkel im Bogenmaß).
static func bogen_punkte(zentrum: Vector2, rx: float, ry: float, start_rad: float, end_rad: float, schritte: int = 12, drehung: float = 0.0) -> PackedVector2Array:
	var punkte: PackedVector2Array = PackedVector2Array()
	var anzahl: int = maxi(2, schritte)
	for i: int in anzahl + 1:
		var winkel: float = lerpf(start_rad, end_rad, float(i) / float(anzahl))
		var punkt: Vector2 = Vector2(cos(winkel) * rx, sin(winkel) * ry)
		if not is_zero_approx(drehung):
			punkt = punkt.rotated(drehung)
		punkte.append(zentrum + punkt)
	return punkte


## Abgerundetes Rechteck (im Uhrzeigersinn, oben links beginnend).
static func rechteck_punkte(rechteck: Rect2, radius: float = 0.0, schritte: int = 4) -> PackedVector2Array:
	var punkte: PackedVector2Array = PackedVector2Array()
	var r: float = clampf(radius, 0.0, minf(rechteck.size.x, rechteck.size.y) * 0.5)
	if r <= 0.01:
		punkte.append(rechteck.position)
		punkte.append(Vector2(rechteck.end.x, rechteck.position.y))
		punkte.append(rechteck.end)
		punkte.append(Vector2(rechteck.position.x, rechteck.end.y))
		return punkte
	var ecken: Array[Vector2] = [
		Vector2(rechteck.position.x + r, rechteck.position.y + r),
		Vector2(rechteck.end.x - r, rechteck.position.y + r),
		Vector2(rechteck.end.x - r, rechteck.end.y - r),
		Vector2(rechteck.position.x + r, rechteck.end.y - r),
	]
	var start_winkel: Array[float] = [PI, -PI * 0.5, 0.0, PI * 0.5]
	var schritt_anzahl: int = maxi(2, schritte)
	for ecke: int in 4:
		var bogen: PackedVector2Array = bogen_punkte(ecken[ecke], r, r, start_winkel[ecke], start_winkel[ecke] + PI * 0.5, schritt_anzahl)
		punkte.append_array(bogen)
	return punkte


## Kubische Bezierkurve.
static func bezier_punkte(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, schritte: int = 16) -> PackedVector2Array:
	var punkte: PackedVector2Array = PackedVector2Array()
	var anzahl: int = maxi(2, schritte)
	for i: int in anzahl + 1:
		var t: float = float(i) / float(anzahl)
		var u: float = 1.0 - t
		var punkt: Vector2 = p0 * (u * u * u) + p1 * (3.0 * u * u * t) + p2 * (3.0 * u * t * t) + p3 * (t * t * t)
		punkte.append(punkt)
	return punkte


## Aneinanderhängende Bezierstücke: [p0, c1, c2, p1, c3, c4, p2, ...].
static func bezier_kette(stuetz: Array, schritte_pro_stueck: int = 14) -> PackedVector2Array:
	var punkte: PackedVector2Array = PackedVector2Array()
	if stuetz.size() < 4:
		return punkte
	var i: int = 0
	while i + 3 < stuetz.size():
		var stueck: PackedVector2Array = bezier_punkte(stuetz[i], stuetz[i + 1], stuetz[i + 2], stuetz[i + 3], schritte_pro_stueck)
		if punkte.size() > 0:
			stueck.remove_at(0)
		punkte.append_array(stueck)
		i += 3
	return punkte


## Band mit konstanter halber Breite entlang einer Mittellinie (für Wege).
static func band_punkte(mitte: PackedVector2Array, halbe_breite: float) -> PackedVector2Array:
	var links: PackedVector2Array = PackedVector2Array()
	var rechts: PackedVector2Array = PackedVector2Array()
	var anzahl: int = mitte.size()
	for i: int in anzahl:
		var vorher: Vector2 = mitte[maxi(i - 1, 0)]
		var nachher: Vector2 = mitte[mini(i + 1, anzahl - 1)]
		var richtung: Vector2 = (nachher - vorher).normalized()
		if richtung == Vector2.ZERO:
			richtung = Vector2.RIGHT
		var normal: Vector2 = Vector2(-richtung.y, richtung.x)
		links.append(mitte[i] + normal * halbe_breite)
		rechts.append(mitte[i] - normal * halbe_breite)
	var ergebnis: PackedVector2Array = PackedVector2Array()
	ergebnis.append_array(links)
	for i: int in range(rechts.size() - 1, -1, -1):
		ergebnis.append(rechts[i])
	return ergebnis


## Gefüllte Form mit Konturlinie (leicht gerundete Ecken durch Antialiasing).
static func zeichne(ci: CanvasItem, punkte: PackedVector2Array, fuellung: Color, kontur: Color = KONTUR, breite: float = KONTUR_BREITE, geschlossen: bool = true) -> void:
	if punkte.size() < 3:
		return
	ci.draw_colored_polygon(punkte, fuellung)
	if breite > 0.0:
		var linie: PackedVector2Array = punkte.duplicate()
		if geschlossen:
			linie.append(punkte[0])
		ci.draw_polyline(linie, kontur, breite, true)


## Offene Linie (glatt, rund).
static func zeichne_linie(ci: CanvasItem, punkte: PackedVector2Array, farbe: Color = KONTUR, breite: float = KONTUR_BREITE) -> void:
	if punkte.size() < 2:
		return
	ci.draw_polyline(punkte, farbe, breite, true)


## Weicher Schatten aus mehreren Ellipsen (dunkles Warmbraun, niedriger Alpha).
static func zeichne_schatten(ci: CanvasItem, mittel: Vector2, rx: float, ry: float, staerke: float = 1.0) -> void:
	for schicht: int in 5:
		var faktor: float = 1.0 - 0.13 * float(schicht)
		ci.draw_colored_polygon(ellipse_punkte(mittel, rx * faktor, ry * faktor, 28), Color(0.19, 0.13, 0.09, 0.062 * staerke))


## Weiches Highlight (weiße Ellipse, niedriger Alpha).
static func zeichne_glanz(ci: CanvasItem, mittel: Vector2, rx: float, ry: float, alpha: float = 0.22, drehung: float = 0.0) -> void:
	ci.draw_colored_polygon(ellipse_punkte(mittel, rx, ry, 20, drehung), Color(1.0, 1.0, 1.0, alpha))


## Einzelnes Körperteil/Objekt zeichnen: Füllung plus Kontur (ohne Kontur bei breite <= 0 oder Alpha 0).
static func teil(ci: CanvasItem, punkte: PackedVector2Array, fuellung: Color, kontur: Color = KONTUR, breite: float = KONTUR_BREITE) -> void:
	if punkte.size() < 3:
		return
	if fuellung.a > 0.0:
		ci.draw_colored_polygon(punkte, fuellung)
	if breite > 0.0 and kontur.a > 0.0:
		var linie: PackedVector2Array = punkte.duplicate()
		linie.append(punkte[0])
		ci.draw_polyline(linie, kontur, breite, true)


## Farbfläche ohne Kontur (Glanz, Schattierung, Muster). alpha multipliziert die Deckkraft.
static func fleck_polygon(ci: CanvasItem, punkte: PackedVector2Array, farbe: Color, alpha: float = 1.0) -> void:
	if punkte.size() < 3:
		return
	ci.draw_colored_polygon(punkte, Color(farbe.r, farbe.g, farbe.b, farbe.a * alpha))


## Rechteck mit vertikalem Farbverlauf (für den Wiesen-Grund).
static func verlauf_flaeche(ci: CanvasItem, rechteck: Rect2, farbe_oben: Color, farbe_unten: Color) -> void:
	var punkte: PackedVector2Array = PackedVector2Array([
		rechteck.position,
		Vector2(rechteck.end.x, rechteck.position.y),
		rechteck.end,
		Vector2(rechteck.position.x, rechteck.end.y),
	])
	var farben: PackedColorArray = PackedColorArray([farbe_oben, farbe_oben, farbe_unten, farbe_unten])
	ci.draw_polygon(punkte, farben)
