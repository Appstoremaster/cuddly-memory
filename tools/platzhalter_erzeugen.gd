extends SceneTree
## Erzeugt alle PNG-Platzhalter für "Farming Fighters" unter res://assets/art/.
## Aufruf: godot --headless --path . --script res://tools/platzhalter_erzeugen.gd
## Regeln: docs/welt_topologie.md Abschnitt 4 und assets/art/PLATZHALTER.md.
## Alles eigenes, einfaches Platzhalter-Material (keine KI-Bilder, keine Fremdassets).
## Objekte: Anker = Fußpunkt unten mittig. Hintergründe: Ursprung oben links, volle Weltgröße.

var _s: int = 1
var _tw: int = 0
var _th: int = 0
var _w: int = 0
var _h: int = 0
var _ok: int = 0
var _fehler: Array[String] = []

# Palette (abgeleitet aus assets/art/referenz_stil.png, nur als Farbvorbild)
var OUT: Color = Color("4b372b")
var GRAS_HELL: Color = Color("b7d48a")
var GRAS: Color = Color("a9c97e")
var GRAS_DUNKEL: Color = Color("93b66d")
var GRAS_TIEF: Color = Color("7f9a78")
var WEG: Color = Color("e6d5b0")
var WEG_DUNKEL: Color = Color("d4bd92")
var WEG_RAND: Color = Color("bfa77b")
var HOLZ: Color = Color("c98d5f")
var HOLZ_DUNKEL: Color = Color("a86b3d")
var HOLZ_TIEF: Color = Color("8a5630")
var DACH: Color = Color("c8553d")
var DACH_DUNKEL: Color = Color("a8432f")
var DACH_HELL: Color = Color("d96a50")
var CREME: Color = Color("fff1d6")
var CREME_DUNKEL: Color = Color("efdcb8")
var WEISS: Color = Color("fbf6ec")
var WASSER: Color = Color("8fc7d8")
var WASSER_HELL: Color = Color("b5e0ea")
var WASSER_DUNKEL: Color = Color("6fa9bd")
var STEIN: Color = Color("b8bcc0")
var STEIN_DUNKEL: Color = Color("9aa0a6")
var STEIN_HELL: Color = Color("d6dade")
var ORANGE: Color = Color("e8772e")
var ORANGE_DUNKEL: Color = Color("c75f1f")
var KATZE: Color = Color("e8964a")
var KATZE_DUNKEL: Color = Color("c9772f")
var GELB: Color = Color("f2c14e")
var ROSA: Color = Color("e6688a")
var BLAU: Color = Color("4f7fb3")
var HIMMEL: Color = Color("bfe0f2")
# Dämmerung Waldlichtung (Runde 4)
var DUSK_INDIGO: Color = Color("23244e")
var DUSK_VIOLETT: Color = Color("5a3f7c")
var DUSK_ABENDROT: Color = Color("b55b63")
var DUSK_SONNE: Color = Color("ffd27a")
var DUSK_GLUT: Color = Color("ffb45c")
var MOND: Color = Color("f4f1dc")
var MOND_LICHT: Color = Color("fffbe8")
var MOND_SCHATTEN: Color = Color("cfc9b8")
var STERN: Color = Color("fff6d8")
var SILHOUETTE: Color = Color("18242f")
var SILHOUETTE_FERN: Color = Color("243748")


func _initialize() -> void:
	var t0: int = Time.get_ticks_msec()
	for ordner: String in ["hintergrund", "gebaeude", "deko", "hof", "wege", "fahrzeuge", "tiere", "accessoires"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/art/" + ordner))
	_hintergruende()
	_gebaeude()
	_deko()
	_hof()
	_wege()
	_fahrzeug()
	_tiere()
	_accessoires()
	print("FERTIG: %d PNGs, %d ms, Fehler: %d" % [_ok, Time.get_ticks_msec() - t0, _fehler.size()])
	for f: String in _fehler:
		print("FEHLER: " + f)
	quit(1 if _fehler.size() > 0 else 0)


# --- Grundhelfer -------------------------------------------------------------

func _neu(w: int, h: int, ss: int) -> Image:
	_s = ss
	_tw = w
	_th = h
	_w = w * ss
	_h = h * ss
	var img: Image = Image.create_empty(_w, _h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img


func _put(img: Image, x: int, y: int, c: Color) -> void:
	if x < 0 or y < 0 or x >= _w or y >= _h:
		return
	if c.a >= 0.998:
		img.set_pixel(x, y, c)
		return
	var d: Color = img.get_pixel(x, y)
	var oa: float = c.a + d.a * (1.0 - c.a)
	if oa <= 0.0005:
		return
	var k: float = d.a * (1.0 - c.a)
	img.set_pixel(x, y, Color((c.r * c.a + d.r * k) / oa, (c.g * c.a + d.g * k) / oa, (c.b * c.a + d.b * k) / oa, oa))


## Opaques Rechteck (schnell, für Hintergründe in voller Größe)
func _frect(img: Image, x0: float, y0: float, x1: float, y1: float, c: Color) -> void:
	var sx: int = int(round(x0 * _s))
	var sy: int = int(round(y0 * _s))
	var sw: int = int(round(x1 * _s)) - sx
	var sh: int = int(round(y1 * _s)) - sy
	if sw > 0 and sh > 0:
		img.fill_rect(Rect2i(sx, sy, sw, sh), c)


func _rect(img: Image, x0: float, y0: float, x1: float, y1: float, c: Color) -> void:
	var ax: int = int(round(x0 * _s))
	var ay: int = int(round(y0 * _s))
	var bx: int = int(round(x1 * _s))
	var by: int = int(round(y1 * _s))
	for y in range(ay, by):
		for x in range(ax, bx):
			_put(img, x, y, c)


func _o_rect(img: Image, x0: float, y0: float, x1: float, y1: float, c: Color, lw: float = 3.0) -> void:
	_rect(img, x0 - lw, y0 - lw, x1 + lw, y1 + lw, OUT)
	_rect(img, x0, y0, x1, y1, c)


func _ell(img: Image, cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	if rx <= 0.0 or ry <= 0.0:
		return
	var x0: int = int(floor((cx - rx) * _s))
	var x1: int = int(ceil((cx + rx) * _s))
	var y0: int = int(floor((cy - ry) * _s))
	var y1: int = int(ceil((cy + ry) * _s))
	for y in range(y0, y1 + 1):
		var dy: float = ((float(y) + 0.5) / float(_s) - cy) / ry
		if absf(dy) > 1.0:
			continue
		var span: float = rx * sqrt(maxf(0.0, 1.0 - dy * dy))
		var xa: int = int(ceil((cx - span) * _s - 0.5))
		var xb: int = int(floor((cx + span) * _s - 0.5))
		for x in range(xa, xb + 1):
			_put(img, x, y, c)


func _o_ell(img: Image, cx: float, cy: float, rx: float, ry: float, c: Color, lw: float = 3.0) -> void:
	_ell(img, cx, cy, rx + lw, ry + lw, OUT)
	_ell(img, cx, cy, rx, ry, c)


func _ring(img: Image, cx: float, cy: float, rx: float, ry: float, t: float, c: Color) -> void:
	var x0: int = int(floor((cx - rx - t) * _s))
	var x1: int = int(ceil((cx + rx + t) * _s))
	var y0: int = int(floor((cy - ry - t) * _s))
	var y1: int = int(ceil((cy + ry + t) * _s))
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var fx: float = (float(x) + 0.5) / float(_s) - cx
			var fy: float = (float(y) + 0.5) / float(_s) - cy
			var d_out: float = (fx * fx) / ((rx + t) * (rx + t)) + (fy * fy) / ((ry + t) * (ry + t))
			var d_in: float = (fx * fx) / (rx * rx) + (fy * fy) / (ry * ry)
			if d_out <= 1.0 and d_in > 1.0:
				_put(img, x, y, c)


func _rrect(img: Image, x: float, y: float, w: float, h: float, r: float, c: Color) -> void:
	var x0: int = int(floor(x * _s))
	var x1: int = int(ceil((x + w) * _s))
	var y0: int = int(floor(y * _s))
	var y1: int = int(ceil((y + h) * _s))
	var rr: float = minf(r, minf(w, h) * 0.5)
	for py in range(y0, y1 + 1):
		var fy: float = (float(py) + 0.5) / float(_s)
		if fy < y or fy > y + h:
			continue
		for px in range(x0, x1 + 1):
			var fx: float = (float(px) + 0.5) / float(_s)
			if fx < x or fx > x + w:
				continue
			var dx: float = maxf(maxf(x + rr - fx, fx - (x + w - rr)), 0.0)
			var dy: float = maxf(maxf(y + rr - fy, fy - (y + h - rr)), 0.0)
			if dx * dx + dy * dy <= rr * rr:
				_put(img, px, py, c)


func _o_rrect(img: Image, x: float, y: float, w: float, h: float, r: float, c: Color, lw: float = 3.0) -> void:
	_rrect(img, x - lw, y - lw, w + 2.0 * lw, h + 2.0 * lw, r + lw, OUT)
	_rrect(img, x, y, w, h, r, c)


func _poly(img: Image, pts: PackedVector2Array, c: Color) -> void:
	var n: int = pts.size()
	if n < 3:
		return
	var sp: PackedVector2Array = PackedVector2Array()
	var miny: float = 1e9
	var maxy: float = -1e9
	for p: Vector2 in pts:
		var q: Vector2 = p * float(_s)
		sp.append(q)
		miny = minf(miny, q.y)
		maxy = maxf(maxy, q.y)
	var y0: int = int(floor(miny))
	var y1: int = int(ceil(maxy))
	for y in range(y0, y1):
		var yf: float = float(y) + 0.5
		var xs: Array[float] = []
		for i: int in range(n):
			var a: Vector2 = sp[i]
			var b: Vector2 = sp[(i + 1) % n]
			if (a.y <= yf and b.y > yf) or (b.y <= yf and a.y > yf):
				var t: float = (yf - a.y) / (b.y - a.y)
				xs.append(a.x + t * (b.x - a.x))
		xs.sort()
		var k: int = 0
		while k + 1 < xs.size():
			var xa: int = int(ceil(xs[k] - 0.5))
			var xb: int = int(floor(xs[k + 1] - 0.5))
			for x in range(xa, xb + 1):
				_put(img, x, y, c)
			k += 2


func _band(img: Image, x1: float, y1: float, x2: float, y2: float, w: float, c: Color) -> void:
	var d: Vector2 = Vector2(x2 - x1, y2 - y1)
	var len: float = d.length()
	if len < 0.001:
		_ell(img, x1, y1, w * 0.5, w * 0.5, c)
		return
	var steps: int = maxi(1, int(ceil(len / maxf(1.0, w * 0.3))))
	for i: int in range(steps + 1):
		var t: float = float(i) / float(steps)
		_ell(img, x1 + d.x * t, y1 + d.y * t, w * 0.5, w * 0.5, c)


func _streckenzug(img: Image, pts: PackedVector2Array, w: float, c: Color, geschlossen: bool = false) -> void:
	for i: int in range(pts.size() - 1):
		_band(img, pts[i].x, pts[i].y, pts[i + 1].x, pts[i + 1].y, w, c)
	if geschlossen and pts.size() > 2:
		_band(img, pts[pts.size() - 1].x, pts[pts.size() - 1].y, pts[0].x, pts[0].y, w, c)


## Band entlang eines Streckenzugs mit variabler Breite (w_start am Anfang, w_end am Ende).
## Fuer geschwungene Wege (Nordweg der Stadt) und den Fluss im Waldsee.
func _band_poly(img: Image, pts: Array[Vector2], w_start: float, w_end: float, c: Color) -> void:
	if pts.size() < 2:
		return
	var gesamt: float = 0.0
	for i: int in range(pts.size() - 1):
		gesamt += pts[i].distance_to(pts[i + 1])
	if gesamt < 0.001:
		return
	var gelaufen: float = 0.0
	for i: int in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var laenge: float = a.distance_to(b)
		if laenge < 0.001:
			continue
		var w_mitte: float = lerpf(w_start, w_end, (gelaufen + laenge * 0.5) / gesamt)
		var schritt: float = maxf(2.0, w_mitte * 0.22)
		var anzahl: int = maxi(1, int(ceil(laenge / schritt)))
		for k: int in range(anzahl + 1):
			var t: float = float(k) / float(anzahl)
			var p: Vector2 = a.lerp(b, t)
			var w: float = lerpf(w_start, w_end, (gelaufen + laenge * t) / gesamt)
			_ell(img, p.x, p.y, w * 0.5, w * 0.5, c)
		gelaufen += laenge


func _o_poly(img: Image, pts: PackedVector2Array, c: Color, lw: float = 3.0) -> void:
	_streckenzug(img, pts, lw * 2.0, OUT, true)
	_poly(img, pts, c)


func _schatten(img: Image, cx: float, cy: float, rx: float, ry: float, staerke: float = 0.22) -> void:
	var base: Color = Color(0.18, 0.14, 0.10)
	for y: int in range(int(floor((cy - ry) * _s)), int(ceil((cy + ry) * _s)) + 1):
		var dy: float = ((float(y) + 0.5) / float(_s) - cy) / ry
		if absf(dy) > 1.0:
			continue
		var span: float = rx * sqrt(maxf(0.0, 1.0 - dy * dy))
		for x: int in range(int(floor((cx - span) * _s)), int(ceil((cx + span) * _s)) + 1):
			var fx: float = ((float(x) + 0.5) / float(_s) - cx) / rx
			var d: float = sqrt(fx * fx + dy * dy)
			if d < 1.0:
				var a: float = staerke * pow(1.0 - d, 1.5)
				_put(img, x, y, Color(base.r, base.g, base.b, a))


func _grad_full(img: Image, c_top: Color, c_bot: Color) -> void:
	for sy: int in range(_h):
		var t: float = float(sy) / float(maxi(1, _h - 1))
		img.fill_rect(Rect2i(0, sy, _w, 1), c_top.lerp(c_bot, t))


func _speichern(img: Image, rel: String) -> void:
	if _s != 1:
		img.resize(_tw, _th, Image.INTERPOLATE_LANCZOS)
	if rel == "hof/zaun_segment.png":
		# Durchsichtigkeit erzwingen: Deckkraft hoechstens 0.50 (Grenze laut Topologie: 0.55)
		for y: int in range(img.get_height()):
			for x: int in range(img.get_width()):
				var c: Color = img.get_pixel(x, y)
				if c.a > 0.5:
					c.a = 0.5
					img.set_pixel(x, y, c)
	var abs_pfad: String = ProjectSettings.globalize_path("res://assets/art/" + rel)
	var err: int = img.save_png(abs_pfad)
	if err != OK:
		_fehler.append("%s: save_png Fehler %d" % [rel, err])
		return
	var pruef: Image = Image.load_from_file(abs_pfad)
	if pruef == null or pruef.is_empty():
		_fehler.append("%s: nicht lesbar" % rel)
		return
	if pruef.get_width() != _tw or pruef.get_height() != _th:
		_fehler.append("%s: Größe %dx%d statt %dx%d" % [rel, pruef.get_width(), pruef.get_height(), _tw, _th])
		return
	if rel == "hof/zaun_segment.png":
		var maxa: float = 0.0
		for y: int in range(pruef.get_height()):
			for x: int in range(pruef.get_width()):
				maxa = maxf(maxa, pruef.get_pixel(x, y).a)
		print("  zaun_segment: maximales Alpha = %.3f (Grenze 0.55)" % maxa)
		if maxa > 0.56:
			_fehler.append("hof/zaun_segment.png: Alpha %.2f > 0.55" % maxa)
	_ok += 1
	print("OK  %-30s %dx%d" % [rel, _tw, _th])


# --- Hintergründe (volle Weltgröße) -----------------------------------------

func _hintergruende() -> void:
	_bg_hof()
	_bg_stadt()
	_bg_kolosseum()
	_bg_waldsee()
	_bg_westland()
	_bg_kreuzung()
	_bg_sackgasse()
	_bg_waldlichtung()
	_bg_nordpfad()


func _wegkanten_h(img: Image, x0: float, x1: float, y0: float, y1: float, rand: float = 6.0) -> void:
	_frect(img, x0, y0, x1, y0 + rand, WEG_RAND)
	_frect(img, x0, y1 - rand, x1, y1, WEG_RAND)


func _wegkanten_v(img: Image, x0: float, x1: float, y0: float, y1: float, rand: float = 6.0) -> void:
	_frect(img, x0, y0, x0 + rand, y1, WEG_RAND)
	_frect(img, x1 - rand, y0, x1, y1, WEG_RAND)


func _bg_hof() -> void:
	var img: Image = _neu(3200, 2000, 1)
	_grad_full(img, GRAS_HELL, GRAS)
	# Außenbereich (vor dem Zaun) leicht dunkler
	_frect(img, 0, 0, 3200, 760, Color("a3c47c"))
	_frect(img, 0, 1640, 3200, 2000, Color("9cbd74"))
	_frect(img, 0, 760, 240, 1640, Color("a3c47c"))
	_frect(img, 2960, 760, 3200, 1640, Color("a3c47c"))
	# Wiesen-Variation (weiche dunklere Flecken)
	for f: Array in [[520, 980, 300, 90], [2240, 1300, 360, 110], [1520, 1560, 300, 70], [860, 1420, 320, 80], [2700, 1560, 260, 70], [1900, 900, 280, 70]]:
		_ell(img, float(f[0]), float(f[1]), float(f[2]), float(f[3]), Color(0.55, 0.68, 0.38, 0.22))
	# Straße Westen (Hof <-> Stadt): x 0..240, y 1060..1260
	_frect(img, 0, 1060, 240, 1260, WEG_DUNKEL)
	_frect(img, 0, 1060, 240, 1068, WEG_RAND)
	_frect(img, 0, 1252, 240, 1260, WEG_RAND)
	_wegkanten_v(img, 190, 240, 1060, 1260, 6.0)
	# Zaunlinie (Rechteck x 240..2960, y 760..1640)
	_frect(img, 240, 760, 2960, 768, Color("b29b6e"))
	_frect(img, 240, 1632, 2960, 1640, Color("b29b6e"))
	_frect(img, 240, 760, 248, 1640, Color("b29b6e"))
	_frect(img, 2952, 760, 2960, 1640, Color("b29b6e"))
	# Weg Osten (zur Kreuzung): x 2700..3200, y 1000..1160
	_frect(img, 2700, 1000, 3200, 1160, WEG)
	_frect(img, 2700, 1000, 3200, 1006, WEG_RAND)
	_frect(img, 2700, 1154, 3200, 1160, WEG_RAND)
	_frect(img, 2700, 1000, 2706, 1160, WEG_RAND)
	# Weg Süden (Platzhalterweg): x 1520..1680, y 1560..2000
	_frect(img, 1520, 1560, 1680, 2000, WEG)
	_frect(img, 1520, 1560, 1526, 2000, WEG_RAND)
	_frect(img, 1674, 1560, 1680, 2000, WEG_RAND)
	# Teich-Andeutung
	_ell(img, 2400, 1500, 178, 62, Color("d9c9a0"))
	_ell(img, 2400, 1500, 160, 52, WASSER)
	_ell(img, 2380, 1492, 110, 30, WASSER_HELL)
	_ell(img, 2430, 1512, 60, 16, WASSER_DUNKEL)
	# Blumenpunkte
	for b: Array in [[420, 860], [1040, 900], [1760, 980], [2080, 1160], [1300, 1180], [700, 1480], [2880, 1360], [2840, 980], [340, 1700], [1240, 1760], [2600, 1760], [1700, 860], [960, 1680], [2560, 880]]:
		_ell(img, float(b[0]), float(b[1]), 5, 5, ROSA if int(b[0] + b[1]) % 2 == 0 else WEISS)
		_ell(img, float(b[0]) + 9, float(b[1]) + 6, 4, 4, GELB)
	_speichern(img, "hintergrund/hof.png")


func _bg_stadt() -> void:
	var img: Image = _neu(3200, 1800, 1)
	_grad_full(img, GRAS_HELL, GRAS)
	# Wiesen-Variation
	for f: Array in [[420, 980, 320, 90], [2760, 980, 300, 90], [700, 1560, 360, 100], [2500, 1620, 320, 90], [980, 420, 300, 80], [2280, 420, 320, 80]]:
		_ell(img, float(f[0]), float(f[1]), float(f[2]), float(f[3]), Color(0.55, 0.68, 0.38, 0.22))
	# Dezente Hügel am oberen Rand
	_ell(img, 520, 120, 560, 140, Color("aacb8a"))
	_ell(img, 1640, 90, 620, 150, Color("b3d295"))
	_ell(img, 2760, 140, 520, 130, Color("a6c786"))
	_ell(img, 1100, 180, 420, 90, Color("bfd9a2"))
	_ell(img, 2260, 200, 460, 90, Color("bad4a0"))
	# Dezente Häuserzeile am Horizont (blass, hinter dem Nordweg)
	for h: Array in [[120, 196, 150, 66], [300, 204, 120, 58], [640, 198, 170, 70], [860, 208, 120, 56], [1900, 196, 160, 66], [2100, 206, 130, 58], [2330, 198, 180, 70], [2560, 208, 140, 60], [2800, 200, 170, 66], [3010, 206, 120, 58]]:
		var hx: float = float(h[0])
		var hy: float = float(h[1])
		var hw: float = float(h[2])
		var hh: float = float(h[3])
		_frect(img, hx, hy, hx + hw, hy + hh, Color("d9d2b8"))
		_poly(img, PackedVector2Array([Vector2(hx - 8, hy), Vector2(hx + hw * 0.5, hy - hh * 0.55), Vector2(hx + hw + 8, hy)]), Color("c4a58e"))
		_frect(img, hx + hw * 0.2, hy + hh * 0.35, hx + hw * 0.34, hy + hh * 0.7, Color("b9c2b0"))
		_frect(img, hx + hw * 0.56, hy + hh * 0.35, hx + hw * 0.7, hy + hh * 0.7, Color("b9c2b0"))
	# Großer Platz (Pflaster-Ellipse) um das Rathaus: Mitte [1600, 1080], ca. 2000 x 1120
	_ell(img, 1600, 1080, 1000, 560, Color("d9d6b4"))
	_ell(img, 1600, 1080, 980, 544, Color("e9e2c2"))
	_ell(img, 1600, 1050, 760, 400, Color("e2daba"))
	# Pflasterfugen (angedeutet)
	for gy: int in range(760, 1420, 60):
		var dy: float = (float(gy) - 1080.0) / 520.0
		if absf(dy) >= 1.0:
			continue
		var span: float = 940.0 * sqrt(1.0 - dy * dy)
		_frect(img, 1600.0 - span, float(gy), 1600.0 + span, float(gy) + 3.0, Color(0.72, 0.68, 0.54, 0.22))
	# Nordweg zum Kolosseum: geschwungene S-Kurve, 160 -> 145 px
	var nord: Array[Vector2] = [Vector2(1540, 700), Vector2(1530, 600), Vector2(1420, 500), Vector2(1410, 400), Vector2(1480, 300), Vector2(1490, 200), Vector2(1460, 120)]
	_band_poly(img, nord, 176.0, 161.0, WEG_RAND)
	_band_poly(img, nord, 160.0, 145.0, WEG)
	_band_poly(img, nord, 86.0, 74.0, Color(0.92, 0.86, 0.72, 0.35))
	for t: Array in [[1532, 640, 22, 12], [1478, 545, 20, 11], [1414, 448, 20, 11], [1448, 350, 19, 10], [1486, 252, 19, 10], [1478, 172, 18, 10]]:
		_ell(img, float(t[0]), float(t[1]), float(t[2]), float(t[3]), WEG_DUNKEL)
	# Westweg (offen -> Westland): x 0..700, y 880..1040, 160 px (gleiche Höhe wie Westland-Ostweg)
	_frect(img, 0, 880, 700, 1040, WEG)
	_frect(img, 0, 880, 700, 886, WEG_RAND)
	_frect(img, 0, 1034, 700, 1040, WEG_RAND)
	# Oststraße (Hof, F150): x 2550..3200, y 1360..1560, 200 px
	_frect(img, 2550, 1360, 3200, 1560, WEG_DUNKEL)
	_frect(img, 2550, 1360, 3200, 1368, WEG_RAND)
	_frect(img, 2550, 1552, 3200, 1560, WEG_RAND)
	_frect(img, 2550, 1368, 2558, 1552, WEG_RAND)
	_frect(img, 2600, 1456, 3200, 1464, Color("c9b58c"))
	# Südwestweg (-> Waldsee): geschwungen, 160 -> 180 px
	var sued: Array[Vector2] = [Vector2(1220, 1280), Vector2(1140, 1460), Vector2(1000, 1620), Vector2(860, 1800)]
	_band_poly(img, sued, 174.0, 196.0, WEG_RAND)
	_band_poly(img, sued, 160.0, 180.0, WEG)
	for t: Array in [[1192, 1360, 22, 12], [1102, 1512, 24, 13], [972, 1672, 26, 14], [892, 1770, 27, 14]]:
		_ell(img, float(t[0]), float(t[1]), float(t[2]), float(t[3]), WEG_DUNKEL)
	# Blumenkübel
	for b: Array in [[1180, 950], [2020, 950], [1150, 1310], [2070, 1310], [300, 800], [2900, 1240], [520, 1300], [2700, 700]]:
		_ell(img, float(b[0]), float(b[1]), 24, 15, Color("b98f5a"))
		_ell(img, float(b[0]) - 6, float(b[1]) - 6, 16, 11, ROSA)
		_ell(img, float(b[0]) + 14, float(b[1]) - 3, 15, 10, GELB)
		_ell(img, float(b[0]) + 2, float(b[1]) - 13, 12, 9, WEISS)
	# Blumenpunkte auf der Wiese
	for b: Array in [[240, 520], [600, 620], [2140, 560], [2960, 520], [360, 1560], [1620, 1700], [2620, 1720], [120, 1180], [3080, 1180], [1360, 380], [1840, 420]]:
		_ell(img, float(b[0]), float(b[1]), 5, 5, ROSA if (int(b[0]) + int(b[1])) % 2 == 0 else WEISS)
		_ell(img, float(b[0]) + 9, float(b[1]) + 6, 4, 4, GELB)
	_speichern(img, "hintergrund/stadt.png")


func _bg_kolosseum() -> void:
	var img: Image = _neu(1600, 1000, 1)
	_grad_full(img, Color("ecd9b0"), Color("e2cc9e"))
	# Sandbahnen
	_ell(img, 800, 620, 760, 330, Color("e8d5aa"))
	# Weg vom Südtor: x 720..880, y 800..1000
	_frect(img, 720, 800, 880, 1000, WEG_DUNKEL)
	_frect(img, 720, 850, 726, 1000, WEG_RAND)
	_frect(img, 874, 850, 880, 1000, WEG_RAND)
	# Ränder: niedrige Steinmauer-Andeutung
	_frect(img, 0, 0, 1600, 40, Color("cfb98c"))
	_frect(img, 0, 960, 1600, 1000, Color("cfb98c"))
	_frect(img, 0, 0, 40, 1000, Color("cfb98c"))
	_frect(img, 1560, 0, 1600, 1000, Color("cfb98c"))
	# Fahnenmasten
	for x: float in [300.0, 1300.0]:
		_frect(img, x - 6, 120, x + 6, 640, HOLZ_TIEF)
		_poly(img, PackedVector2Array([Vector2(x + 6, 130), Vector2(x + 86, 156), Vector2(x + 6, 190)]), DACH)
	# Publikums-Punkte
	for d: Array in [[420, 520], [520, 600], [1120, 560], [1200, 500], [360, 760], [1240, 760]]:
		_ell(img, float(d[0]), float(d[1]), 16, 10, Color(0.35, 0.28, 0.22, 0.25))
	_speichern(img, "hintergrund/kolosseum.png")


func _bg_waldsee() -> void:
	var img: Image = _neu(2400, 1400, 1)
	_grad_full(img, Color("96b877"), Color("86a968"))
	# Waldrand (dunkler)
	_frect(img, 0, 0, 2400, 70, Color("7c9c60"))
	_frect(img, 0, 1330, 2400, 1400, Color("7c9c60"))
	_frect(img, 0, 0, 70, 1400, Color("7c9c60"))
	_frect(img, 2330, 0, 2400, 1400, Color("7c9c60"))
	# Baumkronen-Schatten am Rand (Andeutung dichter Wald)
	for b: Array in [[240, 250, 230, 95], [620, 170, 190, 75], [980, 150, 170, 60], [1860, 150, 200, 80], [2180, 300, 190, 85], [180, 760, 170, 85], [150, 1160, 190, 95], [2260, 700, 160, 75], [1180, 1320, 250, 70], [520, 1300, 190, 65], [1640, 1330, 220, 65]]:
		_ell(img, float(b[0]), float(b[1]), float(b[2]), float(b[3]), Color(0.24, 0.38, 0.24, 0.28))
	# Großer See: Zentrum [1020, 860], rx 590, ry 310, mit Sandufer
	_ell(img, 1020, 860, 610, 328, Color("d9c9a0"))
	_ell(img, 1020, 860, 588, 306, WASSER)
	_ell(img, 960, 815, 440, 205, WASSER_HELL)
	_ell(img, 1220, 965, 250, 100, WASSER_DUNKEL)
	for s: Array in [[880, 780, 64, 18], [1100, 830, 86, 22], [980, 930, 54, 14], [1260, 900, 44, 12]]:
		_ell(img, float(s[0]), float(s[1]), float(s[2]), float(s[3]), Color(1.0, 1.0, 1.0, 0.35))
	# Fluss nach Südwesten: 180 an der Seemündung -> 340 am Bildrand
	var fluss: Array[Vector2] = [Vector2(560, 1080), Vector2(380, 1200), Vector2(160, 1340), Vector2(-60, 1440)]
	_band_poly(img, fluss, 198.0, 358.0, Color("d9c9a0"))
	_band_poly(img, fluss, 180.0, 340.0, WASSER)
	var fluss_licht: Array[Vector2] = [Vector2(540, 1060), Vector2(360, 1180), Vector2(138, 1322), Vector2(-80, 1420)]
	_band_poly(img, fluss_licht, 80.0, 150.0, WASSER_HELL)
	for w: Array in [[420, 1220, 40, 10], [250, 1320, 46, 12], [110, 1390, 50, 12]]:
		_ell(img, float(w[0]), float(w[1]), float(w[2]), float(w[3]), Color("d7f0f4"))
	# Teich (separat): Zentrum [1970, 940], rx 190, ry 105
	_ell(img, 1970, 940, 206, 121, Color("d9c9a0"))
	_ell(img, 1970, 940, 190, 105, WASSER)
	_ell(img, 1940, 920, 118, 56, WASSER_HELL)
	_ell(img, 2030, 968, 78, 34, WASSER_DUNKEL)
	for w: Array in [[1905, 915, 34, 10], [1975, 955, 26, 8]]:
		_ell(img, float(w[0]), float(w[1]), float(w[2]), float(w[3]), Color(1.0, 1.0, 1.0, 0.4))
	# Weg vom Nordosten: [2160,40] -> [1470,640], 160 px, geschwungen
	var weg: Array[Vector2] = [Vector2(2160, 40), Vector2(1940, 180), Vector2(1780, 340), Vector2(1650, 500), Vector2(1470, 640)]
	_band_poly(img, weg, 174.0, 174.0, WEG_RAND)
	_band_poly(img, weg, 160.0, 160.0, WEG)
	for t: Array in [[2040, 112, 22, 12], [1868, 262, 22, 12], [1720, 420, 22, 12], [1572, 574, 22, 12]]:
		_ell(img, float(t[0]), float(t[1]), float(t[2]), float(t[3]), WEG_DUNKEL)
	# Schilf am See- und Teichufer
	for r: Array in [[430, 890], [470, 1010], [1600, 850], [1560, 960], [900, 1180], [1820, 960], [2130, 990], [1960, 1050]]:
		_ell(img, float(r[0]), float(r[1]), 16, 46, Color("7f9a4f"))
		_ell(img, float(r[0]) + 14, float(r[1]) + 10, 12, 34, Color("6d8a44"))
	# Blumenpunkte
	for b: Array in [[300, 420], [760, 520], [1300, 340], [1640, 260], [2180, 600], [2280, 1080], [1840, 1200], [1160, 1240], [300, 640]]:
		_ell(img, float(b[0]), float(b[1]), 5, 5, ROSA if (int(b[0]) + int(b[1])) % 2 == 0 else WEISS)
		_ell(img, float(b[0]) + 9, float(b[1]) + 6, 4, 4, GELB)
	_speichern(img, "hintergrund/waldsee.png")


func _bg_westland() -> void:
	var img: Image = _neu(1920, 1080, 1)
	_grad_full(img, GRAS_HELL, GRAS)
	# Sanfte Hügel am Horizont (oberes Drittel)
	_ell(img, 380, 150, 560, 150, Color("a6c786"))
	_ell(img, 1180, 110, 640, 160, Color("b3d295"))
	_ell(img, 1760, 170, 500, 130, Color("a2c282"))
	_ell(img, 760, 210, 430, 95, Color("bfd9a2"))
	_ell(img, 1560, 230, 460, 90, Color("bad4a0"))
	# Wiesen-Variation
	for f: Array in [[380, 700, 320, 90], [1500, 760, 340, 95], [900, 520, 280, 70], [1700, 460, 240, 65], [600, 980, 280, 70]]:
		_ell(img, float(f[0]), float(f[1]), float(f[2]), float(f[3]), Color(0.55, 0.68, 0.38, 0.22))
	# Weg von Osten: y 880..1040 (Mitte 960), von x 1920 bis x 1080, runde Endung bei [1072, 960]
	_ell(img, 1072, 960, 88, 88, WEG_RAND)
	_ell(img, 1072, 960, 80, 80, WEG)
	_frect(img, 1072, 880, 1920, 1040, WEG)
	_frect(img, 1072, 880, 1920, 886, WEG_RAND)
	_frect(img, 1072, 1034, 1920, 1040, WEG_RAND)
	for t: Array in [[1140, 960, 24, 13], [1320, 952, 22, 12], [1520, 966, 22, 12], [1710, 956, 22, 12]]:
		_ell(img, float(t[0]), float(t[1]), float(t[2]), float(t[3]), WEG_DUNKEL)
	# Blumenpunkte
	for b: Array in [[300, 520], [620, 420], [980, 360], [1340, 430], [1680, 620], [1820, 380], [520, 840], [1280, 860], [1640, 920], [240, 980], [860, 620], [1500, 300]]:
		_ell(img, float(b[0]), float(b[1]), 5, 5, ROSA if (int(b[0]) + int(b[1])) % 2 == 0 else WEISS)
		_ell(img, float(b[0]) + 9, float(b[1]) + 6, 4, 4, GELB)
	_speichern(img, "hintergrund/westland.png")


func _bg_kreuzung() -> void:
	# Runde 4: Wald-Kreuzung mit kleinem Fluss (x 1100..1280, 180 px) und begehbarer Brücke (Deck x 1060..1320, y 500..700)
	var img: Image = _neu(1920, 1080, 1)
	_grad_full(img, Color("96b877"), Color("84a666"))
	# Waldrand-Andeutung an den Rändern
	_frect(img, 0, 0, 1920, 36, Color("7c9c60"))
	_frect(img, 0, 1044, 1920, 1080, Color("7c9c60"))
	_frect(img, 0, 0, 36, 1080, Color("7c9c60"))
	_frect(img, 1884, 0, 1920, 1080, Color("7c9c60"))
	# Baumkronen-Schatten (dichter Wald rundum)
	for b: Array in [[200, 210, 230, 90], [640, 140, 190, 70], [1420, 130, 200, 75], [1760, 230, 200, 85], [220, 880, 210, 85], [600, 950, 190, 70], [1420, 940, 200, 75], [1760, 860, 190, 80], [1010, 300, 130, 55], [1020, 860, 140, 55]]:
		_ell(img, float(b[0]), float(b[1]), float(b[2]), float(b[3]), Color(0.24, 0.38, 0.24, 0.28))
	# Kleiner Fluss vertikal x 1100..1280 über die ganze Höhe, mit Sandufer
	_frect(img, 1088, 0, 1292, 1080, Color("d9c9a0"))
	_frect(img, 1100, 0, 1280, 1080, WASSER)
	_frect(img, 1128, 0, 1186, 1080, WASSER_HELL)
	_frect(img, 1216, 0, 1256, 1080, WASSER_DUNKEL)
	# Wege: West y 500..700 x 0..1100 · Ost y 500..700 x 1280..1920 · Nord x 820..980 y 0..500 · Süd x 820..980 y 700..1080
	_frect(img, 0, 500, 1100, 700, WEG)
	_frect(img, 1280, 500, 1920, 700, WEG)
	_frect(img, 820, 0, 980, 500, WEG)
	_frect(img, 820, 700, 980, 1080, WEG)
	# Wegränder (unter der Brücke nicht sichtbar)
	_frect(img, 0, 500, 1060, 507, WEG_RAND)
	_frect(img, 0, 693, 1060, 700, WEG_RAND)
	_frect(img, 1320, 500, 1920, 507, WEG_RAND)
	_frect(img, 1320, 693, 1920, 700, WEG_RAND)
	_frect(img, 820, 0, 827, 500, WEG_RAND)
	_frect(img, 973, 0, 980, 500, WEG_RAND)
	_frect(img, 820, 700, 827, 1080, WEG_RAND)
	_frect(img, 973, 700, 980, 1080, WEG_RAND)
	# Dezente Trittsteine auf den Wegen
	for t: Array in [[220, 600, 26, 12], [560, 592, 24, 11], [900, 604, 22, 10], [1460, 598, 26, 12], [1760, 606, 24, 11], [900, 200, 20, 11], [898, 880, 22, 11]]:
		_ell(img, float(t[0]), float(t[1]), float(t[2]), float(t[3]), WEG_DUNKEL)
	# Brückendeck-Andeutung x 1060..1320, y 500..700 (darauf liegt deko/bruecke.png mit Fußpunkt [1190, 700])
	_frect(img, 1060, 500, 1320, 700, HOLZ_DUNKEL)
	_frect(img, 1066, 514, 1314, 686, HOLZ)
	for x: int in range(1080, 1310, 18):
		_frect(img, float(x), 514, float(x) + 3, 686, HOLZ_TIEF)
	# Wellen im Fluss (ober- und unterhalb der Brücke)
	for w: Array in [[1160, 120, 42, 10], [1230, 240, 30, 8], [1150, 380, 38, 9], [1210, 820, 40, 10], [1160, 940, 34, 8], [1230, 1020, 30, 8]]:
		_ell(img, float(w[0]), float(w[1]), float(w[2]), float(w[3]), WASSER_HELL)
	# Schilf am Ufer
	for r: Array in [[1092, 420], [1288, 180], [1092, 760], [1288, 880], [1092, 240]]:
		_ell(img, float(r[0]), float(r[1]), 10, 30, Color("7f9a4f"))
		_ell(img, float(r[0]) + 8, float(r[1]) + 8, 8, 22, Color("6d8a44"))
	# Blumenpunkte
	for b: Array in [[320, 420], [640, 780], [260, 780], [1440, 400], [1720, 760], [1460, 860], [560, 320], [1360, 300], [700, 420], [1640, 420]]:
		_ell(img, float(b[0]), float(b[1]), 5, 5, ROSA if (int(b[0]) + int(b[1])) % 2 == 0 else WEISS)
		_ell(img, float(b[0]) + 9, float(b[1]) + 6, 4, 4, GELB)
	_speichern(img, "hintergrund/kreuzung.png")


func _bg_sackgasse() -> void:
	# Runde 4: Ressourcenlager – Weg von Nordosten nach Südwesten, erreicht die Nordkante (y=0) bei x 1745..1905
	var img: Image = _neu(1920, 1080, 1)
	_grad_full(img, Color("9dbc78"), Color("8aa968"))
	# Waldboden-Flecken
	for f: Array in [[420, 260, 320, 110], [1620, 760, 300, 100], [700, 760, 300, 90], [1500, 140, 260, 80], [300, 960, 280, 90]]:
		_ell(img, float(f[0]), float(f[1]), float(f[2]), float(f[3]), Color(0.42, 0.54, 0.30, 0.25))
	# Baumkronen-Schatten
	for b: Array in [[150, 220, 230, 90], [760, 180, 200, 75], [1280, 120, 210, 75], [1760, 300, 180, 75], [1260, 700, 220, 85], [1600, 600, 190, 80], [200, 760, 200, 85], [960, 960, 240, 80]]:
		_ell(img, float(b[0]), float(b[1]), float(b[2]), float(b[3]), Color(0.24, 0.38, 0.24, 0.28))
	# Diagonalweg NO -> SW, 160 px: Nordkante x 1745..1905 -> [1460, 280] -> [1120, 540] -> [800, 800] -> [440, 1040]
	var punkte: Array[Vector2] = [Vector2(1825, -30), Vector2(1825, 20), Vector2(1700, 150), Vector2(1520, 270), Vector2(1300, 420), Vector2(1120, 540), Vector2(800, 800), Vector2(440, 1040), Vector2(220, 1180)]
	_band_poly(img, punkte, 172.0, 172.0, WEG_RAND)
	_band_poly(img, punkte, 160.0, 160.0, WEG)
	# Trittsteine entlang des Wegs
	for t: Array in [[1760, 90, 30, 18], [1610, 200, 30, 18], [1460, 290, 32, 18], [1240, 450, 30, 18], [1020, 595, 32, 18], [880, 720, 32, 18], [700, 865, 32, 18], [540, 970, 30, 18]]:
		_ell(img, float(t[0]), float(t[1]), float(t[2]), float(t[3]), WEG_DUNKEL)
	# Baumstümpfe als Wegweiser (neben dem Weg)
	for s: Array in [[1600, 100], [1240, 330], [960, 500], [600, 800]]:
		_ell(img, float(s[0]), float(s[1]), 34, 20, Color("e6c39a"))
		_ell(img, float(s[0]), float(s[1]), 26, 14, HOLZ_DUNKEL)
		_ell(img, float(s[0]), float(s[1]), 12, 6, Color("e6c39a"))
	_speichern(img, "hintergrund/sackgasse.png")


func _bg_waldlichtung() -> void:
	# Runde 4: permanente Dämmerung – Abendhimmel-Band y 0..260 (Sonne links am Horizont, Mond dominant, Sterne)
	var img: Image = _neu(1600, 1000, 1)
	_grad_full(img, Color("6f8a86"), Color("5f7a7e"))
	# --- Wiese & Boden (gedämpftes Blau-Grün) ---
	_ell(img, 800, 580, 760, 380, Color("7f9a8c"))
	_ell(img, 800, 560, 540, 270, Color("8ea898"))
	_frect(img, 0, 262, 44, 1000, Color("4e666e"))
	_frect(img, 1556, 262, 1600, 1000, Color("4e666e"))
	_frect(img, 0, 956, 1600, 1000, Color("4e666e"))
	# Baum-Schatten andeuten
	for b: Array in [[250, 380, 140, 70], [1350, 380, 150, 75], [1300, 830, 140, 70], [340, 850, 130, 65], [760, 400, 120, 45], [1200, 540, 100, 40]]:
		_ell(img, float(b[0]), float(b[1]), float(b[2]), float(b[3]), Color(0.18, 0.26, 0.32, 0.32))
	# Weg vom Westen: x 0..260, y 740..900
	_frect(img, 0, 740, 260, 900, Color("b7a98a"))
	_frect(img, 0, 740, 260, 746, Color("8f8468"))
	_frect(img, 0, 894, 260, 900, Color("8f8468"))
	_frect(img, 250, 740, 260, 900, Color("8f8468"))
	# Warme Lichtpunkte am Boden (Feuerstelle [800, 560], Laternen bei den Schildern)
	for l: Array in [[800, 610, 160], [560, 660, 80], [1040, 660, 80]]:
		_ell(img, float(l[0]), float(l[1]), float(l[2]), float(l[2]) * 0.5, Color(1.0, 0.72, 0.34, 0.15))
		_ell(img, float(l[0]), float(l[1]), float(l[2]) * 0.5, float(l[2]) * 0.26, Color(1.0, 0.8, 0.4, 0.22))
	# Glühwürmchen
	for g: Array in [[300, 640], [520, 780], [1020, 440], [1240, 640], [1420, 480], [700, 340], [1080, 840], [260, 420], [1380, 900], [620, 880]]:
		_ell(img, float(g[0]), float(g[1]), 5, 5, Color("ffe38a"))
	# --- Abendhimmel-Band y 0..260 (Ausnahme zur Top-Down-Fläche) ---
	var sonne_pos: Vector2 = Vector2(300, 246)
	for y: int in range(260):
		var ty: float = float(y) / 259.0
		var basis: Color
		if ty < 0.55:
			basis = DUSK_INDIGO.lerp(DUSK_VIOLETT, ty / 0.55)
		else:
			basis = DUSK_VIOLETT.lerp(DUSK_ABENDROT, (ty - 0.55) / 0.45)
		for x: int in range(1600):
			var dx: float = float(x) - sonne_pos.x
			var dy: float = (float(y) - sonne_pos.y) * 1.6
			var gl: float = clampf(1.0 - sqrt(dx * dx + dy * dy) / 560.0, 0.0, 1.0)
			img.set_pixel(x, y, basis.lerp(DUSK_GLUT, gl * gl * 0.78))
	# Sterne (deterministisch, viele kleine + einige größere)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 20261226
	for i: int in range(210):
		var sx: float = rng.randf_range(6.0, 1594.0)
		var sy: float = rng.randf_range(6.0, 200.0)
		if Vector2(sx, sy).distance_to(Vector2(1120, 100)) < 86.0 or Vector2(sx, sy).distance_to(sonne_pos) < 120.0:
			continue
		var sr: float = rng.randf_range(0.9, 1.7)
		var sa: float = clampf(1.05 - sy / 240.0, 0.4, 1.0)
		_ell(img, sx, sy, sr, sr, Color(STERN.r, STERN.g, STERN.b, sa))
	for s: Array in [[120, 40, 2.6], [470, 68, 2.4], [690, 30, 2.8], [860, 118, 2.2], [1420, 46, 2.6], [1530, 140, 2.3], [940, 42, 2.4], [610, 132, 2.2], [1340, 168, 2.0], [240, 108, 2.2]]:
		_ell(img, float(s[0]), float(s[1]), float(s[2]) * 2.6, float(s[2]) * 2.6, Color(1.0, 0.95, 0.8, 0.16))
		_ell(img, float(s[0]), float(s[1]), float(s[2]), float(s[2]), STERN)
	# Mond dominant [1120, 100], r ≈ 62, mit Glühen
	_ell(img, 1120, 100, 150, 150, Color(0.82, 0.87, 1.0, 0.08))
	_ell(img, 1120, 100, 104, 104, Color(0.86, 0.9, 1.0, 0.12))
	_ell(img, 1120, 100, 74, 74, Color(0.95, 0.95, 0.9, 0.22))
	_ell(img, 1120, 100, 62, 62, MOND)
	_ell(img, 1100, 82, 44, 44, MOND_LICHT)
	for kr: Array in [[1096, 92, 13, 11], [1142, 118, 17, 14], [1122, 60, 8, 7], [1078, 124, 9, 8], [1158, 74, 9, 8]]:
		_ell(img, float(kr[0]), float(kr[1]), float(kr[2]), float(kr[3]), Color(MOND_SCHATTEN.r, MOND_SCHATTEN.g, MOND_SCHATTEN.b, 0.55))
	# Sonne halb am Horizont links [300, 250], r ≈ 40, mit warmem Glühen
	_ell(img, 300, 246, 130, 84, Color(1.0, 0.72, 0.34, 0.18))
	_ell(img, 300, 246, 80, 64, Color(1.0, 0.76, 0.38, 0.3))
	_ell(img, 300, 246, 46, 46, Color(1.0, 0.7, 0.3, 0.6))
	_ell(img, 300, 246, 40, 40, DUSK_SONNE)
	_ell(img, 292, 238, 24, 24, Color("ffe6a8"))
	# Dunkle Hügel-/Waldsilhouette am Horizont (verdeckt die untere Sonnenhälfte)
	for h: Array in [[180, 272, 320, 62], [700, 272, 420, 42], [1240, 272, 360, 56], [1580, 272, 240, 66]]:
		_ell(img, float(h[0]), float(h[1]), float(h[2]), float(h[3]), SILHOUETTE_FERN)
	_frect(img, 0, 250, 1600, 274, Color("1c2a36"))
	# Baumwipfel-Silhouette (Tannen entlang des Horizonts)
	var xk: float = 0.0
	var idx: int = 0
	while xk < 1610.0:
		var breite: float = 26.0 + float((idx * 37) % 20)
		var hoehe: float = 28.0 + float((idx * 53) % 36)
		if idx % 11 == 3:
			hoehe = 18.0
		_poly(img, PackedVector2Array([Vector2(xk + breite * 0.5, 262.0 - hoehe), Vector2(xk + breite, 268.0), Vector2(xk, 268.0)]), SILHOUETTE)
		xk += breite * 0.62
		idx += 1
	_speichern(img, "hintergrund/waldlichtung.png")


func _bg_nordpfad() -> void:
	# Runde 4: Waldweg von Süden (Kreuzung) nach Nordwesten zur kleinen Lichtung [560, 380]
	var img: Image = _neu(1920, 1080, 1)
	_grad_full(img, Color("96b877"), Color("84a666"))
	_frect(img, 0, 0, 1920, 40, Color("7c9c60"))
	_frect(img, 0, 1040, 1920, 1080, Color("7c9c60"))
	_frect(img, 0, 0, 40, 1080, Color("7c9c60"))
	_frect(img, 1880, 0, 1920, 1080, Color("7c9c60"))
	for b: Array in [[260, 250, 250, 95], [700, 200, 200, 70], [1240, 240, 230, 80], [1700, 260, 230, 90], [180, 820, 190, 85], [460, 980, 220, 75], [1380, 900, 230, 85], [1740, 740, 200, 80], [1100, 660, 210, 75], [360, 520, 190, 70], [1240, 760, 180, 70]]:
		_ell(img, float(b[0]), float(b[1]), float(b[2]), float(b[3]), Color(0.24, 0.38, 0.24, 0.28))
	# Weg 160 px: Süden x 820..980, y 1080..620, dann Bogen [880,520] -> [760,420] -> [620,360] zur Lichtung
	var bogen: Array[Vector2] = [Vector2(900, 690), Vector2(896, 610), Vector2(878, 520), Vector2(800, 440), Vector2(700, 382), Vector2(612, 362)]
	_frect(img, 814, 650, 986, 1080, WEG_RAND)
	_band_poly(img, bogen, 172.0, 172.0, WEG_RAND)
	_ell(img, 560, 380, 162, 110, WEG_RAND)
	_frect(img, 820, 650, 980, 1080, WEG)
	_band_poly(img, bogen, 160.0, 160.0, WEG)
	_ell(img, 560, 380, 150, 99, WEG)
	# Trittsteine
	for t: Array in [[900, 960, 26, 13], [898, 800, 24, 12], [886, 620, 22, 11], [838, 486, 22, 11], [738, 416, 20, 10], [616, 384, 20, 10]]:
		_ell(img, float(t[0]), float(t[1]), float(t[2]), float(t[3]), WEG_DUNKEL)
	# Baumstümpfe und Steine am Wegesrand
	for s: Array in [[1040, 560], [720, 700], [1120, 220]]:
		_ell(img, float(s[0]), float(s[1]), 34, 20, Color("e6c39a"))
		_ell(img, float(s[0]), float(s[1]), 26, 14, HOLZ_DUNKEL)
		_ell(img, float(s[0]), float(s[1]), 12, 6, Color("e6c39a"))
	for st: Array in [[1160, 520, 24, 14], [600, 620, 20, 12], [1340, 640, 26, 15], [280, 720, 22, 13]]:
		_ell(img, float(st[0]), float(st[1]), float(st[2]), float(st[3]), STEIN_DUNKEL)
		_ell(img, float(st[0]) - 4, float(st[1]) - 4, float(st[2]) * 0.45, float(st[3]) * 0.45, STEIN_HELL)
	# Blumenpunkte
	for b: Array in [[300, 420], [560, 260], [840, 200], [1180, 340], [1500, 420], [1640, 900], [1080, 920], [520, 720], [340, 940], [1720, 520]]:
		_ell(img, float(b[0]), float(b[1]), 5, 5, ROSA if (int(b[0]) + int(b[1])) % 2 == 0 else WEISS)
		_ell(img, float(b[0]) + 9, float(b[1]) + 6, 4, 4, GELB)
	_speichern(img, "hintergrund/nordpfad.png")


# --- Gebäude ----------------------------------------------------------------

func _fenster(img: Image, x: float, y: float, w: float, h: float, blumen: bool = true) -> void:
	_o_rect(img, x, y, x + w, y + h, CREME, 3.0)
	_rect(img, x + w * 0.5 - 2, y, x + w * 0.5 + 2, y + h, HOLZ_TIEF)
	_rect(img, x, y + h * 0.5 - 2, x + w, y + h * 0.5 + 2, HOLZ_TIEF)
	_rect(img, x + 4, y + 4, x + w * 0.42, y + h * 0.34, Color(1, 1, 1, 0.55))
	if blumen:
		_o_rect(img, x - 4, y + h + 4, x + w + 4, y + h + 16, HOLZ_DUNKEL, 2.5)
		var i: int = 0
		while i * 16 + 8 < w:
			_ell(img, x + 8 + float(i) * 16, y + h + 4, 6, 6, ROSA if i % 2 == 0 else GELB)
			i += 1


func _tuer(img: Image, x: float, y: float, w: float, h: float, kreuz: bool = true) -> void:
	_o_rect(img, x, y, x + w, y + h, HOLZ_TIEF, 3.5)
	_rect(img, x + 6, y + 6, x + w - 6, y + h - 6, Color("7a4a2a"))
	if kreuz:
		_band(img, x + 8, y + 10, x + w - 8, y + h - 10, 6, HOLZ)
		_band(img, x + w - 8, y + 10, x + 8, y + h - 10, 6, HOLZ)
	_rect(img, x + w - 16, y + h * 0.52, x + w - 9, y + h * 0.52 + 9, GELB)


func _dachschindeln(img: Image, x0: float, y0: float, x1: float, y1: float, reihen: int) -> void:
	for i: int in range(1, reihen):
		var y: float = y0 + (y1 - y0) * float(i) / float(reihen)
		_rect(img, x0 + 6, y, x1 - 6, y + 3, DACH_DUNKEL)
		var versatz: float = 0.0 if i % 2 == 0 else 18.0
		var x: float = x0 + 20 + versatz
		while x < x1 - 20:
			_rect(img, x, y - (y1 - y0) / float(reihen) + 3, x + 3, y, DACH_DUNKEL)
			x += 36.0


func _gebaeude() -> void:
	# Farmhaus 360x280
	var img: Image = _neu(360, 280, 2)
	_schatten(img, 184, 268, 156, 13)
	# Firstbalken + Kamin (hinter dem Dach)
	_o_rect(img, 236, 4, 276, 46, Color("b5754a"), 3.0)
	_rect(img, 232, 4, 280, 14, HOLZ_TIEF)
	# Dach (Traperz mit First oben)
	var dach: PackedVector2Array = PackedVector2Array([Vector2(66, 28), Vector2(294, 28), Vector2(342, 150), Vector2(18, 150)])
	_o_poly(img, dach, DACH, 4.0)
	# Licht oben links, Schatten unten rechts
	_poly(img, PackedVector2Array([Vector2(70, 34), Vector2(160, 34), Vector2(118, 146), Vector2(26, 146)]), Color(1.0, 0.86, 0.75, 0.22))
	_poly(img, PackedVector2Array([Vector2(240, 28), Vector2(294, 28), Vector2(342, 150), Vector2(268, 150)]), Color(0.45, 0.15, 0.10, 0.28))
	_dachschindeln(img, 66, 28, 294, 150, 6)
	# Firstkappe
	_o_rrect(img, 58, 20, 244, 16, 7, HOLZ_DUNKEL, 3.0)
	# Kamin vor dem Dach
	_o_rect(img, 238, 0, 274, 34, Color("c98d5f"), 3.0)
	_o_rect(img, 232, 0, 280, 10, HOLZ_TIEF, 2.5)
	# Dachfenster (Giebel)
	_o_rect(img, 160, 62, 200, 100, CREME, 3.0)
	_rect(img, 178, 62, 182, 100, HOLZ_TIEF)
	_rect(img, 160, 79, 200, 83, HOLZ_TIEF)
	# Wand
	_o_rect(img, 40, 150, 320, 262, HOLZ, 4.0)
	_rect(img, 252, 154, 316, 258, Color(0.42, 0.28, 0.16, 0.28))
	for x: int in range(68, 316, 28):
		_rect(img, float(x), 154, float(x) + 3, 258, Color(0.42, 0.28, 0.16, 0.5))
	# Fußbalken
	_o_rect(img, 40, 250, 320, 264, HOLZ_TIEF, 3.0)
	# Traufe (Dachschatten auf Wand)
	_rect(img, 40, 150, 320, 162, Color(0.25, 0.15, 0.08, 0.35))
	# Tür + Stufe
	_stufe_und_tuer(img, 160, 178, 48, 84)
	# Fenster
	_fenster(img, 66, 178, 56, 46)
	_fenster(img, 248, 178, 56, 46)
	_speichern(img, "gebaeude/farmhaus.png")

	# Stall 330x290
	img = _neu(330, 290, 2)
	_schatten(img, 170, 278, 146, 13)
	var dach2: PackedVector2Array = PackedVector2Array([Vector2(86, 24), Vector2(244, 24), Vector2(308, 150), Vector2(22, 150)])
	_o_poly(img, dach2, DACH, 4.0)
	_poly(img, PackedVector2Array([Vector2(92, 32), Vector2(160, 32), Vector2(108, 146), Vector2(32, 146)]), Color(1.0, 0.86, 0.75, 0.2))
	_poly(img, PackedVector2Array([Vector2(212, 24), Vector2(244, 24), Vector2(308, 150), Vector2(250, 150)]), Color(0.45, 0.15, 0.10, 0.28))
	_dachschindeln(img, 86, 24, 244, 150, 6)
	_o_rrect(img, 78, 16, 174, 16, 7, HOLZ_DUNKEL, 3.0)
	# Heuluke im Giebel
	_o_rect(img, 134, 50, 196, 104, Color("5a3a28"), 3.5)
	_rect(img, 138, 92, 192, 102, GELB)
	for x: int in range(144, 190, 10):
		_rect(img, float(x), 84, float(x) + 3, 94, HOLZ)
	# Wand
	_o_rect(img, 46, 150, 292, 272, Color("b5754a"), 4.0)
	_rect(img, 234, 154, 288, 268, Color(0.35, 0.2, 0.12, 0.28))
	for x: int in range(74, 288, 28):
		_rect(img, float(x), 154, float(x) + 3, 268, Color(0.32, 0.19, 0.1, 0.5))
	_rect(img, 46, 150, 292, 162, Color(0.25, 0.15, 0.08, 0.35))
	_o_rect(img, 46, 258, 292, 272, HOLZ_TIEF, 3.0)
	# Große Doppeltür mit weißem Kreuz
	_o_rect(img, 104, 180, 242, 268, HOLZ_TIEF, 4.0)
	_rect(img, 112, 188, 234, 264, Color("7a4a2a"))
	_rect(img, 171, 188, 175, 264, OUT)
	_band(img, 116, 194, 168, 258, 7, WEISS)
	_band(img, 168, 194, 116, 258, 7, WEISS)
	_band(img, 178, 194, 230, 258, 7, WEISS)
	_band(img, 230, 194, 178, 258, 7, WEISS)
	# kleines Fenster links
	_fenster(img, 58, 190, 36, 36, false)
	# Stufe
	_o_rect(img, 100, 268, 246, 280, WEG_DUNKEL, 3.0)
	_speichern(img, "gebaeude/stall.png")

	# Lager 200x160
	img = _neu(200, 160, 2)
	_schatten(img, 102, 152, 84, 9)
	_o_rrect(img, 34, 66, 132, 84, 6, HOLZ, 3.5)
	for x: int in range(56, 160, 26):
		_rect(img, float(x), 70, float(x) + 3, 148, Color(0.42, 0.28, 0.16, 0.5))
	_rect(img, 40, 124, 160, 148, Color(0.3, 0.18, 0.1, 0.25))
	_band(img, 44, 140, 156, 76, 7, HOLZ_DUNKEL)
	_o_poly(img, PackedVector2Array([Vector2(26, 68), Vector2(174, 68), Vector2(158, 28), Vector2(42, 28)]), HOLZ_DUNKEL, 3.5)
	_rect(img, 60, 46, 142, 52, HOLZ_TIEF)
	_rect(img, 70, 34, 132, 39, HOLZ_TIEF)
	_speichern(img, "gebaeude/lager.png")

	# Rathaus 520x420
	img = _neu(520, 420, 2)
	_schatten(img, 262, 406, 232, 16)
	# Hauptdach
	var dach3: PackedVector2Array = PackedVector2Array([Vector2(150, 92), Vector2(370, 92), Vector2(486, 204), Vector2(34, 204)])
	_o_poly(img, dach3, DACH, 4.0)
	_poly(img, PackedVector2Array([Vector2(156, 100), Vector2(250, 100), Vector2(136, 200), Vector2(46, 200)]), Color(1.0, 0.86, 0.75, 0.2))
	_poly(img, PackedVector2Array([Vector2(320, 92), Vector2(370, 92), Vector2(486, 204), Vector2(400, 204)]), Color(0.45, 0.15, 0.10, 0.28))
	_dachschindeln(img, 150, 92, 370, 204, 5)
	# Wand
	_o_rect(img, 66, 200, 454, 398, CREME, 4.0)
	_rect(img, 410, 204, 450, 394, Color(0.5, 0.38, 0.24, 0.22))
	_rect(img, 66, 200, 454, 214, Color(0.3, 0.2, 0.1, 0.28))
	_rect(img, 66, 288, 454, 294, Color("d9c8a4"))
	# Turm
	_o_rect(img, 214, 58, 306, 204, Color("f4e8cd"), 4.0)
	_o_poly(img, PackedVector2Array([Vector2(206, 60), Vector2(314, 60), Vector2(260, 12)]), DACH, 4.0)
	_rect(img, 260, 2, 265, 24, GELB)
	# Uhr
	_o_ell(img, 260, 112, 26, 26, WEISS, 4.0)
	_rect(img, 258, 96, 262, 114, OUT)
	_rect(img, 260, 110, 276, 114, OUT)
	# Fenster unten
	for x: float in [96.0, 160.0, 340.0, 404.0]:
		_o_rrect(img, x, 236, 40, 78, 18, CREME, 3.0)
		_rect(img, x + 17, 240, x + 23, 312, HOLZ_DUNKEL)
		_rect(img, x + 4, 262, x + 36, 268, HOLZ_DUNKEL)
		_o_rect(img, x - 6, 314, x + 46, 326, CREME_DUNKEL, 2.5)
	# Portal
	_o_rrect(img, 222, 296, 76, 102, 18, HOLZ_TIEF, 4.0)
	_rect(img, 230, 306, 290, 394, Color("7a4a2a"))
	_rect(img, 258, 306, 262, 394, OUT)
	_rect(img, 276, 346, 284, 356, GELB)
	# Säulen
	for x: float in [196.0, 308.0]:
		_o_rect(img, x, 300, x + 16, 372, CREME, 3.0)
		_o_rect(img, x - 5, 294, x + 21, 304, CREME_DUNKEL, 2.5)
		_o_rect(img, x - 5, 370, x + 21, 380, CREME_DUNKEL, 2.5)
	# Stufen
	_o_rect(img, 186, 394, 334, 406, WEG_DUNKEL, 3.0)
	_o_rect(img, 172, 406, 348, 415, Color("c9b389"), 2.5)
	_speichern(img, "gebaeude/rathaus.png")

	# Ausstatter (Ausrüstungsladen) 340x300
	img = _neu(340, 300, 2)
	_schatten(img, 172, 288, 142, 12)
	var dach4: PackedVector2Array = PackedVector2Array([Vector2(88, 42), Vector2(252, 42), Vector2(312, 132), Vector2(28, 132)])
	_o_poly(img, dach4, Color("b0624a"), 4.0)
	_dachschindeln(img, 88, 42, 252, 132, 4)
	_poly(img, PackedVector2Array([Vector2(94, 48), Vector2(160, 48), Vector2(104, 128), Vector2(40, 128)]), Color(1.0, 0.86, 0.75, 0.2))
	_o_rrect(img, 80, 34, 180, 16, 7, HOLZ_DUNKEL, 3.0)
	# Schild
	_o_rrect(img, 116, 66, 108, 38, 8, CREME, 3.0)
	_o_poly(img, PackedVector2Array([Vector2(170, 72), Vector2(196, 76), Vector2(196, 84), Vector2(170, 94), Vector2(176, 84), Vector2(170, 84)]), ORANGE, 2.5)
	# Wand
	_o_rect(img, 48, 132, 292, 280, HOLZ, 4.0)
	_rect(img, 240, 136, 288, 276, Color(0.42, 0.28, 0.16, 0.28))
	for x: int in range(76, 288, 28):
		_rect(img, float(x), 136, float(x) + 3, 276, Color(0.42, 0.28, 0.16, 0.5))
	_rect(img, 48, 132, 292, 144, Color(0.25, 0.15, 0.08, 0.35))
	# Markise (rot/creme gestreift)
	var streifen: int = 8
	for i: int in range(streifen):
		var tx0: float = 54.0 + float(i) * 232.0 / float(streifen)
		var tx1: float = 54.0 + float(i + 1) * 232.0 / float(streifen)
		var bx0: float = 40.0 + float(i) * 260.0 / float(streifen)
		var bx1: float = 40.0 + float(i + 1) * 260.0 / float(streifen)
		var farbe: Color = DACH if i % 2 == 0 else WEISS
		_poly(img, PackedVector2Array([Vector2(tx0, 150), Vector2(tx1, 150), Vector2(bx1, 188), Vector2(bx0, 188)]), farbe)
	_streckenzug(img, PackedVector2Array([Vector2(54, 150), Vector2(286, 150), Vector2(300, 188), Vector2(40, 188)]), 6.0, OUT, true)
	# Schaufenster
	_o_rrect(img, 72, 206, 100, 56, 6, Color("bfe0ea"), 3.5)
	_rect(img, 82, 214, 118, 220, Color(1, 1, 1, 0.5))
	_o_poly(img, PackedVector2Array([Vector2(122, 224), Vector2(144, 230), Vector2(140, 246), Vector2(122, 252), Vector2(104, 246), Vector2(100, 230)]), ORANGE, 2.5)
	_rect(img, 118, 230, 126, 244, CREME)
	# Tür
	_o_rect(img, 200, 204, 252, 280, HOLZ_TIEF, 3.5)
	_rect(img, 206, 210, 246, 224, Color("bfe0ea"))
	_rect(img, 238, 240, 244, 248, GELB)
	_speichern(img, "gebaeude/ausstatter.png")

	# Eierladen (Eiform) 300x340
	img = _neu(300, 340, 2)
	_schatten(img, 152, 330, 118, 11)
	# Ei-Silhouette (zwei Ellipsen vereinigt): Umriss zuerst
	_ell(img, 150, 152, 102, 114, OUT)
	_ell(img, 150, 214, 122, 120, OUT)
	_ell(img, 150, 152, 98, 110, CREME)
	_ell(img, 150, 214, 118, 116, CREME)
	# Schattierung rechts unten + Glanz links oben
	_ell(img, 176, 248, 72, 66, Color(0.86, 0.76, 0.6, 0.45))
	_ell(img, 108, 128, 34, 48, Color(1, 1, 1, 0.55))
	# Rotes Dachhütchen (Halbkreis-Polygon über dem Ei)
	var hut: PackedVector2Array = PackedVector2Array()
	for i: int in range(25):
		var a: float = PI + PI * float(i) / 24.0
		hut.append(Vector2(150.0 + cos(a) * 64.0, 72.0 + sin(a) * 38.0))
	_o_poly(img, hut, DACH, 4.0)
	_band(img, 100, 56, 200, 56, 4, DACH_DUNKEL)
	_band(img, 120, 44, 180, 44, 4, DACH_DUNKEL)
	_poly(img, PackedVector2Array([Vector2(104, 66), Vector2(122, 44), Vector2(132, 44), Vector2(116, 66)]), Color(1.0, 0.86, 0.75, 0.25))
	_o_rrect(img, 82, 66, 136, 10, 5, HOLZ_DUNKEL, 2.5)
	# runde Fenster
	_o_ell(img, 102, 196, 20, 20, Color("bfe0ea"), 3.5)
	_o_ell(img, 198, 196, 20, 20, Color("bfe0ea"), 3.5)
	_rect(img, 96, 186, 106, 191, Color(1, 1, 1, 0.6))
	_rect(img, 192, 186, 202, 191, Color(1, 1, 1, 0.6))
	# Tür (Bogen)
	_o_rrect(img, 126, 246, 48, 70, 22, HOLZ_TIEF, 3.5)
	_rect(img, 132, 254, 168, 316, Color("7a4a2a"))
	_rect(img, 160, 282, 166, 290, GELB)
	# kleines Ei-Schild über der Tür
	_o_ell(img, 150, 226, 10, 13, WEISS, 2.5)
	# Tupfen
	for t: Array in [[92, 250, 7], [212, 252, 6], [76, 160, 5], [224, 160, 5]]:
		_ell(img, float(t[0]), float(t[1]), float(t[2]), float(t[2]), Color("f2d59a"))
	_speichern(img, "gebaeude/eierladen.png")

	# Kolosseum 760x480
	img = _neu(760, 480, 2)
	_schatten(img, 380, 452, 336, 22)
	_o_ell(img, 380, 302, 340, 150, Color("e3c79a"), 5.0)
	# Sandfläche oben
	_ell(img, 380, 282, 296, 112, Color("ead9b4"))
	_ell(img, 380, 286, 240, 84, Color("e2cf9f"))
	# Bogenreihe auf der Frontmauer
	for i: int in range(9):
		var ax: float = 136.0 + float(i) * 61.0
		_o_rrect(img, ax, 352, 40, 52, 19, Color("8a6a4a"), 2.5)
	# Steinfugen
	for x: int in range(80, 700, 44):
		_rect(img, float(x), 300, float(x) + 3, 318, Color(0.45, 0.35, 0.2, 0.35))
	# Eingang (Mitte)
	_o_rrect(img, 342, 366, 76, 68, 24, Color("5a4030"), 4.0)
	# Banner
	for bx: float in [180.0, 580.0]:
		_o_rect(img, bx - 12, 306, bx + 12, 352, DACH, 3.0)
		_ell(img, bx, 330, 7, 7, GELB)
	_speichern(img, "gebaeude/kolosseum.png")

	# Holzfällerlager 380x260
	img = _neu(380, 260, 2)
	_schatten(img, 192, 248, 164, 12)
	# Holzstapel links (3 Reihen)
	var reihen: Array = [[4, 232.0], [3, 190.0], [2, 148.0]]
	for r: Array in reihen:
		var anzahl: int = int(r[0])
		var y: float = float(r[1])
		for i: int in range(anzahl):
			var lx: float = 78.0 + float(i) * 46.0 + (0.0 if anzahl == 4 else 23.0)
			_o_ell(img, lx, y, 21, 21, HOLZ if (i + int(y)) % 2 == 0 else Color("b5754a"), 3.0)
			_ell(img, lx, y, 11, 11, Color("e6c39a"))
			_ell(img, lx, y, 4, 4, HOLZ_DUNKEL)
	# Unterstand rechts mit Dach
	_o_rect(img, 218, 104, 234, 240, HOLZ_TIEF, 3.0)
	_o_rect(img, 330, 104, 346, 240, HOLZ_TIEF, 3.0)
	_o_rect(img, 266, 128, 292, 240, HOLZ_DUNKEL, 3.0)
	var dach5: PackedVector2Array = PackedVector2Array([Vector2(212, 48), Vector2(342, 48), Vector2(366, 106), Vector2(190, 106)])
	_o_poly(img, dach5, Color("a86b3d"), 4.0)
	for i: int in range(1, 4):
		_rect(img, 200, 48 + float(i) * 14, 354, 48 + float(i) * 14 + 3, HOLZ_TIEF)
	# Sägeblätter/Stamm
	_o_rrect(img, 236, 182, 82, 24, 10, Color("c98d5f"), 3.0)
	_ell(img, 318, 194, 10, 12, Color("e6c39a"))
	# Axt
	_band(img, 286, 150, 320, 178, 8, HOLZ_TIEF)
	_o_poly(img, PackedVector2Array([Vector2(282, 144), Vector2(298, 136), Vector2(306, 156), Vector2(288, 164)]), STEIN_HELL, 3.0)
	# Baumstumpf
	_o_ell(img, 350, 238, 20, 10, Color("e6c39a"), 3.0)
	_ell(img, 350, 234, 20, 12, HOLZ_DUNKEL)
	_ell(img, 350, 234, 10, 6, Color("e6c39a"))
	_speichern(img, "gebaeude/holzfaellerlager.png")

	# Erzmine 360x260
	img = _neu(360, 260, 2)
	_schatten(img, 184, 248, 158, 11)
	# Felsberg
	_o_ell(img, 196, 196, 150, 92, Color("9aa0a6"), 4.5)
	_o_ell(img, 290, 214, 82, 68, Color("8a9198"), 4.0)
	_ell(img, 140, 150, 60, 34, Color(1, 1, 1, 0.18))
	# Erzadern (Gold/Blau)
	for e: Array in [[72, 186, 16, 10], [96, 216, 12, 8], [300, 160, 18, 10], [262, 240, 14, 9], [322, 196, 10, 8]]:
		_o_ell(img, float(e[0]), float(e[1]), float(e[2]), float(e[3]), GELB, 2.5)
	# Stolleneingang
	_o_rrect(img, 130, 150, 104, 96, 44, Color("3f3a3a"), 4.0)
	# Holzrahmen
	_o_rect(img, 114, 150, 130, 246, HOLZ_DUNKEL, 3.0)
	_o_rect(img, 234, 150, 250, 246, HOLZ_DUNKEL, 3.0)
	_o_rect(img, 108, 132, 256, 150, HOLZ, 3.0)
	# Schienen
	_band(img, 162, 246, 140, 260, 6, OUT)
	_band(img, 202, 246, 224, 260, 6, OUT)
	# Lore
	_o_rrect(img, 150, 214, 64, 30, 6, Color("7a6a5a"), 3.0)
	_o_ell(img, 166, 244, 9, 9, OUT, 2.0)
	_o_ell(img, 198, 244, 9, 9, OUT, 2.0)
	_ell(img, 182, 222, 18, 8, GELB)
	# Schild
	_o_rrect(img, 262, 118, 44, 30, 6, CREME, 3.0)
	_rect(img, 270, 130, 298, 136, OUT)
	_speichern(img, "gebaeude/erzmine.png")

	# Steinbruch 360x240
	img = _neu(360, 240, 2)
	_schatten(img, 184, 230, 160, 10)
	# Stufenförmige Felsblöcke
	_o_rect(img, 26, 176, 334, 224, Color("b8bcc0"), 4.0)
	_o_rect(img, 70, 132, 302, 178, Color("a9aeb4"), 4.0)
	_o_rect(img, 116, 92, 254, 134, Color("9aa0a6"), 4.0)
	# Lichtkanten oben links
	_rect(img, 30, 180, 330, 188, Color(1, 1, 1, 0.25))
	_rect(img, 74, 136, 298, 144, Color(1, 1, 1, 0.25))
	_rect(img, 120, 96, 250, 104, Color(1, 1, 1, 0.25))
	# Risse / Fugen
	for f: Array in [[88, 150, 88, 216], [160, 110, 160, 208], [236, 150, 236, 216], [292, 146, 292, 200], [130, 184, 200, 184], [210, 138, 286, 138]]:
		_band(img, float(f[0]), float(f[1]), float(f[2]), float(f[3]), 5, OUT)
	# Behauener Block vorne rechts
	_o_rect(img, 262, 186, 326, 222, Color("c6cace"), 3.5)
	_rect(img, 268, 190, 320, 196, Color(1, 1, 1, 0.35))
	# Spitzhacke links
	_band(img, 60, 190, 96, 130, 8, HOLZ_TIEF)
	_streckenzug(img, PackedVector2Array([Vector2(74, 128), Vector2(96, 118), Vector2(116, 134)]), 14, OUT)
	_streckenzug(img, PackedVector2Array([Vector2(74, 128), Vector2(96, 118), Vector2(116, 134)]), 8, STEIN_HELL)
	_speichern(img, "gebaeude/steinbruch.png")


func _stufe_und_tuer(img: Image, x: float, y: float, w: float, h: float) -> void:
	_o_rect(img, x - 10, y + h - 4, x + w + 10, y + h + 12, WEG_DUNKEL, 3.0)
	_tuer(img, x, y, w, h, true)


# --- Deko -------------------------------------------------------------------

func _stern_punkte(cx: float, cy: float, r_aus: float, r_in: float, zacken: int) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in range(zacken * 2):
		var winkel: float = -PI * 0.5 + float(i) * PI / float(zacken)
		var r: float = r_aus if i % 2 == 0 else r_in
		pts.append(Vector2(cx + cos(winkel) * r, cy + sin(winkel) * r))
	return pts


func _deko() -> void:
	# Baum 230x240
	var img: Image = _neu(230, 240, 2)
	_schatten(img, 118, 230, 84, 11)
	_o_rect(img, 100, 150, 128, 230, HOLZ_DUNKEL, 3.5)
	_rect(img, 115, 155, 126, 226, Color(0.3, 0.18, 0.1, 0.35))
	_o_ell(img, 92, 226, 22, 8, HOLZ_DUNKEL, 3.0)
	_o_ell(img, 136, 226, 22, 8, HOLZ_DUNKEL, 3.0)
	# Krone (3 Ebenen)
	_o_ell(img, 116, 112, 96, 82, Color("7fa65f"), 4.5)
	_ell(img, 104, 92, 86, 68, Color("8fb86a"))
	_ell(img, 90, 76, 58, 46, Color("a3c978"))
	_ell(img, 76, 64, 30, 22, Color(1, 1, 0.8, 0.28))
	for s: Array in [[150, 100, 34, 24], [152, 140, 30, 20], [60, 120, 30, 20], [104, 156, 44, 22]]:
		_ell(img, float(s[0]), float(s[1]), float(s[2]), float(s[3]), Color(0.42, 0.56, 0.3, 0.35))
	for l: Array in [[84, 108, 14, 9], [128, 76, 12, 8], [70, 142, 11, 7], [112, 130, 13, 8]]:
		_ell(img, float(l[0]), float(l[1]), float(l[2]), float(l[3]), Color(0.68, 0.8, 0.48, 0.6))
	_speichern(img, "deko/baum.png")

	# Busch 110x60
	img = _neu(110, 60, 2)
	_schatten(img, 56, 56, 44, 5)
	_o_ell(img, 56, 38, 44, 20, Color("8fb86a"), 3.0)
	_ell(img, 42, 30, 24, 13, Color("a3c978"))
	_ell(img, 76, 32, 20, 11, Color("a3c978"))
	for d: Array in [[36, 40, 7, 4], [66, 42, 6, 4], [84, 38, 5, 3]]:
		_ell(img, float(d[0]), float(d[1]), float(d[2]), float(d[3]), Color(0.42, 0.56, 0.3, 0.45))
	_speichern(img, "deko/busch.png")

	# Blumenbeet 120x64
	img = _neu(120, 64, 2)
	_schatten(img, 60, 58, 48, 5)
	_o_ell(img, 60, 46, 50, 13, Color("a86b3d"), 3.0)
	_ell(img, 48, 44, 26, 6, Color("c98d5f"))
	for b: Array in [[32, 30, ROSA], [52, 22, GELB], [74, 28, WEISS], [92, 24, ORANGE]]:
		_ell(img, float(b[0]), float(b[1]) + 6, 4, 8, Color("5f8f4a"))
		_ell(img, float(b[0]), float(b[1]), 7, 7, OUT)
		_ell(img, float(b[0]), float(b[1]), 5, 5, b[2])
		_ell(img, float(b[0]), float(b[1]), 2, 2, GELB if b[2] != GELB else ORANGE)
	_speichern(img, "deko/blumenbeet.png")

	# Stein 52x40
	img = _neu(52, 40, 2)
	_schatten(img, 27, 35, 20, 4)
	_o_ell(img, 26, 24, 21, 12, Color("a9aeb4"), 2.5)
	_ell(img, 18, 18, 10, 5, Color("c6cace"))
	_ell(img, 34, 28, 8, 4, Color(0.3, 0.32, 0.35, 0.35))
	_speichern(img, "deko/stein.png")

	# Heuballen 108x66
	img = _neu(108, 66, 2)
	_schatten(img, 55, 60, 44, 5)
	_o_rrect(img, 10, 18, 88, 42, 9, Color("ecc264"), 3.0)
	_rect(img, 16, 22, 92, 30, Color(1, 1, 0.85, 0.35))
	_o_rect(img, 38, 18, 46, 60, Color("c9a24a"), 2.5)
	_o_rect(img, 68, 18, 76, 60, Color("c9a24a"), 2.5)
	for s: Array in [[22, 46, 8, 2], [52, 38, 9, 2], [84, 48, 7, 2]]:
		_rect(img, float(s[0]), float(s[1]), float(s[0]) + float(s[2]), float(s[1]) + 2.5, Color("b98f3a"))
	_speichern(img, "deko/heuballen.png")

	# Zaun (Deko) 150x70
	img = _neu(150, 70, 2)
	_schatten(img, 75, 64, 66, 4)
	for x: float in [18.0, 62.0, 106.0]:
		_o_rrect(img, x, 14, 14, 50, 4, HOLZ_DUNKEL, 3.0)
	_o_rrect(img, 4, 24, 136, 10, 4, HOLZ, 2.5)
	_o_rrect(img, 4, 42, 136, 10, 4, HOLZ, 2.5)
	_speichern(img, "deko/zaun.png")

	# Brunnen 140x140
	img = _neu(140, 140, 2)
	_schatten(img, 72, 132, 54, 7)
	_o_rect(img, 24, 84, 34, 116, HOLZ_TIEF, 3.0)
	_o_rect(img, 106, 84, 116, 116, HOLZ_TIEF, 3.0)
	_o_rect(img, 22, 84, 118, 116, Color("c6cace"), 3.5)
	_rect(img, 26, 110, 114, 116, Color(0.3, 0.32, 0.35, 0.35))
	_o_ell(img, 70, 84, 54, 16, Color("d6dade"), 3.5)
	_ell(img, 70, 84, 40, 10, WASSER)
	_ell(img, 58, 81, 18, 4, WASSER_HELL)
	# Dach
	_o_poly(img, PackedVector2Array([Vector2(20, 34), Vector2(122, 34), Vector2(106, 12), Vector2(36, 12)]), DACH, 3.5)
	for i: int in range(1, 3):
		_rect(img, 28, 34.0 - float(i) * 9.0, 116, 34.0 - float(i) * 9.0 + 2.5, DACH_DUNKEL)
	_o_rrect(img, 14, 32, 114, 10, 4, HOLZ_DUNKEL, 3.0)
	_o_rect(img, 64, 42, 76, 86, HOLZ_TIEF, 2.5)
	_o_rrect(img, 56, 64, 28, 20, 4, HOLZ, 2.5)
	_speichern(img, "deko/brunnen.png")

	# Speer-Wache 110x180
	img = _neu(110, 180, 2)
	_schatten(img, 56, 174, 34, 5)
	# Beine
	_o_rrect(img, 40, 128, 14, 44, 5, Color("6b4a34"), 3.0)
	_o_rrect(img, 58, 128, 14, 44, 5, Color("6b4a34"), 3.0)
	# Tunika
	_o_rrect(img, 32, 78, 48, 58, 10, BLAU, 3.5)
	_rect(img, 36, 104, 76, 112, OUT)
	_rect(img, 52, 84, 58, 104, Color(1, 1, 1, 0.25))
	# Arme
	_o_rrect(img, 22, 86, 13, 32, 6, Color("f2c9a0"), 3.0)
	_o_rrect(img, 76, 84, 13, 30, 6, Color("f2c9a0"), 3.0)
	# Kopf
	_o_ell(img, 56, 60, 19, 18, Color("f2c9a0"), 3.5)
	_rect(img, 48, 58, 52, 62, OUT)
	_rect(img, 60, 58, 64, 62, OUT)
	# Helm mit rotem Kamm
	_ell(img, 56, 58, 24, 20, OUT)
	_o_ell(img, 56, 50, 20, 16, STEIN, 3.0)
	_streckenzug(img, PackedVector2Array([Vector2(44, 40), Vector2(56, 28), Vector2(68, 40)]), 9, DACH)
	_rect(img, 53, 44, 59, 68, STEIN_DUNKEL)
	# Speer
	_band(img, 90, 34, 90, 172, 6, HOLZ_TIEF)
	_o_poly(img, PackedVector2Array([Vector2(90, 4), Vector2(101, 32), Vector2(90, 44), Vector2(79, 32)]), STEIN_HELL, 2.5)
	# Schild
	_o_ell(img, 34, 110, 16, 20, DACH, 3.5)
	_ell(img, 34, 110, 6, 6, CREME)
	_speichern(img, "deko/speerwache.png")

	# Runstein 160x140
	img = _neu(160, 140, 2)
	_schatten(img, 82, 132, 52, 7)
	_o_poly(img, PackedVector2Array([Vector2(52, 132), Vector2(42, 72), Vector2(62, 18), Vector2(96, 10), Vector2(116, 56), Vector2(118, 132)]), STEIN_DUNKEL, 4.0)
	_poly(img, PackedVector2Array([Vector2(54, 124), Vector2(48, 74), Vector2(64, 26), Vector2(78, 22), Vector2(70, 78), Vector2(76, 124)]), Color(1, 1, 1, 0.18))
	# Leuchtende Runen
	var rune1: PackedVector2Array = PackedVector2Array([Vector2(72, 64), Vector2(92, 52), Vector2(80, 76), Vector2(98, 84)])
	var rune2: PackedVector2Array = PackedVector2Array([Vector2(82, 96), Vector2(96, 104), Vector2(84, 116)])
	for r: PackedVector2Array in [rune1, rune2]:
		_streckenzug(img, r, 11, Color(1.0, 0.8, 0.35, 0.3))
		_streckenzug(img, r, 5, Color("ffd76a"))
	# Grasbüschel
	for g: Array in [[46, 130, 18, 7], [110, 132, 20, 7], [76, 136, 14, 5]]:
		_ell(img, float(g[0]), float(g[1]), float(g[2]), float(g[3]), Color("6f9a5a"))
	_speichern(img, "deko/runstein.png")

	# Tor 160x120
	img = _neu(160, 120, 2)
	_schatten(img, 82, 112, 62, 7)
	_o_rrect(img, 22, 26, 18, 84, 5, HOLZ_DUNKEL, 3.5)
	_o_rrect(img, 120, 26, 18, 84, 5, HOLZ_DUNKEL, 3.5)
	_o_rrect(img, 14, 14, 132, 24, 10, HOLZ, 4.0)
	_o_rrect(img, 50, 44, 60, 42, 8, CREME, 3.5)
	_o_poly(img, PackedVector2Array([Vector2(64, 54), Vector2(98, 64), Vector2(98, 70), Vector2(64, 82), Vector2(72, 68), Vector2(64, 68)]), ORANGE, 2.5)
	_band(img, 82, 0, 82, 16, 5, HOLZ_TIEF)
	_speichern(img, "deko/tor.png")

	# Tanne 200x260 (Wald)
	img = _neu(200, 260, 2)
	_schatten(img, 104, 250, 72, 10)
	_o_rrect(img, 86, 190, 28, 60, 5, HOLZ_DUNKEL, 3.5)
	_rect(img, 94, 196, 104, 250, Color(0.3, 0.18, 0.1, 0.35))
	var tanne_mittel: Color = Color("5f8f52")
	var tanne_hell: Color = Color("79a95e")
	var tanne_schatten: Color = Color("3f6644")
	var tanne_ebenen: Array = [
		[Vector2(100, 138), Vector2(182, 226), Vector2(18, 226)],
		[Vector2(100, 82), Vector2(170, 172), Vector2(30, 172)],
		[Vector2(100, 22), Vector2(154, 118), Vector2(46, 118)],
	]
	for ebene: Array in tanne_ebenen:
		var spitze: Vector2 = ebene[0]
		var rechts: Vector2 = ebene[1]
		var links: Vector2 = ebene[2]
		_poly(img, PackedVector2Array([spitze, rechts, links]), tanne_mittel)
		_poly(img, PackedVector2Array([spitze, spitze.lerp(links, 0.94), Vector2(spitze.x, spitze.y + (links.y - spitze.y) * 0.88)]), tanne_hell)
		_poly(img, PackedVector2Array([spitze, spitze.lerp(rechts, 0.94), Vector2(spitze.x, spitze.y + (rechts.y - spitze.y) * 0.88)]), Color(tanne_schatten.r, tanne_schatten.g, tanne_schatten.b, 0.55))
		# Licht-/Schnee-Highlight oben links
		_poly(img, PackedVector2Array([spitze + Vector2(0, 12), spitze.lerp(links, 0.26), spitze.lerp(rechts, 0.15)]), Color(1.0, 1.0, 0.9, 0.32))
		_streckenzug(img, PackedVector2Array([spitze, rechts, links]), 8.0, OUT, true)
	_speichern(img, "deko/tanne.png")

	# Kolosseum (Fernblick) 320x190 – kleiner, blassere und leicht bläuliche Farben (Luftperspektive)
	img = _neu(320, 190, 2)
	var fern_out: Color = Color("7f776b")
	var fern_stein: Color = Color("cfc5ad")
	var fern_dunkel: Color = Color("b5aa92")
	_schatten(img, 160, 180, 128, 9, 0.16)
	_ell(img, 160, 104, 142, 68, fern_out)
	_ell(img, 160, 104, 137, 63, fern_stein)
	_ell(img, 160, 98, 116, 46, Color("dcd3bd"))
	_ell(img, 160, 104, 100, 36, Color("8f8574"))
	_ell(img, 160, 110, 84, 28, Color("d3c29b"))
	# Obere Bogenreihe (angedeutet)
	for i: int in range(8):
		var bx: float = 78.0 + float(i) * 21.0
		_o_rrect(img, bx, 78, 12, 16, 5, fern_dunkel, 2.0)
	# Untere Bogenreihe vorne
	for i: int in range(9):
		var ax: float = 44.0 + float(i) * 27.0
		_o_rrect(img, ax, 126, 18, 28, 8, fern_dunkel, 2.5)
	# Banner
	_o_rect(img, 70, 62, 84, 86, Color("cf9a8a"), 2.0)
	_o_rect(img, 236, 62, 250, 86, Color("cf9a8a"), 2.0)
	_speichern(img, "deko/kolosseum_fern.png")

	# Wachen mit gekreuzten Speeren 240x190 (Blockade Stadt-Nordweg)
	img = _neu(240, 190, 2)
	_schatten(img, 120, 183, 94, 8)
	for gx: float in [76.0, 164.0]:
		# Beine
		_o_rrect(img, gx - 14, 140, 12, 40, 4, Color("6b4a34"), 3.0)
		_o_rrect(img, gx + 2, 140, 12, 40, 4, Color("6b4a34"), 3.0)
		# Tunika
		_o_rrect(img, gx - 24, 96, 48, 52, 10, BLAU, 3.5)
		_rect(img, gx - 20, 116, gx + 20, 122, OUT)
		# Arme
		_o_rrect(img, gx - 34, 102, 12, 28, 5, Color("f2c9a0"), 2.5)
		_o_rrect(img, gx + 22, 102, 12, 28, 5, Color("f2c9a0"), 2.5)
		# Kopf
		_o_ell(img, gx, 76, 17, 16, Color("f2c9a0"), 3.0)
		_rect(img, gx - 7, 74, gx - 3, 78, OUT)
		_rect(img, gx + 3, 74, gx + 7, 78, OUT)
		# Helm mit rotem Kamm
		_ell(img, gx, 74, 22, 18, OUT)
		_o_ell(img, gx, 66, 18, 14, STEIN, 2.5)
		_streckenzug(img, PackedVector2Array([Vector2(gx - 10, 56), Vector2(gx, 44), Vector2(gx + 10, 56)]), 8, DACH)
		# Schild
		_o_ell(img, gx, 124, 16, 19, DACH, 3.0)
		_ell(img, gx, 124, 6, 6, CREME)
	# Zwei gekreuzte Speere (deutliches X vor den Wachen)
	for s: Array in [[52, 184, 196, 34], [188, 184, 44, 34]]:
		var x1: float = float(s[0])
		var y1: float = float(s[1])
		var x2: float = float(s[2])
		var y2: float = float(s[3])
		_band(img, x1, y1, x2, y2, 13, OUT)
		_band(img, x1, y1, x2, y2, 7, HOLZ)
		var d: Vector2 = Vector2(x2 - x1, y2 - y1).normalized()
		var n: Vector2 = Vector2(-d.y, d.x)
		var spitze: PackedVector2Array = PackedVector2Array([Vector2(x2, y2) + d * 24.0, Vector2(x2, y2) + n * 11.0, Vector2(x2, y2) - n * 11.0])
		_o_poly(img, spitze, STEIN_HELL, 2.5)
	_speichern(img, "deko/wachen_gekreuzt.png")

	# Angelplatz 140x80 (Steg mit Angelpose am Seeufer – kein Brunnen)
	img = _neu(140, 80, 2)
	_schatten(img, 72, 74, 56, 5)
	_ell(img, 92, 68, 42, 9, WASSER_HELL)
	_o_rrect(img, 34, 40, 10, 34, 3, HOLZ_TIEF, 2.5)
	_o_rrect(img, 96, 44, 10, 30, 3, HOLZ_TIEF, 2.5)
	_o_poly(img, PackedVector2Array([Vector2(40, 40), Vector2(104, 40), Vector2(116, 56), Vector2(46, 56)]), HOLZ, 3.0)
	for i: int in range(1, 6):
		var fx: float = 42.0 + float(i) * 11.5
		_band(img, fx, 41, fx + 3, 55, 1.8, HOLZ_TIEF)
	# Angelrute + Schnur + rote Pose
	_band(img, 58, 48, 118, 14, 5, OUT)
	_band(img, 58, 48, 118, 14, 2.5, HOLZ_DUNKEL)
	_band(img, 118, 16, 126, 60, 1.8, Color("6b5a48"))
	_o_ell(img, 126, 66, 5, 6, DACH, 2.0)
	_ell(img, 126, 66, 2.6, 3.0, WEISS)
	_speichern(img, "deko/angelplatz.png")

	# Brücke 260x200 (Runde 4: begehbare Holzbrücke über den Fluss, Fußpunkt unten mittig)
	img = _neu(260, 200, 2)
	_schatten(img, 130, 190, 118, 12, 0.18)
	# Deckfläche
	_o_rrect(img, 4, 26, 252, 152, 10, HOLZ_DUNKEL, 3.0)
	_rrect(img, 10, 32, 240, 140, 7, HOLZ)
	# Planken (Fugen quer zur Laufrichtung West–Ost)
	for x: int in range(22, 248, 15):
		_rect(img, float(x), 32, float(x) + 2.4, 172, HOLZ_TIEF)
		_rect(img, float(x) + 2.4, 32, float(x) + 9.0, 172, Color(1, 1, 0.9, 0.10))
	_rrect(img, 14, 36, 232, 22, 6, Color(1, 1, 0.9, 0.16))
	# Geländer Nordseite (oben)
	_o_rrect(img, 6, 8, 248, 22, 8, HOLZ_DUNKEL, 3.0)
	for x: float in [16.0, 70.0, 124.0, 178.0, 232.0]:
		_o_rrect(img, x - 8, 2, 16, 30, 5, HOLZ_TIEF, 2.5)
	# Geländer Südseite (unten, näher)
	_o_rrect(img, 6, 172, 248, 22, 8, HOLZ_DUNKEL, 3.0)
	for x: float in [16.0, 70.0, 124.0, 178.0, 232.0]:
		_o_rrect(img, x - 8, 166, 16, 30, 5, HOLZ_TIEF, 2.5)
	for x: float in [16.0, 70.0, 124.0, 178.0, 232.0]:
		_ell(img, x - 2, 6, 3.4, 2.4, Color(1, 1, 0.85, 0.35))
		_ell(img, x - 2, 170, 3.4, 2.4, Color(1, 1, 0.85, 0.35))
	_speichern(img, "deko/bruecke.png")

	# Lagerfeuer 140x120 (Runde 4: Steinring, Scheite, Flamme, warmes Glühen)
	img = _neu(140, 120, 2)
	_ell(img, 70, 82, 66, 42, Color(1.0, 0.62, 0.22, 0.14))
	_ell(img, 70, 84, 48, 30, Color(1.0, 0.68, 0.26, 0.24))
	_schatten(img, 70, 104, 46, 9, 0.20)
	# Scheite (gekreuzt)
	for s: Array in [[34, 92, 106, 104], [36, 104, 102, 88], [50, 98, 92, 98]]:
		_band(img, float(s[0]), float(s[1]), float(s[2]), float(s[3]), 13, OUT)
		_band(img, float(s[0]), float(s[1]), float(s[2]), float(s[3]), 8, HOLZ_DUNKEL)
		_band(img, float(s[0]) + 6, float(s[1]) - 2, float(s[2]) - 6, float(s[3]) - 2, 3, HOLZ)
	# Flamme (außen Orange, Mitte Gelb, Kern Creme)
	var flamme_aussen: PackedVector2Array = PackedVector2Array([Vector2(70, 14), Vector2(92, 52), Vector2(98, 80), Vector2(84, 98), Vector2(70, 102), Vector2(52, 98), Vector2(42, 80), Vector2(50, 48)])
	_o_poly(img, flamme_aussen, ORANGE, 3.0)
	var flamme_mitte: PackedVector2Array = PackedVector2Array([Vector2(70, 34), Vector2(84, 62), Vector2(86, 82), Vector2(76, 96), Vector2(64, 96), Vector2(54, 82), Vector2(58, 58)])
	_poly(img, flamme_mitte, GELB)
	var flamme_kern: PackedVector2Array = PackedVector2Array([Vector2(70, 56), Vector2(77, 74), Vector2(77, 88), Vector2(70, 95), Vector2(63, 88), Vector2(63, 74)])
	_poly(img, flamme_kern, CREME)
	# Funken
	for f: Array in [[58, 24, 2.4], [82, 18, 2.0], [72, 8, 1.8], [90, 34, 1.6]]:
		_ell(img, float(f[0]), float(f[1]), float(f[2]), float(f[2]), Color("ffd76a"))
	# Steinring (vorne)
	for st: Array in [[22, 98, 12, 8], [40, 108, 13, 8], [60, 112, 12, 7], [80, 112, 12, 7], [100, 108, 13, 8], [118, 98, 12, 8]]:
		_o_ell(img, float(st[0]), float(st[1]), float(st[2]), float(st[3]), STEIN, 2.5)
		_ell(img, float(st[0]) - 3, float(st[1]) - 2, float(st[2]) * 0.45, float(st[3]) * 0.4, STEIN_HELL)
	_speichern(img, "deko/lagerfeuer.png")

	# Schild Guide 150x170 (Runde 4: Holzschild mit Buch- und Stern-Symbol)
	img = _neu(150, 170, 2)
	_schatten(img, 78, 162, 46, 7)
	_o_rrect(img, 66, 104, 18, 58, 5, HOLZ_DUNKEL, 3.0)
	_rect(img, 69, 110, 74, 154, Color(1, 1, 0.9, 0.18))
	_o_rrect(img, 12, 20, 126, 100, 10, HOLZ, 4.0)
	_rrect(img, 20, 28, 110, 84, 7, Color("d8a06e"))
	_rect(img, 20, 54, 130, 56.5, HOLZ_DUNKEL)
	_rect(img, 20, 82, 130, 84.5, HOLZ_DUNKEL)
	_o_poly(img, PackedVector2Array([Vector2(40, 58), Vector2(72, 66), Vector2(72, 92), Vector2(40, 84)]), CREME, 3.0)
	_o_poly(img, PackedVector2Array([Vector2(110, 58), Vector2(78, 66), Vector2(78, 92), Vector2(110, 84)]), CREME, 3.0)
	_band(img, 75, 66, 75, 92, 3.0, OUT)
	_o_poly(img, _stern_punkte(75, 40, 14.0, 6.0, 5), GELB, 2.5)
	for n: Array in [[22, 30], [128, 30], [22, 110], [128, 110]]:
		_ell(img, float(n[0]), float(n[1]), 3.2, 3.2, STEIN_DUNKEL)
	_speichern(img, "deko/schild_guide.png")

	# Schild Run 150x170 (Runde 4: Holzschild mit gekreuzten Klingen)
	img = _neu(150, 170, 2)
	_schatten(img, 78, 162, 46, 7)
	_o_rrect(img, 66, 104, 18, 58, 5, HOLZ_DUNKEL, 3.0)
	_rect(img, 69, 110, 74, 154, Color(1, 1, 0.9, 0.18))
	_o_rrect(img, 12, 20, 126, 100, 10, HOLZ, 4.0)
	_rrect(img, 20, 28, 110, 84, 7, Color("d8a06e"))
	_rect(img, 20, 54, 130, 56.5, HOLZ_DUNKEL)
	_rect(img, 20, 82, 130, 84.5, HOLZ_DUNKEL)
	for k: Array in [[52, 92, 102, 44], [98, 92, 48, 44]]:
		var h: Vector2 = Vector2(float(k[0]), float(k[1]))
		var t: Vector2 = Vector2(float(k[2]), float(k[3]))
		var d: Vector2 = (t - h).normalized()
		var n2: Vector2 = Vector2(-d.y, d.x)
		var g: Vector2 = h + d * 26.0
		_band(img, g.x, g.y, t.x, t.y, 13.0, OUT)
		_band(img, g.x, g.y, t.x, t.y, 7.0, STEIN_HELL)
		_band(img, g.x - n2.x * 1.6, g.y - n2.y * 1.6, t.x - n2.x * 1.6, t.y - n2.y * 1.6, 2.2, Color(1, 1, 1, 0.5))
		_band(img, g.x - n2.x * 12.0, g.y - n2.y * 12.0, g.x + n2.x * 12.0, g.y + n2.y * 12.0, 11.0, OUT)
		_band(img, g.x - n2.x * 10.0, g.y - n2.y * 10.0, g.x + n2.x * 10.0, g.y + n2.y * 10.0, 6.0, HOLZ_DUNKEL)
		_band(img, h.x, h.y, g.x, g.y, 11.0, OUT)
		_band(img, h.x, h.y, g.x, g.y, 6.0, HOLZ_DUNKEL)
		_ell(img, h.x, h.y, 5.0, 5.0, OUT)
		_ell(img, h.x, h.y, 3.0, 3.0, GELB)
	_speichern(img, "deko/schild_run.png")


# --- Hof-Zaun (durchsichtig) ------------------------------------------------

func _hof() -> void:
	var img: Image = _neu(192, 96, 2)
	# Opak zeichnen (2x, weiche Kanten); die Deckkraft wird beim Speichern auf 0.50 begrenzt.
	# Pfosten (links, Mitte, rechts) – Segment ist 192 breit und wird lückenlos gekachelt
	for x: float in [10.0, 86.0, 162.0]:
		_rect(img, x - 3, 18, x + 17, 92, OUT)
		_rect(img, x, 21, x + 14, 90, HOLZ_DUNKEL)
		_rect(img, x + 2, 24, x + 6, 88, HOLZ)
	# Zwei Latten
	for y: float in [34.0, 58.0]:
		_rect(img, 0, y - 3, 192, y + 11, OUT)
		_rect(img, 0, y, 192, y + 8, HOLZ)
		_rect(img, 0, y + 1, 192, y + 3, Color("dcae7f"))
	_speichern(img, "hof/zaun_segment.png")


# --- Wegkacheln 96x96 -------------------------------------------------------

func _wegkachel(img: Image, typ: String) -> void:
	# Randform (WEG_RAND) und Innenform (WEG)
	if typ == "gerade":
		_rect(img, 21, 0, 75, 96, WEG_RAND)
		_rect(img, 24, 0, 72, 96, WEG)
	elif typ == "kurve":
		_rect(img, 21, 0, 75, 51, WEG_RAND)
		_rect(img, 45, 0, 96, 75, WEG_RAND)
		_rect(img, 24, 0, 72, 48, WEG)
		_rect(img, 48, 0, 96, 72, WEG)
	elif typ == "kreuzung":
		_rect(img, 21, 0, 75, 96, WEG_RAND)
		_rect(img, 0, 21, 96, 75, WEG_RAND)
		_rect(img, 24, 0, 72, 96, WEG)
		_rect(img, 0, 24, 96, 72, WEG)
	else:
		_rect(img, 21, 0, 75, 72, WEG_RAND)
		_ell(img, 48, 72, 27, 22, WEG_RAND)
		_rect(img, 24, 0, 72, 70, WEG)
		_ell(img, 48, 70, 24, 19, WEG)
	# helle Mitte + Trittsteine
	if typ == "gerade":
		_rect(img, 40, 0, 56, 96, WEG_DUNKEL)
		for p: Array in [[48, 18, 8, 4], [48, 48, 10, 5], [48, 78, 8, 4]]:
			_ell(img, float(p[0]), float(p[1]), float(p[2]), float(p[3]), Color("d0b98c"))
	elif typ == "kurve":
		_ell(img, 48, 24, 8, 4, Color("d0b98c"))
		_ell(img, 60, 48, 10, 5, Color("d0b98c"))
		_ell(img, 78, 48, 8, 4, Color("d0b98c"))
	elif typ == "kreuzung":
		for p: Array in [[48, 14, 8, 4], [20, 48, 9, 5], [48, 48, 10, 6], [76, 48, 9, 5], [48, 82, 8, 4]]:
			_ell(img, float(p[0]), float(p[1]), float(p[2]), float(p[3]), Color("d0b98c"))
	else:
		for p: Array in [[48, 20, 8, 4], [48, 50, 10, 5], [48, 74, 7, 4]]:
			_ell(img, float(p[0]), float(p[1]), float(p[2]), float(p[3]), Color("d0b98c"))
	# Kiesel
	for k: Array in [[34, 34, 4, 2.5], [62, 70, 4, 2.5], [36, 84, 3, 2], [60, 12, 3, 2]]:
		if typ == "kurve" and float(k[0]) < 48.0 and float(k[1]) < 48.0:
			continue
		if typ == "kreuzung" and ((float(k[0]) < 24.0 or float(k[0]) > 72.0) and (float(k[1]) < 24.0 or float(k[1]) > 72.0)):
			continue
		_ell(img, float(k[0]), float(k[1]), float(k[2]), float(k[3]), Color("f0e2c2"))


func _wege() -> void:
	for typ: String in ["gerade", "kurve", "kreuzung", "ende"]:
		var img: Image = _neu(96, 96, 2)
		_wegkachel(img, typ)
		_speichern(img, "wege/weg_%s.png" % typ)


# --- Ford F150 (oranger Pickup, zeigt nach rechts) --------------------------

func _fahrzeug() -> void:
	var img: Image = _neu(260, 120, 2)
	_schatten(img, 130, 108, 110, 9)
	# Pritsche links (Aufbau)
	_o_poly(img, PackedVector2Array([Vector2(16, 66), Vector2(110, 66), Vector2(110, 44), Vector2(22, 44)]), ORANGE_DUNKEL, 3.5)
	_rect(img, 24, 48, 104, 52, Color(1, 1, 1, 0.22))
	# Karosserie
	_o_rrect(img, 14, 60, 226, 38, 10, ORANGE, 4.0)
	# Kabine
	_o_poly(img, PackedVector2Array([Vector2(112, 62), Vector2(124, 30), Vector2(190, 30), Vector2(208, 62)]), ORANGE, 4.0)
	# Fenster
	_o_poly(img, PackedVector2Array([Vector2(124, 56), Vector2(132, 36), Vector2(156, 36), Vector2(156, 56)]), HIMMEL, 2.5)
	_o_poly(img, PackedVector2Array([Vector2(162, 56), Vector2(162, 36), Vector2(184, 36), Vector2(196, 56)]), HIMMEL, 2.5)
	_band(img, 130, 54, 136, 38, 4, Color(1, 1, 1, 0.5))
	# Motorhaube + Kühlergrill
	_rect(img, 208, 66, 236, 72, Color(1, 1, 1, 0.25))
	_o_rect(img, 236, 70, 246, 90, STEIN_DUNKEL, 2.5)
	_o_rrect(img, 234, 88, 16, 10, 4, STEIN_HELL, 2.5)
	# Rücklicht links
	_o_rrect(img, 8, 68, 9, 14, 3, DACH, 2.0)
	# Radkästen + Räder
	for wx: float in [66.0, 198.0]:
		_ell(img, wx, 96, 30, 22, Color("3f3630"))
		_o_ell(img, wx, 98, 22, 22, Color("2e2a28"), 3.0)
		_ell(img, wx, 98, 10, 10, STEIN)
		_ell(img, wx, 98, 4, 4, OUT)
	# Türgriff + Zierlinie
	_rect(img, 162, 74, 178, 79, HOLZ_TIEF)
	_rect(img, 26, 86, 228, 90, Color(0.45, 0.2, 0.08, 0.3))
	# Scheinwerfer
	_o_ell(img, 242, 76, 5, 6, Color("fff2b0"), 2.0)
	_speichern(img, "fahrzeuge/f150.png")


# --- Tiere ------------------------------------------------------------------

func _tiere() -> void:
	# Katze 140x120 (Blick nach vorn, sitzend)
	var img: Image = _neu(140, 120, 2)
	_schatten(img, 70, 114, 46, 7)
	# Schwanz (rechts hoch, geringelt)
	_streckenzug(img, PackedVector2Array([Vector2(92, 100), Vector2(116, 94), Vector2(126, 72), Vector2(116, 52)]), 17, OUT)
	_streckenzug(img, PackedVector2Array([Vector2(92, 100), Vector2(116, 94), Vector2(126, 72), Vector2(116, 52)]), 11, KATZE)
	for t: Array in [[114, 88, 8, 5], [124, 74, 8, 5], [122, 60, 8, 5]]:
		_ell(img, float(t[0]), float(t[1]), float(t[2]) + 6.0, float(t[3]) + 6.0, Color(0, 0, 0, 0))
	_o_ell(img, 115, 50, 8, 8, WEISS, 2.5)
	# Körper
	_o_ell(img, 66, 84, 34, 26, KATZE, 4.0)
	# Rückenstreifen
	for s: Array in [[78, 70, 12, 4], [88, 80, 12, 4], [88, 92, 10, 4]]:
		_ell(img, float(s[0]), float(s[1]), float(s[2]), float(s[3]), KATZE_DUNKEL)
	# Weiße Brust
	_ell(img, 56, 86, 16, 21, WEISS)
	# Vorderpfoten
	_o_rrect(img, 44, 96, 13, 17, 5, KATZE, 3.0)
	_o_rrect(img, 60, 96, 13, 17, 5, KATZE, 3.0)
	_rect(img, 47, 105, 57, 113, WEISS)
	_rect(img, 60, 105, 73, 113, WEISS)
	# Kopf
	_o_ell(img, 54, 48, 24, 22, KATZE, 4.0)
	# Ohren
	_o_poly(img, PackedVector2Array([Vector2(32, 34), Vector2(36, 10), Vector2(54, 28)]), KATZE, 3.5)
	_o_poly(img, PackedVector2Array([Vector2(58, 28), Vector2(76, 10), Vector2(78, 36)]), KATZE, 3.5)
	_poly(img, PackedVector2Array([Vector2(37, 30), Vector2(40, 17), Vector2(49, 27)]), ROSA)
	_poly(img, PackedVector2Array([Vector2(64, 27), Vector2(73, 17), Vector2(74, 31)]), ROSA)
	# Gesicht
	_ell(img, 54, 58, 15, 10, WEISS)
	_ell(img, 45, 46, 3.5, 4.5, OUT)
	_ell(img, 64, 46, 3.5, 4.5, OUT)
	_ell(img, 44, 44.5, 1.3, 1.5, WEISS)
	_ell(img, 63, 44.5, 1.3, 1.5, WEISS)
	_ell(img, 54, 53, 3, 2.2, Color("d97a8a"))
	_ell(img, 54, 58, 2, 3, KATZE_DUNKEL)
	# Schnurrhaare
	for w: Array in [[30, 54, 16, -3], [30, 59, 16, 2], [70, 54, 16, 3], [70, 59, 16, -2]]:
		_band(img, float(w[0]), float(w[1]), float(w[0]) + float(w[2]), float(w[1]) + float(w[3]), 1.6, Color("6b5a48"))
	# Stirnstreifen
	for s: Array in [[47, 30, 5, 3], [54, 28, 5, 3], [61, 30, 5, 3]]:
		_ell(img, float(s[0]), float(s[1]), float(s[2]), float(s[3]), KATZE_DUNKEL)
	_speichern(img, "tiere/katze.png")

	# Ziege 150x130
	img = _neu(150, 130, 2)
	_schatten(img, 76, 124, 54, 7)
	# Beine
	for lx: float in [38.0, 54.0, 86.0, 102.0]:
		_o_rrect(img, lx, 92, 12, 30, 5, CREME, 3.0)
		_rect(img, lx, 114, lx + 12, 122, Color("6b4a34"))
	# Körper
	_o_ell(img, 66, 76, 40, 26, CREME, 4.0)
	_ell(img, 74, 88, 28, 12, Color(0.85, 0.78, 0.66, 0.55))
	# Schwanz
	_o_ell(img, 26, 62, 8, 10, CREME, 3.0)
	# Hals + Kopf
	_o_ell(img, 108, 66, 18, 20, CREME, 3.5)
	_o_ell(img, 118, 56, 21, 19, CREME, 4.0)
	# Hörner
	_streckenzug(img, PackedVector2Array([Vector2(108, 40), Vector2(100, 24), Vector2(108, 12)]), 11, OUT)
	_streckenzug(img, PackedVector2Array([Vector2(108, 40), Vector2(100, 24), Vector2(108, 12)]), 6, Color("c9b48f"))
	_streckenzug(img, PackedVector2Array([Vector2(124, 38), Vector2(130, 22), Vector2(140, 16)]), 11, OUT)
	_streckenzug(img, PackedVector2Array([Vector2(124, 38), Vector2(130, 22), Vector2(140, 16)]), 6, Color("c9b48f"))
	# Ohren
	_o_ell(img, 98, 54, 9, 5, CREME, 2.5)
	_o_ell(img, 138, 52, 9, 5, CREME, 2.5)
	# Gesicht
	_ell(img, 124, 58, 4, 4.5, OUT)
	_ell(img, 123.5, 56.5, 1.3, 1.5, WEISS)
	_o_ell(img, 126, 64, 5, 4, ROSA, 2.0)
	# Ziegenbart
	_o_poly(img, PackedVector2Array([Vector2(114, 72), Vector2(122, 72), Vector2(118, 92)]), CREME, 2.5)
	# Glöckchen
	_band(img, 100, 82, 114, 86, 4, OUT)
	_o_ell(img, 110, 90, 6, 6, GELB, 2.5)
	_speichern(img, "tiere/ziege.png")

	# Ente 110x100
	img = _neu(110, 100, 2)
	_schatten(img, 54, 94, 38, 6)
	# Körper
	_o_ell(img, 50, 66, 34, 24, WEISS, 4.0)
	# Schwanzfedern
	_o_poly(img, PackedVector2Array([Vector2(22, 56), Vector2(6, 46), Vector2(26, 68)]), WEISS, 3.0)
	# Flügel
	_ell(img, 44, 64, 22, 13, Color("eadfca"))
	_streckenzug(img, PackedVector2Array([Vector2(28, 62), Vector2(42, 70), Vector2(58, 62)]), 4, Color("b9ab90"))
	# Hals + Kopf
	_o_ell(img, 70, 48, 16, 18, WEISS, 3.5)
	_o_ell(img, 78, 36, 17, 16, WEISS, 4.0)
	# Schnabel
	_o_poly(img, PackedVector2Array([Vector2(92, 34), Vector2(108, 40), Vector2(92, 46)]), Color("f2a03d"), 3.0)
	# Auge
	_ell(img, 80, 32, 2.8, 3.4, OUT)
	_ell(img, 79.3, 30.8, 1.1, 1.3, WEISS)
	# Füße
	_o_poly(img, PackedVector2Array([Vector2(40, 88), Vector2(58, 88), Vector2(52, 98), Vector2(44, 94)]), Color("f2a03d"), 2.5)
	_o_poly(img, PackedVector2Array([Vector2(58, 88), Vector2(76, 88), Vector2(70, 98), Vector2(62, 94)]), Color("f2a03d"), 2.5)
	_speichern(img, "tiere/ente.png")

	# Tier-Platzhalter 120x120
	img = _neu(120, 120, 2)
	_schatten(img, 62, 114, 42, 6)
	_o_rect(img, 42, 100, 54, 114, CREME, 3.0)
	_o_rect(img, 66, 100, 78, 114, CREME, 3.0)
	_o_ell(img, 60, 80, 34, 28, CREME, 4.0)
	_o_ell(img, 40, 30, 10, 12, CREME, 3.0)
	_o_ell(img, 80, 30, 10, 12, CREME, 3.0)
	_o_ell(img, 60, 46, 25, 23, CREME, 4.0)
	_ell(img, 51, 44, 3.4, 4.2, OUT)
	_ell(img, 69, 44, 3.4, 4.2, OUT)
	_ell(img, 50.3, 42.6, 1.2, 1.4, WEISS)
	_ell(img, 68.3, 42.6, 1.2, 1.4, WEISS)
	_o_ell(img, 60, 55, 6, 4.5, ROSA, 2.0)
	# Fragezeichen als Haarbüschel-Andeutung
	_streckenzug(img, PackedVector2Array([Vector2(96, 22), Vector2(104, 14), Vector2(112, 18), Vector2(108, 28), Vector2(104, 34)]), 16, OUT)
	_streckenzug(img, PackedVector2Array([Vector2(96, 22), Vector2(104, 14), Vector2(112, 18), Vector2(108, 28), Vector2(104, 34)]), 9, ORANGE)
	_ell(img, 104, 44, 6, 6, OUT)
	_ell(img, 104, 44, 3.5, 3.5, ORANGE)
	_speichern(img, "tiere/tier_platzhalter.png")

	# Zustands-Hinweise 48x48
	_hinweis("fressen")
	_hinweis("schlafen")
	_hinweis("spielen")
	_hinweis("arbeiten")

	# Schatten 110x36
	var sch: Image = _neu(110, 36, 1)
	for y: int in range(36):
		for x: int in range(110):
			var fx: float = (float(x) + 0.5 - 55.0) / 55.0
			var fy: float = (float(y) + 0.5 - 18.0) / 18.0
			var d: float = sqrt(fx * fx + fy * fy)
			if d < 1.0:
				var a: float = 0.30 * pow(1.0 - d, 1.4)
				_put(sch, x, y, Color(0.15, 0.12, 0.08, a))
	_speichern(sch, "tiere/schatten.png")


func _hinweis(art: String) -> void:
	var img: Image = _neu(48, 48, 2)
	_o_ell(img, 24, 24, 19, 19, CREME, 3.0)
	if art == "fressen":
		_o_ell(img, 24, 27, 12, 8, ORANGE, 2.5)
		_rect(img, 10, 20, 38, 25, ORANGE)
		_o_rect(img, 10, 18, 38, 23, HOLZ, 2.0)
		_ell(img, 20, 19, 3.5, 2.5, HOLZ_TIEF)
		_ell(img, 28, 19, 3.5, 2.5, HOLZ_TIEF)
	elif art == "schlafen":
		for z: Array in [[13, 12, 13, 4.0], [25, 26, 9, 2.6]]:
			var x: float = float(z[0])
			var y: float = float(z[1])
			var w: float = float(z[2])
			var d: float = float(z[3])
			_streckenzug(img, PackedVector2Array([Vector2(x, y), Vector2(x + w, y), Vector2(x, y + w), Vector2(x + w, y + w)]), d, Color("3f4f7a"))
	elif art == "spielen":
		_o_ell(img, 24, 24, 11, 11, ROSA, 2.5)
		_streckenzug(img, PackedVector2Array([Vector2(14, 25), Vector2(24, 20), Vector2(34, 24)]), 3.5, CREME)
		_ell(img, 18, 19, 2.5, 2.0, Color(1, 1, 1, 0.6))
	else:
		_band(img, 14, 35, 30, 19, 4, HOLZ_TIEF)
		_streckenzug(img, PackedVector2Array([Vector2(15, 20), Vector2(24, 11), Vector2(37, 15)]), 9, OUT)
		_streckenzug(img, PackedVector2Array([Vector2(15, 20), Vector2(24, 11), Vector2(37, 15)]), 4.5, STEIN)
	_speichern(img, "tiere/hinweis_%s.png" % art)


# --- Accessoires ------------------------------------------------------------

func _accessoires() -> void:
	var img: Image = _neu(72, 72, 2)
	_schatten(img, 36, 64, 26, 5, 0.18)
	# Rosette mit Bändern
	_o_poly(img, PackedVector2Array([Vector2(28, 52), Vector2(20, 68), Vector2(30, 64), Vector2(34, 56)]), DACH, 2.5)
	_o_poly(img, PackedVector2Array([Vector2(44, 52), Vector2(52, 68), Vector2(42, 64), Vector2(38, 56)]), DACH, 2.5)
	_o_ell(img, 36, 34, 24, 24, ORANGE, 4.0)
	_o_ell(img, 36, 34, 12, 12, CREME, 3.0)
	_ell(img, 36, 34, 5, 5, GELB)
	_ell(img, 28, 26, 8, 5, Color(1, 1, 1, 0.3))
	_speichern(img, "accessoires/platzhalter.png")
