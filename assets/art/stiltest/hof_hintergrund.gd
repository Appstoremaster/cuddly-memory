extends Node2D
## Hof-Hintergrund für den Stiltest (Agent 2): Wiese, Hecke, Wege, Teich, Grasdetails.
## Wird als unterste Ebene gezeichnet; alle Objekte mit Fußpunkt liegen darüber im Y-Sort.

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")

const WIESE_OBEN: Color = Color("adcf71")
const WIESE_UNTEN: Color = Color("7cb055")
const WEG: Color = Color("e7cf9b")
const WEG_RAND: Color = Color("a8845a")
const STEIN_A: Color = Color("f3e2b7")
const STEIN_B: Color = Color("e9d4a4")
const STEIN_RAND: Color = Color("9c7a52")
const UFER: Color = Color("e3ca96")
const WASSER: Color = Color("63b4d8")
const WASSER_HELL: Color = Color("a6dbee")
const WASSER_KONTUR: Color = Color("2f6f8f")
const HECKE_DUNKEL: Color = Color("3d7437")
const HECKE: Color = Color("569647")
const HECKE_HELL: Color = Color("7fbd60")
const PFLANZEN_KONTUR: Color = Color("2e4b24")
const TEICH_MITTE: Vector2 = Vector2(1122.0, 612.0)

var _wege: Array[PackedVector2Array] = []


func _ready() -> void:
	_wege = [
		# Hauptweg vom unteren Bildrand zum Farmhaus
		CZ.bezier_punkte(Vector2(672.0, 772.0), Vector2(650.0, 610.0), Vector2(470.0, 520.0), Vector2(366.0, 360.0), 30),
		# Abzweig zum Stall
		CZ.bezier_punkte(Vector2(700.0, 760.0), Vector2(792.0, 604.0), Vector2(878.0, 476.0), Vector2(940.0, 384.0), 26),
		# Ausgang links
		CZ.bezier_punkte(Vector2(372.0, 376.0), Vector2(300.0, 438.0), Vector2(160.0, 458.0), Vector2(-40.0, 482.0), 20),
		# Ausgang rechts (oberhalb des Teichs)
		CZ.bezier_punkte(Vector2(970.0, 396.0), Vector2(1090.0, 428.0), Vector2(1190.0, 498.0), Vector2(1320.0, 540.0), 20),
	]
	queue_redraw()


func _draw() -> void:
	_zeichne_wiese()
	_zeichne_hecke()
	_zeichne_wege()
	_zeichne_teich()
	_zeichne_wiese_details()


# --- Wiese ------------------------------------------------------------------

func _zeichne_wiese() -> void:
	CZ.verlauf_flaeche(self, Rect2(-900.0, -600.0, 3080.0, 1920.0), WIESE_OBEN, WIESE_UNTEN)
	# Weiche Licht- und Schattenflecken für Tiefe
	draw_colored_polygon(CZ.ellipse_punkte(Vector2(230.0, 190.0), 300.0, 130.0), Color(1.0, 0.95, 0.5, 0.11))
	draw_colored_polygon(CZ.ellipse_punkte(Vector2(640.0, 600.0), 300.0, 120.0), Color(1.0, 0.95, 0.52, 0.09))
	draw_colored_polygon(CZ.ellipse_punkte(Vector2(1040.0, 180.0), 280.0, 110.0), Color(1.0, 0.94, 0.5, 0.09))
	draw_colored_polygon(CZ.ellipse_punkte(Vector2(80.0, 620.0), 240.0, 110.0), Color(0.16, 0.34, 0.12, 0.07))
	draw_colored_polygon(CZ.ellipse_punkte(Vector2(760.0, 420.0), 260.0, 96.0), Color(0.16, 0.34, 0.12, 0.06))
	draw_colored_polygon(CZ.ellipse_punkte(Vector2(1240.0, 700.0), 220.0, 90.0), Color(0.14, 0.3, 0.1, 0.08))


func _zeichne_hecke() -> void:
	# Hecke am oberen Bildrand: dunkle Rückseite, Hauptreihe, helle Kronen
	var x: float = -46.0
	var index: int = 0
	while x < 1360.0:
		var rx: float = 62.0 + float((index * 7) % 3) * 6.0
		var ry: float = 42.0 + float((index * 5) % 3) * 5.0
		CZ.zeichne(self, CZ.ellipse_punkte(Vector2(x, 66.0), rx, ry, 26), HECKE_DUNKEL, PFLANZEN_KONTUR, 3.0)
		x += 82.0
		index += 1
	x = -18.0
	index = 0
	while x < 1330.0:
		var rx: float = 54.0 + float((index * 11) % 4) * 5.0
		var ry: float = 40.0 + float((index * 13) % 3) * 5.0
		var mitte: Vector2 = Vector2(x, 52.0 + float(index % 2) * 6.0)
		CZ.zeichne(self, CZ.ellipse_punkte(mitte, rx, ry, 26), HECKE, PFLANZEN_KONTUR, 3.0)
		draw_colored_polygon(CZ.ellipse_punkte(mitte + Vector2(-rx * 0.28, -ry * 0.34), rx * 0.48, ry * 0.4), Color(HECKE_HELL, 0.75))
		CZ.zeichne_glanz(self, mitte + Vector2(-rx * 0.36, -ry * 0.46), rx * 0.24, ry * 0.16, 0.22, -0.4)
		x += 76.0
		index += 1
	# Bodenschatten unter der Hecke
	draw_colored_polygon(CZ.band_punkte(CZ.bezier_punkte(Vector2(-60.0, 96.0), Vector2(400.0, 108.0), Vector2(880.0, 108.0), Vector2(1340.0, 96.0), 24), 14.0), Color(0.16, 0.3, 0.12, 0.18))


# --- Wege -------------------------------------------------------------------

func _zeichne_wege() -> void:
	for weg: PackedVector2Array in _wege:
		var band: PackedVector2Array = CZ.band_punkte(weg, 46.0)
		CZ.zeichne(self, band, WEG, WEG_RAND, 3.0)
		# Weiche helle Mitte
		draw_colored_polygon(CZ.band_punkte(weg, 20.0), Color(1.0, 0.97, 0.85, 0.22))
	# Kopfsteinpflaster entlang der Wege
	var zaehler: int = 0
	for weg: PackedVector2Array in _wege:
		var naechster: int = 0
		for i: int in weg.size():
			if i < naechster:
				continue
			var p: Vector2 = weg[i]
			var vorher: Vector2 = weg[maxi(i - 1, 0)]
			var nachher: Vector2 = weg[mini(i + 1, weg.size() - 1)]
			var richtung: Vector2 = (nachher - vorher).normalized()
			var normal: Vector2 = Vector2(-richtung.y, richtung.x)
			var seite: float = 16.0 if zaehler % 2 == 0 else -16.0
			var mitte: Vector2 = p + normal * seite
			var fuellung: Color = STEIN_A if (zaehler / 2) % 2 == 0 else STEIN_B
			var stein: PackedVector2Array = CZ.ellipse_punkte(mitte, 14.5, 9.0, 20, richtung.angle())
			CZ.zeichne(self, stein, fuellung, STEIN_RAND, 2.2)
			CZ.zeichne_glanz(self, mitte + Vector2(-2.0, -2.6).rotated(richtung.angle()), 7.0, 3.0, 0.25, richtung.angle())
			zaehler += 1
			naechster = i + 3


# --- Teich ------------------------------------------------------------------

func _zeichne_teich() -> void:
	# Ufer, Wasser, Lichtringe
	CZ.zeichne(self, CZ.ellipse_punkte(TEICH_MITTE, 118.0, 60.0), UFER, WEG_RAND, 2.6)
	CZ.zeichne(self, CZ.ellipse_punkte(TEICH_MITTE, 100.0, 48.0), WASSER, WASSER_KONTUR, 3.2)
	draw_colored_polygon(CZ.ellipse_punkte(TEICH_MITTE + Vector2(-14.0, -10.0), 62.0, 26.0), Color(WASSER_HELL, 0.55))
	CZ.zeichne_glanz(self, TEICH_MITTE + Vector2(-30.0, -22.0), 24.0, 5.5, 0.4, -0.12)
	# Wellenlinien
	for versatz: Vector3 in [Vector3(-26.0, 6.0, 30.0), Vector3(28.0, 14.0, 24.0), Vector3(-4.0, 26.0, 20.0)]:
		var bogen: PackedVector2Array = CZ.bogen_punkte(TEICH_MITTE + Vector2(versatz.x, versatz.y), versatz.z, versatz.z * 0.32, 0.15, PI - 0.15, 12)
		CZ.zeichne_linie(self, bogen, Color(WASSER_KONTUR, 0.55), 2.2)
	# Seerosen
	_seerose(TEICH_MITTE + Vector2(-58.0, 16.0), 16.0, true)
	_seerose(TEICH_MITTE + Vector2(34.0, 24.0), 12.0, false)
	_seerose(TEICH_MITTE + Vector2(58.0, -8.0), 10.0, false)
	# Schilf am Ufer
	for ort: Vector2 in [Vector2(-104.0, -22.0), Vector2(-96.0, -14.0), Vector2(-110.0, -10.0), Vector2(108.0, -18.0), Vector2(100.0, -10.0)]:
		var basis: Vector2 = TEICH_MITTE + ort
		var spitze: Vector2 = basis + Vector2(4.0, -34.0)
		var stiel: PackedVector2Array = CZ.bezier_punkte(basis, basis + Vector2(-2.0, -14.0), spitze - Vector2(1.0, 10.0), spitze, 8)
		CZ.zeichne_linie(self, stiel, Color("4e8a3d"), 3.2)
		CZ.zeichne(self, CZ.ellipse_punkte(spitze + Vector2(1.0, 6.0), 4.2, 11.0, 14, 0.12), Color("8a5a36"), PFLANZEN_KONTUR, 2.2)


func _seerose(mitte: Vector2, groesse: float, mit_bluete: bool) -> void:
	var blatt: PackedVector2Array = CZ.ellipse_punkte(mitte, groesse, groesse * 0.5, 20)
	CZ.zeichne(self, blatt, Color("5ca552"), PFLANZEN_KONTUR, 2.2)
	CZ.zeichne_linie(self, PackedVector2Array([mitte, mitte + Vector2(groesse * 0.75, -groesse * 0.24)]), Color(PFLANZEN_KONTUR, 0.6), 1.8)
	if mit_bluete:
		for i: int in 5:
			var winkel: float = TAU * float(i) / 5.0 - PI * 0.5
			var bluete: Vector2 = mitte + Vector2(cos(winkel), sin(winkel) * 0.6) * 5.0 + Vector2(0.0, -4.0)
			CZ.zeichne(self, CZ.ellipse_punkte(bluete, 4.0, 2.8, 12, winkel), Color("f7a8bf"), Color("c96a8a"), 1.4)
		CZ.zeichne(self, CZ.ellipse_punkte(mitte + Vector2(0.0, -5.0), 2.6, 2.0, 12), Color("f7d24a"), Color("c99a3a"), 1.2)


# --- Grasdetails ------------------------------------------------------------

func _zeichne_wiese_details() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 20261225
	var gesetzt: int = 0
	var versuche: int = 0
	while gesetzt < 150 and versuche < 900:
		versuche += 1
		var p: Vector2 = Vector2(rng.randf_range(12.0, 1268.0), rng.randf_range(110.0, 708.0))
		if not _frei_fuer_details(p):
			continue
		_zeichne_tuft(p, rng)
		gesetzt += 1
	# Ein paar wilde Bluetenpunkte
	gesetzt = 0
	versuche = 0
	while gesetzt < 26 and versuche < 400:
		versuche += 1
		var p: Vector2 = Vector2(rng.randf_range(20.0, 1260.0), rng.randf_range(120.0, 700.0))
		if not _frei_fuer_details(p):
			continue
		var farben: Array[Color] = [Color("fffdf5"), Color("f7d24a"), Color("f49ab5"), Color("f08a6a")]
		var farbe: Color = farben[gesetzt % farben.size()]
		for i: int in 5:
			var winkel: float = TAU * float(i) / 5.0
			draw_colored_polygon(CZ.ellipse_punkte(p + Vector2(cos(winkel), sin(winkel) * 0.7) * 3.0, 2.4, 1.9, 10), farbe)
		draw_colored_polygon(CZ.ellipse_punkte(p, 1.8, 1.5, 10), Color("f2b33d"))
		gesetzt += 1


func _frei_fuer_details(p: Vector2) -> bool:
	# Teich (mit Ufer)
	var teich_dx: float = (p.x - TEICH_MITTE.x) / 132.0
	var teich_dy: float = (p.y - TEICH_MITTE.y) / 72.0
	if teich_dx * teich_dx + teich_dy * teich_dy < 1.0:
		return false
	# Gebäude-Flächen (Farmhaus, Stall)
	if Rect2(150.0, 92.0, 390.0, 276.0).has_point(p):
		return false
	if Rect2(770.0, 128.0, 360.0, 252.0).has_point(p):
		return false
	# Wege (inkl. Rand)
	for weg: PackedVector2Array in _wege:
		for i: int in range(0, weg.size() - 1):
			var nah: Vector2 = Geometry2D.get_closest_point_to_segment(p, weg[i], weg[i + 1])
			if p.distance_to(nah) < 56.0:
				return false
	return true


func _zeichne_tuft(basis: Vector2, rng: RandomNumberGenerator) -> void:
	var farbe: Color = Color(0.22, 0.42, 0.18, 0.55)
	for versatz: float in [-5.0, 0.0, 5.0]:
		var spitze: Vector2 = basis + Vector2(versatz * 1.5 + rng.randf_range(-1.5, 1.5), -rng.randf_range(7.0, 12.0))
		var bogen: PackedVector2Array = CZ.bezier_punkte(basis + Vector2(versatz, 0.0), basis + Vector2(versatz, -4.0), spitze - Vector2(0.0, 2.0), spitze, 4)
		CZ.zeichne_linie(self, bogen, farbe, 2.2)
