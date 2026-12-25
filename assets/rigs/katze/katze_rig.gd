extends Node2D
## Katzen-Skelett-Rig (Agent 2): Skeleton2D + Bone2D + Polygon2D-Körperteile (transparent).
## Standard-Rig-Schnittstelle (alle Tier-Rigs): zustand_setzen(zustand), socket(name),
## accessoire_anlegen(slot, knoten), animationsspieler(). Siehe docs/stil_leitfaden.md.
## Ursprung (0,0) = Fußpunkt zwischen den Pfoten. Die Katze schaut nach rechts.
## Gelenke: Beine, Schwanz und Kopf überlappen tief in Rumpf bzw. Vorgänger-Teil (keine Lücken).

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")
const RH = preload("res://assets/rigs/rig_helfer.gd")

const ORANGE: Color = Color("f0aa62")
const ORANGE_DUNKEL: Color = Color("df9954")
const ORANGE_HELL: Color = Color("f2b46e")
const STREIFEN: Color = Color("d98f49")
const TAIL_STREIFEN: Color = Color("c9803f")
const CREME: Color = Color("fdf2df")
const CREME_DUNKEL: Color = Color("f0e2c6")
const INNENOHR: Color = Color("f4bdb0")
const NASE: Color = Color("d9776c")
const AUGE: Color = Color("33221a")
const GLANZ: Color = Color(1.0, 1.0, 1.0, 0.22)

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


## Einheitliche Rig-Schnittstelle: Zustand als Animation setzen ("stehen", "laufen").
func zustand_setzen(zustand: String) -> void:
	if _spieler != null and _spieler.has_animation(zustand):
		if _spieler.current_animation != zustand or not _spieler.is_playing():
			_spieler.play(zustand)


## Liefert den Socket-Bone (z. B. "socket_kopf"), an den ein Accessoire gehängt wird.
func socket(socket_name: String) -> Bone2D:
	var pfad: String = str(SOCKET_PFADE.get(socket_name, ""))
	if pfad == "" or not has_node(pfad):
		return null
	return get_node(pfad) as Bone2D


## Einheitliche Rig-Schnittstelle: Accessoire-Knoten an einen Socket hängen.
## offset/rotation_grad/skala kommen aus den Accessoire-Daten (Standard: Socket-Anker).
func accessoire_anlegen(slot: String, knoten: Node2D, offset: Vector2 = Vector2.ZERO, rotation_grad: float = 0.0, skala: Vector2 = Vector2.ONE) -> bool:
	var ziel: Bone2D = socket("socket_" + slot)
	if ziel == null or knoten == null:
		return false
	if knoten.get_parent() != null:
		knoten.get_parent().remove_child(knoten)
	knoten.position = offset
	knoten.rotation_degrees = rotation_grad
	knoten.scale = skala
	ziel.add_child(knoten)
	return true


func animationsspieler() -> AnimationPlayer:
	return _spieler


## Namen der Socket-Bones dieses Rigs.
func socket_namen() -> Array[String]:
	return ["socket_kopf", "socket_ruecken", "socket_pfote"]


# --- Aufbau ----------------------------------------------------------------

func _aufbauen() -> void:
	_skelett = Skeleton2D.new()
	_skelett.name = "Skelett"
	add_child(_skelett)
	# Wurzel-Bone sitzt in der Körpermitte (Hüfte/Rumpf).
	var rumpf: Bone2D = RH.bone(_skelett, "rumpf", Vector2(0.0, -52.0))

	# --- Hintere Beine (zuletzt gezeichnet, also hinter dem Körper) ---
	var bein_hi_f: Bone2D = RH.bone(rumpf, "bein_hi_f", Vector2(-12.0, 12.0))
	RH.teil(bein_hi_f, CZ.ellipse_punkte(Vector2(0.0, 0.0), 17.0, 17.0, 22), ORANGE_DUNKEL, CZ.KONTUR, 2.8)
	RH.teil(bein_hi_f, CZ.rechteck_punkte(Rect2(-7.0, 2.0, 14.0, 34.0), 6.0, 3), ORANGE_DUNKEL, CZ.KONTUR, 2.8)
	RH.teil(bein_hi_f, CZ.ellipse_punkte(Vector2(2.0, 34.0), 10.0, 6.0, 16), CREME_DUNKEL, CZ.KONTUR, 2.6)

	var bein_vo_f: Bone2D = RH.bone(rumpf, "bein_vo_f", Vector2(32.0, 12.0))
	RH.teil(bein_vo_f, CZ.rechteck_punkte(Rect2(-7.0, -12.0, 14.0, 44.0), 7.0, 3), ORANGE_DUNKEL, CZ.KONTUR, 2.8)
	RH.teil(bein_vo_f, CZ.ellipse_punkte(Vector2(2.0, 32.0), 10.0, 6.0, 16), CREME_DUNKEL, CZ.KONTUR, 2.6)

	# --- Schwanz (zwei runde Segmente, die sich stark überlappen) ---
	var schwanz1: Bone2D = RH.bone(rumpf, "schwanz1", Vector2(-40.0, -6.0))
	RH.teil(schwanz1, CZ.ellipse_punkte(Vector2(-10.0, -8.0), 26.0, 13.0, 26, -0.55), ORANGE, CZ.KONTUR, 2.9)
	RH.fleck(schwanz1, CZ.ellipse_punkte(Vector2(-16.0, -16.0), 8.0, 3.2, 14, -0.5), STREIFEN)
	var schwanz2: Bone2D = RH.bone(schwanz1, "schwanz2", Vector2(-30.0, -24.0))
	RH.teil(schwanz2, CZ.ellipse_punkte(Vector2(-4.0, -14.0), 12.0, 22.0, 24, 0.22), ORANGE, CZ.KONTUR, 2.9)
	RH.fleck(schwanz2, CZ.ellipse_punkte(Vector2(-3.0, -12.0), 5.5, 3.0, 12, 0.25), TAIL_STREIFEN)
	RH.fleck(schwanz2, CZ.ellipse_punkte(Vector2(-2.0, -2.0), 5.0, 2.8, 12, 0.2), TAIL_STREIFEN)
	RH.teil(schwanz2, CZ.ellipse_punkte(Vector2(-5.0, -32.0), 9.5, 10.0, 18), CREME, CZ.KONTUR, 2.6)

	# --- Vordere Beine (Beine mit runden Gelenkkappen, tief im Rumpf verankert) ---
	var bein_hi_n: Bone2D = RH.bone(rumpf, "bein_hi_n", Vector2(-24.0, 13.0))
	RH.teil(bein_hi_n, CZ.ellipse_punkte(Vector2(0.0, -2.0), 19.0, 18.0, 24), ORANGE_HELL, CZ.KONTUR, 2.9)
	RH.teil(bein_hi_n, CZ.rechteck_punkte(Rect2(-8.0, -4.0, 16.0, 40.0), 8.0, 3), ORANGE, CZ.KONTUR, 2.8)
	RH.teil(bein_hi_n, CZ.ellipse_punkte(Vector2(3.0, 34.0), 11.5, 7.0, 18), CREME, CZ.KONTUR, 2.8)
	RH.linie(bein_hi_n, PackedVector2Array([Vector2(7.0, 33.0), Vector2(8.0, 38.0)]), CZ.KONTUR, 1.6)
	RH.linie(bein_hi_n, PackedVector2Array([Vector2(11.0, 33.0), Vector2(12.0, 38.0)]), CZ.KONTUR, 1.6)

	var bein_vo_n: Bone2D = RH.bone(rumpf, "bein_vo_n", Vector2(22.0, 14.0))
	RH.teil(bein_vo_n, CZ.ellipse_punkte(Vector2(0.0, -6.0), 12.0, 12.0, 20), ORANGE, CZ.KONTUR, 2.8)
	RH.teil(bein_vo_n, CZ.rechteck_punkte(Rect2(-8.0, -10.0, 16.0, 46.0), 8.0, 3), ORANGE, CZ.KONTUR, 2.8)
	RH.teil(bein_vo_n, CZ.ellipse_punkte(Vector2(3.0, 34.0), 12.0, 7.5, 18), CREME, CZ.KONTUR, 2.8)
	RH.linie(bein_vo_n, PackedVector2Array([Vector2(8.0, 33.0), Vector2(9.0, 38.0)]), CZ.KONTUR, 1.6)
	RH.linie(bein_vo_n, PackedVector2Array([Vector2(12.0, 33.0), Vector2(13.0, 38.0)]), CZ.KONTUR, 1.6)

	# --- Rumpf ---
	RH.teil(rumpf, CZ.ellipse_punkte(Vector2(0.0, 0.0), 46.0, 30.0, 36, -0.05), ORANGE, CZ.KONTUR, 3.0, "Koerper")
	RH.teil(rumpf, CZ.ellipse_punkte(Vector2(16.0, 12.0), 24.0, 17.0, 26), CREME, CZ.KONTUR, 2.6, "Bauch")
	RH.fleck(rumpf, CZ.ellipse_punkte(Vector2(-27.0, -19.0), 9.0, 4.6, 14, 0.45), STREIFEN)
	RH.fleck(rumpf, CZ.ellipse_punkte(Vector2(-11.0, -24.0), 9.0, 4.4, 14, 0.25), STREIFEN)
	RH.fleck(rumpf, CZ.ellipse_punkte(Vector2(5.0, -25.0), 8.5, 4.2, 14, 0.1), STREIFEN)
	RH.fleck(rumpf, CZ.ellipse_punkte(Vector2(-4.0, -18.0), 22.0, 7.5, 18, -0.12), GLANZ)

	# --- Kopf mit Halskrause (verdeckt das Kopfgelenk), Ohren, Gesicht ---
	var kopf: Bone2D = RH.bone(rumpf, "kopf", Vector2(26.0, -22.0))
	var ohr_h: Bone2D = RH.bone(kopf, "ohr_hinten", Vector2(0.0, -30.0))
	RH.teil(ohr_h, CZ.rechteck_punkte(Rect2(-13.0, -20.0, 21.0, 30.0), 9.0, 4), ORANGE, CZ.KONTUR, 2.8)
	RH.fleck(ohr_h, CZ.ellipse_punkte(Vector2(-2.0, -3.0), 3.6, 7.5, 12, 0.15), INNENOHR)
	var ohr_v: Bone2D = RH.bone(kopf, "ohr_vorne", Vector2(32.0, -28.0))
	RH.teil(ohr_v, CZ.rechteck_punkte(Rect2(-11.0, -22.0, 22.0, 32.0), 9.5, 4), ORANGE, CZ.KONTUR, 2.8)
	RH.fleck(ohr_v, CZ.ellipse_punkte(Vector2(1.0, -4.0), 3.8, 8.0, 12, 0.15), INNENOHR)

	# Halskrause: runde Fellfläche über dem Rumpf (Kopfgelenk bleibt immer verdeckt)
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(-8.0, 10.0), 21.0, 21.0, 26), ORANGE, CZ.KONTUR, 2.9, "Halskrause")
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(-13.0, 14.0), 10.0, 9.0, 18), ORANGE_HELL, 0.55)

	RH.teil(kopf, CZ.ellipse_punkte(Vector2(0.0, 2.0), 9.0, 8.0, 16), ORANGE, CZ.KONTUR, 2.6)
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(34.0, 1.0), 8.5, 7.5, 16), ORANGE, CZ.KONTUR, 2.6)
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(16.0, -8.0), 30.0, 26.0, 32), ORANGE, CZ.KONTUR, 3.0, "Kopf")
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(29.0, 1.0), 15.5, 11.0, 24), CREME, CZ.KONTUR, 2.4, "Schnauze")
	# Stirnstreifen
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(11.0, -28.0), 3.0, 6.5, 12, 0.12), STREIFEN)
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(18.0, -30.0), 3.0, 6.8, 12, 0.05), STREIFEN)
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(25.0, -29.0), 2.8, 6.2, 12, -0.05), STREIFEN)
	# Augen mit Glanzpunkt
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(8.0, -13.0), 5.6, 7.6, 18), AUGE, CZ.KONTUR, 1.4)
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(9.8, -15.6), 1.9, 2.3, 10), Color("ffffff"))
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(27.0, -14.0), 4.9, 6.9, 18), AUGE, CZ.KONTUR, 1.4)
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(28.5, -16.3), 1.6, 2.0, 10), Color("ffffff"))
	# Nase und Mund
	RH.teil(kopf, PackedVector2Array([Vector2(29.0, -6.0), Vector2(38.0, -6.0), Vector2(33.5, 0.0)]), NASE, CZ.KONTUR, 1.6)
	RH.linie(kopf, PackedVector2Array([Vector2(33.5, 0.0), Vector2(33.5, 4.0)]), CZ.KONTUR, 1.9)
	RH.linie(kopf, CZ.bogen_punkte(Vector2(29.5, 4.0), 4.2, 3.4, 0.0, PI, 6), CZ.KONTUR, 1.9)
	RH.linie(kopf, CZ.bogen_punkte(Vector2(37.5, 4.0), 4.2, 3.4, 0.0, PI, 6), CZ.KONTUR, 1.9)
	# Schnurrhaare
	RH.linie(kopf, PackedVector2Array([Vector2(42.0, -1.0), Vector2(58.0, -6.0)]), CZ.KONTUR, 1.8)
	RH.linie(kopf, PackedVector2Array([Vector2(43.0, 3.0), Vector2(60.0, 3.0)]), CZ.KONTUR, 1.8)
	RH.linie(kopf, PackedVector2Array([Vector2(41.0, 7.0), Vector2(56.0, 12.0)]), CZ.KONTUR, 1.8)
	RH.linie(kopf, PackedVector2Array([Vector2(18.0, -1.0), Vector2(4.0, -6.0)]), CZ.KONTUR, 1.8)
	RH.linie(kopf, PackedVector2Array([Vector2(17.0, 3.0), Vector2(2.0, 3.0)]), CZ.KONTUR, 1.8)
	RH.linie(kopf, PackedVector2Array([Vector2(19.0, 7.0), Vector2(5.0, 12.0)]), CZ.KONTUR, 1.8)
	# Backenrosa
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(2.0, -2.0), 4.6, 3.0, 12), Color(0.96, 0.6, 0.55, 0.4))
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(33.0, -3.0), 4.0, 2.6, 12), Color(0.96, 0.6, 0.55, 0.36))

	# --- Socket-Bones für Accessoires ---
	RH.bone(kopf, "socket_kopf", Vector2(18.0, -34.0))
	RH.bone(rumpf, "socket_ruecken", Vector2(0.0, -28.0))
	RH.bone(bein_vo_n, "socket_pfote", Vector2(4.0, 32.0))


# --- Animation ---------------------------------------------------------------

func _animationen_anlegen() -> void:
	_spieler = RH.animationsspieler_anlegen(self)
	var bibliothek: AnimationLibrary = _spieler.get_animation_library("")
	bibliothek.add_animation("stehen", _stehen_animation())
	bibliothek.add_animation("laufen", _laufen_animation())


func _stehen_animation() -> Animation:
	# Ruhiges Atmen, Schwanzwedeln, Kopfnicken, Ohrenzucken
	var a: Animation = Animation.new()
	a.length = 2.4
	a.loop_mode = Animation.LOOP_LINEAR
	RH.spur(a, "Skelett/rumpf:position", [[0.0, Vector2(0.0, -52.0)], [0.6, Vector2(0.0, -54.0)], [1.2, Vector2(0.0, -52.0)], [1.8, Vector2(0.0, -54.0)], [2.4, Vector2(0.0, -52.0)]])
	RH.spur(a, "Skelett/rumpf/schwanz1:rotation", [[0.0, 0.0], [0.6, 0.2], [1.2, -0.1], [1.8, 0.16], [2.4, 0.0]])
	RH.spur(a, "Skelett/rumpf/schwanz1/schwanz2:rotation", [[0.0, 0.0], [0.8, 0.28], [1.5, -0.18], [2.1, 0.22], [2.4, 0.0]])
	RH.spur(a, "Skelett/rumpf/kopf:rotation", [[0.0, 0.0], [0.7, -0.07], [1.4, 0.05], [2.0, -0.03], [2.4, 0.0]])
	RH.spur(a, "Skelett/rumpf/kopf/ohr_vorne:rotation", [[0.0, 0.0], [1.35, 0.0], [1.5, -0.22], [1.65, 0.05], [1.8, 0.0], [2.4, 0.0]])
	RH.spur(a, "Skelett/rumpf/kopf/ohr_hinten:rotation", [[0.0, 0.0], [0.45, 0.0], [0.6, -0.15], [0.75, 0.04], [0.9, 0.0], [2.4, 0.0]])
	return a


func _laufen_animation() -> Animation:
	# Laufzyklus: Beine wechseln, Körper wippt, Schwanz schwingt
	var a: Animation = Animation.new()
	a.length = 0.52
	a.loop_mode = Animation.LOOP_LINEAR
	RH.spur(a, "Skelett/rumpf:position", [[0.0, Vector2(0.0, -52.0)], [0.13, Vector2(0.0, -54.5)], [0.26, Vector2(0.0, -52.0)], [0.39, Vector2(0.0, -54.5)], [0.52, Vector2(0.0, -52.0)]])
	RH.spur(a, "Skelett/rumpf/bein_vo_n:rotation", [[0.0, 0.32], [0.26, -0.32], [0.52, 0.32]])
	RH.spur(a, "Skelett/rumpf/bein_hi_n:rotation", [[0.0, -0.3], [0.26, 0.3], [0.52, -0.3]])
	RH.spur(a, "Skelett/rumpf/bein_vo_f:rotation", [[0.0, -0.28], [0.26, 0.28], [0.52, -0.28]])
	RH.spur(a, "Skelett/rumpf/bein_hi_f:rotation", [[0.0, 0.26], [0.26, -0.26], [0.52, 0.26]])
	RH.spur(a, "Skelett/rumpf/schwanz1:rotation", [[0.0, 0.24], [0.26, -0.04], [0.52, 0.24]])
	RH.spur(a, "Skelett/rumpf/kopf:rotation", [[0.0, 0.03], [0.26, -0.03], [0.52, 0.03]])
	return a
