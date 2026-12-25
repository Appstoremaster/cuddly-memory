extends Node2D
## Laubbaum in 3/4-Ansicht (Agent 2, Stiltest). Ursprung = Fußpunkt am Stamm.

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")

@export var groesse: float = 1.0
@export var variante: int = 0


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(groesse, groesse))
	var paletten: Array[Array] = [
		[Color("4f8f3f"), Color("6aad4b"), Color("95cf66")],
		[Color("467c39"), Color("5f9c46"), Color("8ac05e")],
		[Color("5c9640"), Color("7ab54e"), Color("a6d36c")],
	]
	var palette: Array = paletten[variante % paletten.size()]
	var dunkel: Color = palette[0]
	var mittel: Color = palette[1]
	var hell: Color = palette[2]
	var pflanzen_kontur: Color = CZ.KONTUR_PFLANZE

	# Schatten am Fußpunkt
	CZ.zeichne_schatten(self, Vector2(14.0, 4.0), 86.0, 22.0, 1.0)

	# Stamm mit Wurzelfüßen
	var stamm: PackedVector2Array = PackedVector2Array([
		Vector2(-24.0, 4.0), Vector2(-14.0, -6.0), Vector2(-11.0, -92.0), Vector2(11.0, -92.0),
		Vector2(14.0, -6.0), Vector2(24.0, 4.0), Vector2(12.0, 8.0), Vector2(-12.0, 8.0),
	])
	CZ.zeichne(self, stamm, Color("8a5a36"), CZ.KONTUR, 3.4)
	CZ.zeichne_linie(self, CZ.bezier_punkte(Vector2(-4.0, -10.0), Vector2(-2.0, -36.0), Vector2(-5.0, -60.0), Vector2(-3.0, -84.0), 10), Color(0.35, 0.2, 0.11, 0.5), 2.2)
	CZ.zeichne_linie(self, CZ.bezier_punkte(Vector2(6.0, -16.0), Vector2(4.0, -40.0), Vector2(7.0, -56.0), Vector2(5.0, -76.0), 10), Color(0.35, 0.2, 0.11, 0.4), 2.0)
	CZ.zeichne(self, CZ.ellipse_punkte(Vector2(-2.0, -52.0), 5.0, 8.0, 14), Color(0.42, 0.26, 0.15, 0.45), Color(0, 0, 0, 0), 0.0)

	# Baumkrone: dunkle Grundblobs
	var blobs: Array[Vector4] = [
		Vector4(0.0, -148.0, 88.0, 68.0),
		Vector4(-60.0, -124.0, 52.0, 46.0),
		Vector4(62.0, -124.0, 54.0, 48.0),
		Vector4(-18.0, -198.0, 50.0, 44.0),
		Vector4(36.0, -180.0, 44.0, 38.0),
	]
	for blob: Vector4 in blobs:
		CZ.zeichne(self, CZ.ellipse_punkte(Vector2(blob.x, blob.y), blob.z, blob.w, 30), dunkel, pflanzen_kontur, 3.4)

	# Mittlere Tonflächen (ohne Kontur, leicht nach oben links versetzt)
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(-10.0, -160.0), 66.0, 46.0, 26), mittel)
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(-58.0, -136.0), 36.0, 26.0, 22), mittel)
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(42.0, -150.0), 40.0, 28.0, 22), mittel)
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(-14.0, -200.0), 34.0, 24.0, 20), mittel)

	# Helle Lichtflächen oben links (Sonne von links oben)
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(-26.0, -176.0), 36.0, 23.0, 22, -0.25), hell, 0.85)
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(-66.0, -142.0), 20.0, 13.0, 18, -0.3), hell, 0.7)
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(22.0, -168.0), 22.0, 13.0, 18, -0.2), hell, 0.6)
	CZ.zeichne_glanz(self, Vector2(-34.0, -186.0), 18.0, 9.0, 0.3, -0.3)

	# Schattierung unten rechts
	draw_colored_polygon(CZ.ellipse_punkte(Vector2(38.0, -112.0), 40.0, 20.0, 20, 0.2), Color(0.1, 0.25, 0.08, 0.2))
	# Schatten der Krone auf dem Stamm
	draw_colored_polygon(CZ.ellipse_punkte(Vector2(0.0, -96.0), 24.0, 9.0, 16), Color(0.1, 0.2, 0.08, 0.28))

	# Blattlocken (kleine Bogenstriche)
	var locken: Array[Vector3] = [
		Vector3(-48.0, -170.0, 9.0), Vector3(8.0, -192.0, 8.0), Vector3(50.0, -150.0, 9.0),
		Vector3(-10.0, -138.0, 8.0), Vector3(78.0, -112.0, 8.0), Vector3(-80.0, -108.0, 8.0),
	]
	for locke: Vector3 in locken:
		var bogen: PackedVector2Array = CZ.bogen_punkte(Vector2(locke.x, locke.y), locke.z, locke.z * 0.8, 0.2, PI - 0.2, 8)
		CZ.zeichne_linie(self, bogen, Color(0.12, 0.28, 0.1, 0.42), 2.4)
