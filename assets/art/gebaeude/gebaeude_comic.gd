extends Node2D
## Vektor-Comic-Gebäude in 3/4-Ansicht (Agent 2, Stiltest).
## Ursprung (0,0) = Fußpunkt (Bodenkontakt in der Mitte der Frontfassade).
## Sichtbar sind immer Dachfläche UND Frontfassade.

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")

@export var art: String = "farmhaus"


func _draw() -> void:
	match art:
		"stall":
			_stall()
		_:
			_farmhaus()


# --- Farmhaus ---------------------------------------------------------------

func _farmhaus() -> void:
	CZ.zeichne_schatten(self, Vector2(16.0, 5.0), 190.0, 31.0, 1.0)

	# Schornstein (liegt hinter dem Dach)
	var schornstein: PackedVector2Array = CZ.rechteck_punkte(Rect2(68.0, -272.0, 36.0, 76.0), 4.0, 2)
	CZ.zeichne(self, schornstein, Color("ad6650"), CZ.KONTUR, 3.2)
	for reihe: int in 3:
		var y: float = -258.0 + float(reihe) * 18.0
		CZ.zeichne_linie(self, PackedVector2Array([Vector2(70.0, y), Vector2(102.0, y)]), Color(0.35, 0.18, 0.12, 0.45), 2.0)
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(86.0, -260.0), Vector2(86.0, -228.0)]), Color(0.35, 0.18, 0.12, 0.45), 2.0)
	var kappe: PackedVector2Array = CZ.rechteck_punkte(Rect2(62.0, -280.0, 48.0, 12.0), 5.0, 3)
	CZ.zeichne(self, kappe, Color("956350"), CZ.KONTUR, 3.0)

	# Frontfassade (Putz)
	var wand: PackedVector2Array = CZ.rechteck_punkte(Rect2(-150.0, -118.0, 300.0, 118.0), 8.0, 4)
	CZ.zeichne(self, wand, Color("f6e8ca"), CZ.KONTUR, 3.6)
	# Weiche Verschattung rechts unten
	draw_colored_polygon(CZ.rechteck_punkte(Rect2(86.0, -110.0, 58.0, 104.0), 6.0, 3), Color(0.35, 0.22, 0.14, 0.08))
	draw_colored_polygon(CZ.rechteck_punkte(Rect2(-146.0, -30.0, 292.0, 24.0), 4.0, 3), Color(0.35, 0.22, 0.14, 0.07))

	# Fachwerk-Balken
	_balken(Rect2(-150.0, -118.0, 300.0, 15.0), Color("7a4a2c"))
	_balken(Rect2(-148.0, -118.0, 16.0, 118.0), Color("7a4a2c"))
	_balken(Rect2(132.0, -118.0, 16.0, 118.0), Color("7a4a2c"))
	_balken(Rect2(-148.0, -14.0, 298.0, 14.0), Color("7a4a2c"))
	_balken(Rect2(-16.0, -106.0, 14.0, 94.0), Color("7a4a2c"))

	# Fenster links mit Blumenkasten
	_fenster(Rect2(-122.0, -94.0, 70.0, 58.0))
	_blumenkasten(Rect2(-124.0, -38.0, 74.0, 15.0))

	# Tür mit Rahmen, Planken und Knauf
	var tuer_rahmen: PackedVector2Array = CZ.rechteck_punkte(Rect2(34.0, -106.0, 78.0, 106.0), 26.0, 5)
	CZ.zeichne(self, tuer_rahmen, Color("fff2d8"), CZ.KONTUR, 3.4)
	var tuer: PackedVector2Array = CZ.rechteck_punkte(Rect2(42.0, -98.0, 62.0, 98.0), 20.0, 5)
	CZ.zeichne(self, tuer, Color("9c5a32"), CZ.KONTUR, 3.2)
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(62.0, -72.0), Vector2(62.0, -2.0)]), Color(0.33, 0.18, 0.1, 0.55), 2.2)
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(84.0, -72.0), Vector2(84.0, -2.0)]), Color(0.33, 0.18, 0.1, 0.55), 2.2)
	CZ.zeichne(self, CZ.ellipse_punkte(Vector2(92.0, -48.0), 5.0, 5.0, 14), Color("f2c14e"), CZ.KONTUR, 2.2)
	CZ.zeichne_glanz(self, Vector2(90.4, -49.8), 1.6, 1.4, 0.6)
	# Trittstein vor der Tür
	CZ.zeichne(self, CZ.ellipse_punkte(Vector2(74.0, 4.0), 46.0, 10.0, 22), Color("d9c7a2"), CZ.KONTUR, 2.8)

	# Dachschatten auf der Wand unter der Traufe
	draw_colored_polygon(PackedVector2Array([Vector2(-150.0, -103.0), Vector2(150.0, -103.0), Vector2(150.0, -88.0), Vector2(-150.0, -88.0)]), Color(0.3, 0.2, 0.13, 0.10))

	# Dachfläche (Traufe unten, First oben)
	var dach: PackedVector2Array = PackedVector2Array([
		Vector2(-178.0, -108.0), Vector2(178.0, -108.0), Vector2(112.0, -252.0), Vector2(-112.0, -252.0),
	])
	CZ.zeichne(self, dach, Color("d67c5e"), CZ.KONTUR, 3.8)
	# Lichtseite links oben
	draw_colored_polygon(PackedVector2Array([Vector2(-170.0, -112.0), Vector2(-132.0, -112.0), Vector2(-82.0, -250.0), Vector2(-108.0, -250.0)]), Color(1.0, 0.95, 0.82, 0.11))
	# Schattenseite rechts
	draw_colored_polygon(PackedVector2Array([Vector2(128.0, -112.0), Vector2(172.0, -112.0), Vector2(109.0, -250.0), Vector2(84.0, -250.0)]), Color(0.25, 0.12, 0.08, 0.10))
	# Ziegelreihen (Schuppenmuster)
	_ziegelreihen(Vector2(-178.0, -108.0), Vector2(178.0, -108.0), Vector2(-112.0, -252.0), Vector2(112.0, -252.0), 4, 12, Color("b15c45"), 2.8)
	# Traufe (helle Kante)
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(-180.0, -107.0), Vector2(180.0, -107.0)]), Color("e9b197"), 5.0)
	# Firstziegel
	var first: PackedVector2Array = CZ.rechteck_punkte(Rect2(-122.0, -262.0, 244.0, 15.0), 7.0, 4)
	CZ.zeichne(self, first, Color("e9a084"), CZ.KONTUR, 3.2)
	CZ.zeichne_glanz(self, Vector2(-40.0, -258.0), 56.0, 2.6, 0.3)

	# Schornsteinrauch
	_rauch(Vector2(98.0, -292.0))

	# Warmes Licht an der Tür
	draw_colored_polygon(CZ.ellipse_punkte(Vector2(74.0, -108.0), 10.0, 6.0, 14), Color(1.0, 0.85, 0.4, 0.35))


func _fenster(rechteck: Rect2) -> void:
	var rahmen: PackedVector2Array = CZ.rechteck_punkte(rechteck, 7.0, 3)
	CZ.zeichne(self, rahmen, Color("fff4dc"), CZ.KONTUR, 3.2)
	var glas: PackedVector2Array = CZ.rechteck_punkte(Rect2(rechteck.position + Vector2(7.0, 7.0), rechteck.size - Vector2(14.0, 14.0)), 4.0, 3)
	CZ.zeichne(self, glas, Color("9ed2e4"), CZ.KONTUR, 2.4)
	# Glasreflexion
	var glas_innen: Rect2 = Rect2(rechteck.position + Vector2(7.0, 7.0), rechteck.size - Vector2(14.0, 14.0))
	draw_colored_polygon(PackedVector2Array([
		Vector2(glas_innen.position.x + 6.0, glas_innen.position.y + glas_innen.size.y - 4.0),
		Vector2(glas_innen.position.x + 22.0, glas_innen.position.y + 4.0),
		Vector2(glas_innen.position.x + 32.0, glas_innen.position.y + 4.0),
		Vector2(glas_innen.position.x + 16.0, glas_innen.position.y + glas_innen.size.y - 4.0),
	]), Color(1.0, 1.0, 1.0, 0.35))
	# Sprossen
	var mitte: Vector2 = rechteck.position + rechteck.size * 0.5
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(mitte.x, rechteck.position.y + 5.0), Vector2(mitte.x, rechteck.end.y - 5.0)]), Color("7a4a2c"), 4.4)
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(rechteck.position.x + 5.0, mitte.y), Vector2(rechteck.end.x - 5.0, mitte.y)]), Color("7a4a2c"), 4.4)
	# Fensterbank
	var bank: PackedVector2Array = CZ.rechteck_punkte(Rect2(rechteck.position.x - 6.0, rechteck.end.y - 2.0, rechteck.size.x + 12.0, 9.0), 4.0, 3)
	CZ.zeichne(self, bank, Color("e6d2a8"), CZ.KONTUR, 2.8)


func _blumenkasten(rechteck: Rect2) -> void:
	# Blätter
	for i: int in 3:
		var x: float = rechteck.position.x + 14.0 + float(i) * 22.0
		CZ.zeichne(self, CZ.ellipse_punkte(Vector2(x, rechteck.position.y - 2.0), 12.0, 8.0, 14), Color("63a84a"), Color("35512a"), 2.0)
	# Kasten
	var kasten: PackedVector2Array = CZ.rechteck_punkte(rechteck, 5.0, 3)
	CZ.zeichne(self, kasten, Color("8a5432"), CZ.KONTUR, 2.8)
	CZ.zeichne_glanz(self, Vector2(rechteck.position.x + 20.0, rechteck.position.y + 4.0), 12.0, 2.0, 0.22)
	# Blüten
	var farben: Array[Color] = [Color("e4574a"), Color("f7d24a"), Color("f49ab5"), Color("fffdf5")]
	for i: int in 4:
		var mitte: Vector2 = Vector2(rechteck.position.x + 10.0 + float(i) * 18.0, rechteck.position.y - 7.0)
		CZ.zeichne(self, CZ.ellipse_punkte(mitte, 4.6, 4.0, 12), farben[i], Color("7a4a3a"), 1.6)
		draw_colored_polygon(CZ.ellipse_punkte(mitte, 1.8, 1.6, 8), Color("f2b33d"))


func _balken(rechteck: Rect2, farbe: Color) -> void:
	var punkte: PackedVector2Array = CZ.rechteck_punkte(rechteck, 3.0, 2)
	CZ.zeichne(self, punkte, farbe, CZ.KONTUR, 2.8)


func _ziegelreihen(links_unten: Vector2, rechts_unten: Vector2, links_oben: Vector2, rechts_oben: Vector2, reihen: int, fliesen: int, farbe: Color, breite: float = 2.8) -> void:
	for r: int in reihen:
		var ty: float = (float(r) + 1.0) / float(reihen)
		var links: Vector2 = links_unten.lerp(links_oben, ty)
		var rechts: Vector2 = rechts_unten.lerp(rechts_oben, ty)
		var breite_zeile: float = rechts.x - links.x
		var tw: float = breite_zeile / float(fliesen)
		var start: float = 0.0 if r % 2 == 0 else -0.5
		var i: float = start
		while i < float(fliesen):
			var cx: float = links.x + (i + 0.5) * tw
			if cx - tw * 0.5 >= links.x + 2.0 and cx + tw * 0.5 <= rechts.x - 2.0:
				var bogen: PackedVector2Array = CZ.bogen_punkte(Vector2(cx, links.y), tw * 0.5, tw * 0.36, 0.0, PI, 8)
				CZ.zeichne_linie(self, bogen, farbe, breite)
				CZ.zeichne_linie(self, CZ.bogen_punkte(Vector2(cx - 1.0, links.y + 1.4), tw * 0.3, tw * 0.2, 0.25, PI * 0.75, 6), Color(1.0, 0.92, 0.8, 0.22), 1.8)
			i += 1.0


func _rauch(start: Vector2) -> void:
	var wolken: Array[Vector3] = [
		Vector3(0.0, 0.0, 12.0), Vector3(16.0, -22.0, 15.0), Vector3(34.0, -46.0, 18.0), Vector3(52.0, -72.0, 21.0),
	]
	var alpha_werte: Array[float] = [0.62, 0.48, 0.34, 0.22]
	for i: int in wolken.size():
		var w: Vector3 = wolken[i]
		var mitte: Vector2 = start + Vector2(w.x, w.y)
		draw_colored_polygon(CZ.ellipse_punkte(mitte, w.z * 1.15, w.z * 0.82, 20), Color(1.0, 0.98, 0.93, alpha_werte[i]))
		draw_colored_polygon(CZ.ellipse_punkte(mitte + Vector2(-w.z * 0.28, -w.z * 0.2), w.z * 0.5, w.z * 0.34, 16), Color(1.0, 1.0, 1.0, alpha_werte[i] * 0.6))


# --- Stall ------------------------------------------------------------------

func _stall() -> void:
	CZ.zeichne_schatten(self, Vector2(14.0, 5.0), 176.0, 29.0, 1.0)

	# Holzwand (Planken)
	var wand: PackedVector2Array = CZ.rechteck_punkte(Rect2(-135.0, -112.0, 270.0, 112.0), 6.0, 4)
	CZ.zeichne(self, wand, Color("b57b56"), CZ.KONTUR, 3.6)
	var plank_x: float = -124.0
	var plank_index: int = 0
	while plank_x < 126.0:
		if plank_index % 2 == 0:
			draw_colored_polygon(CZ.rechteck_punkte(Rect2(plank_x, -110.0, 20.0, 108.0), 2.0, 2), Color(1.0, 0.92, 0.78, 0.08))
		CZ.zeichne_linie(self, PackedVector2Array([Vector2(plank_x + 22.0, -108.0), Vector2(plank_x + 22.0, -3.0)]), Color(0.45, 0.24, 0.12, 0.55), 2.2)
		plank_x += 22.0
		plank_index += 1
	# Eckpfosten und Rähm
	_balken(Rect2(-135.0, -112.0, 18.0, 112.0), Color("7a4a2c"))
	_balken(Rect2(117.0, -112.0, 18.0, 112.0), Color("7a4a2c"))
	_balken(Rect2(-135.0, -112.0, 270.0, 16.0), Color("7a4a2c"))
	_balken(Rect2(-135.0, -14.0, 270.0, 14.0), Color("8a5432"))

	# Kleines Fenster links
	_fenster(Rect2(-114.0, -84.0, 40.0, 36.0))

	# Scheunentor mit weißem Rahmen und Kreuzen
	var rahmen: PackedVector2Array = CZ.rechteck_punkte(Rect2(-64.0, -102.0, 128.0, 102.0), 7.0, 3)
	CZ.zeichne(self, rahmen, Color("f6ead0"), CZ.KONTUR, 3.4)
	var tor: PackedVector2Array = CZ.rechteck_punkte(Rect2(-53.0, -91.0, 106.0, 91.0), 4.0, 3)
	CZ.zeichne(self, tor, Color("96603e"), CZ.KONTUR, 3.0)
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(0.0, -89.0), Vector2(0.0, -2.0)]), Color(0.3, 0.16, 0.09, 0.7), 3.0)
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(-48.0, -84.0), Vector2(48.0, -6.0)]), Color("6b3719"), 7.0)
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(48.0, -84.0), Vector2(-48.0, -6.0)]), Color("6b3719"), 7.0)
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(-51.0, -62.0), Vector2(51.0, -62.0)]), Color("6b3719"), 5.0)
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(-51.0, -28.0), Vector2(51.0, -28.0)]), Color("6b3719"), 5.0)
	CZ.zeichne(self, CZ.ellipse_punkte(Vector2(-8.0, -46.0), 3.6, 3.6, 12), Color("f2c14e"), CZ.KONTUR, 1.8)
	CZ.zeichne(self, CZ.ellipse_punkte(Vector2(8.0, -46.0), 3.6, 3.6, 12), Color("f2c14e"), CZ.KONTUR, 1.8)

	# Heuluke über dem Tor
	var luke: PackedVector2Array = CZ.rechteck_punkte(Rect2(-26.0, -110.0, 52.0, 26.0), 6.0, 3)
	CZ.zeichne(self, luke, Color("3f2a1c"), CZ.KONTUR, 2.8)
	for i: int in 3:
		var hx: float = -14.0 + float(i) * 14.0
		CZ.zeichne(self, CZ.ellipse_punkte(Vector2(hx, -85.0), 10.0, 7.0, 14), Color("edc65e"), CZ.KONTUR, 2.2)
	CZ.zeichne_linie(self, CZ.bezier_punkte(Vector2(-6.0, -88.0), Vector2(-8.0, -96.0), Vector2(-2.0, -100.0), Vector2(2.0, -102.0), 6), Color("b98f3a"), 2.4)

	# Traufschatten und Zierbrett
	draw_colored_polygon(PackedVector2Array([Vector2(-135.0, -97.0), Vector2(135.0, -97.0), Vector2(135.0, -84.0), Vector2(-135.0, -84.0)]), Color(0.3, 0.2, 0.13, 0.10))
	var zierbrett: PackedVector2Array = CZ.rechteck_punkte(Rect2(-140.0, -126.0, 280.0, 14.0), 5.0, 3)
	CZ.zeichne(self, zierbrett, Color("f3e2c0"), CZ.KONTUR, 3.0)

	# Dachfläche
	var dach: PackedVector2Array = PackedVector2Array([
		Vector2(-162.0, -120.0), Vector2(162.0, -120.0), Vector2(92.0, -232.0), Vector2(-92.0, -232.0),
	])
	CZ.zeichne(self, dach, Color("c96e56"), CZ.KONTUR, 3.8)
	draw_colored_polygon(PackedVector2Array([Vector2(-154.0, -124.0), Vector2(-118.0, -124.0), Vector2(-66.0, -230.0), Vector2(-88.0, -230.0)]), Color(1.0, 0.95, 0.82, 0.10))
	draw_colored_polygon(PackedVector2Array([Vector2(116.0, -124.0), Vector2(156.0, -124.0), Vector2(89.0, -230.0), Vector2(68.0, -230.0)]), Color(0.25, 0.12, 0.08, 0.10))
	_ziegelreihen(Vector2(-162.0, -120.0), Vector2(162.0, -120.0), Vector2(-92.0, -232.0), Vector2(92.0, -232.0), 4, 10, Color("a65742"), 2.8)
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(-164.0, -119.0), Vector2(164.0, -119.0)]), Color("e6a68e"), 5.0)
	var first: PackedVector2Array = CZ.rechteck_punkte(Rect2(-100.0, -242.0, 200.0, 14.0), 7.0, 4)
	CZ.zeichne(self, first, Color("e09377"), CZ.KONTUR, 3.2)
	CZ.zeichne_glanz(self, Vector2(-30.0, -238.0), 44.0, 2.4, 0.28)

	# Wetterfahne
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(0.0, -242.0), Vector2(0.0, -282.0)]), CZ.KONTUR, 4.2)
	var pfeil: PackedVector2Array = PackedVector2Array([Vector2(-24.0, -272.0), Vector2(4.0, -281.0), Vector2(26.0, -272.0), Vector2(4.0, -263.0)])
	CZ.zeichne(self, pfeil, Color("f2c14e"), CZ.KONTUR, 2.6)
	CZ.zeichne(self, CZ.ellipse_punkte(Vector2(0.0, -288.0), 5.5, 5.5, 14), Color("f2c14e"), CZ.KONTUR, 2.4)
