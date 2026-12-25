extends SceneTree
## Eigene Prüfungen für Agent 4 (Tiere, Info-Panel, Accessoires, Arbeit). Headless:
##   godot --headless --path . --script res://scripts/animals/pruefung_tiere.gd
## Prüft die echten Szenen aus scenes/animals/ mit den Autoloads EventBus, GameState, _sm.
## Exit-Code 0 = alles grün, 1 = mindestens ein Fehler. (Vorher einmal --import ausführen.)

const VERWALTUNG_SZENE: String = "res://scenes/animals/tier_verwaltung.tscn"
const PLATZHALTER_PANEL_SZENE: String = "res://scenes/animals/platzhalter_panel.tscn"
const TEST_PFAD: String = "user://test_agent4_spielstand.json"

var _fehler: Array[String] = []
var _anzahl: int = 0
var _welt: Node2D = null
var _verwaltung: Node2D = null
# Autoloads werden ohne Typangabe gehalten: Im --script-Modus sind die globalen Namen
# (GameState, EventBus, SaveManager) im Hauptskript nicht bekannt, die Knoten aber schon.
var _gs = null
var _bus = null
var _sm = null


func _initialize() -> void:
	_autoloads_einrichten()
	_gs = root.get_node_or_null("GameState")
	_bus = root.get_node_or_null("EventBus")
	_sm = root.get_node_or_null("SaveManager")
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
		print("PRUEFUNG_OK %d Prüfungen" % _anzahl)
	else:
		for meldung: String in _fehler:
			print("FEHLER: " + meldung)
		print("PRUEFUNG_FEHLER %d von %d Prüfungen" % [_fehler.size(), _anzahl])
	quit(1 if not _fehler.is_empty() else 0)


func _welt_aufbauen() -> void:
	_gs.neues_spiel()
	_gs.tier_hinzufuegen("ziege", {"position": [770.0, 528.0], "gebiet": "hof"})
	_gs.tier_hinzufuegen("ente", {"position": [1000.0, 618.0], "gebiet": "hof"})
	_gs.tier_status_setzen("katze", "position", [430.0, 540.0])
	if is_instance_valid(_welt):
		_welt.queue_free()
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


func _aufbau_pruefen() -> void:
	await _welt_aufbauen()
	_pruefe(_verwaltung.call("tier_anzahl") == 3, "Hof zeigt drei Tiere (katze, ziege, ente)")
	_pruefe(_verwaltung.call("tier_knoten", "katze") != null, "Knoten für Katze vorhanden")
	_pruefe(_verwaltung.call("tier_knoten", "ziege") != null, "Knoten für Ziege vorhanden")
	_pruefe(_verwaltung.call("tier_knoten", "ente") != null, "Knoten für Ente vorhanden")
	# Platzhalter-Tier ohne Daten/Rig
	_gs.tier_hinzufuegen("frosch", {"position": [640.0, 560.0], "gebiet": "hof"})
	await process_frame
	_pruefe(_verwaltung.call("tier_anzahl") == 4, "Neues Tier erscheint nach tier_hinzugefuegt")
	var frosch: Node2D = _verwaltung.call("tier_knoten", "frosch")
	_pruefe(frosch != null and bool(frosch.get("_platzhalter")), "Tier ohne Rig nutzt den [PLATZHALTER]")
	# Antippen: Trefferfläche findet das Tier, weit weg trifft nichts
	var katze: Node2D = _verwaltung.call("tier_knoten", "katze")
	var mitte: Vector2 = katze.call("treffer_mitte_global")
	_pruefe(str(_verwaltung.call("_treffer", mitte)) == "katze", "Trefferfläche findet die Katze")
	_pruefe(str(_verwaltung.call("_treffer", Vector2(40.0, 360.0))) == "", "Leere Stelle trifft kein Tier")
	# Gebiet wechseln: Tiere im Hof verschwinden
	_gs.gebiet_wechseln("wildpfad")
	await process_frame
	await process_frame
	_pruefe(_verwaltung.call("tier_anzahl") == 0, "Im Wildpfad sind keine Hof-Tiere sichtbar")
	_gs.gebiet_wechseln("hof")
	await process_frame
	await process_frame
	_pruefe(_verwaltung.call("tier_anzahl") == 4, "Zurück im Hof sind alle vier Tiere da")
	# Aufräumen: Frosch wieder entfernen
	_gs.daten["tiere"].erase("frosch")
	_gs.aus_dict(_gs.als_dict())
	await process_frame
	_bus.tier_geaendert.emit("frosch")
	await process_frame
	_pruefe(_verwaltung.call("tier_anzahl") == 3, "Entferntes Tier verschwindet aus dem Hof")


func _panel_pruefen() -> void:
	_verwaltung.call("tafel_oeffnen", "katze")
	await process_frame
	var panel: CanvasLayer = _verwaltung.call("info_panel")
	_pruefe(panel != null, "Info-Panel wird angelegt")
	if panel == null:
		return
	_pruefe(bool(panel.call("ist_offen")), "Info-Panel ist nach tafel_oeffnen offen")
	_pruefe(str(panel.call("angezeigtes_tier")) == "katze", "Info-Panel zeigt die Katze")
	var wurzel: Variant = panel.get("_wurzel")
	if typeof(wurzel) == TYPE_OBJECT:
		var kontrolle: Control = wurzel as Control
		_pruefe(kontrolle.visible, "Panel-Wurzel ist sichtbar")
		_pruefe(kontrolle.size.x >= 1000.0 and kontrolle.size.y >= 600.0, "Panel-Wurzel füllt den Bildschirm (Debug: %s)" % str(kontrolle.size))
	# Streicheln erhöht die Zuneigung
	var vorher: int = int(_gs.tier_holen("katze").get("zuneigung", 0))
	panel.call("_bei_streicheln")
	await process_frame
	var nachher: int = int(_gs.tier_holen("katze").get("zuneigung", 0))
	_pruefe(nachher > vorher, "Streicheln erhöht die Zuneigung (%d -> %d)" % [vorher, nachher])
	var katze: Node2D = _verwaltung.call("tier_knoten", "katze")
	_pruefe(katze != null and (katze.get("_schwebe_texte") as Array).size() > 0, "Streicheln löst eine sichtbare Reaktion aus")
	# Füttern ohne Futter schlägt fehl und meldet es
	_gs.daten["ressourcen"]["futter"] = 0.0
	panel.call("_bei_fuettern")
	await process_frame
	_pruefe(int(_gs.tier_holen("katze").get("zuneigung", 0)) == nachher, "Füttern ohne Futter ändert die Zuneigung nicht")
	var meldung: Variant = panel.get("_meldung_label")
	if typeof(meldung) == TYPE_OBJECT:
		_pruefe(str((meldung as Label).text).contains("Zu wenig Futter"), "Hinweis 'Zu wenig Futter' erscheint")
	_gs.ressource_addieren("futter", 2.0)
	panel.call("_bei_fuettern")
	await process_frame
	_pruefe(is_equal_approx(_gs.ressourcen_wert("futter"), 1.0), "Füttern verbraucht 1 Futter")
	_pruefe(int(_gs.tier_holen("katze").get("zuneigung", 0)) > nachher, "Füttern erhöht die Zuneigung")
	# Schließen
	panel.call("schliessen")
	await process_frame
	_pruefe(not bool(panel.call("ist_offen")), "Info-Panel schließt")


func _arbeit_pruefen() -> void:
	# Katze zur Arbeit schicken (Standard-Arbeitsort = aktuelles Gebiet, Hof)
	_verwaltung.call("tafel_oeffnen", "katze")
	await process_frame
	var panel: CanvasLayer = _verwaltung.call("info_panel")
	panel.call("_bei_arbeit_gedrueckt")
	await process_frame
	var katze_eintrag: Dictionary = _gs.tier_holen("katze")
	_pruefe(str(katze_eintrag.get("beschaeftigung", "")) == "arbeit", "Zur Arbeit schicken setzt Beschäftigung 'arbeit'")
	_pruefe(str(katze_eintrag.get("arbeitsort", "")) == "hof", "Ohne Daten arbeitet die Katze im aktuellen Gebiet (hof)")
	var katze: Node2D = _verwaltung.call("tier_knoten", "katze")
	_pruefe(katze != null and bool(katze.get("arbeit_aktiv")), "Katze ist im Hof als arbeitend markiert")
	_pruefe(katze != null and katze.position.distance_to(Vector2(600.0, 512.0)) < 1.0, "Katze steht am Arbeitsplatz (Debug: %s)" % (str(katze.position) if katze != null else "kein Knoten"))
	await process_frame
	if katze != null:
		_pruefe(int(katze.get("_zustand")) == 5, "Zustand der Katze ist ARBEITEN")
	# Zurück holen
	panel.call("_bei_arbeit_gedrueckt")
	await process_frame
	_pruefe(str(_gs.tier_holen("katze").get("beschaeftigung", "")) == "frei", "Zurück holen setzt Beschäftigung 'frei'")
	_pruefe(katze != null and not bool(katze.get("arbeit_aktiv")), "Katze arbeitet nicht mehr")
	panel.call("schliessen")
	# Arbeit in einem anderen Gebiet: Katze verlässt den Hof und erscheint im Bergwerk
	_gs.tier_arbeit_setzen("katze", "bergwerk")
	await process_frame
	_pruefe(_verwaltung.call("tier_knoten", "katze") == null, "Arbeit im Bergwerk: Katze ist im Hof nicht mehr sichtbar")
	_gs.gebiet_wechseln("bergwerk")
	await process_frame
	await process_frame
	var bergwerk_katze: Node2D = _verwaltung.call("tier_knoten", "katze")
	_pruefe(bergwerk_katze != null and bool(bergwerk_katze.get("arbeit_aktiv")), "Im Bergwerk erscheint die Katze bei der Arbeit")
	_pruefe(bergwerk_katze != null and bergwerk_katze.position.y >= 500.0, "Katze steht im Bergwerk im erlaubten Bereich")
	# Zurück in den Hof, Arbeit beenden
	_gs.gebiet_wechseln("hof")
	await process_frame
	await process_frame
	_gs.tier_arbeit_setzen("katze", "")
	await process_frame
	_pruefe(_verwaltung.call("tier_knoten", "katze") != null, "Nach Arbeitsende ist die Katze wieder im Hof")
	_pruefe(str(_gs.tier_holen("katze").get("zustand", "")) == "laufen", "Zustand nach Arbeitsende ist 'laufen'")


func _accessoires_pruefen() -> void:
	var kopf_id: String = _erstes_accessoire("kopf")
	_pruefe(kopf_id != "", "Mindestens ein Kopf-Accessoire verfügbar (Daten oder Platzhalter-Fallback)")
	if kopf_id != "":
		_gs.accessoire_anlegen("katze", "kopf", kopf_id)
		await process_frame
		var katze: Node2D = _verwaltung.call("tier_knoten", "katze")
		_pruefe(katze != null, "Katze nach Accessoire-Anlegen vorhanden")
		if katze != null:
			var rig: Variant = katze.get("_rig")
			var knoten_liste: Array = katze.get("_accessoire_knoten")
			if rig != null and is_instance_valid(rig):
				_pruefe(knoten_liste.size() == 1, "Kopf-Accessoire ist am Rig befestigt")
				if knoten_liste.size() == 1:
					var acc_knoten: Node = knoten_liste[0]
					var eltern: Node = acc_knoten.get_parent()
					_pruefe(eltern != null and eltern is Bone2D and eltern.name == "socket_kopf", "Accessoire hängt am Socket-Bone 'socket_kopf' (Debug: %s)" % (str(eltern.name) if eltern != null else "kein Elternteil"))
			else:
				_pruefe(knoten_liste.is_empty(), "Ohne Rig (Platzhalter) wird kein Accessoire-Knoten angehängt")
		# Abnehmen
		_gs.accessoire_anlegen("katze", "kopf", "")
		await process_frame
		if katze != null and is_instance_valid(katze):
			_pruefe((katze.get("_accessoire_knoten") as Array).is_empty(), "Abgenommenes Accessoire wird entfernt")
	# Rücken- und Pfoten-Slot mit Platzhalter-ID (Daten fehlen) bzw. vorhandenem Accessoire
	_gs.accessoire_anlegen("ziege", "ruecken", _erstes_accessoire("ruecken"))
	_gs.accessoire_anlegen("ziege", "pfote", _erstes_accessoire("pfote"))
	await process_frame
	var ziege: Node2D = _verwaltung.call("tier_knoten", "ziege")
	if ziege != null:
		var rig_z: Variant = ziege.get("_rig")
		var anzahl: int = (ziege.get("_accessoire_knoten") as Array).size()
		var erwartet: int = 2 if (rig_z != null and is_instance_valid(rig_z)) else 0
		_pruefe(anzahl == erwartet, "Ziege trägt Accessoires an Rücken und Pfote (%d von %d)" % [anzahl, erwartet])
	# Unbekannter Slot bleibt abgelehnt
	_pruefe(not _gs.accessoire_anlegen("katze", "schwanz", kopf_id), "Unbekannter Slot wird abgelehnt")


func _platzhalter_pruefen() -> void:
	var res: Resource = load(PLATZHALTER_PANEL_SZENE)
	if res == null or not (res is PackedScene):
		_pruefe(false, "platzhalter_panel.tscn ladbar")
		return
	var panel: CanvasLayer = (res as PackedScene).instantiate() as CanvasLayer
	root.add_child(panel)
	await process_frame
	panel.call("oeffnen", "Eierladen", "[PLATZHALTER] Hier gibt es später Starter-Eier und Zubehör.")
	await process_frame
	_pruefe(bool(panel.call("ist_offen")), "Platzhalter-Panel öffnet mit Titel und Text")
	var titel: Variant = panel.get("_titel_label")
	if typeof(titel) == TYPE_OBJECT:
		_pruefe(str((titel as Label).text) == "Eierladen", "Platzhalter-Panel zeigt den Titel")
	panel.call("schliessen")
	await process_frame
	_pruefe(not bool(panel.call("ist_offen")), "Platzhalter-Panel schließt")
	panel.queue_free()
	await process_frame


func _speichern_pruefen() -> void:
	# Arbeit + Accessoire speichern, neu laden und im Hof anzeigen
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PFAD))
	var kopf_id: String = _erstes_accessoire("kopf")
	_gs.accessoire_anlegen("katze", "kopf", kopf_id)
	_gs.tier_arbeit_setzen("ente", "hof")
	_pruefe(bool(_sm.call("speichern", TEST_PFAD)), "Speichern in Testdatei klappt")
	_gs.neues_spiel()
	_pruefe(bool(_sm.call("laden", TEST_PFAD)), "Laden aus Testdatei klappt")
	_pruefe(str(_gs.tier_holen("ente").get("beschaeftigung", "")) == "arbeit", "Arbeit der Ente bleibt nach Speichern/Laden erhalten")
	_pruefe(str((_gs.tier_holen("katze").get("accessoires", {}) as Dictionary).get("kopf", "")) == kopf_id, "Kopf-Accessoire bleibt nach Speichern/Laden erhalten")
	await process_frame
	await process_frame
	_pruefe(_verwaltung.call("tier_knoten", "ente") != null and bool((_verwaltung.call("tier_knoten", "ente") as Node2D).get("arbeit_aktiv")), "Geladene Ente erscheint im Hof als arbeitend")


## Bevorzugt "strohhut" (echte Accessoire-Szene), sonst das erste Accessoire für den Slot aus den Daten,
## sonst eine Platzhalter-ID (nur gültig, solange data/accessoires.json fehlt).
func _erstes_accessoire(slot: String) -> String:
	if slot == "kopf" and _gs.accessoire_ist_bekannt("strohhut"):
		return "strohhut"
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
