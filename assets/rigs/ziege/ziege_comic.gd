extends Node2D
## Ziege als Vektor-Comic-Rig (Agent 2, Stiltest). Getrennte Körperteile, transparenter Hintergrund.
## Ursprung (0,0) = Fußpunkt. Die Ziege schaut nach rechts. Leichtes Atmen/Kopfwiegen als Idle.

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")

const FELL: Color = Color("f7f1e3")
const FELL_DUNKEL: Color = Color("e6dcc9")
const FELL_SCHATTEN: Color = Color("dcd0ba")
const FLECK: Color = Color("d9b48f")
const HUF: Color = Color("6b4a36")
const HORN: Color = Color("c9a26b")
const HORN_DUNKEL: Color = Color("a8834f")
const INNENOHR: Color = Color("f2c2b0")
const NASE: Color = Color("e08a85")
const AUGE: Color = Color("2f1b12")
const HALSBAND: Color = Color("c8553d")
const GLOCKE: Color = Color("f2c14e")

var _zeit: float = 0.0


func _process(delta: float) -> void:
	_zeit += delta
	queue_redraw()


func _draw() -> void:
	var kopf_wippen: float = sin(_zeit * 1.5) * 1.8
	var atmen: float = sin(_zeit * 1.5) * 1.2
	var schweif_wedeln: float = sin(_zeit * 2.3) * 0.16

	CZ.zeichne_schatten(self, Vector2(8.0, 4.0), 74.0, 20.0, 1.0)

	# --- Hintere Beine (dunkler) ---
	_bein(Vector2(-34.0, -34.0), FELL_DUNKEL, false)
	_bein(Vector2(34.0, -34.0), FELL_DUNKEL, false)

	# --- Schweif ---
	draw_set_transform(Vector2(-50.0, -86.0), schweif_wedeln, Vector2.ONE)
	CZ.teil(self, CZ.ellipse_punkte(Vector2(-6.0, -10.0), 9.0, 15.0, 18, 0.35), FELL, CZ.KONTUR, 3.0)
	CZ.zeichne_glanz(self, Vector2(-8.0, -14.0), 3.4, 5.0, 0.3, 0.3)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# --- Hintere Beine (nah) ---
	_bein(Vector2(-24.0, -34.0), FELL, true)

	# --- Rumpf ---
	var rumpf_mitte: Vector2 = Vector2(0.0, -64.0 + atmen)
	CZ.teil(self, CZ.ellipse_punkte(rumpf_mitte, 50.0, 36.0, 34, -0.05), FELL, CZ.KONTUR, 3.4)
	# Fellflecken (ohne Kontur)
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(-26.0, -74.0 + atmen), 22.0, 19.0, 22, 0.2), FLECK)
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(-38.0, -60.0 + atmen), 11.0, 9.0, 16), FLECK)
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(18.0, -82.0 + atmen), 14.0, 9.0, 18, -0.2), Color(FLECK, 0.55))
	# Bauchschattierung + Glanz
	draw_colored_polygon(CZ.ellipse_punkte(Vector2(4.0, -40.0), 34.0, 10.0, 22), Color(0.4, 0.3, 0.2, 0.10))
	CZ.zeichne_glanz(self, Vector2(-12.0, -88.0 + atmen), 22.0, 7.0, 0.3, -0.15)

	# --- Vordere Beine (nah) ---
	_bein(Vector2(22.0, -34.0), FELL, true)
	# Bein-Kontur über dem Rumpf mit Fellzottel verdecken
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(20.0, -58.0), 12.0, 12.0, 16), FELL)
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(-24.0, -58.0), 13.0, 12.0, 16), FELL)

	# --- Hals ---
	draw_set_transform(Vector2(0.0, kopf_wippen), 0.0, Vector2.ONE)
	var hals: PackedVector2Array = PackedVector2Array([
		Vector2(28.0, -88.0), Vector2(42.0, -112.0), Vector2(64.0, -114.0), Vector2(70.0, -100.0), Vector2(52.0, -82.0), Vector2(36.0, -70.0),
	])
	CZ.teil(self, hals, FELL, CZ.KONTUR, 3.2)
	# Halsband mit Glocke
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(44.0, -106.0), Vector2(66.0, -92.0)]), HALSBAND, 7.0)
	CZ.zeichne(self, CZ.ellipse_punkte(Vector2(58.0, -88.0), 7.5, 7.5, 18), GLOCKE, CZ.KONTUR, 2.4)
	draw_colored_polygon(CZ.ellipse_punkte(Vector2(58.0, -86.2), 1.6, 2.0, 8), Color("6b4426"))
	CZ.zeichne_glanz(self, Vector2(55.6, -90.2), 2.0, 1.8, 0.6)

	# --- Hinteres Ohr und Hörner (liegen hinter dem Kopf) ---
	CZ.teil(self, CZ.ellipse_punkte(Vector2(58.0, -138.0), 11.0, 6.5, 16, -0.3), FELL_SCHATTEN, CZ.KONTUR, 2.8)
	var horn_f: PackedVector2Array = PackedVector2Array([
		Vector2(70.0, -134.0), Vector2(80.0, -140.0), Vector2(76.0, -156.0), Vector2(60.0, -168.0), Vector2(52.0, -162.0), Vector2(66.0, -150.0),
	])
	CZ.teil(self, horn_f, HORN_DUNKEL, CZ.KONTUR, 2.8)

	# --- Kopf ---
	var kopf_mitte: Vector2 = Vector2(66.0, -122.0)
	CZ.teil(self, CZ.ellipse_punkte(kopf_mitte, 25.0, 20.5, 28, -0.12), FELL, CZ.KONTUR, 3.2)
	# Stirnlocke
	CZ.teil(self, CZ.ellipse_punkte(Vector2(62.0, -140.0), 9.0, 6.0, 14, -0.3), FELL, CZ.KONTUR, 2.6)
	# Near horn (vor dem Kopf, kräftig geschwungen)
	var horn_n: PackedVector2Array = PackedVector2Array([
		Vector2(58.0, -136.0), Vector2(68.0, -140.0), Vector2(64.0, -156.0), Vector2(48.0, -168.0), Vector2(42.0, -162.0), Vector2(54.0, -150.0),
	])
	CZ.teil(self, horn_n, HORN, CZ.KONTUR, 2.8)
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(54.0, -146.0), Vector2(60.0, -150.0)]), HORN_DUNKEL, 2.0)
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(50.0, -156.0), Vector2(56.0, -159.0)]), HORN_DUNKEL, 2.0)
	# Schlappohr (nah)
	CZ.teil(self, CZ.ellipse_punkte(Vector2(44.0, -122.0), 14.0, 7.5, 18, 0.42), FELL_DUNKEL, CZ.KONTUR, 2.8)
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(44.0, -122.0), 8.5, 3.6, 14, 0.42), INNENOHR)
	# Schnauze
	CZ.teil(self, CZ.ellipse_punkte(Vector2(84.0, -112.0), 14.5, 11.0, 24), Color("fdf8ee"), CZ.KONTUR, 2.8)
	draw_colored_polygon(CZ.ellipse_punkte(Vector2(91.0, -111.0), 2.6, 1.9, 10), NASE)
	CZ.zeichne_linie(self, CZ.bogen_punkte(Vector2(84.0, -106.0), 5.0, 3.4, 0.1, PI - 0.2, 8), CZ.KONTUR, 2.0)
	# Auge
	CZ.teil(self, CZ.ellipse_punkte(Vector2(66.0, -126.0), 5.2, 6.8, 18), AUGE, CZ.KONTUR, 1.6)
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(67.6, -128.4), 1.8, 2.1, 10), Color("ffffff"))
	# Augenbraue
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(58.0, -136.0), Vector2(70.0, -134.0)]), CZ.KONTUR, 2.6)
	# Backenrosa
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(56.0, -114.0), 5.2, 3.2, 12), Color(0.96, 0.55, 0.5, 0.4))
	# Ziegenbart
	var bart: PackedVector2Array = PackedVector2Array([
		Vector2(72.0, -102.0), Vector2(82.0, -100.0), Vector2(80.0, -82.0), Vector2(73.0, -90.0), Vector2(70.0, -98.0),
	])
	CZ.teil(self, bart, Color("f0e8d6"), CZ.KONTUR, 2.6)
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(76.0, -96.0), Vector2(77.0, -86.0)]), Color(0.6, 0.52, 0.4, 0.6), 1.8)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _bein(schulter: Vector2, farbe: Color, mit_schatten: bool) -> void:
	# Bein aus dem Ursprung: Oberschenkel/Röhre bis zum Huf
	var bein: PackedVector2Array = CZ.rechteck_punkte(Rect2(schulter.x - 8.0, schulter.y, 17.0, 38.0), 7.0, 3)
	CZ.zeichne(self, bein, farbe, CZ.KONTUR, 3.0)
	CZ.zeichne_glanz(self, Vector2(schulter.x - 3.0, schulter.y + 18.0), 2.2, 10.0, 0.28)
	var huf: PackedVector2Array = CZ.rechteck_punkte(Rect2(schulter.x - 9.5, schulter.y + 30.0, 20.0, 9.0), 4.0, 3)
	CZ.zeichne(self, huf, HUF if mit_schatten else Color("573c2c"), CZ.KONTUR, 2.8)
	# Fellzottel am Beinansatz
	CZ.fleck_polygon(self, CZ.ellipse_punkte(Vector2(schulter.x, schulter.y + 1.0), 9.0, 6.0, 12), farbe)
