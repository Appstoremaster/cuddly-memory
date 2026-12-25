extends Node2D
## Holzzaun in 3/4-Ansicht (Agent 2, Stiltest). Ursprung = linkes Ende am Boden.
## Läuft waagerecht nach rechts; Fußpunkt = y 0.

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")

@export var laenge: float = 240.0
@export var pfosten_abstand: float = 56.0


func _draw() -> void:
	var anzahl: int = maxi(1, int(round(laenge / pfosten_abstand)))
	var schritt: float = laenge / float(anzahl)
	# Bodenschatten
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(-10.0, 4.0), Vector2(laenge + 10.0, 4.0)]), Color(0.17, 0.11, 0.07, 0.16), 9.0)
	# Querlatten (hinter den Pfosten)
	for y: float in [-48.0, -24.0]:
		var latte: PackedVector2Array = CZ.rechteck_punkte(Rect2(-8.0, y, laenge + 16.0, 11.0), 5.0, 3)
		CZ.zeichne(self, latte, Color("c58b52"), CZ.KONTUR, 3.0)
		CZ.zeichne_linie(self, PackedVector2Array([Vector2(-3.0, y + 3.0), Vector2(laenge + 3.0, y + 3.0)]), Color(1.0, 1.0, 1.0, 0.22), 2.0)
	# Pfosten
	for i: int in anzahl + 1:
		var x: float = float(i) * schritt
		var pfosten: PackedVector2Array = CZ.rechteck_punkte(Rect2(x - 8.0, -66.0, 16.0, 68.0), 6.0, 3)
		CZ.zeichne(self, pfosten, Color("b97a45"), CZ.KONTUR, 3.0)
		CZ.zeichne(self, CZ.ellipse_punkte(Vector2(x, -67.0), 10.0, 6.0, 16), Color("d09a5e"), CZ.KONTUR, 2.6)
		CZ.zeichne_glanz(self, Vector2(x - 3.0, -38.0), 2.0, 15.0, 0.22)
		draw_colored_polygon(CZ.ellipse_punkte(Vector2(x, -46.0), 2.2, 2.2, 10), Color("6b4426"))
		draw_colored_polygon(CZ.ellipse_punkte(Vector2(x, -22.0), 2.2, 2.2, 10), Color("6b4426"))
