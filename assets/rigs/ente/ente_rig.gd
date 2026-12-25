extends Node2D
## Enten-Skelett-Rig (Agent 2): Skeleton2D + Bone2D + Polygon2D-Körperteile (transparent).
## Gleicher Rig-Standard wie Katze und Ziege: zustand_setzen(zustand), socket(name),
## accessoire_anlegen(slot, knoten), animationsspieler(). Siehe docs/stil_leitfaden.md.
## Ursprung (0,0) = Fußpunkt zwischen den Füßen. Die Ente schaut nach rechts.

const CZ = preload("res://assets/art/vektor/comic_zeichner.gd")
const RH = preload("res://assets/rigs/rig_helfer.gd")

const GELB: Color = Color("f6d866")
const GELB_DUNKEL: Color = Color("ecc14b")
const GELB_HELL: Color = Color("fce89b")
const SCHNABEL: Color = Color("ef9a4a")
const SCHNABEL_DUNKEL: Color = Color("dc8538")
const FUESSE: Color = Color("ef9a4a")
const AUGE: Color = Color("33221a")

const SOCKET_PFADE: Dictionary = {
	"socket_kopf": "Skelett/rumpf/kopf/socket_kopf",
	"socket_ruecken": "Skelett/rumpf/socket_ruecken",
	"socket_pfote": "Skelett/rumpf/fuss_v/socket_pfote",
}
const RUMPF_Y: float = -26.0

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

	# --- Füße (hinter dem Körper; oberes Ende steckt in der Bauchrundung) ---
	var fuss_a: Bone2D = RH.bone(rumpf, "fuss_a", Vector2(4.0, 26.0))
	_fuss(fuss_a)
	var fuss_v: Bone2D = RH.bone(rumpf, "fuss_v", Vector2(16.0, 26.0))
	_fuss(fuss_v)

	# --- Schwanz (hinter dem Körper, rundlich) ---
	var schwanz: Bone2D = RH.bone(rumpf, "schwanz", Vector2(-22.0, -4.0))
	RH.teil(schwanz, CZ.ellipse_punkte(Vector2(-8.0, -8.0), 11.0, 6.5, 18, -0.75), GELB, CZ.KONTUR, 2.8)

	# --- Körper ---
	RH.teil(rumpf, CZ.ellipse_punkte(Vector2(0.0, 0.0), 27.0, 19.0, 32, -0.04), GELB, CZ.KONTUR, 3.0, "Koerper")
	RH.fleck(rumpf, CZ.ellipse_punkte(Vector2(10.0, 6.0), 11.0, 9.0, 18, 0.2), GELB_HELL, 0.85)
	RH.fleck(rumpf, CZ.ellipse_punkte(Vector2(-8.0, -12.0), 14.0, 4.0, 16, -0.1), Color(1.0, 1.0, 1.0, 0.22))

	# --- Flügel (eigenes Teil, wippt leicht mit) ---
	var fluegel: Bone2D = RH.bone(rumpf, "fluegel", Vector2(-4.0, 0.0))
	RH.teil(fluegel, CZ.ellipse_punkte(Vector2(0.0, 0.0), 15.5, 10.5, 24, -0.14), GELB_DUNKEL, CZ.KONTUR, 2.6)
	RH.linie(fluegel, CZ.bogen_punkte(Vector2(-2.0, 2.0), 9.0, 5.0, 0.2, PI * 0.9, 8), Color(0.62, 0.46, 0.18, 0.5), 1.9)
	RH.linie(fluegel, CZ.bogen_punkte(Vector2(0.0, -3.0), 8.0, 4.0, 0.2, PI * 0.9, 8), Color(0.62, 0.46, 0.18, 0.4), 1.9)
	RH.fleck(fluegel, CZ.ellipse_punkte(Vector2(-5.0, -4.0), 6.0, 2.4, 14, -0.2), Color(1.0, 1.0, 1.0, 0.26))

	# --- Kopf (Hals steckt im Körper; Kopf überlappt den Hals) ---
	var kopf: Bone2D = RH.bone(rumpf, "kopf", Vector2(18.0, -20.0))
	# Hals: nur Füllung, ohne Kontur, damit der Übergang zum Körper weich bleibt
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(-1.0, 8.0), 10.0, 12.0, 20, 0.2), GELB)
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(2.0, 0.0), 14.5, 13.5, 28), GELB, CZ.KONTUR, 3.0)
	# Federbüschel
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(-3.0, -14.0), 6.0, 3.2, 14, 0.7), GELB, CZ.KONTUR, 2.2)
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(3.0, -15.0), 5.4, 2.8, 14, 0.2), GELB_HELL, CZ.KONTUR, 2.0)
	# Schnabel (unten und oben)
	RH.teil(kopf, PackedVector2Array([Vector2(14.0, 6.0), Vector2(29.0, 7.0), Vector2(16.0, 11.0)]), SCHNABEL_DUNKEL, CZ.KONTUR, 2.4)
	RH.teil(kopf, PackedVector2Array([Vector2(13.0, -3.0), Vector2(24.0, -1.0), Vector2(33.0, 3.0), Vector2(24.0, 6.0), Vector2(14.0, 6.0)]), SCHNABEL, CZ.KONTUR, 2.6)
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(21.0, 1.0), 5.0, 1.4, 12, 0.15), Color(1.0, 1.0, 1.0, 0.34))
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(22.0, 1.4), 1.3, 1.0, 8), SCHNABEL_DUNKEL)
	# Auge, Glanz, Backenrosa
	RH.teil(kopf, CZ.ellipse_punkte(Vector2(6.0, -3.0), 3.6, 4.4, 16), AUGE, CZ.KONTUR, 1.3)
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(7.2, -4.6), 1.3, 1.5, 8), Color("ffffff"))
	RH.fleck(kopf, CZ.ellipse_punkte(Vector2(-5.0, 3.0), 3.0, 1.9, 10), Color(0.96, 0.6, 0.55, 0.36))

	# --- Socket-Bones für Accessoires ---
	RH.bone(kopf, "socket_kopf", Vector2(0.0, -13.0))
	RH.bone(rumpf, "socket_ruecken", Vector2(-2.0, -14.0))
	RH.bone(fuss_v, "socket_pfote", Vector2(2.0, -3.0))


## Fuß mit Schwimmhäuten; Bone-Ursprung = Fußpunkt am Boden.
func _fuss(bone: Bone2D) -> void:
	var form: PackedVector2Array = PackedVector2Array([
		Vector2(-6.0, -10.0), Vector2(3.0, -10.0), Vector2(10.0, -2.0), Vector2(-4.0, -2.0),
	])
	RH.teil(bone, form, FUESSE, CZ.KONTUR, 2.5)
	RH.linie(bone, PackedVector2Array([Vector2(0.0, -9.0), Vector2(2.0, -3.0)]), SCHNABEL_DUNKEL, 1.5)
	RH.linie(bone, PackedVector2Array([Vector2(4.0, -7.5), Vector2(5.0, -3.0)]), SCHNABEL_DUNKEL, 1.5)


# --- Animation ---------------------------------------------------------------

func _animationen_anlegen() -> void:
	_spieler = RH.animationsspieler_anlegen(self)
	var bibliothek: AnimationLibrary = _spieler.get_animation_library("")
	bibliothek.add_animation("stehen", _stehen_animation())
	bibliothek.add_animation("laufen", _laufen_animation())


func _stehen_animation() -> Animation:
	# Ruhiges Atmen, Kopfnicken, Flügel und Schwanz wippen leicht
	var a: Animation = Animation.new()
	a.length = 2.2
	a.loop_mode = Animation.LOOP_LINEAR
	RH.spur(a, "Skelett/rumpf:position", [[0.0, Vector2(0.0, RUMPF_Y)], [0.55, Vector2(0.0, RUMPF_Y - 1.6)], [1.1, Vector2(0.0, RUMPF_Y)], [1.65, Vector2(0.0, RUMPF_Y - 1.6)], [2.2, Vector2(0.0, RUMPF_Y)]])
	RH.spur(a, "Skelett/rumpf/kopf:rotation", [[0.0, 0.0], [0.6, 0.07], [1.2, -0.05], [1.7, 0.03], [2.2, 0.0]])
	RH.spur(a, "Skelett/rumpf/fluegel:rotation", [[0.0, 0.0], [0.55, -0.06], [1.1, 0.0], [1.65, -0.04], [2.2, 0.0]])
	RH.spur(a, "Skelett/rumpf/schwanz:rotation", [[0.0, 0.0], [0.7, 0.18], [1.4, -0.12], [1.9, 0.1], [2.2, 0.0]])
	return a


func _laufen_animation() -> Animation:
	# Watschelgang: Füße wechseln, Körper wippt und schaukelt leicht
	var a: Animation = Animation.new()
	a.length = 0.5
	a.loop_mode = Animation.LOOP_LINEAR
	RH.spur(a, "Skelett/rumpf:position", [[0.0, Vector2(0.0, RUMPF_Y)], [0.125, Vector2(0.0, RUMPF_Y - 2.4)], [0.25, Vector2(0.0, RUMPF_Y)], [0.375, Vector2(0.0, RUMPF_Y - 2.4)], [0.5, Vector2(0.0, RUMPF_Y)]])
	RH.spur(a, "Skelett/rumpf:rotation", [[0.0, 0.05], [0.25, -0.05], [0.5, 0.05]])
	RH.spur(a, "Skelett/rumpf/fuss_v:rotation", [[0.0, 0.34], [0.25, -0.34], [0.5, 0.34]])
	RH.spur(a, "Skelett/rumpf/fuss_a:rotation", [[0.0, -0.34], [0.25, 0.34], [0.5, -0.34]])
	RH.spur(a, "Skelett/rumpf/kopf:rotation", [[0.0, -0.04], [0.25, 0.04], [0.5, -0.04]])
	RH.spur(a, "Skelett/rumpf/schwanz:rotation", [[0.0, 0.2], [0.25, -0.1], [0.5, 0.2]])
	return a
