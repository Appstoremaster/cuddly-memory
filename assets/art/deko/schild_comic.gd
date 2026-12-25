extends Node2D
## Wegweiser für Gebietsausgänge (Agent 2, Stiltest). Ursprung = Fußpunkt am Pfosten.

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")

@export var richtung: String = "links"


func _draw() -> void:
	var seite: float = -1.0 if richtung == "links" else 1.0
	CZ.zeichne_schatten(self, Vector2(8.0, 2.0), 34.0, 9.0, 0.8)
	var pfosten: PackedVector2Array = CZ.rechteck_punkte(Rect2(-7.0, -96.0, 14.0, 98.0), 5.0, 3)
	CZ.zeichne(self, pfosten, Color("a86b3d"), CZ.KONTUR, 3.2)
	CZ.zeichne(self, CZ.ellipse_punkte(Vector2(0.0, -97.0), 9.0, 5.5, 14), Color("c98f58"), CZ.KONTUR, 2.6)
	CZ.zeichne_glanz(self, Vector2(-2.0, -52.0), 1.8, 22.0, 0.2)
	# Pfeilschild (zeigt in Richtung des Ausgangs)
	var pfeil: PackedVector2Array = PackedVector2Array()
	for punkt: Vector2 in [Vector2(-44.0, -90.0), Vector2(26.0, -90.0), Vector2(52.0, -73.0), Vector2(26.0, -56.0), Vector2(-44.0, -56.0)]:
		pfeil.append(Vector2(punkt.x * seite, punkt.y))
	if seite < 0.0:
		pfeil.reverse()
	CZ.zeichne(self, pfeil, Color("f1dcae"), CZ.KONTUR, 3.2)
	# Gemaltes Pfeilzeichen
	var start: Vector2 = Vector2(-18.0 * seite, -73.0)
	var ende: Vector2 = Vector2(22.0 * seite, -73.0)
	CZ.zeichne_linie(self, PackedVector2Array([start, ende]), Color("6b4426"), 5.0)
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(10.0 * seite, -82.0), ende, Vector2(10.0 * seite, -64.0)]), Color("6b4426"), 5.0)
	# Nagel
	draw_colored_polygon(CZ.ellipse_punkte(Vector2(0.0, -73.0), 2.8, 2.8, 10), Color("6b4426"))
