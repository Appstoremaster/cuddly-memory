extends Node2D
## Strohballen in 3/4-Ansicht (Agent 2, Stiltest). Ursprung = Fußpunkt.

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")

@export var groesse: float = 1.0


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(groesse, groesse))
	CZ.zeichne_schatten(self, Vector2(7.0, 3.0), 64.0, 17.0, 0.9)
	# Strohballen: Vorderseite + sichtbare Oberseite
	var koerper: PackedVector2Array = CZ.rechteck_punkte(Rect2(-54.0, -52.0, 108.0, 54.0), 14.0, 4)
	CZ.zeichne(self, koerper, Color("ebc55e"), CZ.KONTUR, 3.4)
	for i: int in 6:
		var x: float = -40.0 + float(i) * 16.0
		CZ.zeichne_linie(self, PackedVector2Array([Vector2(x, -44.0), Vector2(x + 2.0, -6.0)]), Color(0.68, 0.5, 0.16, 0.5), 2.2)
	draw_colored_polygon(CZ.rechteck_punkte(Rect2(-50.0, -12.0, 104.0, 10.0), 4.0, 2), Color(0.5, 0.34, 0.1, 0.16))
	# Oberseite (flache Ellipse, heller)
	var oben: PackedVector2Array = CZ.ellipse_punkte(Vector2(0.0, -52.0), 54.0, 14.0, 26)
	CZ.zeichne(self, oben, Color("f6da84"), CZ.KONTUR, 3.0)
	# Bindfäden
	for x: float in [-24.0, 24.0]:
		CZ.zeichne_linie(self, PackedVector2Array([Vector2(x, -50.0), Vector2(x, 0.0)]), Color("9c6b3a"), 3.8)
	# Überstehende Halme
	for i: int in 5:
		var basis: Vector2 = Vector2(-34.0 + float(i) * 17.0, -62.0)
		var halm: PackedVector2Array = CZ.bezier_punkte(basis, basis + Vector2(-4.0, -8.0), basis + Vector2(4.0, -14.0), basis + Vector2(10.0, -18.0), 5)
		CZ.zeichne_linie(self, halm, Color("b98f3a"), 2.4)
	CZ.zeichne_glanz(self, Vector2(-22.0, -57.0), 18.0, 4.0, 0.28, -0.1)
