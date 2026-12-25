extends Node2D
## Hof-Stiltest (Agent 2): eigenständige 1280x720-Szene für das Stiltest-Gate.
## Setzt sich nur aus wiederverwendbaren Bausteinen zusammen:
##   - Hintergrund: res://assets/art/hof/hof_hintergrund.tscn (Wiese, Ferne, Wege, Teich)
##   - Gebäude: farmhaus.tscn, stall.tscn (Fußpunkt = Ursprung)
##   - Deko: Baum-/Zaun-/Blumen-/Stein-/Strohballen-/Wegweiser-Skripte (Fußpunkt = Ursprung)
##   - Tiere: Rig-Szenen katze.tscn, ziege.tscn, ente.tscn (einheitliche Rig-Schnittstelle)
## Start: godot --path . -- --szene=res://assets/art/stiltest/stiltest.tscn --screenshot=<pfad> --frames=45

const HINTERGRUND_SZENE: PackedScene = preload("res://assets/art/hof/hof_hintergrund.tscn")
const FARMHAUS_SZENE: PackedScene = preload("res://assets/art/gebaeude/farmhaus.tscn")
const STALL_SZENE: PackedScene = preload("res://assets/art/gebaeude/stall.tscn")
const KATZE_SZENE: PackedScene = preload("res://assets/rigs/katze/katze.tscn")
const ZIEGE_SZENE: PackedScene = preload("res://assets/rigs/ziege/ziege.tscn")
const ENTE_SZENE: PackedScene = preload("res://assets/rigs/ente/ente.tscn")
const STROHHUT_SZENE: PackedScene = preload("res://assets/rigs/accessoires/strohhut.tscn")
const BAUM_SKRIPT = preload("res://assets/art/deko/baum_comic.gd")
const BUSCH_SKRIPT = preload("res://assets/art/deko/busch_comic.gd")
const ZAUN_SKRIPT = preload("res://assets/art/deko/zaun_comic.gd")
const BLUMEN_SKRIPT = preload("res://assets/art/deko/blumen_comic.gd")
const STEIN_SKRIPT = preload("res://assets/art/deko/stein_comic.gd")
const HEU_SKRIPT = preload("res://assets/art/deko/heuballen_comic.gd")
const SCHILD_SKRIPT = preload("res://assets/art/deko/schild_comic.gd")

var _katze: Node2D
var _hut: Node2D
var _hut_socket: Bone2D


func _ready() -> void:
	# Unterste Ebene: Hof-Hintergrund (eigene Szene, auch für die Hof-Szene von Agent 3)
	var hintergrund: Node = HINTERGRUND_SZENE.instantiate()
	hintergrund.name = "Hintergrund"
	add_child(hintergrund)

	# Y-sortierte Welt: Tiefensortierung nach Fußpunkt (y)
	var welt: Node2D = Node2D.new()
	welt.name = "Welt"
	welt.y_sort_enabled = true
	add_child(welt)

	# --- Gebäude (3/4-Ansicht: Dach + Frontfassade) ---
	_platzieren(FARMHAUS_SZENE.instantiate() as Node2D, welt, Vector2(300.0, 400.0), "Farmhaus")
	_platzieren(STALL_SZENE.instantiate() as Node2D, welt, Vector2(1000.0, 400.0), "Stall")

	# --- Bäume: drei unterschiedliche Formen, viel Luft dazwischen ---
	_deko(BAUM_SKRIPT, welt, Vector2(58.0, 392.0), {"groesse": 0.98, "variante": 2}, "BaumLinks")
	_deko(BAUM_SKRIPT, welt, Vector2(656.0, 304.0), {"groesse": 0.78, "variante": 3}, "BaumJungMitte")
	_deko(BAUM_SKRIPT, welt, Vector2(1242.0, 330.0), {"groesse": 0.9, "variante": 1}, "BaumRechts")

	# --- Ein Zaunstück rechts neben dem Farmhaus ---
	_deko(ZAUN_SKRIPT, welt, Vector2(472.0, 446.0), {"laenge": 140.0}, "ZaunGarten")

	# --- Strohballen links vor dem Stall (locker, nicht gestapelt) ---
	_deko(HEU_SKRIPT, welt, Vector2(894.0, 440.0), {"groesse": 0.82}, "Heuballen")
	_deko(HEU_SKRIPT, welt, Vector2(924.0, 458.0), {"groesse": 0.6}, "HeuballenKlein")

	# --- Wegweiser an den Ausgängen links und rechts ---
	_deko(SCHILD_SKRIPT, welt, Vector2(52.0, 552.0), {"richtung": "links"}, "WegweiserLinks")
	_deko(SCHILD_SKRIPT, welt, Vector2(1206.0, 570.0), {"richtung": "rechts"}, "WegweiserRechts")

	# --- Busch in der unteren linken Ecke ---
	_deko(BUSCH_SKRIPT, welt, Vector2(168.0, 676.0), {"groesse": 0.9, "variante": 0}, "BuschLinks")

	# --- Blumen und Steine: wenige, ruhige Akzente ---
	_deko(BLUMEN_SKRIPT, welt, Vector2(530.0, 404.0), {"variante": 2, "groesse": 1.0}, "BlumenGarten")
	_deko(BLUMEN_SKRIPT, welt, Vector2(236.0, 602.0), {"variante": 0, "groesse": 0.95}, "BlumenLinks")
	_deko(BLUMEN_SKRIPT, welt, Vector2(856.0, 610.0), {"variante": 1, "groesse": 0.95}, "BlumenRechts")
	_deko(BLUMEN_SKRIPT, welt, Vector2(1212.0, 424.0), {"variante": 3, "groesse": 0.9}, "BlumenEcke")
	_deko(STEIN_SKRIPT, welt, Vector2(466.0, 604.0), {"groesse": 0.7, "variante": 0}, "SteinLinks")
	_deko(STEIN_SKRIPT, welt, Vector2(942.0, 544.0), {"groesse": 0.55, "variante": 1}, "SteinTeich")

	# --- Tiere (Fußpunkt = Position, Schattenellipse, gleicher Rig-Standard) ---
	_katze = KATZE_SZENE.instantiate() as Node2D
	_platzieren(_katze, welt, Vector2(556.0, 524.0), "Katze")
	_katze.scale = Vector2(1.15, 1.15)
	_hut = STROHHUT_SZENE.instantiate() as Node2D
	_hut.name = "Strohhut"
	# Accessoire über Socket + Offset/Rotation/Skalierung (Standard: Socket-Anker)
	if not _katze.accessoire_anlegen("kopf", _hut, Vector2(0.0, -7.0), -7.0, Vector2(0.95, 0.95)):
		push_warning("Stiltest: Strohhut konnte nicht am Socket befestigt werden.")
	_hut_socket = _katze.socket("socket_kopf")

	_platzieren(ZIEGE_SZENE.instantiate() as Node2D, welt, Vector2(800.0, 526.0), "Ziege")
	_platzieren(ENTE_SZENE.instantiate() as Node2D, welt, Vector2(1008.0, 668.0), "Ente")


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
