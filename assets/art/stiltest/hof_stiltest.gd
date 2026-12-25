extends Node2D
## Hof-Stiltest (Agent 2): eigenständige 1280x720-Szene für das Stiltest-Gate.
## Aufbau: Hintergrund (Wiese, Hecke, Wege, Teich) + Y-sortierte Welt (Gebäude, Deko, Tiere).
## Start über: godot --path . -- --szene=res://assets/art/stiltest/stiltest.tscn --screenshot=<pfad> --frames=45

const HINTERGRUND = preload("res://assets/art/stiltest/hof_hintergrund.gd")
const FARMHAUS_SZENE: PackedScene = preload("res://assets/art/gebaeude/farmhaus.tscn")
const STALL_SZENE: PackedScene = preload("res://assets/art/gebaeude/stall.tscn")
const KATZE_SZENE: PackedScene = preload("res://assets/rigs/katze/katze.tscn")
const ZIEGE_SZENE: PackedScene = preload("res://assets/rigs/ziege/ziege.tscn")
const ENTE_SZENE: PackedScene = preload("res://assets/rigs/ente/ente.tscn")
const STROHHUT_SZENE: PackedScene = preload("res://assets/rigs/accessoires/strohhut.tscn")
const BAUM_SKRIPT = preload("res://assets/art/deko/baum_comic.gd")
const ZAUN_SKRIPT = preload("res://assets/art/deko/zaun_comic.gd")
const BLUMEN_SKRIPT = preload("res://assets/art/deko/blumen_comic.gd")
const STEIN_SKRIPT = preload("res://assets/art/deko/stein_comic.gd")
const HEU_SKRIPT = preload("res://assets/art/deko/heuballen_comic.gd")
const SCHILD_SKRIPT = preload("res://assets/art/deko/schild_comic.gd")

var _katze: Node2D
var _hut: Node2D
var _hut_socket: Bone2D


func _ready() -> void:
	# Unterste Ebene: Hof-Hintergrund
	var hintergrund: Node2D = Node2D.new()
	hintergrund.name = "Hintergrund"
	hintergrund.set_script(HINTERGRUND)
	add_child(hintergrund)

	# Y-sortierte Welt: Tiefensortierung nach Fußpunkt (y)
	var welt: Node2D = Node2D.new()
	welt.name = "Welt"
	welt.y_sort_enabled = true
	add_child(welt)

	# --- Gebäude (3/4-Ansicht: Dach + Frontfassade) ---
	_platzieren(FARMHAUS_SZENE.instantiate() as Node2D, welt, Vector2(352.0, 356.0), "Farmhaus")
	_platzieren(STALL_SZENE.instantiate() as Node2D, welt, Vector2(944.0, 372.0), "Stall")

	# --- Bäume ---
	_deko(BAUM_SKRIPT, welt, Vector2(100.0, 262.0), {"groesse": 1.02, "variante": 0}, "BaumLinks")
	_deko(BAUM_SKRIPT, welt, Vector2(624.0, 238.0), {"groesse": 0.86, "variante": 1}, "BaumMitte")
	_deko(BAUM_SKRIPT, welt, Vector2(1192.0, 258.0), {"groesse": 0.9, "variante": 2}, "BaumRechts")
	_deko(BAUM_SKRIPT, welt, Vector2(150.0, 660.0), {"groesse": 1.05, "variante": 1}, "BaumVorneLinks")

	# --- Zäune ---
	_deko(ZAUN_SKRIPT, welt, Vector2(40.0, 304.0), {"laenge": 228.0}, "ZaunLinks")
	_deko(ZAUN_SKRIPT, welt, Vector2(538.0, 292.0), {"laenge": 212.0}, "ZaunMitte")

	# --- Strohballen, Wegweiser ---
	_deko(HEU_SKRIPT, welt, Vector2(748.0, 406.0), {"groesse": 0.92}, "Heuballen")
	_deko(HEU_SKRIPT, welt, Vector2(712.0, 428.0), {"groesse": 0.68}, "HeuballenKlein")
	_deko(SCHILD_SKRIPT, welt, Vector2(92.0, 472.0), {"richtung": "links"}, "WegweiserLinks")
	_deko(SCHILD_SKRIPT, welt, Vector2(1206.0, 510.0), {"richtung": "rechts"}, "WegweiserRechts")

	# --- Blumen und Steine ---
	_deko(BLUMEN_SKRIPT, welt, Vector2(482.0, 338.0), {"variante": 2, "groesse": 1.05}, "BlumenHaus")
	_deko(BLUMEN_SKRIPT, welt, Vector2(520.0, 350.0), {"variante": 1, "groesse": 0.9}, "BlumenHaus2")
	_deko(BLUMEN_SKRIPT, welt, Vector2(300.0, 598.0), {"variante": 0, "groesse": 1.0}, "BlumenLinks")
	_deko(BLUMEN_SKRIPT, welt, Vector2(406.0, 556.0), {"variante": 3, "groesse": 0.92}, "BlumenWeg")
	_deko(BLUMEN_SKRIPT, welt, Vector2(872.0, 602.0), {"variante": 2, "groesse": 1.0}, "BlumenRechts")
	_deko(BLUMEN_SKRIPT, welt, Vector2(1222.0, 404.0), {"variante": 4, "groesse": 0.95}, "BlumenEcke")
	_deko(BLUMEN_SKRIPT, welt, Vector2(764.0, 330.0), {"variante": 0, "groesse": 0.86}, "BlumenZaun")
	_deko(BLUMEN_SKRIPT, welt, Vector2(556.0, 632.0), {"variante": 4, "groesse": 0.9}, "BlumenUnten")
	_deko(STEIN_SKRIPT, welt, Vector2(486.0, 430.0), {"groesse": 0.86, "variante": 0}, "SteinWeg")
	_deko(STEIN_SKRIPT, welt, Vector2(792.0, 654.0), {"groesse": 1.0, "variante": 1}, "SteinUnten")
	_deko(STEIN_SKRIPT, welt, Vector2(352.0, 668.0), {"groesse": 0.7, "variante": 2}, "SteinLinks")
	_deko(STEIN_SKRIPT, welt, Vector2(1012.0, 468.0), {"groesse": 0.6, "variante": 0}, "SteinTeich")

	# --- Tiere (Fußpunkt = Position, Schattenellipse) ---
	_katze = KATZE_SZENE.instantiate() as Node2D
	_platzieren(_katze, welt, Vector2(540.0, 498.0), "Katze")
	_katze.scale = Vector2(1.12, 1.12)
	_hut_socket = _katze.socket("socket_kopf")
	if _hut_socket != null:
		_hut = STROHHUT_SZENE.instantiate() as Node2D
		_hut.name = "Strohhut"
		_hut.position = Vector2(0.0, -7.0)
		_hut.rotation_degrees = -7.0
		_hut.scale = Vector2(0.95, 0.95)
		_hut_socket.add_child(_hut)

	_platzieren(ZIEGE_SZENE.instantiate() as Node2D, welt, Vector2(806.0, 514.0), "Ziege")
	_platzieren(ENTE_SZENE.instantiate() as Node2D, welt, Vector2(982.0, 650.0), "Ente")


func _platzieren(knoten: Node2D, eltern: Node, position: Vector2, name: String) -> void:
	knoten.name = name
	knoten.position = position
	eltern.add_child(knoten)


func _deko(skript: Script, eltern: Node, position: Vector2, eigenschaften: Dictionary, name: String) -> void:
	var knoten: Node2D = Node2D.new()
	knoten.set_script(skript)
	for schluessel: Variant in eigenschaften.keys():
		knoten.set(schluessel, eigenschaften[schluessel])
	knoten.name = name
	knoten.position = position
	eltern.add_child(knoten)
