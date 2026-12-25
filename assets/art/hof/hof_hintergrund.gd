extends Node2D
## Hof-Hintergrund (Agent 2): eigenständige, wiederverwendbare 1280x720-Szene.
## Enthält nur die unterste Ebene: ferne Hügel mit Tiefenstaffelung, weiche Wiese,
## ruhige Wege, Teich und wenige Grasdetails. Gebäude, Deko und Tiere stehen darin
## im Y-Sort (Fußpunkt-Regel) und werden von Agent 3 aus Data gebaut.
##
## Schnittstelle für andere Szenen:
##   GROESSE          logische Größe (1280 x 720)
##   AUSGAENGE        Positionen der Wegenden an den Bildrändern (Fußpunkt der Tore)
##   ausgang_position(seite) -> Vector2
##   groesse() -> Vector2

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")

const GROESSE: Vector2 = Vector2(1280.0, 720.0)
## Ausgänge: links, rechts, unten (Auftrag: Hof hat Ausgänge links, rechts und unten).
const AUSGAENGE: Dictionary = {
	"links": Vector2(0.0, 505.0),
	"rechts": Vector2(1280.0, 520.0),
	"unten": Vector2(640.0, 720.0),
}

# Palette: weich und warm, wenig gesättigt
const HIMMEL_OBEN: Color = Color("d3e6ee")
const HIMMEL_UNTEN: Color = Color("eef2df")
const HUEGEL_FERN: Color = Color("c8dcc0")
const HUEGEL_NAH: Color = Color("b3cfa6")
const FERNBAUM_DUNKEL: Color = Color("9dbc96")
const FERNBAUM: Color = Color("aac8a2")
const FERNBAUM_HELL: Color = Color("b9d3ae")
const WIESE_OBEN: Color = Color("c8da97")
const WIESE_UNTEN: Color = Color("a3c67b")
const WEG: Color = Color("e5d5b3")
const WEG_RAND: Color = Color("c3a980")
const WEG_SCHATTEN: Color = Color("6e5a3a")
const UFER: Color = Color("e0cfa6")
const WASSER: Color = Color("7fc0da")
const WASSER_HELL: Color = Color("b8dff0")
const WASSER_KONTUR: Color = Color("5f9cb8")
const PFLANZEN_KONTUR: Color = Color("47663f")
const TEICH_MITTE: Vector2 = Vector2(1084.0, 636.0)

var _wege: Array[PackedVector2Array] = []


## Position eines Wegendes (z. B. für Tor-Schilder in der Spielszene).
func ausgang_position(seite: String) -> Vector2:
	return AUSGAENGE.get(seite, Vector2.ZERO)


func groesse() -> Vector2:
	return GROESSE


func _ready() -> void:
	# Ruhige Wege: drei Ausgänge (links, rechts, unten) zu den beiden Höfen (Farmhaus, Stall).
	_wege = [
		# Hauptweg vom unteren Rand zum Farmhaus (Tür bei ca. x 374)
		CZ.bezier_punkte(Vector2(640.0, 764.0), Vector2(600.0, 610.0), Vector2(440.0, 486.0), Vector2(378.0, 408.0), 30),
		# Abzweig zum Stall (Tor bei ca. x 1000)
		CZ.bezier_punkte(Vector2(640.0, 764.0), Vector2(742.0, 626.0), Vector2(930.0, 480.0), Vector2(1000.0, 408.0), 30),
		# Ausgang links
		CZ.bezier_punkte(Vector2(352.0, 438.0), Vector2(262.0, 474.0), Vector2(128.0, 498.0), Vector2(-36.0, 505.0), 22),
		# Ausgang rechts (oberhalb des Teichs)
		CZ.bezier_punkte(Vector2(1032.0, 434.0), Vector2(1126.0, 470.0), Vector2(1212.0, 506.0), Vector2(1316.0, 520.0), 22),
	]
	queue_redraw()


func _draw() -> void:
	_zeichne_wiese()
	_zeichne_ferne()
	_zeichne_licht()
	_zeichne_wege()
	_zeichne_teich()
	_zeichne_wiese_details()


# --- Wiese ------------------------------------------------------------------

func _zeichne_wiese() -> void:
	# Beginnt bei y = 210 (dort endet der weiche Übergang aus _zeichne_ferne, kein sichtbarer Saum)
	CZ.verlauf_flaeche(self, Rect2(-900.0, 210.0, 3080.0, 1400.0), WIESE_OBEN, WIESE_UNTEN)


func _zeichne_ferne() -> void:
	# Himmel: schmaler, lichter Streifen am oberen Rand
	CZ.verlauf_flaeche(self, Rect2(-900.0, -100.0, 3080.0, 220.0), HIMMEL_OBEN, HIMMEL_UNTEN)
	# Ferne Hügel: zwei weiche, unterschiedlich hohe Schichten (keine gerade Linie)
	var huegel_fern: PackedVector2Array = CZ.bezier_kette([
		Vector2(-120.0, 96.0), Vector2(120.0, 30.0), Vector2(330.0, 60.0), Vector2(560.0, 90.0),
		Vector2(730.0, 52.0), Vector2(920.0, 36.0), Vector2(1130.0, 84.0),
		Vector2(1280.0, 68.0), Vector2(1420.0, 76.0), Vector2(1480.0, 96.0),
	], 22)
	huegel_fern.append(Vector2(1480.0, 170.0))
	huegel_fern.append(Vector2(-120.0, 170.0))
	draw_colored_polygon(huegel_fern, HUEGEL_FERN)
	# Mittlere Hügellinie (etwas dunkler, tiefer)
	var huegel_nah: PackedVector2Array = CZ.bezier_kette([
		Vector2(-120.0, 128.0), Vector2(90.0, 92.0), Vector2(300.0, 106.0), Vector2(520.0, 132.0),
		Vector2(790.0, 108.0), Vector2(1040.0, 96.0), Vector2(1280.0, 124.0),
		Vector2(1360.0, 114.0), Vector2(1430.0, 116.0), Vector2(1480.0, 128.0),
	], 22)
	huegel_nah.append(Vector2(1480.0, 180.0))
	huegel_nah.append(Vector2(-120.0, 180.0))
	draw_colored_polygon(huegel_nah, HUEGEL_NAH)
	# Ferne Baumgruppen: drei locker getrennte Haine mit viel freier Sicht dazwischen
	# (links hinter dem Farmhaus, kleiner Hain in der Mitte, rechts hinter dem Stall).
	_ferner_hain(64.0, 112.0, 1.0, 3.1)
	_ferner_hain(604.0, 102.0, 0.72, 8.7)
	_ferner_hain(1092.0, 114.0, 0.98, 13.4)
	# Ein einzelner kleiner Baum weit hinten rechts als Asymmetrie
	_ferner_baum(Vector2(520.0, 102.0), 16.0, 24.0, FERNBAUM_HELL, 5.2)
	# Sanfter Übergang: Hügel laufen unten in der Wiese aus (kein sichtbarer Saum)
	CZ.verlauf_flaeche(self, Rect2(-900.0, 124.0, 3080.0, 86.0), Color(WIESE_OBEN, 0.0), WIESE_OBEN)


func _ferner_hain(start_x: float, fuss_y: float, groesse: float, phase: float) -> void:
	# Ein Hain = 4–5 stark überlappende Kronen verschiedener Form (breit, mittel, schmal hoch)
	# mit niedrigem Strauchsaum am Fuß. Formen: [x-Versatz, Höhe, Breite, Farbindex, Form] (Form 0 = breit, 1 = hoch)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = int(phase * 1000.0)
	var x: float = start_x
	var anzahl: int = 5
	# Niedriger Strauchsaum verbindet die Kronen mit dem Boden
	var saum_breite: float = 128.0 * groesse
	draw_colored_polygon(CZ.organische_punkte(Vector2(start_x + saum_breite * 0.46, fuss_y - 4.0), saum_breite * 0.56, 14.0 * groesse, 22, phase + 0.7, 0.1), FERNBAUM_DUNKEL)
	for i: int in anzahl:
		var hoch: bool = (i == 1 or i == 3)
		var hoehe: float = rng.randf_range(46.0, 58.0) * groesse if hoch else rng.randf_range(30.0, 42.0) * groesse
		var breite: float = rng.randf_range(15.0, 20.0) * groesse if hoch else rng.randf_range(30.0, 44.0) * groesse
		var fuss: float = fuss_y - rng.randf_range(0.0, 5.0) * groesse
		var mitte: Vector2 = Vector2(x, fuss - hoehe * 0.86)
		var farbe_index: int = (i + int(phase)) % 3
		var farbe: Color = [FERNBAUM_DUNKEL, FERNBAUM, FERNBAUM_HELL][farbe_index]
		_ferner_baum(mitte, breite, hoehe, farbe, phase + float(i) * 1.9)
		x += breite * rng.randf_range(1.05, 1.32)


func _ferner_baum(mitte: Vector2, breite: float, hoehe: float, farbe: Color, phase: float) -> void:
	draw_colored_polygon(CZ.organische_punkte(mitte, breite, hoehe, 24, phase, 0.11), farbe)
	# Lichtseite oben links
	draw_colored_polygon(CZ.organische_punkte(mitte + Vector2(-breite * 0.24, -hoehe * 0.3), breite * 0.5, hoehe * 0.4, 16, phase + 0.6, 0.08), Color(1.0, 1.0, 0.94, 0.22))


func _zeichne_licht() -> void:
	# Große, very weiche Licht- und Schattenflecken (Sonnenlicht von links oben)
	draw_colored_polygon(CZ.organische_punkte(Vector2(300.0, 360.0), 330.0, 150.0, 26, 0.4, 0.12), Color(1.0, 0.96, 0.72, 0.15))
	draw_colored_polygon(CZ.organische_punkte(Vector2(850.0, 560.0), 360.0, 140.0, 26, 2.2, 0.12), Color(1.0, 0.96, 0.72, 0.12))
	draw_colored_polygon(CZ.organische_punkte(Vector2(1090.0, 300.0), 240.0, 96.0, 24, 4.0, 0.1), Color(0.22, 0.36, 0.2, 0.05))
	draw_colored_polygon(CZ.organische_punkte(Vector2(90.0, 640.0), 260.0, 110.0, 24, 5.6, 0.1), Color(0.22, 0.36, 0.2, 0.06))
	draw_colored_polygon(CZ.organische_punkte(Vector2(640.0, 160.0), 380.0, 46.0, 24, 1.3, 0.08), Color(0.3, 0.42, 0.26, 0.045))


# --- Wege -------------------------------------------------------------------

func _zeichne_wege() -> void:
	for weg: PackedVector2Array in _wege:
		# Weicher Schatten unter dem Weg
		draw_colored_polygon(CZ.band_punkte(weg, 48.0), Color(WEG_SCHATTEN, 0.07))
	for weg: PackedVector2Array in _wege:
		var band: PackedVector2Array = CZ.band_punkte(weg, 40.0)
		CZ.zeichne(self, band, WEG, WEG_RAND, 2.4)
		# Ruhige helle Mitte
		draw_colored_polygon(CZ.band_punkte(weg, 22.0), Color(1.0, 0.97, 0.86, 0.26))
	# Ein paar weiche, unauffällige Steine als Akzent (kein Muster)
	var steine: Array[Vector3] = [
		Vector3(560.0, 678.0, 0.0), Vector3(508.0, 590.0, -0.4), Vector3(690.0, 640.0, 0.3),
		Vector3(780.0, 560.0, -0.2), Vector3(902.0, 478.0, 0.1), Vector3(900.0, 640.0, 0.25),
	]
	for stein: Vector3 in steine:
		var mitte: Vector2 = Vector2(stein.x, stein.y)
		draw_colored_polygon(CZ.ellipse_punkte(mitte + Vector2(0.0, 1.5), 11.0, 5.2, 18, stein.z), Color(WEG_SCHATTEN, 0.08))
		draw_colored_polygon(CZ.ellipse_punkte(mitte, 9.0, 4.2, 18, stein.z), Color(0.98, 0.94, 0.84, 0.6))


# --- Teich ------------------------------------------------------------------

func _zeichne_teich() -> void:
	# Ufer, Wasser, weiche Lichtflächen
	CZ.zeichne(self, CZ.organische_punkte(TEICH_MITTE, 104.0, 52.0, 26, 1.1, 0.06), UFER, Color("c9b28b"), 2.2)
	CZ.zeichne(self, CZ.organische_punkte(TEICH_MITTE, 86.0, 40.0, 26, 2.4, 0.05), WASSER, WASSER_KONTUR, 2.6)
	draw_colored_polygon(CZ.ellipse_punkte(TEICH_MITTE + Vector2(-12.0, -8.0), 54.0, 22.0), Color(WASSER_HELL, 0.5))
	CZ.zeichne_glanz(self, TEICH_MITTE + Vector2(-26.0, -18.0), 22.0, 4.6, 0.34, -0.12)
	for versatz: Vector3 in [Vector3(-22.0, 6.0, 26.0), Vector3(26.0, 13.0, 20.0)]:
		var bogen: PackedVector2Array = CZ.bogen_punkte(TEICH_MITTE + Vector2(versatz.x, versatz.y), versatz.z, versatz.z * 0.3, 0.18, PI - 0.18, 12)
		CZ.zeichne_linie(self, bogen, Color(WASSER_KONTUR, 0.42), 2.0)
	# Seerosen
	_seerose(TEICH_MITTE + Vector2(-48.0, 14.0), 14.0, true)
	_seerose(TEICH_MITTE + Vector2(32.0, 20.0), 11.0, false)
	_seerose(TEICH_MITTE + Vector2(50.0, -10.0), 9.0, false)
	# Schilf (locker, an zwei Stellen)
	for ort: Vector2 in [Vector2(-86.0, -18.0), Vector2(-80.0, -10.0), Vector2(88.0, -14.0), Vector2(82.0, -8.0)]:
		var basis: Vector2 = TEICH_MITTE + ort
		var spitze: Vector2 = basis + Vector2(4.0, -32.0)
		var stiel: PackedVector2Array = CZ.bezier_punkte(basis, basis + Vector2(-2.0, -13.0), spitze - Vector2(1.0, 9.0), spitze, 8)
		CZ.zeichne_linie(self, stiel, Color("6a9a58"), 3.0)
		CZ.zeichne(self, CZ.ellipse_punkte(spitze + Vector2(1.0, 5.0), 4.0, 10.5, 14, 0.12), Color("9a7250"), PFLANZEN_KONTUR, 2.0)


func _seerose(mitte: Vector2, groesse: float, mit_bluete: bool) -> void:
	var blatt: PackedVector2Array = CZ.ellipse_punkte(mitte, groesse, groesse * 0.48, 20)
	CZ.zeichne(self, blatt, Color("7ab274"), PFLANZEN_KONTUR, 2.0)
	CZ.zeichne_linie(self, PackedVector2Array([mitte, mitte + Vector2(groesse * 0.75, -groesse * 0.22)]), Color(PFLANZEN_KONTUR, 0.55), 1.7)
	if mit_bluete:
		for i: int in 5:
			var winkel: float = TAU * float(i) / 5.0 - PI * 0.5
			var bluete: Vector2 = mitte + Vector2(cos(winkel), sin(winkel) * 0.6) * 4.6 + Vector2(0.0, -4.0)
			CZ.zeichne(self, CZ.ellipse_punkte(bluete, 3.8, 2.6, 12, winkel), Color("f6b4c6"), Color("cf83a0"), 1.3)
		CZ.zeichne(self, CZ.ellipse_punkte(mitte + Vector2(0.0, -5.0), 2.4, 1.9, 12), Color("f4d472"), Color("cfa552"), 1.1)


# --- Grasdetails (ruhig und sparsam) ---------------------------------------

func _zeichne_wiese_details() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 20261226
	# Grasbüschel: wenige, weich und klein
	var gesetzt: int = 0
	var versuche: int = 0
	while gesetzt < 70 and versuche < 700:
		versuche += 1
		var p: Vector2 = Vector2(rng.randf_range(24.0, 1256.0), rng.randf_range(206.0, 704.0))
		if not _frei_fuer_details(p):
			continue
		_zeichne_tuft(p, rng)
		gesetzt += 1
	# Weiche Farbtupfer im Gras (Klee/Blattgruppen)
	gesetzt = 0
	versuche = 0
	while gesetzt < 22 and versuche < 400:
		versuche += 1
		var p: Vector2 = Vector2(rng.randf_range(40.0, 1240.0), rng.randf_range(220.0, 700.0))
		if not _frei_fuer_details(p):
			continue
		var rx: float = rng.randf_range(16.0, 30.0)
		draw_colored_polygon(CZ.organische_punkte(p, rx, rx * 0.42, 14, rng.randf_range(0.0, 6.0), 0.1), Color(0.42, 0.56, 0.3, 0.1))
		gesetzt += 1
	# Ein paar wilde Blütenpunkte
	gesetzt = 0
	versuche = 0
	while gesetzt < 18 and versuche < 300:
		versuche += 1
		var p: Vector2 = Vector2(rng.randf_range(30.0, 1250.0), rng.randf_range(215.0, 698.0))
		if not _frei_fuer_details(p):
			continue
		var farben: Array[Color] = [Color("fffdf5"), Color("f6d66a"), Color("f5a9bd"), Color("f39c80")]
		var farbe: Color = farben[gesetzt % farben.size()]
		for i: int in 5:
			var winkel: float = TAU * float(i) / 5.0
			draw_colored_polygon(CZ.ellipse_punkte(p + Vector2(cos(winkel), sin(winkel) * 0.7) * 2.6, 2.1, 1.7, 10), Color(farbe, 0.85))
		draw_colored_polygon(CZ.ellipse_punkte(p, 1.6, 1.3, 10), Color("f2b84a"))
		gesetzt += 1


func _frei_fuer_details(p: Vector2) -> bool:
	# Ferne / oberer Saum
	if p.y < 200.0:
		return false
	# Teich mit Ufer
	var teich_dx: float = (p.x - TEICH_MITTE.x) / 118.0
	var teich_dy: float = (p.y - TEICH_MITTE.y) / 64.0
	if teich_dx * teich_dx + teich_dy * teich_dy < 1.0:
		return false
	# Gebäudeflächen (Farmhaus bei (300, 400), Stall bei (1000, 400))
	if Rect2(110.0, 132.0, 390.0, 274.0).has_point(p):
		return false
	if Rect2(790.0, 148.0, 380.0, 258.0).has_point(p):
		return false
	# Wege (inkl. Rand)
	for weg: PackedVector2Array in _wege:
		for i: int in range(0, weg.size() - 1):
			var nah: Vector2 = Geometry2D.get_closest_point_to_segment(p, weg[i], weg[i + 1])
			if p.distance_to(nah) < 52.0:
				return false
	return true


func _zeichne_tuft(basis: Vector2, rng: RandomNumberGenerator) -> void:
	var farbe: Color = Color(0.28, 0.44, 0.22, 0.42)
	for versatz: float in [-4.0, 0.0, 4.0]:
		var spitze: Vector2 = basis + Vector2(versatz * 1.4 + rng.randf_range(-1.2, 1.2), -rng.randf_range(6.0, 10.0))
		var bogen: PackedVector2Array = CZ.bezier_punkte(basis + Vector2(versatz, 0.0), basis + Vector2(versatz, -3.5), spitze - Vector2(0.0, 2.0), spitze, 4)
		CZ.zeichne_linie(self, bogen, farbe, 2.0)
