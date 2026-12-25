extends Node2D
## Ziegen-Skelett-Rig (Agent 2): Skeleton2D + Bone2D + Polygon2D-Körperteile (transparent).
## Gleicher Rig-Standard wie die Katze: zustand_setzen(zustand), socket(name),
## accessoire_anlegen(slot, knoten), animationsspieler(). Siehe docs/stil_leitfaden.md.
## Ursprung (0,0) = Fußpunkt zwischen den Hufen. Die Ziege schaut nach rechts.

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")
const RH = preload("res://assets/rigs/rig_helfer.gd")

const FELL: Color = Color("f7f2e8")
const FELL_DUNKEL: Color = Color("e9e0d0")
const FELL_SCHATTEN: Color = Color("ddd2be")
const FLECK: Color = Color("dcc0a1")
const HUF: Color = Color("755744")
const HUF_FERN: Color = Color("63493a")
const HORN: Color = Color("cdb083")
const HORN_DUNKEL: Color = Color("b09163")
const INNENOHR: Color = Color("f2c6b6")
const NASE: Color = Color("db938d")
const AUGE: Color = Color("33221a")
const HALSBAND: Color = Color("cf6a52")
const GLOCKE: Color = Color("f1c96a")
const SCHNAUZE: Color = Color("fcf7ee")
const BART: Color = Color("f0ebdd")

const SOCKET_PFADE: Dictionary = {
	"socket_kopf": "Skelett/rumpf/kopf/socket_kopf",
	"socket_ruecken": "Skelett/rumpf/socket_ruecken",
	"socket_pfote": "Skelett/rumpf/bein_vo_n/socket_pfote",
}
const RUMPF_Y: float = -64.0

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


## Liefert den Socket-Bone (z. B. "socket_kopf").
func socket(socket_name: String) -> Bone2D:
	var pfad: String = str(SOCKET_PFADE.get(socket_name, ""))
	if pfad == "" or not has_node(pfad):
		return null
	return get_node(pfad) as Bone2D


## Einheitliche Rig-Schnittstelle: Accessoire-Knoten an einen Socket hängen.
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


func socket_namen() -> Array[String]:
	return ["socket_kopf", "socket_ruecken", "socket_pfote"]


# --- Aufbau ----------------------------------------------------------------

func _aufbauen() -> void:
	_skelett = Skeleton2D.new()
	_skelett.name = "Skelett"
	add_child(_skelett)
	var rumpf: Bone2D = RH.bone(_skelett, "rumpf", Vector2(0.0, RUMPF_Y))

	# --- Beine (tief im Rumpf verankert; ferne Beine dunkler und zuerst gezeichnet) ---
	var bein_hi_f: Bone2D = RH.bone(rumpf, "bein_hi_f", Vector2(-34.0, 14.0))
	_bein(bein_hi_f, 52.0, FELL_DUNKEL, HUF_FERN)
	var bein_vo_f: Bone2D = RH.bone(rumpf, "bein_vo_f", Vector2(32.0, 14.0))
	_bein(bein_vo_f, 52.0, FELL_DUNKEL, HUF_FERN)

	# --- Schweif (hinter dem Rumpf) ---
	var schwanz: Bone2D = RH.bone(rumpf, "schwanz", Vector2(-44.0, -22.0))
	RH.teil(schwanz, CZ.ellipse_punkte(Vector2(-3.0, 0.0), 10.0, 15.0, 20, 0.35), FELL, CZ.KONTUR, 2.8)
	RH.fleck(schwanz, CZ.ellipse_punkte(Vector2(-6.0, -5.0), 3.2, 5.6, 12, 0.35), Color(1.0, 1.0, 1.0, 0.3))

	var bein_hi_n: Bone2D = RH.bone(rumpf, "bein_hi_n", Vector2(-22.0, 16.0))
	_bein(bein_hi_n, 50.0, FELL, HUF)
	var bein_vo_n: Bone2D = RH.bone(rumpf, "bein_vo_n", Vector2(22.0, 18.0))
	_bein(bein_vo_n, 48.0, FELL, HUF)

	# --- Rumpf ---
	RH.teil(rumpf, CZ.ellipse_punkte(Vector2(0.0, 0.0), 50.0, 36.0, 36, -0.04), FELL, CZ.KONTUR, 3.1, "Rumpf")
	RH.fleck(rumpf, CZ.organische_punkte(Vector2(-26.0, -10.0), 22.0, 19.0, 22, 0.4, 0.08, 0.2), FLECK)
	RH.fleck(rumpf, CZ.ellipse_punkte(Vector2(-38.0, 4.0), 11.0, 9.0, 16), FLECK)
	RH.fleck(rumpf, CZ.ellipse_punkte(Vector2(18.0, -18.0), 14.0, 9.0, 18, -0.2), Color(FLECK, 0.5))
	RH.fleck(rumpf, CZ.ellipse_punkte(Vector2(4.0, 24.0), 34.0, 10.0, 22), Color(0.42, 0.32, 0.24, 0.08))
	RH.fleck(rumpf, CZ.ellipse_punkte(Vector2(-12.0, -24.0), 22.0, 7.0, 18, -0.15), Color(1.0, 1.0, 1.0, 0.3))

	# --- Kopf (Hals, Halsband, Glocke, Ohren, Hörner, Gesicht) ---
	var kopf: Bone2D = RH.bone(rumpf, "kopf", Vector2(50.0, -50.0))

	# Hinteres Ohr und hinteres Horn liegen hinter dem Kopf
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(8.0, -24.0), 11.0, 6.5, 16, -0.3), FELL_SCHATTEN, CZ.KONTUR, 2.6)
	RH.teil(kopf, PackedVector2Array([
		Vector2(20.0, -20.0), Vector2(30.0, -26.0), Vector2(26.0, -42.0), Vector2(10.0, -54.0), Vector2(2.0, -48.0), Vector2(16.0, -36.0),
	]), HORN_DUNKEL, CZ.KONTUR, 2.6)

	# Hals (überlappt tief in den Rumpf; das untere Ende verschwindet im Fell)
	RH.teil(kopf, PackedVector2Array([
		Vector2(-22.0, 26.0), Vector2(-8.0, 2.0), Vector2(14.0, 0.0), Vector2(20.0, 14.0), Vector2(2.0, 32.0), Vector2(-14.0, 44.0),
	]), FELL, CZ.KONTUR, 2.9, "Hals")

	# Halsband mit Glocke
	RH.linie(kopf, PackedVector2Array([Vector2(-6.0, 8.0), Vector2(16.0, 22.0)]), HALSBAND, 6.5)
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(8.0, 26.0), 7.0, 7.0, 18), GLOCKE, CZ.KONTUR, 2.2)
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(8.0, 27.6), 1.5, 1.9, 8), Color("6b4426"))
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(5.8, 23.8), 1.9, 1.7, 8), Color(1.0, 1.0, 1.0, 0.55))

	# Kopf mit Stirnlocke
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(16.0, -8.0), 25.0, 20.5, 30, -0.1), FELL, CZ.KONTUR, 3.0, "Kopf")
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(12.0, -26.0), 9.0, 6.0, 16, -0.3), FELL, CZ.KONTUR, 2.4)

	# Vorderes Horn mit Rillen
	RH.teil(kopf, PackedVector2Array([
		Vector2(8.0, -22.0), Vector2(18.0, -26.0), Vector2(14.0, -42.0), Vector2(-2.0, -54.0), Vector2(-8.0, -48.0), Vector2(4.0, -36.0),
	]), HORN, CZ.KONTUR, 2.6)
	RH.linie(kopf, PackedVector2Array([Vector2(4.0, -32.0), Vector2(10.0, -36.0)]), HORN_DUNKEL, 1.9)
	RH.linie(kopf, PackedVector2Array([Vector2(0.0, -42.0), Vector2(6.0, -45.0)]), HORN_DUNKEL, 1.9)

	# Schlappohr (nah)
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(-6.0, -8.0), 14.0, 7.5, 18, 0.42), FELL_DUNKEL, CZ.KONTUR, 2.6)
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(-6.0, -8.0), 8.5, 3.6, 14, 0.42), INNENOHR)

	# Schnauze, Nase, Mund
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(34.0, 2.0), 14.5, 11.0, 24), SCHNAUZE, CZ.KONTUR, 2.6)
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(41.0, 3.0), 2.6, 1.9, 10), NASE)
	RH.linie(kopf, CZ.bogen_punkte(Vector2(34.0, 8.0), 5.0, 3.4, 0.1, PI - 0.2, 8), CZ.KONTUR, 1.9)

	# Auge, Braue, Backenrosa
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(16.0, -12.0), 5.2, 6.8, 18), AUGE, CZ.KONTUR, 1.4)
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(17.6, -14.4), 1.8, 2.1, 10), Color("ffffff"))
	RH.linie(kopf, PackedVector2Array([Vector2(8.0, -22.0), Vector2(20.0, -20.0)]), CZ.KONTUR, 2.4)
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(6.0, 0.0), 5.2, 3.2, 12), Color(0.96, 0.6, 0.55, 0.38))

	# Ziegenbart
	RH.teil(kopf, PackedVector2Array([
		Vector2(22.0, 12.0), Vector2(32.0, 14.0), Vector2(30.0, 32.0), Vector2(23.0, 24.0), Vector2(20.0, 16.0),
	]), BART, CZ.KONTUR, 2.4)
	RH.linie(kopf, PackedVector2Array([Vector2(26.0, 18.0), Vector2(27.0, 28.0)]), Color(0.68, 0.62, 0.52, 0.55), 1.7)

	# --- Socket-Bones für Accessoires ---
	RH.bone(kopf, "socket_kopf", Vector2(8.0, -30.0))
	RH.bone(rumpf, "socket_ruecken", Vector2(0.0, -30.0))
	RH.bone(bein_vo_n, "socket_pfote", Vector2(4.0, 38.0))


## Bein im Bone-Koordinatensystem: Bone-Ursprung = oberes Gelenk (tief im Rumpf),
## laenge = Abstand Bone-Ursprung bis Hufunterkante. Ferne Beine nutzen dunklere Farben.
func _bein(bone: Bone2D, laenge: float, farbe: Color, huf_farbe: Color) -> void:
	var oben: float = -12.0
	var bein: PackedVector2Array = CZ.rechteck_punkte(Rect2(-8.0, oben, 17.0, laenge - oben), 7.5, 3)
	RH.teil(bone, bein, farbe, CZ.KONTUR, 2.8)
	RH.fleck(bone, CZ.ellipse_punkte(Vector2(-2.5, laenge * 0.45), 2.2, laenge * 0.2, 12), Color(1.0, 1.0, 1.0, 0.26))
	var huf: PackedVector2Array = CZ.rechteck_punkte(Rect2(-9.5, laenge - 9.0, 20.0, 9.0), 4.0, 3)
	RH.teil(bone, huf, huf_farbe, CZ.KONTUR, 2.6)


# --- Animation ---------------------------------------------------------------

func _animationen_anlegen() -> void:
	_spieler = RH.animationsspieler_anlegen(self)
	var bibliothek: AnimationLibrary = _spieler.get_animation_library("")
	bibliothek.add_animation("stehen", _stehen_animation())
	bibliothek.add_animation("laufen", _laufen_animation())


func _stehen_animation() -> Animation:
	# Ruhiges Atmen, Kopfwiegen, Schweif und Glocke schwingen leicht
	var a: Animation = Animation.new()
	a.length = 2.6
	a.loop_mode = Animation.LOOP_LINEAR
	RH.spur(a, "Skelett/rumpf:position", [[0.0, Vector2(0.0, RUMPF_Y)], [0.65, Vector2(0.0, RUMPF_Y - 2.2)], [1.3, Vector2(0.0, RUMPF_Y)], [1.95, Vector2(0.0, RUMPF_Y - 2.2)], [2.6, Vector2(0.0, RUMPF_Y)]])
	RH.spur(a, "Skelett/rumpf/kopf:rotation", [[0.0, 0.0], [0.8, -0.05], [1.6, 0.045], [2.2, -0.025], [2.6, 0.0]])
	RH.spur(a, "Skelett/rumpf/schwanz:rotation", [[0.0, 0.0], [0.7, 0.2], [1.4, -0.12], [2.0, 0.16], [2.6, 0.0]])
	return a


func _laufen_animation() -> Animation:
	# Trab: diagonale Beinpaare wechseln, Rumpf wippt, Kopf nickt leicht
	var a: Animation = Animation.new()
	a.length = 0.56
	a.loop_mode = Animation.LOOP_LINEAR
	RH.spur(a, "Skelett/rumpf:position", [[0.0, Vector2(0.0, RUMPF_Y)], [0.14, Vector2(0.0, RUMPF_Y - 3.0)], [0.28, Vector2(0.0, RUMPF_Y)], [0.42, Vector2(0.0, RUMPF_Y - 3.0)], [0.56, Vector2(0.0, RUMPF_Y)]])
	RH.spur(a, "Skelett/rumpf/bein_vo_n:rotation", [[0.0, 0.26], [0.28, -0.26], [0.56, 0.26]])
	RH.spur(a, "Skelett/rumpf/bein_hi_f:rotation", [[0.0, 0.24], [0.28, -0.24], [0.56, 0.24]])
	RH.spur(a, "Skelett/rumpf/bein_hi_n:rotation", [[0.0, -0.24], [0.28, 0.24], [0.56, -0.24]])
	RH.spur(a, "Skelett/rumpf/bein_vo_f:rotation", [[0.0, -0.22], [0.28, 0.22], [0.56, -0.22]])
	RH.spur(a, "Skelett/rumpf/schwanz:rotation", [[0.0, 0.18], [0.28, -0.08], [0.56, 0.18]])
	RH.spur(a, "Skelett/rumpf/kopf:rotation", [[0.0, 0.035], [0.28, -0.035], [0.56, 0.035]])
	return a
