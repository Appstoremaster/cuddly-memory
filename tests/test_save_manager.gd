extends RefCounted
## Tests für core/save_manager.gd + Offline-Zeit beim Laden (Agent 6).

var pruefer

const T: int = 1_700_000_000
const TEST_PFAD: String = "user://test_save_manager.json"
const FEHLT_PFAD: String = "user://test_gibt_es_nicht.json"


func test_frische_testumgebung() -> void:
	_aufraeumen(TEST_PFAD)
	_aufraeumen(FEHLT_PFAD)
	GameState.neues_spiel()
	pruefer.pruefe_falsch(SaveManager.spielstand_existiert(TEST_PFAD), "Testpfad ist am Anfang leer")


func test_roundtrip_speichern_und_laden() -> void:
	_aufraeumen(TEST_PFAD)
	GameState.neues_spiel()
	GameState.ressource_addieren("holz", 42.5)
	GameState.ressource_addieren("gold", 7.0)
	var angelegt: bool = GameState.tier_hinzufuegen("ziege", {"name": "Berta"})
	pruefer.pruefe_wahr(angelegt, "Ziege lässt sich anlegen")
	var gebaeude_id: String = GameState.gebaeude_hinzufuegen("farmhaus", "hof", Vector2(300.0, 400.0))
	GameState.gebaeude_verschieben(gebaeude_id, Vector2(512.5, 333.25))
	GameState.gebiet_wechseln("wildpfad")

	var gespeichert: bool = SaveManager.speichern(TEST_PFAD)
	pruefer.pruefe_wahr(gespeichert, "speichern liefert true" + _fehler_text())
	pruefer.pruefe_wahr(FileAccess.file_exists(TEST_PFAD), "Spielstanddatei existiert nach dem Speichern")
	pruefer.pruefe_falsch(FileAccess.file_exists(TEST_PFAD + ".tmp"), "keine .tmp-Datei nach dem Speichern übrig")

	# Zustand zurücksetzen und neu laden.
	GameState.neues_spiel()
	pruefer.pruefe_gleich(GameState.ressourcen_wert("holz"), 0.0, "Holz ist nach neues_spiel wieder 0")
	var geladen: bool = SaveManager.laden(TEST_PFAD)
	pruefer.pruefe_wahr(geladen, "laden liefert true" + _fehler_text())
	pruefer.pruefe_nahe(GameState.ressourcen_wert("holz"), 42.5, 0.001, "Holz bleibt erhalten")
	pruefer.pruefe_nahe(GameState.ressourcen_wert("gold"), 7.0, 0.001, "Gold bleibt erhalten")
	pruefer.pruefe_wahr(GameState.tier_besitzen("ziege"), "Ziege bleibt erhalten")
	pruefer.pruefe_gleich(str(GameState.tier_holen("ziege").get("name", "")), "Berta", "Tierfelder bleiben erhalten")
	pruefer.pruefe_gleich(GameState.aktuelles_gebiet(), "wildpfad", "Gebiet bleibt erhalten")
	var pos: Vector2 = GameState.gebaeude_position(gebaeude_id)
	pruefer.pruefe_nahe(pos.x, 512.5, 0.01, "Gebäude-X bleibt erhalten")
	pruefer.pruefe_nahe(pos.y, 333.25, 0.01, "Gebäude-Y bleibt erhalten")
	_aufraeumen(TEST_PFAD)


func test_zweites_speichern_ueberschreibt() -> void:
	_aufraeumen(TEST_PFAD)
	GameState.neues_spiel()
	GameState.ressource_addieren("stein", 11.0)
	pruefer.pruefe_wahr(SaveManager.speichern(TEST_PFAD), "erstes Speichern klappt" + _fehler_text())
	GameState.ressource_addieren("stein", 89.0)
	pruefer.pruefe_wahr(SaveManager.speichern(TEST_PFAD), "zweites Speichern überschreibt die Datei" + _fehler_text())
	pruefer.pruefe_falsch(FileAccess.file_exists(TEST_PFAD + ".tmp"), "keine .tmp-Datei nach dem Überschreiben übrig")
	GameState.neues_spiel()
	pruefer.pruefe_wahr(SaveManager.laden(TEST_PFAD), "laden nach dem Überschreiben klappt" + _fehler_text())
	pruefer.pruefe_nahe(GameState.ressourcen_wert("stein"), 100.0, 0.001, "neuer Wert 100 statt altem Wert 11")
	_aufraeumen(TEST_PFAD)


func test_fehlende_datei_laden_false() -> void:
	_aufraeumen(FEHLT_PFAD)
	GameState.neues_spiel()
	pruefer.pruefe_falsch(SaveManager.laden(FEHLT_PFAD), "laden ohne Datei liefert false")
	pruefer.pruefe_nicht_gleich(SaveManager.letzter_fehler, "", "letzter_fehler ist gesetzt")


func test_kaputte_json_laden_false() -> void:
	_aufraeumen(TEST_PFAD)
	_datei_schreiben(TEST_PFAD, "{ das ist kein json")
	GameState.neues_spiel()
	pruefer.pruefe_falsch(SaveManager.laden(TEST_PFAD), "kaputtes JSON liefert false")
	pruefer.pruefe_nicht_gleich(SaveManager.letzter_fehler, "", "letzter_fehler ist bei kaputtem JSON gesetzt")
	# Kein Objekt, sondern eine Liste.
	_datei_schreiben(TEST_PFAD, "[1, 2, 3]")
	pruefer.pruefe_falsch(SaveManager.laden(TEST_PFAD), "JSON-Liste liefert false")
	pruefer.pruefe_wahr(GameState.tier_besitzen("katze"), "GameState bleibt bei kaputter Datei unverändert")
	_aufraeumen(TEST_PFAD)


func test_offline_zeit_beim_laden() -> void:
	_aufraeumen(TEST_PFAD)
	_datei_schreiben(TEST_PFAD, _spielstand_json(T, T))
	pruefer.pruefe_wahr(SaveManager.laden(TEST_PFAD, T + 3600), "laden mit fester Zeit klappt" + _fehler_text())
	pruefer.pruefe_gleich(GameState.letzter_offline_gewinn_sekunden, 3600, "1 h Abwesenheit ergibt 3600 Offline-Sekunden")
	pruefer.pruefe_gleich(int(GameState.daten["uhr_marke_utc"]), T + 3600, "Marke steht nach dem Laden auf jetzt")
	pruefer.pruefe_gleich(int(GameState.daten["zuletzt_gesehen_utc"]), T + 3600, "zuletzt_gesehen steht nach dem Laden auf jetzt")
	# Gleiche Zeit noch einmal laden: kein doppelter Gewinn.
	pruefer.pruefe_wahr(SaveManager.laden(TEST_PFAD, T + 3600), "zweites Laden klappt")
	pruefer.pruefe_gleich(GameState.letzter_offline_gewinn_sekunden, 0, "zweites Laden mit gleicher Zeit ergibt 0 Sekunden")
	_aufraeumen(TEST_PFAD)


func test_offline_zeit_cap_beim_laden() -> void:
	_aufraeumen(TEST_PFAD)
	_datei_schreiben(TEST_PFAD, _spielstand_json(T, T))
	pruefer.pruefe_wahr(SaveManager.laden(TEST_PFAD, T + 30 * 3600), "laden nach 30 h klappt" + _fehler_text())
	pruefer.pruefe_gleich(GameState.letzter_offline_gewinn_sekunden, 12 * 3600, "Offline-Zeit wird auf den Standard-Cap 12 h begrenzt")
	_aufraeumen(TEST_PFAD)


func test_uhr_zurueck_beim_laden() -> void:
	_aufraeumen(TEST_PFAD)
	_datei_schreiben(TEST_PFAD, _spielstand_json(T, T))
	pruefer.pruefe_wahr(SaveManager.laden(TEST_PFAD, T - 3600), "laden mit zurückgestellter Uhr klappt" + _fehler_text())
	pruefer.pruefe_gleich(GameState.letzter_offline_gewinn_sekunden, 0, "Uhr zurück ergibt 0 Offline-Sekunden")
	pruefer.pruefe_gleich(int(GameState.daten["uhr_marke_utc"]), T, "Marke bleibt bei zurückgestellter Uhr erhalten")
	pruefer.pruefe_gleich(int(GameState.daten["zuletzt_gesehen_utc"]), T, "zuletzt_gesehen wird nicht gesenkt")
	_aufraeumen(TEST_PFAD)


func test_neuer_spielstand_null_offline_sekunden() -> void:
	GameState.neues_spiel()
	pruefer.pruefe_gleich(GameState.letzter_offline_gewinn_sekunden, 0, "neues_spiel liefert 0 Offline-Sekunden")
	pruefer.pruefe_wahr(GameState.tier_besitzen("katze"), "neues_spiel enthält die Startkatze")
	var jetzt: int = Zeitquelle.jetzt_utc()
	var marke: int = int(GameState.daten.get("uhr_marke_utc", 0))
	pruefer.pruefe_nahe(float(marke), float(jetzt), 5.0, "neues_spiel setzt die Zeitmarke auf jetzt")


func test_loeschen() -> void:
	_aufraeumen(TEST_PFAD)
	GameState.neues_spiel()
	pruefer.pruefe_wahr(SaveManager.speichern(TEST_PFAD), "speichern klappt" + _fehler_text())
	pruefer.pruefe_wahr(SaveManager.spielstand_existiert(TEST_PFAD), "Datei existiert")
	pruefer.pruefe_wahr(SaveManager.loeschen(TEST_PFAD), "loeschen liefert true")
	pruefer.pruefe_falsch(FileAccess.file_exists(TEST_PFAD), "Datei ist nach loeschen weg")
	pruefer.pruefe_wahr(SaveManager.loeschen(TEST_PFAD), "loeschen einer fehlenden Datei liefert true")


# --- Helfer -----------------------------------------------------------------

func _fehler_text() -> String:
	if SaveManager.letzter_fehler == "":
		return ""
	return " [SaveManager: %s]" % SaveManager.letzter_fehler


func _spielstand_json(zuletzt: int, marke: int) -> String:
	var daten: Dictionary = {
		"save_version": 1,
		"zuletzt_gesehen_utc": zuletzt,
		"uhr_marke_utc": marke,
		"ressourcen": {"holz": 5.0},
	}
	return JSON.stringify(daten)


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
