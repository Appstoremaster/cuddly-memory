extends RefCounted
## Tests Runde 3: Fortschritt/Sperre „waldsee_besucht“, Datenmigration und Navigation (Agent 6).
## Prüft core/game_state.gd (fortschritt_*, gebiet_wechseln), SaveManager-Roundtrip und statische Belege
## für Zurück-Taste → Hof (scenes/main/main.gd), HUD-Knopf (scenes/ui/hud.gd) und die Speer-Wachen-Sperre
## (scenes/world/gebiet_layout.gd). Die Laufzeit-Sperre am Tor prüft scenes/world/pruefung_platzierung.gd.

var pruefer

const TEST_PFAD: String = "user://test_fortschritt.json"
const T: int = 1_700_000_000
var _empfangen: Array[String] = []


func _empfange_fortschritt(schluessel: String) -> void:
	_empfangen.append(schluessel)


func test_fortschritt_standard_nach_neuem_spiel() -> void:
	GameState.neues_spiel()
	var f: Variant = GameState.daten.get("fortschritt", null)
	pruefer.pruefe_wahr(typeof(f) == TYPE_DICTIONARY, "Spielstand enthält fortschritt als Dictionary")
	if typeof(f) == TYPE_DICTIONARY:
		pruefer.pruefe_falsch(bool((f as Dictionary).get("waldsee_besucht", true)), "waldsee_besucht ist anfangs false")
	pruefer.pruefe_wahr(GameState.fortschritt_erfuellt(""), "leerer Schlüssel gilt als erfüllt")
	pruefer.pruefe_falsch(GameState.fortschritt_erfuellt("waldsee_besucht"), "waldsee_besucht ist anfangs nicht erfüllt")
	pruefer.pruefe_falsch(GameState.fortschritt_erfuellt("gibt_es_nicht"), "unbekannter Schlüssel ist nicht erfüllt")
	pruefer.pruefe_wahr(GameState.aktuelles_gebiet() == "hof", "Startgebiet ist der Hof")


func test_waldsee_besuch_setzt_fortschritt_und_signal() -> void:
	GameState.neues_spiel()
	_empfangen.clear()
	if EventBus.fortschritt_geaendert.is_connected(_empfange_fortschritt):
		EventBus.fortschritt_geaendert.disconnect(_empfange_fortschritt)
	EventBus.fortschritt_geaendert.connect(_empfange_fortschritt)
	pruefer.pruefe_falsch(GameState.fortschritt_erfuellt("waldsee_besucht"), "vor dem Besuch nicht erfüllt")
	pruefer.pruefe_wahr(GameState.gebiet_wechseln("waldsee"), "Wechsel in den Waldsee klappt")
	pruefer.pruefe_wahr(GameState.fortschritt_erfuellt("waldsee_besucht"), "Waldsee-Besuch setzt waldsee_besucht")
	pruefer.pruefe_gleich(_empfangen.count("waldsee_besucht"), 1, "fortschritt_geaendert meldet 'waldsee_besucht' genau einmal")
	# Runde 4: Neues Fortschrittssignal 'gebiet:<id>' für besuchte Gebiete (Guide-Fortschritt) – zusaetzlich, genau einmal.
	pruefer.pruefe_gleich(_empfangen.count("gebiet:waldsee"), 1, "erster Waldsee-Besuch meldet 'gebiet:waldsee' genau einmal (besuchte Gebiete)")
	pruefer.pruefe_gleich(_empfangen.size(), 2, "erster Waldsee-Besuch meldet genau zwei Fortschrittssignale")
	pruefer.pruefe_wahr(GameState.gebiet_wechseln("hof"), "Rückkehr in den Hof klappt")
	pruefer.pruefe_wahr(GameState.fortschritt_erfuellt("waldsee_besucht"), "Flag bleibt nach der Rückkehr gesetzt")
	pruefer.pruefe_wahr(GameState.gebiet_wechseln("waldsee"), "zweiter Waldsee-Besuch klappt")
	pruefer.pruefe_gleich(_empfangen.count("waldsee_besucht"), 1, "zweiter Besuch meldet 'waldsee_besucht' nicht erneut")
	pruefer.pruefe_gleich(_empfangen.count("gebiet:waldsee"), 1, "zweiter Besuch meldet 'gebiet:waldsee' nicht erneut")
	pruefer.pruefe_gleich(_empfangen.size(), 2, "zweiter Besuch meldet keine weiteren Fortschrittssignale")
	if EventBus.fortschritt_geaendert.is_connected(_empfange_fortschritt):
		EventBus.fortschritt_geaendert.disconnect(_empfange_fortschritt)


func test_fortschritt_setzen() -> void:
	GameState.neues_spiel()
	GameState.fortschritt_setzen("waldsee_besucht", true)
	pruefer.pruefe_wahr(GameState.fortschritt_erfuellt("waldsee_besucht"), "fortschritt_setzen(true) setzt das Flag")
	GameState.fortschritt_setzen("waldsee_besucht", false)
	pruefer.pruefe_falsch(GameState.fortschritt_erfuellt("waldsee_besucht"), "fortschritt_setzen(false) löscht das Flag")
	var vorher: int = (GameState.daten["fortschritt"] as Dictionary).size()
	GameState.fortschritt_setzen("", true)
	pruefer.pruefe_gleich((GameState.daten["fortschritt"] as Dictionary).size(), vorher, "leerer Schlüssel wird nicht gespeichert")
	GameState.fortschritt_setzen("anderer_schluessel", true)
	pruefer.pruefe_wahr(GameState.fortschritt_erfuellt("anderer_schluessel"), "weitere Fortschritts-Schlüssel sind möglich")


func test_fortschritt_speichern_und_laden() -> void:
	_aufraeumen(TEST_PFAD)
	GameState.neues_spiel()
	pruefer.pruefe_falsch(GameState.fortschritt_erfuellt("waldsee_besucht"), "frisch: nicht erfüllt")
	pruefer.pruefe_wahr(GameState.gebiet_wechseln("waldsee"), "Waldsee besuchen")
	pruefer.pruefe_wahr(SaveManager.speichern(TEST_PFAD), "Speichern klappt" + _fehler_text())
	GameState.neues_spiel()
	pruefer.pruefe_falsch(GameState.fortschritt_erfuellt("waldsee_besucht"), "nach neues_spiel wieder false")
	pruefer.pruefe_wahr(SaveManager.laden(TEST_PFAD, T), "Laden klappt" + _fehler_text())
	pruefer.pruefe_wahr(GameState.fortschritt_erfuellt("waldsee_besucht"), "waldsee_besucht bleibt nach Speichern/Laden erhalten")
	pruefer.pruefe_gleich(GameState.aktuelles_gebiet(), "waldsee", "Gebiet bleibt Waldsee")
	_aufraeumen(TEST_PFAD)


func test_alter_spielstand_ohne_fortschritt() -> void:
	_aufraeumen(TEST_PFAD)
	_datei_schreiben(TEST_PFAD, JSON.stringify({
		"save_version": 1,
		"zuletzt_gesehen_utc": T,
		"uhr_marke_utc": T,
		"gebiet": "hof",
		"ressourcen": {"holz": 5.0},
	}))
	GameState.neues_spiel()
	pruefer.pruefe_wahr(SaveManager.laden(TEST_PFAD, T), "alter Spielstand ohne fortschritt lädt" + _fehler_text())
	var f: Variant = GameState.daten.get("fortschritt", null)
	pruefer.pruefe_wahr(typeof(f) == TYPE_DICTIONARY, "fehlendes fortschritt-Feld wird als Dictionary ergänzt")
	if typeof(f) == TYPE_DICTIONARY:
		pruefer.pruefe_falsch(bool((f as Dictionary).get("waldsee_besucht", true)), "waldsee_besucht startet false")
	pruefer.pruefe_falsch(GameState.fortschritt_erfuellt("waldsee_besucht"), "ohne Waldsee-Besuch bleibt die Sperre zu")
	pruefer.pruefe_gleich(GameState.aktuelles_gebiet(), "hof", "Gebiet bleibt der Hof")
	_aufraeumen(TEST_PFAD)


func test_alter_spielstand_im_waldsee_setzt_besuch() -> void:
	_aufraeumen(TEST_PFAD)
	_datei_schreiben(TEST_PFAD, JSON.stringify({
		"save_version": 1,
		"zuletzt_gesehen_utc": T,
		"uhr_marke_utc": T,
		"gebiet": "waldsee",
		"ressourcen": {"holz": 5.0},
	}))
	GameState.neues_spiel()
	pruefer.pruefe_wahr(SaveManager.laden(TEST_PFAD, T), "alter Spielstand im Waldsee lädt" + _fehler_text())
	pruefer.pruefe_gleich(GameState.aktuelles_gebiet(), "waldsee", "aktuelles Gebiet bleibt Waldsee")
	pruefer.pruefe_wahr(GameState.fortschritt_erfuellt("waldsee_besucht"), "wer im Waldsee steht, hat ihn besucht (Flag true)")
	_aufraeumen(TEST_PFAD)


func test_alter_runde2_spielstand_bekommt_westland() -> void:
	_aufraeumen(TEST_PFAD)
	_datei_schreiben(TEST_PFAD, JSON.stringify({
		"save_version": 1,
		"zuletzt_gesehen_utc": T,
		"uhr_marke_utc": T,
		"gebiet": "hof",
		"freigeschaltet": {"gebiete": ["hof", "stadt", "kolosseum", "waldsee", "kreuzung", "sackgasse", "waldlichtung"], "quests": []},
		"ressourcen": {"holz": 5.0},
	}))
	GameState.neues_spiel()
	pruefer.pruefe_wahr(SaveManager.laden(TEST_PFAD, T), "Runde-2-Spielstand (7 Gebiete) lädt" + _fehler_text())
	var gebiete: Array = GameState.daten["freigeschaltet"]["gebiete"]
	pruefer.pruefe_gleich(gebiete.size(), 9, "genau 9 Gebiete nach der Migration (inkl. Nordpfad)")
	pruefer.pruefe_wahr(gebiete.has("westland"), "westland ist nach der Migration freigeschaltet")
	for id: String in GameState.GEBIETE_BASIS:
		pruefer.pruefe_wahr(gebiete.has(id), "Gebiet '%s' ist freigeschaltet" % id)
	pruefer.pruefe_falsch(GameState.fortschritt_erfuellt("waldsee_besucht"), "Runde-2-Spielstand startet ohne Waldsee-Besuch")
	pruefer.pruefe_wahr(GameState.gebiet_wechseln("westland"), "Wechsel ins Unbenannte Land klappt nach der Migration")
	pruefer.pruefe_gleich(GameState.aktuelles_gebiet(), "westland", "aktuelles Gebiet ist westland")
	_aufraeumen(TEST_PFAD)


func test_zurueck_in_den_hof_aus_allen_gebieten() -> void:
	var andere: Array[String] = []
	for id: String in GameState.GEBIETE_BASIS:
		if id != "hof":
			andere.append(id)
	pruefer.pruefe_gleich(andere.size(), 8, "acht Gebiete außer dem Hof")
	for ziel: String in andere:
		GameState.neues_spiel()
		pruefer.pruefe_wahr(GameState.gebiet_wechseln(ziel), "Wechsel nach '%s' klappt" % ziel)
		pruefer.pruefe_wahr(GameState.gebiet_wechseln("hof"), "Zurück in den Hof von '%s' klappt" % ziel)
		pruefer.pruefe_gleich(GameState.aktuelles_gebiet(), "hof", "aktuelles Gebiet nach Rückkehr aus '%s' ist hof" % ziel)


func test_navigation_und_sperren_im_code_belegt() -> void:
	var main_code: String = FileAccess.get_file_as_string("res://scenes/main/main.gd")
	pruefer.pruefe_wahr(main_code.contains("NOTIFICATION_WM_GO_BACK_REQUEST"), "main.gd behandelt die Android-Zurück-Taste")
	pruefer.pruefe_wahr(main_code.contains("GameState.gebiet_wechseln(\"hof\")"), "Zurück-Taste führt in den Hof")
	pruefer.pruefe_wahr(main_code.contains("_ist_modal_offen()"), "Zurück-Taste respektiert offene Panels")
	pruefer.pruefe_wahr(main_code.contains("KEY_ESCAPE"), "Escape (Desktop) ist als Zurück-Taste verdrahtet")
	pruefer.pruefe_wahr(main_code.contains("func _unhandled_input"), "main.gd hat _unhandled_input für Escape")
	pruefer.pruefe_wahr(main_code.contains("\"westland\": \"res://scenes/world/westland.tscn\""), "main.gd kennt die Westland-Szene")
	pruefer.pruefe_wahr(main_code.contains("\"westland\": \"Unbenanntes Land\""), "main.gd kennt den Namen 'Unbenanntes Land'")
	var hud_code: String = FileAccess.get_file_as_string("res://scenes/ui/hud.gd")
	pruefer.pruefe_wahr(hud_code.contains("\"Zum Hof\""), "HUD hat den Knopf 'Zum Hof'")
	pruefer.pruefe_wahr(hud_code.contains("_hof_knopf.visible = gebiet != \"hof\""), "HUD zeigt 'Zum Hof' nur außerhalb des Hofs")
	pruefer.pruefe_wahr(hud_code.contains("GameState.gebiet_wechseln(\"hof\")"), "HUD-Knopf wechselt in den Hof")
	pruefer.pruefe_wahr(hud_code.contains("\"westland\": \"Unbenanntes Land\""), "HUD kennt den Gebietsnamen 'Unbenanntes Land'")
	var welt_code: String = FileAccess.get_file_as_string("res://scenes/world/gebiet_layout.gd")
	pruefer.pruefe_wahr(welt_code.contains("fortschritt_erfuellt"), "Welt prüft die Tor-Sperre über GameState.fortschritt_erfuellt")
	pruefer.pruefe_wahr(welt_code.contains("hinweis_gesperrt"), "Welt nutzt den kurzen Hinweis hinweis_gesperrt")
	pruefer.pruefe_wahr(welt_code.contains("wachen_gekreuzt.png"), "Welt zeigt die gekreuzten Speer-Wachen")
	pruefer.pruefe_wahr(welt_code.contains("speerwache.png"), "Welt zeigt nach Freigabe die Speer-Wachen")
	pruefer.pruefe_wahr(welt_code.contains("kolosseum_fern.png"), "Welt zeigt das ferne Kolosseum in der Stadt")
	pruefer.pruefe_wahr(welt_code.contains("angelplatz.png"), "Welt zeigt den Angelplatz im Waldsee")
	pruefer.pruefe_wahr(welt_code.contains("tanne.png"), "Welt zeigt Tannen im Waldsee/Westland")
	pruefer.pruefe_wahr(welt_code.contains("\"westland\""), "Welt kennt das Gebiet westland")
	pruefer.pruefe_falsch(welt_code.contains("Brunnen: Hier angelst"), "alte Brunnen-Angel-Aktion im Waldsee ist entfernt")
	pruefer.pruefe_wahr(FileAccess.file_exists("res://scenes/world/westland.tscn"), "westland.tscn existiert")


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
