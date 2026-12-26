extends RefCounted
## Tests für die platzierbaren Wege (Runde 2: Welt-Topologie & PNG-Platzhalter, Agent 6).
## Prüft core/game_state.gd (weg_*, weg_werkzeug) und Speichern/Laden über core/save_manager.gd.
## Die Sichtbarkeit in der Hof-Szene prüft scenes/world/pruefung_platzierung.gd (Agent 3).

var pruefer

const TEST_PFAD: String = "user://test_wege.json"
const T: int = 1_700_000_000


func test_weg_hinzufuegen_alle_typen() -> void:
	GameState.neues_spiel()
	var ids: Array[String] = []
	var typen: Array = GameState.WEG_TYPEN
	pruefer.pruefe_gleich(typen.size(), 4, "vier Wegtypen (gerade, kurve, kreuzung, ende)")
	for i: int in typen.size():
		var typ: String = str(typen[i])
		var pos: Vector2 = Vector2(336.0 + 96.0 * float(i) + 48.0, 856.0)
		var id: String = GameState.weg_hinzufuegen(typ, "hof", pos, i)
		pruefer.pruefe_wahr(id != "", "Wegkachel %s angelegt" % typ)
		pruefer.pruefe_falsch(ids.has(id), "Weg-ID %s ist eindeutig" % id)
		ids.append(id)
		var eintrag: Dictionary = GameState.weg_holen(id)
		pruefer.pruefe_gleich(str(eintrag.get("typ", "")), typ, "Typ von %s gespeichert" % id)
		pruefer.pruefe_gleich(str(eintrag.get("gebiet", "")), "hof", "Gebiet von %s ist hof" % id)
		pruefer.pruefe_gleich(int(eintrag.get("rotation", -1)), i, "Rotation von %s ist %d" % [id, i])
		pruefer.pruefe_wahr(GameState.weg_position(id).distance_to(pos) <= 0.001, "Position von %s gespeichert" % id)
		pruefer.pruefe_gleich(GameState.weg_rotation(id), i, "weg_rotation liefert %d für %s" % [i, id])
	pruefer.pruefe_gleich(GameState.wege_liste("hof").size(), 4, "vier Wegkacheln im Hof")
	pruefer.pruefe_gleich(GameState.wege_liste().size(), 4, "wege_liste() ohne Filter liefert alle")
	pruefer.pruefe_wahr(GameState.wege_liste("stadt").is_empty(), "keine Wegkacheln in der Stadt")
	pruefer.pruefe_wahr(typeof(GameState.daten.get("wege")) == TYPE_ARRAY, "Spielstand enthält das Feld wege als Liste")


func test_ungueltige_typen_und_rotation() -> void:
	GameState.neues_spiel()
	pruefer.pruefe_gleich(GameState.weg_hinzufuegen("gibt_es_nicht", "hof", Vector2(400.0, 900.0)), "", "ungültiger Typ liefert leere ID")
	pruefer.pruefe_gleich(GameState.weg_hinzufuegen("gerade", "", Vector2(400.0, 900.0)), "", "leeres Gebiet liefert leere ID")
	pruefer.pruefe_wahr(GameState.wege_liste().is_empty(), "nichts angelegt")
	var id5: String = GameState.weg_hinzufuegen("gerade", "hof", Vector2(432.0, 904.0), 5)
	pruefer.pruefe_gleich(GameState.weg_rotation(id5), 1, "Rotation 5 wird auf 1 normalisiert (90-Grad-Schritte)")
	var id_neg: String = GameState.weg_hinzufuegen("kurve", "hof", Vector2(528.0, 904.0), -1)
	pruefer.pruefe_gleich(GameState.weg_rotation(id_neg), 3, "Rotation -1 wird auf 3 normalisiert")
	pruefer.pruefe_nicht_gleich(id5, id_neg, "IDs bleiben eindeutig")


func test_weg_verschieben() -> void:
	GameState.neues_spiel()
	var id: String = GameState.weg_hinzufuegen("kurve", "hof", Vector2(432.0, 856.0), 2)
	pruefer.pruefe_wahr(GameState.weg_verschieben(id, Vector2(624.0, 1048.0)), "Verschieben klappt")
	pruefer.pruefe_wahr(GameState.weg_position(id).distance_to(Vector2(624.0, 1048.0)) <= 0.001, "neue Position gespeichert")
	pruefer.pruefe_gleich(GameState.weg_rotation(id), 2, "Rotation bleibt ohne Angabe erhalten")
	pruefer.pruefe_wahr(GameState.weg_verschieben(id, Vector2(720.0, 1048.0), 3), "Verschieben mit Drehung klappt")
	pruefer.pruefe_gleich(GameState.weg_rotation(id), 3, "Rotation auf 3 geändert")
	pruefer.pruefe_wahr(GameState.weg_position(id).distance_to(Vector2(720.0, 1048.0)) <= 0.001, "zweite Position gespeichert")
	pruefer.pruefe_falsch(GameState.weg_verschieben("gibt_es_nicht", Vector2(1.0, 1.0)), "unbekannte ID liefert false")
	pruefer.pruefe_wahr(GameState.weg_holen("gibt_es_nicht").is_empty(), "weg_holen für unbekannte ID ist leer")
	pruefer.pruefe_wahr(GameState.weg_position("gibt_es_nicht") == Vector2.ZERO, "weg_position unbekannter ID ist (0,0)")
	pruefer.pruefe_gleich(GameState.weg_rotation("gibt_es_nicht"), 0, "weg_rotation unbekannter ID ist 0")


func test_wege_liste_filter_und_entfernen() -> void:
	GameState.neues_spiel()
	var a: String = GameState.weg_hinzufuegen("gerade", "hof", Vector2(432.0, 856.0), 0)
	var b: String = GameState.weg_hinzufuegen("ende", "hof", Vector2(528.0, 856.0), 0)
	var c: String = GameState.weg_hinzufuegen("kreuzung", "stadt", Vector2(400.0, 400.0), 0)
	pruefer.pruefe_gleich(GameState.wege_liste("hof").size(), 2, "zwei Kacheln im Hof")
	pruefer.pruefe_gleich(GameState.wege_liste("stadt").size(), 1, "eine Kachel in der Stadt")
	pruefer.pruefe_wahr(GameState.weg_entfernen(a), "Entfernen von a klappt")
	pruefer.pruefe_falsch(GameState.weg_entfernen(a), "nochmaliges Entfernen liefert false")
	pruefer.pruefe_wahr(GameState.weg_holen(a).is_empty(), "a ist entfernt")
	pruefer.pruefe_gleich(GameState.wege_liste("hof").size(), 1, "nur b bleibt im Hof")
	pruefer.pruefe_wahr(not GameState.weg_holen(b).is_empty() and not GameState.weg_holen(c).is_empty(), "b und c bleiben erhalten")
	pruefer.pruefe_gleich(GameState.wege_liste().size(), 2, "insgesamt zwei Kacheln übrig")
	var d: String = GameState.weg_hinzufuegen("gerade", "hof", Vector2(432.0, 856.0), 0)
	pruefer.pruefe_wahr(d != "", "nach dem Entfernen lässt sich wieder eine gerade Kachel anlegen")
	var doppelt: int = 0
	for w_v: Variant in GameState.wege_liste():
		if str((w_v as Dictionary).get("instanz_id", "")) == d:
			doppelt += 1
	pruefer.pruefe_gleich(doppelt, 1, "neue Kachel-ID '%s' kommt genau einmal vor" % d)
	pruefer.pruefe_gleich(GameState.wege_liste("hof").size(), 2, "wieder zwei Kacheln im Hof")


func test_weg_werkzeug_zustand() -> void:
	GameState.weg_werkzeug_setzen(false, "gerade", 0, false)
	pruefer.pruefe_falsch(bool(GameState.weg_werkzeug.get("aktiv", true)), "Werkzeug anfangs aus")
	GameState.weg_werkzeug_setzen(true, "kurve", 1, false)
	pruefer.pruefe_wahr(bool(GameState.weg_werkzeug.get("aktiv", false)), "Werkzeug aktiv")
	pruefer.pruefe_gleich(str(GameState.weg_werkzeug.get("typ", "")), "kurve", "Typ kurve gesetzt")
	pruefer.pruefe_gleich(int(GameState.weg_werkzeug.get("rotation", -1)), 1, "Rotation 1 gesetzt")
	GameState.weg_werkzeug_setzen(true, "gibt_es_nicht", -1, true)
	pruefer.pruefe_gleich(str(GameState.weg_werkzeug.get("typ", "")), "kurve", "ungültiger Typ ändert den Typ nicht")
	pruefer.pruefe_gleich(int(GameState.weg_werkzeug.get("rotation", -1)), 1, "-1 lässt die Rotation unverändert")
	pruefer.pruefe_wahr(bool(GameState.weg_werkzeug.get("entfernen", false)), "Entfernen umgeschaltet")
	GameState.weg_werkzeug_setzen(false, "gerade", 0, false)
	pruefer.pruefe_falsch(bool(GameState.weg_werkzeug.get("aktiv", true)), "Werkzeug wieder aus")
	pruefer.pruefe_falsch(bool(GameState.weg_werkzeug.get("entfernen", true)), "Entfernen wieder aus")


func test_speichern_und_laden_der_wege() -> void:
	_aufraeumen(TEST_PFAD)
	GameState.neues_spiel()
	var id1: String = GameState.weg_hinzufuegen("gerade", "hof", Vector2(432.0, 856.0), 0)
	var id2: String = GameState.weg_hinzufuegen("kurve", "hof", Vector2(1200.0, 1048.0), 1)
	var id3: String = GameState.weg_hinzufuegen("ende", "hof", Vector2(1488.0, 1432.0), 2)
	GameState.weg_entfernen(id1)
	pruefer.pruefe_wahr(SaveManager.speichern(TEST_PFAD), "Speichern klappt" + _fehler_text())
	GameState.neues_spiel()
	pruefer.pruefe_wahr(GameState.wege_liste().is_empty(), "nach neues_spiel sind keine Wege da")
	pruefer.pruefe_wahr(SaveManager.laden(TEST_PFAD), "Laden klappt" + _fehler_text())
	pruefer.pruefe_gleich(GameState.wege_liste("hof").size(), 2, "zwei Wegkacheln nach dem Laden")
	pruefer.pruefe_wahr(GameState.weg_position(id2).distance_to(Vector2(1200.0, 1048.0)) <= 0.001, "Position von id2 bleibt erhalten")
	pruefer.pruefe_gleich(GameState.weg_rotation(id2), 1, "Rotation von id2 bleibt erhalten")
	pruefer.pruefe_gleich(str(GameState.weg_holen(id2).get("typ", "")), "kurve", "Typ von id2 bleibt erhalten")
	pruefer.pruefe_gleich(str(GameState.weg_holen(id2).get("gebiet", "")), "hof", "Gebiet von id2 bleibt erhalten")
	pruefer.pruefe_wahr(GameState.weg_position(id3).distance_to(Vector2(1488.0, 1432.0)) <= 0.001, "Position von id3 bleibt erhalten")
	pruefer.pruefe_gleich(GameState.weg_rotation(id3), 2, "Rotation von id3 bleibt erhalten")
	pruefer.pruefe_wahr(GameState.weg_holen(id1).is_empty(), "entfernte Kachel id1 bleibt entfernt")
	pruefer.pruefe_gleich(GameState.wege_liste().size(), 2, "genau zwei Kacheln nach dem Laden")
	_aufraeumen(TEST_PFAD)


func test_alter_spielstand_ohne_wege() -> void:
	_aufraeumen(TEST_PFAD)
	_datei_schreiben(TEST_PFAD, JSON.stringify({
		"save_version": 1,
		"zuletzt_gesehen_utc": T,
		"uhr_marke_utc": T,
		"ressourcen": {"holz": 5.0},
	}))
	GameState.neues_spiel()
	pruefer.pruefe_wahr(SaveManager.laden(TEST_PFAD, T), "alter Spielstand ohne wege lädt" + _fehler_text())
	pruefer.pruefe_wahr(typeof(GameState.daten.get("wege")) == TYPE_ARRAY, "fehlendes wege-Feld wird als Liste ergänzt")
	pruefer.pruefe_wahr(GameState.wege_liste().is_empty(), "alte Spielstände starten ohne Wegkacheln")
	var id: String = GameState.weg_hinzufuegen("gerade", "hof", Vector2(432.0, 856.0), 0)
	pruefer.pruefe_wahr(id != "", "nach dem Laden lassen sich Wege anlegen")
	_aufraeumen(TEST_PFAD)


func test_alter_spielstand_mit_alten_gebieten() -> void:
	_aufraeumen(TEST_PFAD)
	_datei_schreiben(TEST_PFAD, JSON.stringify({
		"save_version": 1,
		"zuletzt_gesehen_utc": T,
		"uhr_marke_utc": T,
		"gebiet": "wildpfad",
		"freigeschaltet": {"gebiete": ["hof", "wildpfad", "lichtung", "bergwerk", "stadt"], "quests": []},
		"ressourcen": {"holz": 5.0},
	}))
	GameState.neues_spiel()
	pruefer.pruefe_wahr(SaveManager.laden(TEST_PFAD, T), "alter Spielstand mit alten Gebieten lädt" + _fehler_text())
	var gebiete: Array = GameState.daten["freigeschaltet"]["gebiete"]
	for id: String in GameState.GEBIETE_BASIS:
		pruefer.pruefe_wahr(gebiete.has(id), "Gebiet '%s' ist nach der Migration freigeschaltet" % id)
	for alt: String in ["wildpfad", "lichtung", "bergwerk"]:
		pruefer.pruefe_falsch(gebiete.has(alt), "altes Gebiet '%s' wurde entfernt" % alt)
	pruefer.pruefe_gleich(GameState.GEBIETE_BASIS.size(), 9, "neun Basis-Gebiete (inkl. Unbenanntes Land und Nordpfad)")
	pruefer.pruefe_gleich(gebiete.size(), GameState.GEBIETE_BASIS.size(), "genau die 9 Basis-Gebiete sind freigeschaltet")
	pruefer.pruefe_wahr(gebiete.has("westland"), "Unbenanntes Land ist nach der Migration freigeschaltet")
	pruefer.pruefe_gleich(GameState.aktuelles_gebiet(), "hof", "altes aktuelles Gebiet 'wildpfad' wird auf den Hof umgestellt")
	pruefer.pruefe_wahr(GameState.gebiet_wechseln("kreuzung"), "Wechsel zur Kreuzung klappt nach der Migration")
	pruefer.pruefe_gleich(GameState.aktuelles_gebiet(), "kreuzung", "aktuelles Gebiet ist Kreuzung")
	pruefer.pruefe_wahr(GameState.gebiet_wechseln("sackgasse"), "Wechsel ins Ressourcenlager klappt")
	pruefer.pruefe_wahr(GameState.gebiet_wechseln("nordpfad"), "Wechsel auf den Nordpfad klappt")
	pruefer.pruefe_wahr(GameState.gebiet_wechseln("waldlichtung"), "Wechsel in die Waldlichtung klappt")
	pruefer.pruefe_wahr(GameState.gebiet_wechseln("kolosseum"), "Wechsel ins Kolosseum klappt")
	pruefer.pruefe_wahr(GameState.gebiet_wechseln("waldsee"), "Wechsel zum Waldsee klappt")
	_aufraeumen(TEST_PFAD)


# --- Helfer -----------------------------------------------------------------

func _fehler_text() -> String:
	if SaveManager.letzter_fehler == "":
		return ""
	return " [SaveManager: %s]" % SaveManager.letzter_fehler


func _datei_schreiben(pfad: String, inhalt: String) -> void:
	var datei: FileAccess = FileAccess.open(pfad, FileAccess.WRITE)
	if datei == null:
		pruefer.pruefe_wahr(false, "Testdatei nicht schreibbar: " + pfad)
		return
	datei.store_string(inhalt)
	datei.close()


func _aufraeumen(pfad: String) -> void:
	for p: String in [pfad, pfad + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
