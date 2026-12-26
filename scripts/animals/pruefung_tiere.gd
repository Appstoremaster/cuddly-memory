extends SceneTree
## Eigene Pruefungen fuer Agent 4 (Tiere als Sprite2D, Zustaende, Laufbereiche, Panel, Arbeit,
## Accessoires, Speichern/Laden). Headless:
##   godot --headless --path . --script res://scripts/animals/pruefung_tiere.gd
## Prueft die echten Szenen aus scenes/animals/ mit den Autoloads EventBus, GameState, SaveManager.
## Exit-Code 0 = alles gruen, 1 = mindestens ein Fehler. (Vorher einmal --import ausfuehren.)

const TierDaten = preload("res://scripts/animals/tier_daten.gd")
const VERWALTUNG_SZENE: String = "res://scenes/animals/tier_verwaltung.tscn"
const PLATZHALTER_PANEL_SZENE: String = "res://scenes/animals/platzhalter_panel.tscn"
const TIER_BILDER_PFAD: String = "res://assets/art/tiere/"
const ACCESSOIRE_PLATZHALTER: String = "res://assets/art/accessoires/platzhalter.png"
const TEST_PFAD: String = "user://test_agent4_spielstand.json"

const NEUE_GEBIETE: Array[String] = ["hof", "stadt", "kolosseum", "waldsee", "kreuzung", "sackgasse", "waldlichtung", "westland"]
const ERWARTETE_BEREICHE: Dictionary = {
	"hof": Rect2(300.0, 800.0, 2600.0, 780.0),
	"stadt": Rect2(360.0, 1300.0, 2280.0, 200.0),
	"kolosseum": Rect2(260.0, 720.0, 1080.0, 180.0),
	"waldsee": Rect2(240.0, 260.0, 1950.0, 280.0),
	"kreuzung": Rect2(160.0, 760.0, 700.0, 240.0),
	"sackgasse": Rect2(220.0, 200.0, 1500.0, 760.0),
	"waldlichtung": Rect2(260.0, 660.0, 1080.0, 260.0),
	"westland": Rect2(260.0, 360.0, 1400.0, 520.0),
}
const VERBOTENE_KNOTEN: Array[String] = ["Polygon2D", "Line2D", "CollisionPolygon2D", "Skeleton2D", "Bone2D", "MeshInstance2D", "GPUParticles2D"]

var _fehler: Array[String] = []
var _anzahl: int = 0
var _welt: Node2D = null
var _verwaltung: Node2D = null
# Autoloads werden ohne Typangabe gehalten: Im --script-Modus sind die globalen Namen
# (GameState, EventBus, SaveManager) im Hauptskript nicht bekannt, die Knoten aber schon.
var _gs = null
var _bus = null
var _sm = null
var _tier_skript: Script = null


func _initialize() -> void:
	_autoloads_einrichten()
	_gs = root.get_node_or_null("GameState")
	_bus = root.get_node_or_null("EventBus")
	_sm = root.get_node_or_null("SaveManager")
	_tier_skript = load("res://scripts/animals/tier.gd") as Script
	call_deferred("_laufen")


func _autoloads_einrichten() -> void:
	for name: String in ["EventBus", "GameState", "SaveManager"]:
		if root.get_node_or_null(NodePath(name)) != null:
			continue
		var skript: Script = load("res://core/%s.gd" % name.to_snake_case()) as Script
		if skript == null:
			_fehler.append("Autoload-Skript nicht ladbar: " + name)
			continue
		var knoten: Node = skript.new() as Node
		knoten.name = name
		root.add_child(knoten)


func _pruefe(bedingung: bool, meldung: String) -> void:
	_anzahl += 1
	if not bedingung:
		_fehler.append(meldung)
		print("FEHLER: " + meldung)


func _laufen() -> void:
	await process_frame
	await _aufbau_pruefen()
	if not _fehler.is_empty():
		await _abschluss()
		return
	await _zustaende_pruefen()
	await _grenzen_pruefen()
	await _panel_pruefen()
	await _arbeit_pruefen()
	await _accessoires_pruefen()
	await _platzhalter_pruefen()
	await _speichern_pruefen()
	await _abschluss()


func _abschluss() -> void:
	if is_instance_valid(_welt):
		_welt.queue_free()
	await process_frame
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PFAD))
	if _fehler.is_empty():
		print("PRUEFUNG_TIERE_OK %d Pruefungen, 0 Fehler" % _anzahl)
	else:
		for meldung: String in _fehler:
			print("FEHLER: " + meldung)
		print("PRUEFUNG_TIERE_FEHLER %d von %d Pruefungen" % [_fehler.size(), _anzahl])
	quit(1 if not _fehler.is_empty() else 0)


func _welt_aufbauen() -> void:
	_gs.neues_spiel()
	_gs.tier_hinzufuegen("ziege", {"gebiet": "hof"})
	_gs.tier_hinzufuegen("ente", {"gebiet": "hof"})
	if is_instance_valid(_welt):
		_welt.queue_free()
		await process_frame
	_welt = Node2D.new()
	_welt.name = "Welt"
	_welt.y_sort_enabled = true
	root.add_child(_welt)
	var res: Resource = load(VERWALTUNG_SZENE)
	_verwaltung = (res as PackedScene).instantiate() as Node2D
	_verwaltung.name = "Tierverwaltung"
	_welt.add_child(_verwaltung)
	await process_frame
	await process_frame


## Sammelt alle Knoten-Klassennamen unterhalb von knoten (inklusive knoten).
func _knoten_typen(knoten: Node, liste: Array[String]) -> void:
	liste.append(knoten.get_class())
	for kind: Node in knoten.get_children():
		_knoten_typen(kind, liste)


func _pruefe_nur_sprites(tier: Node, name: String) -> void:
	var typen: Array[String] = []
	_knoten_typen(tier, typen)
	for typ: String in typen:
		_pruefe(not VERBOTENE_KNOTEN.has(typ), "%s: kein %s im Tier (nur Sprite2D/Node2D/Label)" % [name, typ])
	var erlaubt: Array[String] = ["Node2D", "Sprite2D", "Label"]
	for typ: String in typen:
		_pruefe(erlaubt.has(typ), "%s: Knotentyp %s ist erlaubt (nur Sprite2D/Node2D/Label)" % [name, typ])
	_pruefe(tier.get("_rig") == null, "%s: kein Rig-Verweis mehr vorhanden" % name)
	var elk: Node = tier.find_child("Rig", true, false)
	_pruefe(elk == null, "%s: kein Rig-Knoten im Baum" % name)


func _aufbau_pruefen() -> void:
	await _welt_aufbauen()
	_pruefe(_verwaltung.call("tier_anzahl") == 3, "Hof zeigt drei Tiere (katze, ziege, ente)")
	var ids: Array = _verwaltung.call("tier_ids")
	_pruefe(ids.has("katze") and ids.has("ziege") and ids.has("ente"), "Tier-IDs katze, ziege, ente vorhanden (%s)" % str(ids))
	# Startpositionen aus GameState.START_POSITIONEN (grosser Hof)
	var erwartet_start: Dictionary = {"katze": Vector2(900.0, 1420.0), "ziege": Vector2(1350.0, 1500.0), "ente": Vector2(2250.0, 1420.0)}
	for id: String in ["katze", "ziege", "ente"]:
		var tier: Node2D = _verwaltung.call("tier_knoten", id)
		_pruefe(tier != null, "Knoten fuer %s vorhanden" % id)
		if tier == null:
			continue
		var ziel: Vector2 = erwartet_start[id]
		var heim_wert: Variant = tier.get("_heim")
		var heim: Vector2 = heim_wert if typeof(heim_wert) == TYPE_VECTOR2 else Vector2.ZERO
		_pruefe(heim.distance_to(ziel) <= 1.0, "%s hat START_POSITIONEN %s als Heimatplatz (Debug: %s)" % [id, str(ziel), str(heim)])
		_pruefe(tier.position.distance_to(ziel) <= 24.0, "%s startet in der Naehe von START_POSITIONEN %s (Debug: %s)" % [id, str(ziel), str(tier.position)])
		var spieldaten_pos: Variant = _gs.tier_holen(id).get("position", [])
		_pruefe(typeof(spieldaten_pos) == TYPE_ARRAY and (spieldaten_pos as Array).size() >= 2 and is_equal_approx(float((spieldaten_pos as Array)[0]), ziel.x) and is_equal_approx(float((spieldaten_pos as Array)[1]), ziel.y), "%s: Spielstand-Position entspricht START_POSITIONEN %s" % [id, str(ziel)])
		_pruefe_nur_sprites(tier, id)
		var sprite_wert: Variant = tier.get("_sprite")
		_pruefe(sprite_wert is Sprite2D, "%s: Bild ist ein Sprite2D" % id)
		if sprite_wert is Sprite2D:
			var sprite: Sprite2D = sprite_wert as Sprite2D
			_pruefe(sprite.texture != null, "%s: Sprite2D hat eine Textur" % id)
			var png_pfad: String = TIER_BILDER_PFAD + id + ".png"
			_pruefe(ResourceLoader.exists(png_pfad), "Platzhalter-PNG vorhanden: " + png_pfad)
			if ResourceLoader.exists(png_pfad):
				_pruefe(sprite.texture.resource_path == png_pfad, "%s: nutzt PNG-Platzhalter %s (Debug: %s)" % [id, png_pfad, sprite.texture.resource_path])
			_pruefe(not bool(tier.get("_platzhalter")), "%s: kein Notfall-Rechteck noetig (PNG vorhanden)" % id)
			var erwartete_groesse: Vector2 = Vector2(float(sprite.texture.get_width()), float(sprite.texture.get_height()))
			_pruefe(erwartete_groesse.x > 0.0 and erwartete_groesse.y > 0.0, "%s: PNG hat gueltige Groesse" % id)
		# Staendiger Bodenschatten nur, wenn das Schatten-PNG da ist.
		var schatten_png: String = TIER_BILDER_PFAD + "schatten.png"
		if ResourceLoader.exists(schatten_png):
			var schatten_wert: Variant = tier.get("_schatten_sprite")
			_pruefe(schatten_wert is Sprite2D, "%s: Schatten-Sprite vorhanden" % id)
		# Keine Default-Accessoires, keine eingebauten Huete.
		_pruefe(int(tier.call("accessoire_anzahl")) == 0, "%s traegt beim Start kein Accessoire" % id)
		var acc_daten: Variant = _gs.tier_holen(id).get("accessoires", {})
		var alle_leer: bool = true
		if typeof(acc_daten) == TYPE_DICTIONARY:
			for slot: String in _gs.ACCESSOIRE_SLOTS:
				if str((acc_daten as Dictionary).get(slot, "")) != "":
					alle_leer = false
		_pruefe(alle_leer, "%s: Spielstand hat keine Default-Accessoires" % id)
	# Hinweis-Sprite existiert, ist aber anfangs unsichtbar.
	var katze: Node2D = _verwaltung.call("tier_knoten", "katze")
	var hinweis_wert: Variant = katze.get("_hinweis_sprite")
	_pruefe(hinweis_wert is Sprite2D, "Katze: Hinweis-Sprite vorhanden")
	_pruefe(not bool(katze.call("hinweis_sichtbar")), "Katze: Hinweis anfangs unsichtbar")
	# Platzhalter-Tier ohne eigene PNG (Frosch) -> tier_platzhalter.png
	_gs.tier_hinzufuegen("frosch", {"position": [1500.0, 1200.0], "gebiet": "hof"})
	await process_frame
	await process_frame
	_pruefe(_verwaltung.call("tier_anzahl") == 4, "Neues Tier erscheint nach tier_hinzugefuegt")
	var frosch: Node2D = _verwaltung.call("tier_knoten", "frosch")
	_pruefe(frosch != null, "Knoten fuer Frosch vorhanden")
	if frosch != null:
		_pruefe_nur_sprites(frosch, "frosch")
		var frosch_sprite: Variant = frosch.get("_sprite")
		if frosch_sprite is Sprite2D:
			var frosch_tex: Texture2D = (frosch_sprite as Sprite2D).texture
			var standard_png: String = TIER_BILDER_PFAD + "tier_platzhalter.png"
			_pruefe(ResourceLoader.exists(standard_png), "Platzhalter-PNG vorhanden: " + standard_png)
			if ResourceLoader.exists(standard_png) and frosch_tex != null:
				_pruefe(frosch_tex.resource_path == standard_png, "Frosch nutzt tier_platzhalter.png (Debug: %s)" % (frosch_tex.resource_path if frosch_tex != null else "keine Textur"))
	# Antippen: Trefferflaeche findet das Tier, leere Stelle trifft nichts.
	var mitte: Vector2 = katze.call("treffer_mitte_global")
	_pruefe(str(_verwaltung.call("_treffer", mitte)) == "katze", "Trefferflaeche findet die Katze")
	_pruefe(str(_verwaltung.call("_treffer", Vector2(320.0, 820.0))) == "", "Leere Stelle trifft kein Tier")
	# Gebiet wechseln: Hof-Tiere verschwinden in einem anderen Gebiet.
	_gs.gebiet_wechseln("stadt")
	await process_frame
	await process_frame
	_pruefe(_verwaltung.call("tier_anzahl") == 0, "In der Stadt sind keine Hof-Tiere sichtbar")
	_gs.gebiet_wechseln("hof")
	await process_frame
	await process_frame
	_pruefe(_verwaltung.call("tier_anzahl") == 4, "Zurueck im Hof sind alle vier Tiere da")
	# Aufraeumen: Frosch wieder entfernen
	_gs.daten["tiere"].erase("frosch")
	_gs.aus_dict(_gs.als_dict())
	await process_frame
	_bus.tier_geaendert.emit("frosch")
	await process_frame
	_pruefe(_verwaltung.call("tier_anzahl") == 3, "Entferntes Tier verschwindet aus dem Hof")


func _zustaende_pruefen() -> void:
	var katze: Node2D = _verwaltung.call("tier_knoten", "katze")
	_pruefe(katze != null, "Katze fuer Zustandspruefung vorhanden")
	if katze == null:
		return
	var g: Rect2 = _tier_skript.grenzen_fuer("hof")
	var erreicht: Dictionary = {}
	var immer_im_bereich: bool = true
	# Deterministisch viele Simulationsschritte: Zustandszyklus und Laufbereich pruefen.
	for i: int in 900:
		katze.call("_process", 0.2)
		var zname: String = str(katze.call("zustand_name"))
		erreicht[zname] = true
		var p: Vector2 = katze.position
		if p.x < g.position.x - 0.01 or p.x > g.end.x + 0.01 or p.y < g.position.y - 0.01 or p.y > g.end.y + 0.01:
			immer_im_bereich = false
	_pruefe(immer_im_bereich, "Katze bleibt in 900 Simulationsschritten im Hof-Laufbereich")
	for zustand: String in ["stehen", "laufen", "fressen", "schlafen", "spielen"]:
		_pruefe(erreicht.has(zustand), "Zustand '%s' wird im Zustandszyklus erreicht (erreicht: %s)" % [zustand, str(erreicht.keys())])
	# Hinweis-Icons je Zustand (PNG-Sprite, nur bei fressen/schlafen/spielen/arbeiten).
	for zustand: String in ["fressen", "schlafen", "spielen", "arbeiten"]:
		katze.call("zustand_setzen", zustand)
		_pruefe(str(katze.call("zustand_name")) == zustand, "zustand_setzen('%s') setzt den Zustand" % zustand)
		_pruefe(bool(katze.call("hinweis_sichtbar")), "Hinweis sichtbar bei '%s'" % zustand)
		var pfad: String = str(katze.call("hinweis_textur_pfad"))
		var erwartet: String = TIER_BILDER_PFAD + "hinweis_" + zustand + ".png"
		_pruefe(ResourceLoader.exists(erwartet), "Hinweis-PNG vorhanden: " + erwartet)
		_pruefe(pfad == erwartet, "Hinweis zeigt %s (Debug: %s)" % [erwartet, pfad])
		var hinweis: Variant = katze.get("_hinweis_sprite")
		if hinweis is Sprite2D and (hinweis as Sprite2D).texture != null:
			var breite: float = (hinweis as Sprite2D).scale.x * float((hinweis as Sprite2D).texture.get_width())
			_pruefe(breite >= 30.0 and breite <= 42.0, "Hinweis ist lesbar gross (ca. 36 px, Debug: %.1f)" % breite)
	for zustand: String in ["stehen", "laufen"]:
		katze.call("zustand_setzen", zustand)
		_pruefe(not bool(katze.call("hinweis_sichtbar")), "Kein Hinweis bei '%s'" % zustand)
	katze.call("zustand_setzen", "stehen")
	# Reaktion (z. B. Fuettern) setzt Fressen und zeigt den Hinweis.
	katze.call("reaktion_spielen", "Lecker! +5")
	_pruefe(int(katze.get("_zustand")) == 2, "Reaktion 'Lecker!' setzt Zustand FRESSEN")
	_pruefe(bool(katze.call("hinweis_sichtbar")), "Hinweis nach Reaktion sichtbar")
	_pruefe((katze.get("_schwebe_texte") as Array).size() >= 1, "Streicheln/Fuettern erzeugt sichtbaren Reaktionstext")
	katze.call("zustand_setzen", "stehen")


func _grenzen_pruefen() -> void:
	_pruefe(_tier_skript.GEBIET_IDS == NEUE_GEBIETE, "GEBIET_IDS enthaelt die acht neuen Gebiete")
	for gebiet: String in NEUE_GEBIETE:
		_pruefe(_tier_skript.LAUF_BEREICHE.has(gebiet), "Laufbereich fuer '%s' definiert" % gebiet)
		var g: Rect2 = _tier_skript.grenzen_fuer(gebiet)
		_pruefe(g == ERWARTETE_BEREICHE[gebiet], "Laufbereich '%s' entspricht Topologie-Doku (Debug: %s)" % [gebiet, str(g)])
		_pruefe(TierDaten.GEBIET_NAMEN.has(gebiet), "Gebietsname fuer '%s' definiert" % gebiet)
		var platz: Vector2 = _tier_skript.ARBEITSPLATZ_GEBIET.get(gebiet, Vector2(-99999.0, -99999.0))
		_pruefe(g.has_point(platz), "Arbeitsplatz '%s' liegt im Laufbereich (Debug: %s)" % [gebiet, str(platz)])
	_pruefe(TierDaten.GEBIET_NAMEN.get("westland", "") == "Unbenanntes Land", "Gebietsname westland ist 'Unbenanntes Land'")
	for ort: String in NEUE_GEBIETE:
		_pruefe(_tier_skript.ARBEITSPLATZ_GEBIET.has(ort), "Arbeitsplatz fuer '%s' definiert" % ort)
	var panel_skript: Script = load("res://scripts/animals/info_panel.gd") as Script
	if panel_skript != null:
		var orte: Array = panel_skript.get_script_constant_map().get("ARBEITSORTE", [])
		_pruefe(orte == NEUE_GEBIETE, "ARBEITSORTE im Info-Panel enthaelt alle acht Gebiete")
	_pruefe(_tier_skript.grenzen_fuer("unbekannt") == ERWARTETE_BEREICHE["hof"], "Unbekanntes Gebiet faellt auf Hof zurueck")
	_pruefe(_tier_skript.ARBEITSPLATZ_GEBIET.has("hof"), "Arbeitsplatz Hof definiert")
	var katze: Node2D = _verwaltung.call("tier_knoten", "katze")
	if katze == null:
		_pruefe(false, "Katze fuer Grenzpruefung vorhanden")
		return
	# Weit ausserhalb gesetzte Position wird sofort in den Bereich zurueckgeholt.
	katze.position = Vector2(-500.0, -500.0)
	katze.call("_process", 0.01)
	var g_hof: Rect2 = ERWARTETE_BEREICHE["hof"]
	_pruefe(katze.position.is_equal_approx(Vector2(g_hof.position.x, g_hof.position.y)), "Ausserhalb gesetzte Katze wird an den Bereichsrand geholt (Debug: %s)" % str(katze.position))
	# In jedem Gebiet viele Schritte laufen und Bereich pruefen.
	for gebiet: String in NEUE_GEBIETE:
		var g: Rect2 = ERWARTETE_BEREICHE[gebiet]
		katze.set("angezeigtes_gebiet", gebiet)
		katze.position = g.get_center()
		katze.set("_heim", g.get_center())
		katze.set("_ziel", g.get_center())
		katze.call("_zustand_starten_mit", 0)
		var ok: bool = true
		for i: int in 160:
			katze.call("_process", 0.2)
			var p: Vector2 = katze.position
			if p.x < g.position.x - 0.01 or p.x > g.end.x + 0.01 or p.y < g.position.y - 0.01 or p.y > g.end.y + 0.01:
				ok = false
		_pruefe(ok, "Katze bleibt im Laufbereich '%s' (160 Schritte)" % gebiet)
	# Zurueck in den Hof.
	katze.set("angezeigtes_gebiet", "hof")
	katze.position = Vector2(900.0, 1420.0)
	katze.set("_heim", Vector2(900.0, 1420.0))
	katze.set("_ziel", Vector2(900.0, 1420.0))
	katze.call("zustand_setzen", "stehen")


func _panel_pruefen() -> void:
	_verwaltung.call("tafel_oeffnen", "katze")
	await process_frame
	var panel: CanvasLayer = _verwaltung.call("info_panel")
	_pruefe(panel != null, "Info-Panel wird angelegt")
	if panel == null:
		return
	_pruefe(bool(panel.call("ist_offen")), "Info-Panel ist nach tafel_oeffnen offen")
	_pruefe(str(panel.call("angezeigtes_tier")) == "katze", "Info-Panel zeigt die Katze")
	# Runde 5: vier Accessoire-Slots im Info-Panel (Kopf, Hals, Rücken, Pfote)
	var slot_wahl: Variant = panel.get("_slot_wahl")
	if typeof(slot_wahl) == TYPE_DICTIONARY:
		for slot_name: String in ["kopf", "hals", "ruecken", "pfote"]:
			_pruefe((slot_wahl as Dictionary).has(slot_name) and (slot_wahl as Dictionary)[slot_name] is OptionButton, "Info-Panel hat Slot-Auswahl '%s'" % slot_name)
		_pruefe((slot_wahl as Dictionary).size() == 4, "Info-Panel hat genau vier Accessoire-Slots")
	else:
		_pruefe(false, "Info-Panel legt Slot-Auswahlen an")
	var slot_info: Variant = panel.get("_slot_info")
	if typeof(slot_info) == TYPE_DICTIONARY:
		_pruefe((slot_info as Dictionary).has("hals"), "Info-Panel hat Info-Spalte fuer den Hals-Slot")
	var wurzel: Variant = panel.get("_wurzel")
	if typeof(wurzel) == TYPE_OBJECT:
		var kontrolle: Control = wurzel as Control
		_pruefe(kontrolle.visible, "Panel-Wurzel ist sichtbar")
		_pruefe(kontrolle.size.x >= 1000.0 and kontrolle.size.y >= 600.0, "Panel-Wurzel fuellt den Bildschirm (Debug: %s)" % str(kontrolle.size))
	# Streicheln erhoeht die Zuneigung
	var vorher: int = int(_gs.tier_holen("katze").get("zuneigung", 0))
	panel.call("_bei_streicheln")
	await process_frame
	var nachher: int = int(_gs.tier_holen("katze").get("zuneigung", 0))
	_pruefe(nachher > vorher, "Streicheln erhoeht die Zuneigung (%d -> %d)" % [vorher, nachher])
	var katze: Node2D = _verwaltung.call("tier_knoten", "katze")
	_pruefe(katze != null and (katze.get("_schwebe_texte") as Array).size() > 0, "Streicheln loest eine sichtbare Reaktion aus")
	# Fuettern ohne Futter schlaegt fehl und meldet es
	_gs.daten["ressourcen"]["futter"] = 0.0
	panel.call("_bei_fuettern")
	await process_frame
	_pruefe(int(_gs.tier_holen("katze").get("zuneigung", 0)) == nachher, "Fuettern ohne Futter aendert die Zuneigung nicht")
	var meldung: Variant = panel.get("_meldung_label")
	if typeof(meldung) == TYPE_OBJECT:
		_pruefe(str((meldung as Label).text).contains("Zu wenig Futter"), "Hinweis 'Zu wenig Futter' erscheint")
	_gs.ressource_addieren("futter", 2.0)
	panel.call("_bei_fuettern")
	await process_frame
	_pruefe(is_equal_approx(_gs.ressourcen_wert("futter"), 1.0), "Fuettern verbraucht 1 Futter")
	_pruefe(int(_gs.tier_holen("katze").get("zuneigung", 0)) > nachher, "Fuettern erhoeht die Zuneigung")
	if katze != null:
		_pruefe(int(katze.get("_zustand")) == 2, "Fuettern setzt die Katze in den Zustand FRESSEN")
		_pruefe(bool(katze.call("hinweis_sichtbar")), "Fressen-Hinweis ist sichtbar")
		_pruefe(str(katze.call("hinweis_textur_pfad")).ends_with("hinweis_fressen.png"), "Fressen-Hinweis zeigt hinweis_fressen.png")
		_pruefe(int(katze.call("accessoire_anzahl")) == 0, "Fuettern legt kein Accessoire an")
	# Schliessen
	panel.call("schliessen")
	await process_frame
	_pruefe(not bool(panel.call("ist_offen")), "Info-Panel schliesst")


func _arbeit_pruefen() -> void:
	# Katze zur Arbeit schicken (Standard-Arbeitsort = aktuelles Gebiet, Hof)
	_verwaltung.call("tafel_oeffnen", "katze")
	await process_frame
	var panel: CanvasLayer = _verwaltung.call("info_panel")
	panel.call("_bei_arbeit_gedrueckt")
	await process_frame
	var katze_eintrag: Dictionary = _gs.tier_holen("katze")
	_pruefe(str(katze_eintrag.get("beschaeftigung", "")) == "arbeit", "Zur Arbeit schicken setzt Beschaeftigung 'arbeit'")
	_pruefe(str(katze_eintrag.get("arbeitsort", "")) == "hof", "Ohne Daten arbeitet die Katze im aktuellen Gebiet (hof)")
	var katze: Node2D = _verwaltung.call("tier_knoten", "katze")
	var arbeitsplatz: Vector2 = _tier_skript.ARBEITSPLATZ_GEBIET["hof"]
	_pruefe(katze != null and bool(katze.get("arbeit_aktiv")), "Katze ist im Hof als arbeitend markiert")
	_pruefe(katze != null and katze.position.distance_to(arbeitsplatz) < 1.0, "Katze steht am Arbeitsplatz %s (Debug: %s)" % [str(arbeitsplatz), (str(katze.position) if katze != null else "kein Knoten")])
	await process_frame
	if katze != null:
		_pruefe(int(katze.get("_zustand")) == 5, "Zustand der Katze ist ARBEITEN")
		_pruefe(bool(katze.call("hinweis_sichtbar")), "Arbeiten-Hinweis ist sichtbar")
		_pruefe(str(katze.call("hinweis_textur_pfad")).ends_with("hinweis_arbeiten.png"), "Arbeiten-Hinweis zeigt hinweis_arbeiten.png")
	# Zurueck holen
	panel.call("_bei_arbeit_gedrueckt")
	await process_frame
	_pruefe(str(_gs.tier_holen("katze").get("beschaeftigung", "")) == "frei", "Zurueck holen setzt Beschaeftigung 'frei'")
	_pruefe(katze != null and not bool(katze.get("arbeit_aktiv")), "Katze arbeitet nicht mehr")
	panel.call("schliessen")
	# Arbeit in einem anderen Gebiet: Katze verlaesst den Hof und erscheint im Waldlager
	_gs.tier_arbeit_setzen("katze", "sackgasse")
	await process_frame
	_pruefe(_verwaltung.call("tier_knoten", "katze") == null, "Arbeit im Waldlager: Katze ist im Hof nicht mehr sichtbar")
	_gs.gebiet_wechseln("sackgasse")
	await process_frame
	await process_frame
	var lager_katze: Node2D = _verwaltung.call("tier_knoten", "katze")
	var lager_platz: Vector2 = _tier_skript.ARBEITSPLATZ_GEBIET["sackgasse"]
	_pruefe(lager_katze != null and bool(lager_katze.get("arbeit_aktiv")), "Im Waldlager erscheint die Katze bei der Arbeit")
	_pruefe(lager_katze != null and lager_katze.position.distance_to(lager_platz) < 1.0, "Katze steht im Waldlager am Arbeitsplatz %s (Debug: %s)" % [str(lager_platz), (str(lager_katze.position) if lager_katze != null else "kein Knoten")])
	# Zurueck in den Hof, Arbeit beenden
	_gs.gebiet_wechseln("hof")
	await process_frame
	await process_frame
	_gs.tier_arbeit_setzen("katze", "")
	await process_frame
	await process_frame
	_pruefe(_verwaltung.call("tier_knoten", "katze") != null, "Nach Arbeitsende ist die Katze wieder im Hof")
	_pruefe(str(_gs.tier_holen("katze").get("zustand", "")) == "laufen", "Zustand nach Arbeitsende ist 'laufen'")


func _accessoires_pruefen() -> void:
	var katze: Node2D = _verwaltung.call("tier_knoten", "katze")
	_pruefe(katze != null and int(katze.call("accessoire_anzahl")) == 0, "Katze traegt weiterhin kein Default-Accessoire")
	# Runde 5: vier Slots inkl. neuem Hals-Slot
	var slots: Array = _gs.ACCESSOIRE_SLOTS
	_pruefe(slots.size() == 4, "GameState hat genau vier Accessoire-Slots (ist %d)" % slots.size())
	for slot_name: String in ["kopf", "hals", "ruecken", "pfote"]:
		_pruefe(slots.has(slot_name), "Accessoire-Slot '%s' ist vorhanden" % slot_name)
	var offsets: Dictionary = _tier_skript.ACCESSOIRE_OFFSET_ANTEIL
	_pruefe(offsets.has("hals"), "Tier kennt eine Accessoire-Position fuer den Hals-Slot")
	if offsets.has("hals") and offsets.has("kopf") and offsets.has("ruecken"):
		var o_hals: Vector2 = offsets["hals"] as Vector2
		var o_kopf: Vector2 = offsets["kopf"] as Vector2
		var o_ruecken: Vector2 = offsets["ruecken"] as Vector2
		_pruefe(absf(o_hals.x) < 0.01 and o_hals.y < o_ruecken.y and o_hals.y > o_kopf.y, "Hals-Position liegt zwischen Kopf und Ruecken (Debug: %s)" % str(o_hals))
	_pruefe(str(TierDaten.SLOT_NAMEN.get("hals", "")) == "Hals", "Slot-Name fuer 'hals' ist 'Hals'")
	var hals_id: String = _erstes_accessoire("hals")
	_pruefe(hals_id != "", "Mindestens ein Hals-Accessoire in den Daten (data/accessoires.json)")
	var kopf_id: String = _erstes_accessoire("kopf")
	_pruefe(kopf_id != "", "Mindestens ein Kopf-Accessoire in den Daten")
	if kopf_id != "" and katze != null:
		_gs.accessoire_anlegen("katze", "kopf", kopf_id)
		await process_frame
		await process_frame
		_pruefe(int(katze.call("accessoire_anzahl")) == 1, "Kopf-Accessoire ist am Tier befestigt (Anzahl 1)")
		var knoten_liste: Array = katze.get("_accessoire_knoten")
		_pruefe(knoten_liste.size() == 1, "Genau ein Accessoire-Knoten fuer den Kopf-Slot")
		var haltung: Variant = katze.get("_haltung")
		if knoten_liste.size() == 1:
			var acc: Node = knoten_liste[0]
			_pruefe(acc is Sprite2D, "Accessoire ist ein Sprite2D (keine Vektor-Grafik)")
			_pruefe(acc.get_parent() == haltung, "Accessoire haengt an der Tier-Haltung (wandert mit)")
			if acc is Sprite2D:
				var acc_sprite: Sprite2D = acc as Sprite2D
				_pruefe(acc_sprite.texture != null, "Accessoire-Sprite hat eine Textur")
				var daten: Dictionary = TierDaten.listeneintrag(kopf_id)
				var grafik: String = str(daten.get("grafik", ""))
				var erwartet_png: String = grafik if (grafik != "" and ResourceLoader.exists(grafik)) else ACCESSOIRE_PLATZHALTER
				_pruefe(ResourceLoader.exists(erwartet_png), "Accessoire-PNG vorhanden: " + erwartet_png)
				if acc_sprite.texture != null and ResourceLoader.exists(erwartet_png):
					_pruefe(acc_sprite.texture.resource_path == erwartet_png, "Accessoire nutzt PNG %s (Debug: %s)" % [erwartet_png, acc_sprite.texture.resource_path])
				_pruefe(acc_sprite.position.y < -60.0 and absf(acc_sprite.position.x) < 1.0, "Kopf-Accessoire sitzt oben am Tier (Debug: %s)" % str(acc_sprite.position))
			# Runde 5: Hals-Accessoire zusaetzlich anlegen (Daten-Fallback auf Kopf-ID, falls Daten fehlen)
			var hals_test_id: String = hals_id if hals_id != "" else kopf_id
			_gs.accessoire_anlegen("katze", "hals", hals_test_id)
			await process_frame
			await process_frame
			_pruefe(int(katze.call("accessoire_anzahl")) == 2, "Hals-Accessoire ist zusaetzlich am Tier befestigt (Anzahl 2)")
			var hals_knoten: Array = []
			for knoten: Variant in (katze.get("_accessoire_knoten") as Array):
				if knoten is Sprite2D and str((knoten as Sprite2D).name).begins_with("Accessoire_hals_"):
					hals_knoten.append(knoten)
			_pruefe(hals_knoten.size() == 1, "Genau ein Accessoire-Knoten fuer den Hals-Slot")
			var haltung_hals: Variant = katze.get("_haltung")
			if hals_knoten.size() == 1:
				var hals_sprite: Sprite2D = hals_knoten[0] as Sprite2D
				_pruefe(hals_sprite.get_parent() == haltung_hals, "Hals-Accessoire haengt an der Tier-Haltung (wandert mit)")
				_pruefe(hals_sprite.texture != null, "Hals-Accessoire hat eine Textur")
				if hals_sprite.texture != null:
					var hals_daten: Dictionary = TierDaten.listeneintrag(hals_test_id)
					var hals_grafik: String = str(hals_daten.get("grafik", ""))
					var hals_png: String = hals_grafik if (hals_grafik != "" and ResourceLoader.exists(hals_grafik)) else ACCESSOIRE_PLATZHALTER
					_pruefe(hals_sprite.texture.resource_path == hals_png, "Hals-Accessoire nutzt PNG %s (Debug: %s)" % [hals_png, hals_sprite.texture.resource_path])
				_pruefe(absf(hals_sprite.position.x) < 1.0 and hals_sprite.position.y < -20.0, "Hals-Accessoire sitzt am Hals (Debug: %s)" % str(hals_sprite.position))
			# Alle vier Slots gleichzeitig belegt
			var ruecken4: String = _erstes_accessoire("ruecken")
			var pfote4: String = _erstes_accessoire("pfote")
			if ruecken4 != "" and pfote4 != "":
				_gs.accessoire_anlegen("katze", "hals", hals_test_id)
				_gs.accessoire_anlegen("katze", "ruecken", ruecken4)
				_gs.accessoire_anlegen("katze", "pfote", pfote4)
				await process_frame
				await process_frame
				_pruefe(int(katze.call("accessoire_anzahl")) == 4, "Alle vier Slots gleichzeitig belegt (Anzahl 4)")
				var alle_vier_sprites: bool = (katze.get("_accessoire_knoten") as Array).size() == 4
				for knoten: Variant in (katze.get("_accessoire_knoten") as Array):
					if not (knoten is Sprite2D):
						alle_vier_sprites = false
				_pruefe(alle_vier_sprites, "Alle vier Accessoire-Knoten sind Sprite2D")
			_gs.accessoire_anlegen("katze", "hals", "")
			_gs.accessoire_anlegen("katze", "ruecken", "")
			_gs.accessoire_anlegen("katze", "pfote", "")
			await process_frame
			await process_frame
			_pruefe(int(katze.call("accessoire_anzahl")) == 1, "Nach Entfernen bleibt nur das Kopf-Accessoire uebrig (Anzahl 1)")
		# Abnehmen
		_gs.accessoire_anlegen("katze", "kopf", "")
		await process_frame
		await process_frame
		_pruefe(int(katze.call("accessoire_anzahl")) == 0, "Abgenommenes Accessoire wird entfernt")
		# Doppelanlage ersetzt, statt zu verdoppeln (direkte Tier-Methode)
		_pruefe(bool(katze.call("accessoire_anlegen", "kopf", kopf_id)), "Tier.accessoire_anlegen nimmt bekannte ID an")
		_pruefe(bool(katze.call("accessoire_anlegen", "kopf", kopf_id)), "Tier.accessoire_anlegen erneut aufrufbar")
		_pruefe(int(katze.call("accessoire_anzahl")) == 1, "Zweiter Aufruf ersetzt das Accessoire (weiterhin 1)")
		_pruefe(not bool(katze.call("accessoire_anlegen", "schwanz", kopf_id)), "Unbekannter Slot wird vom Tier abgelehnt")
		_pruefe(bool(katze.call("accessoire_anlegen", "kopf", "")), "Tier.accessoire_anlegen entfernt mit leerer ID")
		_pruefe(int(katze.call("accessoire_anzahl")) == 0, "Nach Entfernen bleiben 0 Accessoires")
	# Ruecken- und Pfoten-Slot an der Ziege
	var ruecken_id: String = _erstes_accessoire("ruecken")
	var pfote_id: String = _erstes_accessoire("pfote")
	_pruefe(ruecken_id != "" and pfote_id != "", "Ruecken- und Pfoten-Accessoire in den Daten")
	_gs.accessoire_anlegen("ziege", "ruecken", ruecken_id)
	_gs.accessoire_anlegen("ziege", "pfote", pfote_id)
	await process_frame
	await process_frame
	var ziege: Node2D = _verwaltung.call("tier_knoten", "ziege")
	if ziege != null:
		_pruefe(int(ziege.call("accessoire_anzahl")) == 2, "Ziege traegt Accessoires an Ruecken und Pfote (2)")
		var p_ok: bool = true
		for knoten: Variant in (ziege.get("_accessoire_knoten") as Array):
			if not (knoten is Sprite2D):
				p_ok = false
		_pruefe(p_ok, "Alle Accessoires der Ziege sind Sprite2D")
	# Aufraeumen
	_gs.accessoire_anlegen("ziege", "ruecken", "")
	_gs.accessoire_anlegen("ziege", "pfote", "")
	await process_frame
	# Unbekannter Slot bleibt abgelehnt
	_pruefe(not _gs.accessoire_anlegen("katze", "schwanz", kopf_id), "Unbekannter Slot wird abgelehnt")
	var ente: Node2D = _verwaltung.call("tier_knoten", "ente")
	_pruefe(ente != null and int(ente.call("accessoire_anzahl")) == 0, "Ente bleibt ohne Accessoire")


func _platzhalter_pruefen() -> void:
	var res: Resource = load(PLATZHALTER_PANEL_SZENE)
	if res == null or not (res is PackedScene):
		_pruefe(false, "platzhalter_panel.tscn ladbar")
		return
	var panel: CanvasLayer = (res as PackedScene).instantiate() as CanvasLayer
	root.add_child(panel)
	await process_frame
	panel.call("oeffnen", "Eierladen", "[PLATZHALTER] Hier gibt es spaeter Starter-Eier und Zubehoer.")
	await process_frame
	_pruefe(bool(panel.call("ist_offen")), "Platzhalter-Panel oeffnet mit Titel und Text")
	var titel: Variant = panel.get("_titel_label")
	if typeof(titel) == TYPE_OBJECT:
		_pruefe(str((titel as Label).text) == "Eierladen", "Platzhalter-Panel zeigt den Titel")
	panel.call("schliessen")
	await process_frame
	_pruefe(not bool(panel.call("ist_offen")), "Platzhalter-Panel schliesst")
	panel.queue_free()
	await process_frame


func _speichern_pruefen() -> void:
	# Arbeit + Accessoire speichern, neu laden und im Hof anzeigen
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PFAD))
	var kopf_id: String = _erstes_accessoire("kopf")
	var hals_id: String = _erstes_accessoire("hals")
	var hals_save_id: String = hals_id if hals_id != "" else kopf_id
	_gs.accessoire_anlegen("katze", "kopf", kopf_id)
	_gs.accessoire_anlegen("katze", "hals", hals_save_id)
	_gs.tier_arbeit_setzen("ente", "hof")
	_pruefe(bool(_sm.call("speichern", TEST_PFAD)), "Speichern in Testdatei klappt")
	_gs.neues_spiel()
	_pruefe(bool(_sm.call("laden", TEST_PFAD)), "Laden aus Testdatei klappt")
	_pruefe(str(_gs.tier_holen("ente").get("beschaeftigung", "")) == "arbeit", "Arbeit der Ente bleibt nach Speichern/Laden erhalten")
	_pruefe(str((_gs.tier_holen("katze").get("accessoires", {}) as Dictionary).get("kopf", "")) == kopf_id, "Kopf-Accessoire bleibt nach Speichern/Laden erhalten")
	_pruefe(str((_gs.tier_holen("katze").get("accessoires", {}) as Dictionary).get("hals", "")) == hals_save_id, "Hals-Accessoire bleibt nach Speichern/Laden erhalten")
	await process_frame
	await process_frame
	var ente: Node2D = _verwaltung.call("tier_knoten", "ente")
	_pruefe(ente != null and bool(ente.get("arbeit_aktiv")), "Geladene Ente erscheint im Hof als arbeitend")
	var katze: Node2D = _verwaltung.call("tier_knoten", "katze")
	_pruefe(katze != null and int(katze.call("accessoire_anzahl")) == 2, "Geladene Accessoires (Kopf, Hals) erscheinen als Sprites an der Katze")
	# Kein Sprite-Ersatz durch alte Rigs
	if katze != null:
		_pruefe_nur_sprites(katze, "katze (geladen)")


## Erstes Accessoire fuer diesen Slot aus data/accessoires.json (Haupt-Slot bevorzugt).
func _erstes_accessoire(slot: String) -> String:
	var liste: Array = Datenlader.liste("accessoires", "accessoires")
	if liste.is_empty():
		return "platzhalter_" + slot
	for wert: Variant in liste:
		if typeof(wert) != TYPE_DICTIONARY:
			continue
		var haupt: String = str((wert as Dictionary).get("slot", ""))
		var ausweich: String = str((wert as Dictionary).get("slot_ausweich", ""))
		if haupt == slot or ausweich == slot:
			return str((wert as Dictionary).get("id", ""))
	return ""
