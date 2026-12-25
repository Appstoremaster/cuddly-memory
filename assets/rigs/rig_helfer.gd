extends RefCounted
## Helfer für Skelett-Rigs (Agent 2): Polygon2D-Körperteile mit Line2D-Kontur an Bones hängen.

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")


## Hängt ein gefülltes Polygon (Polygon2D) mit Konturlinie (Line2D als Kind) an einen Bone.
static func teil(bone: Bone2D, punkte: PackedVector2Array, fuellung: Color, kontur: Color = CZ.KONTUR, breite: float = 3.0, name: String = "") -> Polygon2D:
	var poly: Polygon2D = Polygon2D.new()
	if name != "":
		poly.name = name
	poly.polygon = punkte
	poly.color = fuellung
	if breite > 0.0 and kontur.a > 0.0:
		var linie: Line2D = Line2D.new()
		linie.name = "Kontur"
		linie.points = punkte
		linie.closed = true
		linie.default_color = kontur
		linie.width = breite
		linie.antialiased = true
		linie.joint_mode = Line2D.LINE_JOINT_ROUND
		linie.begin_cap_mode = Line2D.LINE_CAP_ROUND
		linie.end_cap_mode = Line2D.LINE_CAP_ROUND
		poly.add_child(linie)
	bone.add_child(poly)
	return poly


## Farbe ohne Kontur (Glanz, Streifen, Schattierungen). alpha multipliziert die Deckkraft (0..1).
static func fleck(bone: Bone2D, punkte: PackedVector2Array, fuellung: Color, alpha: float = 1.0) -> Polygon2D:
	return teil(bone, punkte, Color(fuellung.r, fuellung.g, fuellung.b, fuellung.a * alpha), Color(0, 0, 0, 0), 0.0)


## Offene Konturlinie direkt am Bone (z. B. Mund, Schnurrhaare).
static func linie(bone: Bone2D, punkte: PackedVector2Array, farbe: Color = CZ.KONTUR, breite: float = 2.0) -> Line2D:
	var linie_knoten: Line2D = Line2D.new()
	linie_knoten.points = punkte
	linie_knoten.default_color = farbe
	linie_knoten.width = breite
	linie_knoten.antialiased = true
	linie_knoten.joint_mode = Line2D.LINE_JOINT_ROUND
	linie_knoten.begin_cap_mode = Line2D.LINE_CAP_ROUND
	linie_knoten.end_cap_mode = Line2D.LINE_CAP_ROUND
	bone.add_child(linie_knoten)
	return linie_knoten


## Erstellt einen Bone2D mit fester Länge (kein Skin-Mesh nötig) und hängt ihn an eltern.
static func bone(eltern: Node2D, bone_name: String, position: Vector2) -> Bone2D:
	var b: Bone2D = Bone2D.new()
	b.name = bone_name
	b.set_autocalculate_length_and_angle(false)
	b.set_length(24.0)
	b.position = position
	b.rest = Transform2D(0.0, position)
	eltern.add_child(b)
	return b


## Fügt eine Wertspur (z. B. "Skelett/rumpf/kopf:rotation") mit kubischer Interpolation hinzu.
static func spur(animation: Animation, pfad: String, punkte: Array) -> void:
	var idx: int = animation.add_track(Animation.TYPE_VALUE)
	animation.track_set_path(idx, NodePath(pfad))
	animation.track_set_interpolation_type(idx, Animation.INTERPOLATION_CUBIC)
	for schluessel: Array in punkte:
		animation.track_insert_key(idx, float(schluessel[0]), schluessel[1])


## AnimationPlayer mit leerer Bibliothek anlegen.
static func animationsspieler_anlegen(eltern: Node) -> AnimationPlayer:
	var spieler: AnimationPlayer = AnimationPlayer.new()
	spieler.name = "Animation"
	eltern.add_child(spieler)
	spieler.add_animation_library("", AnimationLibrary.new())
	return spieler


## Verschiebt alle Punkte um einen Versatz (für Koordinaten aus der Tier-Mitte).
static func verschoben(punkte: PackedVector2Array, versatz: Vector2) -> PackedVector2Array:
	var ergebnis: PackedVector2Array = PackedVector2Array()
	for punkt: Vector2 in punkte:
		ergebnis.append(punkt + versatz)
	return ergebnis
