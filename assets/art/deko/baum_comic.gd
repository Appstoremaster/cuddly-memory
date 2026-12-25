extends Node2D
## Laubbaum in 3/4-Ansicht (Agent 2). Ursprung = Fußpunkt am Stamm. Y-sortiert.
## Varianten (weiche Formen, keine perfekten Kreise):
##   0 = runde Eiche, 1 = hohe schmale Krone, 2 = breite buschige Krone, 3 = junger kleiner Baum.

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")

@export var groesse: float = 1.0
@export var variante: int = 0

# Weiche, warme Grüntöne (dunkel, mittel, hell)
const PALETTEN: Array[Array] = [
	[Color("6a9f5e"), Color("87b76f"), Color("a9cc86")],
	[Color("5e9257"), Color("7cad68"), Color("a0c582")],
	[Color("74a95f"), Color("92be76"), Color("b4d58e")],
	[Color("6da05f"), Color("8ab774"), Color("aacd8a")],
]

const STAMM: Color = Color("96684a")
const STAMM_DUNKEL: Color = Color("7f5640")


func _draw() -> void:
	var v: int = posmod(variante, PALETTEN.size())
	var palette: Array = PALETTEN[v]
	var dunkel: Color = palette[0]
	var mittel: Color = palette[1]
	var hell: Color = palette[2]
	var pflanzen_kontur: Color = CZ.KONTUR_PFLANZE
	var skala: float = groesse * (0.72 if v == 3 else 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(skala, skala))

	# Weicher Schatten am Fußpunkt
	CZ.zeichne_schatten(self, Vector2(14.0, 4.0), 86.0, 22.0, 1.0)

	# Stamm mit Wurzelfüßen (junger Baum: dünner)
	var stamm_breit: float = 0.68 if v == 3 else 1.0
	var stamm: PackedVector2Array = PackedVector2Array([
		Vector2(-24.0 * stamm_breit, 4.0), Vector2(-14.0 * stamm_breit, -6.0), Vector2(-11.0 * stamm_breit, -106.0),
		Vector2(11.0 * stamm_breit, -106.0), Vector2(14.0 * stamm_breit, -6.0), Vector2(24.0 * stamm_breit, 4.0),
		Vector2(12.0 * stamm_breit, 8.0), Vector2(-12.0 * stamm_breit, 8.0),
	])
	CZ.zeichne(self, stamm, STAMM, CZ.KONTUR, 3.0)
	# Weiche Rindenlinien
	CZ.zeichne_linie(self, CZ.bezier_punkte(Vector2(-4.0, -10.0), Vector2(-2.0, -36.0), Vector2(-5.0, -62.0), Vector2(-3.0, -88.0), 10), Color(STAMM_DUNKEL, 0.55), 2.0)
	CZ.zeichne_linie(self, CZ.bezier_punkte(Vector2(6.0, -16.0), Vector2(4.0, -40.0), Vector2(7.0, -58.0), Vector2(5.0, -80.0), 10), Color(STAMM_DUNKEL, 0.42), 1.9)
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(-2.0, -56.0), 5.0, 8.0, 14), Color(STAMM_DUNKEL, 0.5))

	# Kronenblobs je Variante: [x, y, rx, ry, phase]
	var blobs: Array[Vector4] = _kronenblobs(v)
	# Dunkle Grundform (ganze Krone) zuerst, dann einzelne Blobs mit Kontur
	for blob: Vector4 in blobs:
		CZ.zeichne(self, CZ.organische_punkte(Vector2(blob.x, blob.y), blob.z, blob.w, 30, blob.w * 7.3 + blob.x, 0.09), dunkel, pflanzen_kontur, 2.9)

	# Mittlere Tonflächen (ohne Kontur, nach oben links versetzt)
	for blob: Vector4 in blobs:
		var mitte: Vector2 = Vector2(blob.x, blob.y)
		CZ.fleck_polygon(self, CZ.organische_punkte(mitte + Vector2(-6.0, -8.0), blob.z * 0.68, blob.w * 0.6, 24, blob.w * 5.1, 0.09), mittel)

	# Helle Lichtflächen oben links (Sonne von links oben)
	for i: int in blobs.size():
		var blob: Vector4 = blobs[i]
		var mitte: Vector2 = Vector2(blob.x, blob.y)
		var staerke: float = 0.75 - 0.06 * float(i)
		CZ.fleck_polygon(self, CZ.organische_punkte(mitte + Vector2(-blob.z * 0.26, -blob.w * 0.3), blob.z * 0.4, blob.w * 0.3, 20, blob.x * 0.11, 0.08), hell, staerke)
	CZ.zeichne_glanz(self, Vector2(-34.0, -186.0), 18.0, 8.0, 0.22, -0.3)

	# Weicher Schatten unten rechts in der Krone
	draw_colored_polygon(CZ.organische_punkte(Vector2(34.0, -112.0), 44.0, 22.0, 22, 1.7, 0.1), Color(0.2, 0.32, 0.16, 0.16))
	# Kronenschatten auf dem Stamm
	draw_colored_polygon(CZ.ellipse_punkte(Vector2(0.0, -104.0), 22.0, 8.0, 16), Color(0.2, 0.3, 0.14, 0.24))

	# Blattlocken (kleine, weiche Bogenstriche)
	var locken: Array[Vector3] = [
		Vector3(-48.0, -170.0, 8.0), Vector3(8.0, -192.0, 7.5), Vector3(50.0, -150.0, 8.0),
		Vector3(-10.0, -138.0, 7.5), Vector3(70.0, -116.0, 7.0), Vector3(-70.0, -116.0, 7.0),
	]
	for locke: Vector3 in locken:
		var bogen: PackedVector2Array = CZ.bogen_punkte(Vector2(locke.x, locke.y), locke.z, locke.z * 0.75, 0.25, PI - 0.25, 8)
		CZ.zeichne_linie(self, bogen, Color(0.16, 0.3, 0.13, 0.34), 2.2)


func _kronenblobs(v: int) -> Array[Vector4]:
	match v:
		1:
			# Hohe, schmale Krone (asymmetrisch nach oben links)
			return [
				Vector4(-6.0, -152.0, 74.0, 70.0),
				Vector4(-46.0, -134.0, 44.0, 44.0),
				Vector4(46.0, -140.0, 44.0, 46.0),
				Vector4(-24.0, -206.0, 48.0, 44.0),
				Vector4(24.0, -190.0, 40.0, 38.0),
			]
		2:
			# Breite, buschige Krone (reicht weiter nach beiden Seiten)
			return [
				Vector4(0.0, -138.0, 96.0, 62.0),
				Vector4(-82.0, -122.0, 48.0, 40.0),
				Vector4(84.0, -118.0, 50.0, 42.0),
				Vector4(-30.0, -184.0, 50.0, 40.0),
				Vector4(36.0, -172.0, 44.0, 36.0),
			]
		3:
			# Junger Baum: kleinere, lockerere Krone
			return [
				Vector4(0.0, -152.0, 62.0, 52.0),
				Vector4(-40.0, -136.0, 34.0, 32.0),
				Vector4(40.0, -132.0, 34.0, 30.0),
				Vector4(-12.0, -190.0, 34.0, 30.0),
			]
		_:
			# Runde Eiche
			return [
				Vector4(0.0, -148.0, 88.0, 68.0),
				Vector4(-60.0, -124.0, 52.0, 46.0),
				Vector4(62.0, -124.0, 54.0, 48.0),
				Vector4(-18.0, -198.0, 50.0, 44.0),
				Vector4(36.0, -180.0, 44.0, 38.0),
			]
