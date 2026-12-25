extends Node2D
## Deko-Stein in 3/4-Ansicht (Agent 2, Stiltest). Ursprung = Fußpunkt.

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")

@export var groesse: float = 1.0
@export var variante: int = 0


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(groesse, groesse))
	CZ.zeichne_schatten(self, Vector2(5.0, 2.0), 30.0, 12.0, 0.85)
	# Felsform: leichte Unregelmäßigkeit
	var form: PackedVector2Array = CZ.ellipse_punkte(Vector2(0.0, -15.0), 26.0, 20.0, 12, 0.2)
	for i: int in form.size():
		var p: Vector2 = form[i]
		var faktor: float = 1.0 + 0.08 * sin(float(i) * 2.3 + float(variante) * 1.7)
		form[i] = Vector2(p.x * faktor, p.y * faktor)
	CZ.zeichne(self, form, Color("aaa49b"), CZ.KONTUR, 3.0)
	# Lichtfläche oben links
	draw_colored_polygon(CZ.ellipse_punkte(Vector2(-7.0, -22.0), 13.0, 7.0, 14, -0.2), Color("d0cac0"))
	CZ.zeichne_glanz(self, Vector2(-10.0, -25.0), 6.0, 2.6, 0.4, -0.25)
	# Schattierung unten rechts
	draw_colored_polygon(CZ.ellipse_punkte(Vector2(10.0, -8.0), 14.0, 6.5, 14, 0.25), Color(0.2, 0.16, 0.12, 0.16))
	# Kleine Moospolster
	draw_colored_polygon(CZ.ellipse_punkte(Vector2(-14.0, -4.0), 8.0, 3.6, 12, -0.2), Color("6fae52"))
	# Riss
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(-2.0, -19.0), Vector2(3.0, -13.0), Vector2(0.0, -8.0)]), Color(0.2, 0.16, 0.12, 0.45), 1.8)
