extends Node2D
## Katzen-Skelett-Rig (Agent 2): Skeleton2D + Bone2D + Polygon2D-Körperteile (transparent, ohne Hintergrund).
## Socket-Bones: socket_kopf, socket_ruecken, socket_pfote. Accessoires hängen als Kind am Socket-Bone
## und wandern mit der Animation mit.
## Ursprung (0,0) = Fußpunkt zwischen den Pfoten. Die Katze schaut nach rechts.

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")
const RH = preload("res://assets/rigs/rig_helfer.gd")

const ORANGE: Color = Color("f2a34e")
const ORANGE_DUNKEL: Color = Color("e18f3d")
const ORANGE_HELL: Color = Color("ee9c46")
const STREIFEN: Color = Color("d9822b")
const TAIL_STREIFEN: Color = Color("c96f26")
const CREME: Color = Color("fff1d6")
const CREME_DUNKEL: Color = Color("eeddb8")
const INNENOHR: Color = Color("f6b7a8")
const NASE: Color = Color("d9645a")
const AUGE: Color = Color("2f1b12")

const SOCKET_PFADE: Dictionary = {
	"socket_kopf": "Skelett/rumpf/kopf/socket_kopf",
	"socket_ruecken": "Skelett/rumpf/socket_ruecken",
	"socket_pfote": "Skelett/rumpf/bein_vo_n/socket_pfote",
}

## Startanimation: "stehen" (Idle) oder "laufen".
@export var start_animation: String = "stehen"
## Animation automatisch starten.
@export var animation_laeuft: bool = true

var _skelett: Skeleton2D
var _spieler: AnimationPlayer


func _ready() -> void:
	_aufbauen()
	_animationen_anlegen()
	if animation_laeuft and _spieler.has_animation(start_animation):
		_spieler.play(start_animation)


## Liefert den Socket-Bone (z. B. "socket_kopf"), an den ein Accessoire gehängt wird.
func socket(socket_name: String) -> Bone2D:
	var pfad: String = str(SOCKET_PFADE.get(socket_name, ""))
	if pfad == "" or not has_node(pfad):
		return null
	return get_node(pfad) as Bone2D


func animationsspieler() -> AnimationPlayer:
	return _spieler


# --- Aufbau ----------------------------------------------------------------

func _bone(eltern: Node2D, bone_name: String, position: Vector2) -> Bone2D:
	var bone: Bone2D = Bone2D.new()
	bone.name = bone_name
	# Kein Skin-Mesh: Länge/Winkel fest setzen, damit Godot keine Bone-Kinder erwartet.
	bone.set_autocalculate_length_and_angle(false)
	bone.set_length(24.0)
	bone.position = position
	bone.rest = Transform2D(0.0, position)
	eltern.add_child(bone)
	return bone


func _aufbauen() -> void:
	_skelett = Skeleton2D.new()
	_skelett.name = "Skelett"
	add_child(_skelett)
	# Wurzel-Bone sitzt in der Körpermitte (Hüfte/Rumpf).
	var rumpf: Bone2D = _bone(_skelett, "rumpf", Vector2(0.0, -52.0))

	# --- Hintere Beine (werden zuerst gezeichnet, also hinter dem Körper) ---
	var bein_hi_f: Bone2D = _bone(rumpf, "bein_hi_f", Vector2(-10.0, 14.0))
	RH.teil(bein_hi_f, CZ.ellipse_punkte(Vector2(0.0, 4.0), 15.0, 17.0, 20), ORANGE_DUNKEL, CZ.KONTUR, 3.0)
	RH.teil(bein_hi_f, CZ.rechteck_punkte(Rect2(-6.0, 12.0, 13.0, 25.0), 5.5, 3), ORANGE_DUNKEL, CZ.KONTUR, 3.0)
	RH.teil(bein_hi_f, CZ.ellipse_punkte(Vector2(3.0, 34.0), 10.0, 6.0, 16), CREME_DUNKEL, CZ.KONTUR, 2.8)

	var bein_vo_f: Bone2D = _bone(rumpf, "bein_vo_f", Vector2(34.0, 14.0))
	RH.teil(bein_vo_f, CZ.rechteck_punkte(Rect2(-7.0, -6.0, 15.0, 40.0), 7.0, 3), ORANGE_DUNKEL, CZ.KONTUR, 3.0)
	RH.teil(bein_vo_f, CZ.ellipse_punkte(Vector2(3.0, 33.0), 10.0, 6.0, 16), CREME_DUNKEL, CZ.KONTUR, 2.8)

	# --- Schwanz (hinter dem Körper, zwei Bones für geschwungenes Wedeln) ---
	var schwanz1: Bone2D = _bone(rumpf, "schwanz1", Vector2(-42.0, -8.0))
	var schwanz_teil1: PackedVector2Array = PackedVector2Array([
		Vector2(8.0, 3.0), Vector2(-8.0, 5.0), Vector2(-24.0, -2.0), Vector2(-34.0, -18.0), Vector2(-30.0, -30.0),
		Vector2(-20.0, -26.0), Vector2(-13.0, -12.0), Vector2(2.0, -7.0),
	])
	RH.teil(schwanz1, schwanz_teil1, ORANGE, CZ.KONTUR, 3.0, "Schwanz1")
	var schwanz2: Bone2D = _bone(schwanz1, "schwanz2", Vector2(-26.0, -26.0))
	var schwanz_teil2: PackedVector2Array = PackedVector2Array([
		Vector2(-6.0, 8.0), Vector2(-16.0, -4.0), Vector2(-14.0, -22.0), Vector2(-2.0, -36.0), Vector2(10.0, -34.0),
		Vector2(8.0, -22.0), Vector2(10.0, -8.0), Vector2(8.0, 4.0),
	])
	RH.teil(schwanz2, schwanz_teil2, ORANGE, CZ.KONTUR, 3.0, "Schwanz2")
	RH.fleck(schwanz2, CZ.ellipse_punkte(Vector2(-5.0, -17.0), 3.2, 8.0, 12, 0.3), TAIL_STREIFEN)
	RH.teil(schwanz2, CZ.ellipse_punkte(Vector2(2.0, -28.0), 7.5, 9.0, 16, -0.4), CREME, CZ.KONTUR, 2.8)

	# --- Körper ---
	RH.teil(rumpf, CZ.ellipse_punkte(Vector2(0.0, 0.0), 46.0, 30.0, 34, -0.07), ORANGE, CZ.KONTUR, 3.2, "Koerper")
	RH.teil(rumpf, CZ.ellipse_punkte(Vector2(16.0, 12.0), 24.0, 17.0, 26), CREME, CZ.KONTUR, 2.8, "Bauch")
	RH.fleck(rumpf, CZ.ellipse_punkte(Vector2(-27.0, -19.0), 9.0, 4.6, 14, 0.45), STREIFEN)
	RH.fleck(rumpf, CZ.ellipse_punkte(Vector2(-11.0, -24.0), 9.0, 4.4, 14, 0.25), STREIFEN)
	RH.fleck(rumpf, CZ.ellipse_punkte(Vector2(5.0, -25.0), 8.5, 4.2, 14, 0.1), STREIFEN)
	RH.teil(rumpf, CZ.ellipse_punkte(Vector2(-26.0, 8.0), 21.0, 20.0, 24, 0.1), ORANGE_HELL, CZ.KONTUR, 3.0, "Keule")
	RH.fleck(rumpf, CZ.ellipse_punkte(Vector2(-10.0, -19.0), 20.0, 7.5, 18, -0.12), Color(1.0, 1.0, 1.0, 0.2))

	# --- Vordere Beine (vor dem Körper) ---
	var bein_hi_n: Bone2D = _bone(rumpf, "bein_hi_n", Vector2(-26.0, 14.0))
	RH.teil(bein_hi_n, CZ.rechteck_punkte(Rect2(-7.0, 12.0, 15.0, 26.0), 6.0, 3), ORANGE, CZ.KONTUR, 3.0)
	RH.teil(bein_hi_n, CZ.ellipse_punkte(Vector2(3.0, 36.0), 11.0, 6.8, 16), CREME, CZ.KONTUR, 2.8)
	RH.linie(bein_hi_n, PackedVector2Array([Vector2(7.0, 35.0), Vector2(8.0, 39.0)]), CZ.KONTUR, 1.6)
	RH.linie(bein_hi_n, PackedVector2Array([Vector2(11.0, 35.0), Vector2(12.0, 39.0)]), CZ.KONTUR, 1.6)

	var bein_vo_n: Bone2D = _bone(rumpf, "bein_vo_n", Vector2(20.0, 16.0))
	RH.teil(bein_vo_n, CZ.rechteck_punkte(Rect2(-8.0, -6.0, 17.0, 42.0), 8.0, 3), ORANGE, CZ.KONTUR, 3.0)
	RH.teil(bein_vo_n, CZ.ellipse_punkte(Vector2(4.0, 34.0), 12.0, 7.5, 16), CREME, CZ.KONTUR, 2.8)
	RH.linie(bein_vo_n, PackedVector2Array([Vector2(8.0, 33.0), Vector2(9.0, 38.0)]), CZ.KONTUR, 1.6)
	RH.linie(bein_vo_n, PackedVector2Array([Vector2(12.0, 33.0), Vector2(13.0, 38.0)]), CZ.KONTUR, 1.6)

	# --- Kopf mit Ohren, Gesicht und Schnurrhaaren ---
	var kopf: Bone2D = _bone(rumpf, "kopf", Vector2(26.0, -22.0))
	var ohr_h: Bone2D = _bone(kopf, "ohr_hinten", Vector2(0.0, -30.0))
	RH.teil(ohr_h, PackedVector2Array([Vector2(-13.0, 8.0), Vector2(-9.0, -8.0), Vector2(-2.0, -20.0), Vector2(5.0, -10.0), Vector2(8.0, 6.0)]), ORANGE, CZ.KONTUR, 3.0)
	RH.fleck(ohr_h, CZ.ellipse_punkte(Vector2(-2.0, -3.0), 3.6, 7.5, 12, 0.15), INNENOHR)
	var ohr_v: Bone2D = _bone(kopf, "ohr_vorne", Vector2(34.0, -28.0))
	RH.teil(ohr_v, PackedVector2Array([Vector2(-12.0, 8.0), Vector2(-6.0, -10.0), Vector2(2.0, -22.0), Vector2(9.0, -10.0), Vector2(10.0, 6.0)]), ORANGE, CZ.KONTUR, 3.0)
	RH.fleck(ohr_v, CZ.ellipse_punkte(Vector2(1.0, -4.0), 3.8, 8.0, 12, 0.15), INNENOHR)

	RH.teil(kopf, CZ.ellipse_punkte(Vector2(16.0, -8.0), 30.0, 26.0, 30), ORANGE, CZ.KONTUR, 3.2, "Kopf")
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(0.0, 2.0), 9.0, 8.0, 16), ORANGE, CZ.KONTUR, 2.8)
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(34.0, 1.0), 8.5, 7.5, 16), ORANGE, CZ.KONTUR, 2.8)
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(29.0, 1.0), 15.5, 11.0, 24), CREME, CZ.KONTUR, 2.6, "Schnauze")
	# Stirnstreifen
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(11.0, -28.0), 3.0, 6.5, 12, 0.12), STREIFEN)
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(18.0, -30.0), 3.0, 6.8, 12, 0.05), STREIFEN)
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(25.0, -29.0), 2.8, 6.2, 12, -0.05), STREIFEN)
	# Augen mit Glanzpunkt
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(8.0, -13.0), 5.6, 7.6, 18), AUGE, CZ.KONTUR, 1.6)
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(9.8, -15.6), 1.9, 2.3, 10), Color("ffffff"))
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(27.0, -14.0), 4.9, 6.9, 18), AUGE, CZ.KONTUR, 1.6)
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(28.5, -16.3), 1.6, 2.0, 10), Color("ffffff"))
	# Nase und Mund
	RH.teil(kopf, PackedVector2Array([Vector2(29.0, -6.0), Vector2(38.0, -6.0), Vector2(33.5, 0.0)]), NASE, CZ.KONTUR, 1.8)
	RH.linie(kopf, PackedVector2Array([Vector2(33.5, 0.0), Vector2(33.5, 4.0)]), CZ.KONTUR, 2.0)
	RH.linie(kopf, CZ.bogen_punkte(Vector2(29.5, 4.0), 4.2, 3.4, 0.0, PI, 6), CZ.KONTUR, 2.0)
	RH.linie(kopf, CZ.bogen_punkte(Vector2(37.5, 4.0), 4.2, 3.4, 0.0, PI, 6), CZ.KONTUR, 2.0)
	# Schnurrhaare
	RH.linie(kopf, PackedVector2Array([Vector2(42.0, -1.0), Vector2(58.0, -6.0)]), CZ.KONTUR, 1.9)
	RH.linie(kopf, PackedVector2Array([Vector2(43.0, 3.0), Vector2(60.0, 3.0)]), CZ.KONTUR, 1.9)
	RH.linie(kopf, PackedVector2Array([Vector2(41.0, 7.0), Vector2(56.0, 12.0)]), CZ.KONTUR, 1.9)
	RH.linie(kopf, PackedVector2Array([Vector2(18.0, -1.0), Vector2(4.0, -6.0)]), CZ.KONTUR, 1.9)
	RH.linie(kopf, PackedVector2Array([Vector2(17.0, 3.0), Vector2(2.0, 3.0)]), CZ.KONTUR, 1.9)
	RH.linie(kopf, PackedVector2Array([Vector2(19.0, 7.0), Vector2(5.0, 12.0)]), CZ.KONTUR, 1.9)
	# Backenrosa
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(2.0, -2.0), 4.6, 3.0, 12), Color(0.96, 0.55, 0.5, 0.42))
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(33.0, -3.0), 4.0, 2.6, 12), Color(0.96, 0.55, 0.5, 0.38))

	# --- Socket-Bones für Accessoires ---
	_bone(kopf, "socket_kopf", Vector2(18.0, -34.0))
	_bone(rumpf, "socket_ruecken", Vector2(0.0, -28.0))
	_bone(bein_vo_n, "socket_pfote", Vector2(4.0, 32.0))


# --- Animation ---------------------------------------------------------------

func _animationen_anlegen() -> void:
	_spieler = AnimationPlayer.new()
	_spieler.name = "Animation"
	add_child(_spieler)
	var bibliothek: AnimationLibrary = AnimationLibrary.new()
	bibliothek.add_animation("stehen", _stehen_animation())
	bibliothek.add_animation("laufen", _laufen_animation())
	_spieler.add_animation_library("", bibliothek)


func _spur_hinzufuegen(animation: Animation, pfad: String, punkte: Array) -> void:
	var idx: int = animation.add_track(Animation.TYPE_VALUE)
	animation.track_set_path(idx, NodePath(pfad))
	animation.track_set_interpolation_type(idx, Animation.INTERPOLATION_CUBIC)
	for schluessel: Array in punkte:
		animation.track_insert_key(idx, float(schluessel[0]), schluessel[1])


func _stehen_animation() -> Animation:
	# Ruhiges Atmen, Schwanzwedeln, Kopfnicken, Ohrenzucken
	var a: Animation = Animation.new()
	a.length = 2.4
	a.loop_mode = Animation.LOOP_LINEAR
	_spur_hinzufuegen(a, "Skelett/rumpf:position", [[0.0, Vector2(0.0, -52.0)], [0.6, Vector2(0.0, -54.0)], [1.2, Vector2(0.0, -52.0)], [1.8, Vector2(0.0, -54.0)], [2.4, Vector2(0.0, -52.0)]])
	_spur_hinzufuegen(a, "Skelett/rumpf/schwanz1:rotation", [[0.0, 0.0], [0.6, 0.24], [1.2, -0.12], [1.8, 0.2], [2.4, 0.0]])
	_spur_hinzufuegen(a, "Skelett/rumpf/schwanz1/schwanz2:rotation", [[0.0, 0.0], [0.8, 0.34], [1.5, -0.22], [2.1, 0.26], [2.4, 0.0]])
	_spur_hinzufuegen(a, "Skelett/rumpf/kopf:rotation", [[0.0, 0.0], [0.7, -0.08], [1.4, 0.06], [2.0, -0.04], [2.4, 0.0]])
	_spur_hinzufuegen(a, "Skelett/rumpf/kopf/ohr_vorne:rotation", [[0.0, 0.0], [1.35, 0.0], [1.5, -0.24], [1.65, 0.06], [1.8, 0.0], [2.4, 0.0]])
	_spur_hinzufuegen(a, "Skelett/rumpf/kopf/ohr_hinten:rotation", [[0.0, 0.0], [0.45, 0.0], [0.6, -0.16], [0.75, 0.04], [0.9, 0.0], [2.4, 0.0]])
	return a


func _laufen_animation() -> Animation:
	# Laufzyklus: Beine wechseln, Körper wippt, Schwanz schwingt
	var a: Animation = Animation.new()
	a.length = 0.5
	a.loop_mode = Animation.LOOP_LINEAR
	_spur_hinzufuegen(a, "Skelett/rumpf:position", [[0.0, Vector2(0.0, -52.0)], [0.125, Vector2(0.0, -55.0)], [0.25, Vector2(0.0, -52.0)], [0.375, Vector2(0.0, -55.0)], [0.5, Vector2(0.0, -52.0)]])
	_spur_hinzufuegen(a, "Skelett/rumpf/bein_vo_n:rotation", [[0.0, 0.4], [0.25, -0.4], [0.5, 0.4]])
	_spur_hinzufuegen(a, "Skelett/rumpf/bein_hi_n:rotation", [[0.0, -0.4], [0.25, 0.4], [0.5, -0.4]])
	_spur_hinzufuegen(a, "Skelett/rumpf/bein_vo_f:rotation", [[0.0, -0.34], [0.25, 0.34], [0.5, -0.34]])
	_spur_hinzufuegen(a, "Skelett/rumpf/bein_hi_f:rotation", [[0.0, 0.34], [0.25, -0.34], [0.5, 0.34]])
	_spur_hinzufuegen(a, "Skelett/rumpf/schwanz1:rotation", [[0.0, 0.3], [0.25, -0.05], [0.5, 0.3]])
	_spur_hinzufuegen(a, "Skelett/rumpf/kopf:rotation", [[0.0, 0.04], [0.25, -0.04], [0.5, 0.04]])
	return a
