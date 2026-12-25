extends Node2D
## Blumenbeet/Blumenstock in 3/4-Ansicht (Agent 2, Stiltest). Ursprung = Fußpunkt.

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")

@export var variante: int = 0
@export var groesse: float = 1.0


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(groesse, groesse))
	CZ.zeichne_schatten(self, Vector2(2.0, 2.0), 22.0, 7.0, 0.7)
	var farben: Array[Color] = [Color("fffdf5"), Color("f7d24a"), Color("f49ab5"), Color("f08a6a"), Color("b9a0e8")]
	var farbe: Color = farben[variante % farben.size()]
	var blueten_rand: Color = Color("94724e") if (variante % farben.size()) <= 1 else Color(farbe.darkened(0.38), 1.0)
	var mitte_farbe: Color = Color("f2b33d") if variante % farben.size() != 1 else Color("e98a3a")
	# Blätter
	for i: int in 3:
		var winkel: float = -0.9 + float(i) * 0.9
		var basis: Vector2 = Vector2(float(i - 1) * 7.0, -6.0)
		var blatt_mitte: Vector2 = basis + Vector2(sin(winkel) * 10.0, -8.0)
		var blatt: PackedVector2Array = CZ.ellipse_punkte(blatt_mitte, 13.0, 5.0, 14, winkel - 0.5)
		CZ.zeichne(self, blatt, Color("63a84a"), Color("35512a"), 2.2)
		CZ.zeichne_linie(self, PackedVector2Array([basis + Vector2(0.0, -2.0), blatt_mitte + Vector2(sin(winkel) * 6.0, -3.0)]), Color(0.18, 0.3, 0.14, 0.6), 1.8)
	# Zwei Blüten
	for b: int in 2:
		var mitte: Vector2 = Vector2(-12.0 + float(b) * 24.0, -36.0 - float(b % 2) * 8.0)
		var r: float = 8.5 if b == 0 else 7.0
		var stiel: PackedVector2Array = CZ.bezier_punkte(Vector2(-9.0 + float(b) * 18.0, 0.0), Vector2(-12.0 + float(b) * 22.0, -14.0), mitte + Vector2(0.0, 12.0), mitte, 8)
		CZ.zeichne_linie(self, stiel, Color("4e8a3d"), 3.2)
		for k: int in 6:
			var winkel: float = TAU * float(k) / 6.0 - PI * 0.5
			var bluete: Vector2 = mitte + Vector2(cos(winkel), sin(winkel)) * r * 0.72
			CZ.zeichne(self, CZ.ellipse_punkte(bluete, r * 0.62, r * 0.48, 14, winkel), farbe, blueten_rand, 2.0)
		CZ.zeichne(self, CZ.ellipse_punkte(mitte, r * 0.5, r * 0.5, 14), mitte_farbe, Color("8a5a2a"), 1.8)
		CZ.zeichne_glanz(self, mitte + Vector2(-r * 0.16, -r * 0.18), r * 0.18, r * 0.14, 0.5)
