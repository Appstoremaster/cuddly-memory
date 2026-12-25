extends Node2D
## Kleiner Busch in 3/4-Ansicht (Agent 2). Ursprung = Fußpunkt. Y-sortiert.
## Varianten: 0 = rundlicher Busch, 1 = breiter niedriger Busch.

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")

@export var groesse: float = 1.0
@export var variante: int = 0


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(groesse, groesse))
	CZ.zeichne_schatten(self, Vector2(6.0, 2.0), 46.0, 13.0, 0.8)
	var dunkel: Color = Color("629457")
	var mittel: Color = Color("7dad66")
	var hell: Color = Color("a0c47e")
	var blobs: Array[Vector4] = [
		Vector4(0.0, -24.0, 38.0, 26.0), Vector4(-30.0, -18.0, 24.0, 18.0), Vector4(28.0, -18.0, 24.0, 18.0),
	]
	if variante % 2 == 1:
		blobs = [
			Vector4(0.0, -18.0, 48.0, 22.0), Vector4(-40.0, -14.0, 24.0, 16.0), Vector4(38.0, -14.0, 24.0, 16.0),
		]
	for blob: Vector4 in blobs:
		CZ.zeichne(self, CZ.organische_punkte(Vector2(blob.x, blob.y), blob.z, blob.w, 26, blob.x * 0.2 + blob.y, 0.1), dunkel, CZ.KONTUR_PFLANZE, 2.8)
	for blob: Vector4 in blobs:
		var mitte: Vector2 = Vector2(blob.x, blob.y)
		CZ.fleck_polygon(self, CZ.organische_punkte(mitte + Vector2(-4.0, -4.0), blob.z * 0.64, blob.w * 0.58, 20, blob.x * 0.3, 0.09), mittel)
		CZ.fleck_polygon(self, CZ.organische_punkte(mitte + Vector2(-blob.z * 0.26, -blob.w * 0.28), blob.z * 0.32, blob.w * 0.26, 16, blob.x, 0.08), hell, 0.7)
	# Ein paar weiche Blattlocken
	for punkt: Vector2 in [Vector2(-16.0, -30.0), Vector2(12.0, -26.0), Vector2(-2.0, -14.0)]:
		CZ.zeichne_linie(self, CZ.bogen_punkte(punkt, 6.0, 4.6, 0.25, PI - 0.25, 7), Color(0.16, 0.3, 0.13, 0.32), 2.0)
