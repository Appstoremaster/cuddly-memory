extends Node2D
## Weiche Ziel-Markierung beim Ziehen eines Gebäudes (Agent 3).
## Ursprung (0,0) = erwarteter Fußpunkt der Ablage.

const FARBE_RING: Color = Color(0.48, 0.29, 0.16, 0.85)


func _draw() -> void:
	draw_colored_polygon(_ellipse(Vector2.ZERO, 104.0, 34.0, 30), Color(1.0, 0.96, 0.78, 0.34))
	draw_colored_polygon(_ellipse(Vector2.ZERO, 74.0, 23.0, 26), Color(1.0, 0.92, 0.62, 0.26))
	draw_polyline(_ellipse_linie(Vector2.ZERO, 104.0, 34.0, 34), FARBE_RING, 3.5, true)
	# Kleiner Mittelpunkt als Landehilfe
	draw_colored_polygon(_ellipse(Vector2.ZERO, 8.0, 4.0, 14), FARBE_RING)


func _ellipse(mitte: Vector2, rx: float, ry: float, segmente: int) -> PackedVector2Array:
	var punkte: PackedVector2Array = PackedVector2Array()
	for i: int in segmente:
		var winkel: float = TAU * float(i) / float(segmente)
		punkte.append(mitte + Vector2(cos(winkel) * rx, sin(winkel) * ry))
	return punkte


func _ellipse_linie(mitte: Vector2, rx: float, ry: float, segmente: int) -> PackedVector2Array:
	var punkte: PackedVector2Array = _ellipse(mitte, rx, ry, segmente)
	if punkte.size() > 0:
		punkte.append(punkte[0])
	return punkte
