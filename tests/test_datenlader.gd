extends RefCounted
## Tests für core/datenlader.gd und Standardwerte bei fehlenden Datendateien (Agent 6).

var pruefer


func test_fehlende_datei_liefert_leeres_dict() -> void:
	var daten: Dictionary = Datenlader.laden("gibt_es_nicht_xyz")
	pruefer.pruefe_wahr(daten.is_empty(), "fehlende Datei liefert ein leeres Dictionary")
	pruefer.pruefe_wahr(typeof(daten) == TYPE_DICTIONARY, "Ergebnis ist ein Dictionary")


func test_fehlende_liste_und_eintrag() -> void:
	pruefer.pruefe_gleich(Datenlader.liste("gibt_es_nicht_xyz", "tiere").size(), 0, "fehlende Datei liefert leere Liste")
	pruefer.pruefe_wahr(Datenlader.eintrag("gibt_es_nicht_xyz", "tiere", "katze").is_empty(), "fehlende Datei liefert leeren Eintrag")


func test_alle_bekannten_dateien_laden_ohne_absturz() -> void:
	for dateiname: String in Datenlader.DATEIEN:
		var daten: Dictionary = Datenlader.laden(dateiname)
		pruefer.pruefe_wahr(typeof(daten) == TYPE_DICTIONARY, "laden(%s) liefert ein Dictionary" % dateiname)
		pruefer.pruefe_wahr(Datenlader.DATEIEN.has("kurven"), "DATEIEN kennt kurven")
	pruefer.pruefe_wahr(Datenlader.DATEIEN.has("tiere"), "DATEIEN kennt tiere")
	pruefer.pruefe_wahr(Datenlader.DATEIEN.has("runs"), "DATEIEN kennt runs (Runde 4)")
	pruefer.pruefe_wahr(Datenlader.laden("runs").size() > 0, "data/runs.json ist geladen und nicht leer")
	var runs: Dictionary = Datenlader.laden("runs")
	pruefer.pruefe_gleich(int(runs.get("dauer_sekunden", 0)), 240, "data/runs.json: Run dauert 240 s (4 Minuten)")
	pruefer.pruefe_gleich(int(runs.get("max_tiere", 0)), 5, "data/runs.json: Run mit höchstens 5 Tieren")
	pruefer.pruefe_wahr(Datenlader.DATEIEN.has("tutorials"), "DATEIEN kennt tutorials (Runde 5)")
	var tutorials: Array = Datenlader.liste("tutorials", "tutorials")
	pruefer.pruefe_gleich(tutorials.size(), 15, "data/tutorials.json: 15 Tutorials (9 Gebiete, 6 Mechaniken)")
	pruefer.pruefe_gleich(Datenlader.laden("tutorials").size(), 1, "data/tutorials.json ist geladen und hat ein Objekt mit tutorials")


func test_kurven_fehlt_standard_cap_12_stunden() -> void:
	var kurven_pfad: String = "res://data/kurven.json"
	var cap: int = int(SaveManager.call("_cap_sekunden"))
	if FileAccess.file_exists(kurven_pfad):
		var kurven: Dictionary = Datenlader.laden("kurven")
		var stunden: float = float(kurven.get("offline_cap_stunden", 12.0))
		pruefer.pruefe_gleich(cap, int(maxf(0.0, stunden) * 3600.0), "Cap aus vorhandener kurven.json")
	else:
		pruefer.pruefe_gleich(cap, 12 * 3600, "ohne kurven.json gilt der Standard-Cap 12 h = 43200 s")


func test_spielstart_ohne_datendateien() -> void:
	GameState.neues_spiel()
	pruefer.pruefe_wahr(GameState.tier_besitzen("katze"), "Startkatze auch ohne Datendateien vorhanden")
	pruefer.pruefe_nahe(GameState.ressource_addieren("holz", 1.0), 1.0, 0.001, "Ressourcen funktionieren ohne Datendateien")
	pruefer.pruefe_wahr(GameState.accessoire_anlegen("katze", "kopf", "strohhut"), "Accessoire auch ohne accessoires.json setzbar")
	pruefer.pruefe_wahr(GameState.accessoire_anlegen("katze", "kopf", ""), "Accessoire wieder leerbar")
