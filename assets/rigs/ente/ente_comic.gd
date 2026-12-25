extends Node2D
## Ente als Vektor-Comic-Rig (Agent 2, Stiltest). Getrennte Körperteile, transparenter Hintergrund.
## Ursprung (0,0) = Fußpunkt. Die Ente schaut nach rechts. Leichtes Watschel-Wippen als Idle.

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")

const GELB: Color = Color("f7d24a")
const GELB_DUNKEL: Color = Color("e9b93a")
const GELB_HELL: Color = Color("fde27e")
const SCHNABEL: Color = Color("ef8a2e")
const SCHNABEL_DUNKEL: Color = Color("d9721e")
const FUESSE: Color = Color("ef8a2e")
const AUGE: Color = Color("2f1b12")

var _zeit: float = 0.0


func _process(delta: float) -> void:
	_zeit += delta
	queue_redraw()


func _draw() -> void:
	var wippen: float = sin(_zeit * 2.6) * 1.6
	var kopf_nicken: float = sin(_zeit * 2.6 + 0.6) * 1.8
	var schwanz_wedeln: float = sin(_zeit * 3.4) * 0.22

	CZ.zeichne_schatten(self, Vector2(3.0, 3.0), 25.0, 7.6, 0.95)

	# --- Füße (orange, mit Schwimmhäuten) ---
	for fuss: Vector2 in [Vector2(4.0, 0.0), Vector2(16.0, 0.0)]:
		var form: PackedVector2Array = PackedVector2Array([
			fuss + Vector2(-5.0, -7.0), fuss + Vector2(4.0, -7.0), fuss + Vector2(11.0, 0.0), fuss + Vector2(-3.0, 0.0),
		])
		CZ.zeichne(self, form, FUESSE, CZ.KONTUR, 2.8)
		CZ.zeichne_linie(self, PackedVector2Array([fuss + Vector2(1.0, -6.0), fuss + Vector2(3.0, -1.0)]), SCHNABEL_DUNKEL, 1.6)
		CZ.zeichne_linie(self, PackedVector2Array([fuss + Vector2(5.0, -4.0), fuss + Vector2(6.0, -1.0)]), SCHNABEL_DUNKEL, 1.6)

	draw_set_transform(Vector2(0.0, wippen), 0.0, Vector2.ONE)

	# --- Schwanz (hinter dem Körper) ---
	draw_set_transform(Vector2(-22.0, -30.0), schwanz_wedeln, Vector2.ONE)
	CZ.teil(self, CZ.ellipse_punkte(Vector2(-8.0, -8.0), 11.0, 6.5, 16, -0.75), GELB, CZ.KONTUR, 3.0)
	draw_set_transform(Vector2(0.0, wippen), 0.0, Vector2.ONE)

	# --- Körper ---
	CZ.teil(self, CZ.ellipse_punkte(Vector2(0.0, -24.0), 27.0, 19.0, 30, -0.05), GELB, CZ.KONTUR, 3.2)
	# Brustglanz
	CZ.teil(self, CZ.ellipse_punkte(Vector2(10.0, -19.0), 11.0, 9.0, 18, 0.2), GELB_HELL, Color(0, 0, 0, 0), 0.0)
	# Flügel (getrenntes Teil, mit Federlinien)
	CZ.teil(self, CZ.ellipse_punkte(Vector2(-4.0, -26.0), 15.5, 10.5, 22, -0.14), GELB_DUNKEL, CZ.KONTUR, 2.8)
	CZ.zeichne_linie(self, CZ.bogen_punkte(Vector2(-6.0, -24.0), 9.0, 5.0, 0.2, PI * 0.9, 8), Color(0.6, 0.42, 0.12, 0.55), 2.0)
	CZ.zeichne_linie(self, CZ.bogen_punkte(Vector2(-4.0, -29.0), 8.0, 4.0, 0.2, PI * 0.9, 8), Color(0.6, 0.42, 0.12, 0.45), 2.0)
	CZ.zeichne_glanz(self, Vector2(-9.0, -32.0), 6.0, 2.4, 0.3, -0.2)

	# --- Hals und Kopf (nicken leicht) ---
	draw_set_transform(Vector2(0.0, wippen + kopf_nicken), 0.0, Vector2.ONE)
	# Hals verbindet Körper und Kopf
	CZ.teil(self, CZ.ellipse_punkte(Vector2(17.0, -38.0), 10.0, 12.0, 18, 0.2), GELB, Color(0, 0, 0, 0), 0.0)
	# Kopf
	CZ.teil(self, CZ.ellipse_punkte(Vector2(20.0, -46.0), 14.5, 13.5, 26), GELB, CZ.KONTUR, 3.2)
	# Federbüschel auf dem Kopf
	CZ.teil(self, CZ.ellipse_punkte(Vector2(15.0, -60.0), 6.0, 3.2, 12, 0.7), GELB, CZ.KONTUR, 2.4)
	CZ.teil(self, CZ.ellipse_punkte(Vector2(21.0, -61.0), 5.4, 2.8, 12, 0.2), GELB_HELL, CZ.KONTUR, 2.2)
	# Schnabel (oben und unten)
	var schnabel_unten: PackedVector2Array = PackedVector2Array([
		Vector2(32.0, -40.0), Vector2(47.0, -39.0), Vector2(34.0, -35.0),
	])
	CZ.zeichne(self, schnabel_unten, SCHNABEL_DUNKEL, CZ.KONTUR, 2.6)
	var schnabel_oben: PackedVector2Array = PackedVector2Array([
		Vector2(31.0, -49.0), Vector2(42.0, -47.0), Vector2(51.0, -43.0), Vector2(42.0, -40.0), Vector2(32.0, -40.0),
	])
	CZ.zeichne(self, schnabel_oben, SCHNABEL, CZ.KONTUR, 2.8)
	CZ.zeichne_glanz(self, Vector2(39.0, -45.0), 5.0, 1.4, 0.35, 0.15)
	draw_colored_polygon(CZ.ellipse_punkte(Vector2(40.0, -44.6), 1.3, 1.0, 8), SCHNABEL_DUNKEL)
	# Auge
	CZ.teil(self, CZ.ellipse_punkte(Vector2(24.0, -49.0), 3.6, 4.4, 16), AUGE, CZ.KONTUR, 1.4)
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(25.2, -50.6), 1.3, 1.5, 8), Color("ffffff"))
	# Backenrosa
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(17.0, -42.0), 3.6, 2.2, 10), Color(0.96, 0.55, 0.5, 0.4))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
