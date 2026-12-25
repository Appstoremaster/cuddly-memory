extends Node2D
## [PLATZHALTER] für Accessoires ohne eigene Grafik-Szene (Agent 4).
## Wird an den Socket-Bone gehängt (Kopf, Rücken, Pfote) und bewegt sich mit der Animation mit.
## Sobald data/accessoires.json unter "grafik" eine echte Szene einträgt, wird diese statt dieses
## Platzhalters verwendet (siehe scripts/animals/tier.gd -> _accessoire_erzeugen).
## Ursprung (0,0) = Auflagepunkt am Socket. Warme Comic-Farben, weiche Kontur (docs/stil_leitfaden.md).

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")

## Socket-Slot, für den der Platzhalter gezeichnet wird: "kopf", "ruecken" oder "pfote".
@export var slot: String = "kopf"
## Füllfarbe (aus der Accessoire-ID abgeleitet, damit verschiedene Teile unterscheidbar sind).
@export var farbe: Color = Color("e8c56a")
## Akzentfarbe (Band, Schnalle, Riemen).
@export var akzent: Color = Color("c8553d")


func _draw() -> void:
	match slot:
		"kopf":
			_zeichne_kopf()
		"ruecken":
			_zeichne_ruecken()
		"pfote":
			_zeichne_pfote()
		_:
			_zeichne_kopf()


## Einfache Kopfbedeckung: Krempe, Krone, Band.
func _zeichne_kopf() -> void:
	CZ.zeichne(self, CZ.ellipse_punkte(Vector2(0.0, 0.0), 36.0, 11.0, 26), farbe, CZ.KONTUR, 3.0)
	var krone: PackedVector2Array = PackedVector2Array([
		Vector2(-19.0, -1.0), Vector2(-15.0, -15.0), Vector2(-6.0, -23.0),
		Vector2(6.0, -23.0), Vector2(15.0, -15.0), Vector2(19.0, -1.0),
	])
	CZ.zeichne(self, krone, farbe.lightened(0.18), CZ.KONTUR, 2.9)
	var band: PackedVector2Array = PackedVector2Array([
		Vector2(-17.5, -2.0), Vector2(-15.5, -10.0), Vector2(15.5, -10.0), Vector2(17.5, -2.0),
	])
	CZ.zeichne(self, band, akzent, CZ.KONTUR, 2.2)
	CZ.zeichne_glanz(self, Vector2(-7.0, -16.0), 5.0, 2.6, 0.35, -0.4)


## Einfacher Rucksack/Beutel mit Klappe, Schnalle und Riemen (Auflagepunkt unten).
func _zeichne_ruecken() -> void:
	var mitte: Vector2 = Vector2(0.0, -22.0)
	CZ.zeichne(self, CZ.ellipse_punkte(mitte, 22.0, 24.0, 26), farbe, CZ.KONTUR, 3.0)
	var klappe: PackedVector2Array = CZ.rechteck_punkte(Rect2(-17.0, -28.0, 34.0, 15.0), 6.0, 3)
	CZ.zeichne(self, klappe, farbe.darkened(0.14), CZ.KONTUR, 2.4)
	CZ.zeichne(self, CZ.ellipse_punkte(Vector2(0.0, -16.0), 5.0, 5.0, 14), akzent, CZ.KONTUR, 2.2)
	CZ.zeichne_glanz(self, Vector2(-8.0, -38.0), 6.0, 3.0, 0.3, -0.35)
	# Riemen zum Rücken
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(-11.0, -2.0), Vector2(-14.0, 8.0)]), farbe.darkened(0.3), 5.0)
	CZ.zeichne_linie(self, PackedVector2Array([Vector2(11.0, -2.0), Vector2(14.0, 8.0)]), farbe.darkened(0.3), 5.0)


## Einfaches Pfotenband mit kleiner Schnalle.
func _zeichne_pfote() -> void:
	CZ.zeichne(self, CZ.ellipse_punkte(Vector2(0.0, 0.0), 17.0, 9.0, 22), farbe, CZ.KONTUR, 2.8)
	CZ.zeichne(self, CZ.ellipse_punkte(Vector2(0.0, -1.0), 7.5, 4.0, 16), akzent, CZ.KONTUR, 1.8)
	CZ.zeichne_glanz(self, Vector2(-6.0, -3.0), 4.0, 1.6, 0.3, -0.2)
