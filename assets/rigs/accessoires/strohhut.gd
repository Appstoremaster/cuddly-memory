extends Node2D
## Beispiel-Accessoire für den Socket "kopf": Strohhut (Agent 2).
## Ursprung (0,0) = Auflagepunkt auf dem Kopf (Socket-Bone). Wird mit der Animation mitbewegt.

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")

const STROH: Color = Color("e8c56a")
const STROH_HELL: Color = Color("f4dc94")
const BAND: Color = Color("c8553d")


func _draw() -> void:
	# Krempe (flache Ellipse in 3/4-Ansicht)
	CZ.zeichne(self, CZ.ellipse_punkte(Vector2(0.0, 0.0), 38.0, 12.0, 28), STROH, CZ.KONTUR, 3.2)
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(0.0, 2.0), 28.0, 7.5, 22), Color(0.72, 0.52, 0.2, 0.28))
	CZ.zeichne_glanz(self, Vector2(-16.0, -3.6), 12.0, 2.8, 0.3, -0.08)
	# Krone (abgerundeter Kegel)
	var krone: PackedVector2Array = PackedVector2Array([
		Vector2(-20.0, -1.0), Vector2(-17.0, -14.0), Vector2(-9.0, -22.0), Vector2(0.0, -25.0),
		Vector2(9.0, -22.0), Vector2(17.0, -14.0), Vector2(20.0, -1.0),
	])
	CZ.zeichne(self, krone, STROH_HELL, CZ.KONTUR, 3.0)
	# Band
	var band: PackedVector2Array = PackedVector2Array([
		Vector2(-19.0, -2.0), Vector2(-17.0, -10.5), Vector2(17.0, -10.5), Vector2(19.0, -2.0),
	])
	CZ.zeichne(self, band, BAND, CZ.KONTUR, 2.4)
	# Strohlinien auf der Krone
	for x: float in [-11.0, -3.5, 4.0, 11.5]:
		CZ.zeichne_linie(self, PackedVector2Array([Vector2(x, -24.0 + absf(x) * 0.36), Vector2(x * 1.12, -11.5)]), Color(0.6, 0.45, 0.18, 0.45), 1.8)
	# Strohlinien auf der Krempe
	for x: float in [-28.0, -18.0, 20.0, 29.0]:
		CZ.zeichne_linie(self, PackedVector2Array([Vector2(x, 3.0), Vector2(x * 1.25, 8.0)]), Color(0.6, 0.45, 0.18, 0.4), 1.8)
	CZ.zeichne_glanz(self, Vector2(-9.0, -17.0), 4.6, 2.6, 0.5, -0.45)
