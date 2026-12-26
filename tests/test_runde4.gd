extends RefCounted
## Tests Runde 4: Runs, Sammelplätze, besuchte Gebiete, Migration sowie Auto-Battler- und Sammel-Logik (Agent 6).
## Prüft core/game_state.gd (runs_*, beute_gutschreiben, sammelplatz_*, gebiete_besucht),
## scripts/runs/run_autobattler.gd (4:00-Timer, max. 5 Tiere, Miniboss/Boss, Beute/Punkte, Aufgeben),
## scripts/runs/sammel_logik.gd (Raten 2,0/1,5/2,0 pro Tier und Minute) und data/runs.json.

var pruefer

const TEST_PFAD: String = "user://test_runde4.json"
const T: int = 1_700_000_000
## Fünfkampf-Team laut Logik-Balancing (gewinnt den 4-Minuten-Run in jedem Seed).
const SIEG_TEAM: Array[String] = ["fuchs", "eule", "esel", "kuh", "ziege"]
var _runs_signale: int = 0
var _sammel_signale: int = 0


func _zaehle_runs() -> void:
	_runs_signale += 1


func _zaehle_sammel() -> void:
	_sammel_signale += 1


## Minimaler GameState-Ersatz für SammelLogik.anwenden().
class SammelStub extends RefCounted:
	var tiere: Dictionary = {}
	var gutschriften: Dictionary = {}

	func sammelplatz_tiere(spot_id: String) -> Array:
		var wert: Variant = tiere.get(spot_id, [])
		return wert if typeof(wert) == TYPE_ARRAY else []

	func ressource_addieren(ressource_id: String, menge: float) -> float:
		gutschriften[ressource_id] = float(gutschriften.get(ressource_id, 0.0)) + menge
		return float(gutschriften[ressource_id])


func test_runs_standard_eintragen_und_signal() -> void:
	GameState.neues_spiel()
	var r0: Dictionary = GameState.runs_daten()
	pruefer.pruefe_gleich(int(r0.get("gesamt", -1)), 0, "runs.gesamt startet bei 0")
	pruefer.pruefe_gleich(int(r0.get("beste_runde", -1)), 0, "runs.beste_runde startet bei 0")
	pruefer.pruefe_gleich(int(r0.get("beste_punkte", -1)), 0, "runs.beste_punkte startet bei 0")
	_runs_signale = 0
	if EventBus.runs_geaendert.is_connected(_zaehle_runs):
		EventBus.runs_geaendert.disconnect(_zaehle_runs)
	EventBus.runs_geaendert.connect(_zaehle_runs)
	GameState.run_eintragen(12, 340)
	pruefer.pruefe_gleich(_runs_signale, 1, "run_eintragen meldet runs_geaendert einmal")
	var r1: Dictionary = GameState.runs_daten()
	pruefer.pruefe_gleich(int(r1.get("gesamt", 0)), 1, "erster Run wird gezählt")
	pruefer.pruefe_gleich(int(r1.get("beste_runde", 0)), 12, "beste_runde ist 12")
	pruefer.pruefe_gleich(int(r1.get("beste_punkte", 0)), 340, "beste_punkte ist 340")
	GameState.run_eintragen(5, 500)
	GameState.run_eintragen(20, 100)
	var r2: Dictionary = GameState.runs_daten()
	pruefer.pruefe_gleich(int(r2.get("gesamt", 0)), 3, "drei Runs werden gezählt")
	pruefer.pruefe_gleich(int(r2.get("beste_runde", 0)), 20, "beste_runde ist das Maximum (20)")
	pruefer.pruefe_gleich(int(r2.get("beste_punkte", 0)), 500, "beste_punkte ist das Maximum (500)")
	pruefer.pruefe_gleich(_runs_signale, 3, "jeder Eintrag meldet runs_geaendert")
	if EventBus.runs_geaendert.is_connected(_zaehle_runs):
		EventBus.runs_geaendert.disconnect(_zaehle_runs)
	r2["gesamt"] = 999
	pruefer.pruefe_gleich(int(GameState.runs_daten().get("gesamt", 0)), 3, "runs_daten() liefert eine Kopie")


func test_beute_gutschreiben() -> void:
	GameState.neues_spiel()
	GameState.beute_gutschreiben({"holz": 5.0, "erz": 2.5, "stein": 0.0, "gold": 3.0, "gibt_es_nicht": 9.0})
	pruefer.pruefe_nahe(GameState.ressourcen_wert("holz"), 5.0, 0.001, "Beute Holz wird gutgeschrieben")
	pruefer.pruefe_nahe(GameState.ressourcen_wert("erz"), 2.5, 0.001, "Beute Erz wird gutgeschrieben")
	pruefer.pruefe_nahe(GameState.ressourcen_wert("stein"), 0.0, 0.001, "Beute Stein 0 ändert nichts")
	pruefer.pruefe_nahe(GameState.ressourcen_wert("gold"), 3.0, 0.001, "Beute Gold wird gutgeschrieben")
	pruefer.pruefe_falsch((GameState.daten["ressourcen"] as Dictionary).has("gibt_es_nicht"), "unbekannte Ressource wird ignoriert")
	GameState.beute_gutschreiben({"holz": -4.0, "gold": 0.5})
	pruefer.pruefe_nahe(GameState.ressourcen_wert("holz"), 5.0, 0.001, "negative Beute wird nicht abgezogen")
	pruefer.pruefe_nahe(GameState.ressourcen_wert("gold"), 3.5, 0.001, "positive Beute wird weiter addiert")
	GameState.beute_gutschreiben({})
	pruefer.pruefe_nahe(GameState.ressourcen_wert("gold"), 3.5, 0.001, "leere Beute ändert nichts")


func test_sammelplatz_tiere_setzen() -> void:
	GameState.neues_spiel()
	pruefer.pruefe_gleich(GameState.SAMMELPLAETZE.size(), 3, "drei Sammelplätze (Holzfällerlager, Erzmine, Steinbruch)")
	pruefer.pruefe_gleich(GameState.SAMMEL_MAX_TIERE, 2, "höchstens 2 Tiere je Sammelplatz")
	for spot: String in GameState.SAMMELPLAETZE:
		pruefer.pruefe_gleich(GameState.sammelplatz_tiere(spot).size(), 0, "Sammelplatz '%s' startet leer" % spot)
	pruefer.pruefe_gleich(GameState.sammelplaetze().size(), 3, "sammelplaetze() liefert alle drei Spots")
	pruefer.pruefe_gleich(GameState.sammelplatz_tiere("garten").size(), 0, "unbekannter Spot liefert leere Liste")
	pruefer.pruefe_falsch(GameState.sammelplatz_tiere_setzen("garten", ["katze"]), "unbekannter Spot wird abgelehnt")
	pruefer.pruefe_wahr(GameState.tier_hinzufuegen("ziege"), "Ziege dazuholen")
	pruefer.pruefe_wahr(GameState.tier_hinzufuegen("ente"), "Ente dazuholen")
	_sammel_signale = 0
	if EventBus.sammelplaetze_geaendert.is_connected(_zaehle_sammel):
		EventBus.sammelplaetze_geaendert.disconnect(_zaehle_sammel)
	EventBus.sammelplaetze_geaendert.connect(_zaehle_sammel)
	pruefer.pruefe_wahr(GameState.sammelplatz_tiere_setzen("holzfaellerlager", ["katze", "ziege"]), "zwei eigene Tiere am Holzfällerlager")
	pruefer.pruefe_gleich(GameState.sammelplatz_tiere("holzfaellerlager"), ["katze", "ziege"], "Holzfällerlager hat Katze und Ziege")
	pruefer.pruefe_gleich(_sammel_signale, 1, "Erfolg meldet sammelplaetze_geaendert einmal")
	pruefer.pruefe_falsch(GameState.sammelplatz_tiere_setzen("erzmine", ["katze", "ziege", "ente"]), "drei Tiere an einem Spot werden abgelehnt")
	pruefer.pruefe_gleich(GameState.sammelplatz_tiere("erzmine").size(), 0, "abgelehnter 3-Tier-Versuch ändert nichts")
	pruefer.pruefe_falsch(GameState.sammelplatz_tiere_setzen("erzmine", ["katze", "katze"]), "doppeltes Tier in der Liste wird abgelehnt")
	pruefer.pruefe_falsch(GameState.sammelplatz_tiere_setzen("erzmine", ["hund"]), "nicht eigenes Tier wird abgelehnt")
	pruefer.pruefe_falsch(GameState.sammelplatz_tiere_setzen("erzmine", ["gibts_nicht"]), "unbekanntes Tier wird abgelehnt")
	pruefer.pruefe_falsch(GameState.sammelplatz_tiere_setzen("erzmine", [""]), "leere Tier-ID wird abgelehnt")
	pruefer.pruefe_gleich(_sammel_signale, 1, "abgelehnte Versuche melden kein Signal")
	# Ein Tier sammelt nur an einem Ort: Umziehen entfernt es vom alten Spot.
	pruefer.pruefe_wahr(GameState.sammelplatz_tiere_setzen("erzmine", ["katze"]), "Katze zur Erzmine umziehen")
	pruefer.pruefe_gleich(GameState.sammelplatz_tiere("erzmine"), ["katze"], "Erzmine hat jetzt die Katze")
	pruefer.pruefe_gleich(GameState.sammelplatz_tiere("holzfaellerlager"), ["ziege"], "Katze wurde vom Holzfällerlager entfernt")
	pruefer.pruefe_gleich(_sammel_signale, 2, "Umzug meldet sammelplaetze_geaendert")
	pruefer.pruefe_wahr(GameState.sammelplatz_tiere_setzen("steinbruch", ["ente"]), "Ente am Steinbruch")
	var kopie: Array = GameState.sammelplatz_tiere("steinbruch")
	kopie.append("katze")
	pruefer.pruefe_gleich(GameState.sammelplatz_tiere("steinbruch"), ["ente"], "sammelplatz_tiere liefert eine Kopie")
	pruefer.pruefe_wahr(GameState.sammelplatz_tiere_setzen("steinbruch", []), "Sammelplatz lässt sich leeren")
	pruefer.pruefe_gleich(GameState.sammelplatz_tiere("steinbruch").size(), 0, "Steinbruch ist leer")
	var alle: Dictionary = GameState.sammelplaetze()
	(alle["erzmine"] as Array).append("ziege")
	pruefer.pruefe_gleich(GameState.sammelplatz_tiere("erzmine"), ["katze"], "sammelplaetze() liefert Kopien")
	if EventBus.sammelplaetze_geaendert.is_connected(_zaehle_sammel):
		EventBus.sammelplaetze_geaendert.disconnect(_zaehle_sammel)


func test_gebiete_besucht() -> void:
	GameState.neues_spiel()
	pruefer.pruefe_gleich(GameState.gebiete_besucht(), ["hof"], "nach neues_spiel ist nur der Hof besucht")
	pruefer.pruefe_wahr(GameState.gebiet_besucht("hof"), "hof ist besucht")
	pruefer.pruefe_falsch(GameState.gebiet_besucht("waldsee"), "waldsee ist anfangs nicht besucht")
	pruefer.pruefe_wahr(GameState.gebiet_wechseln("kreuzung"), "Wechsel zur Kreuzung klappt")
	pruefer.pruefe_wahr(GameState.gebiet_besucht("kreuzung"), "kreuzung ist nach dem Wechsel besucht")
	pruefer.pruefe_gleich(GameState.gebiete_besucht().size(), 2, "zwei Gebiete besucht")
	GameState.gebiet_wechseln("hof")
	GameState.gebiet_wechseln("kreuzung")
	pruefer.pruefe_gleich(GameState.gebiete_besucht().size(), 2, "erneuter Besuch zählt nicht doppelt")
	pruefer.pruefe_wahr(GameState.gebiet_wechseln("nordpfad"), "Wechsel auf den Nordpfad klappt")
	pruefer.pruefe_wahr(GameState.gebiet_besucht("nordpfad"), "nordpfad ist besucht")
	var kopie: Array = GameState.gebiete_besucht()
	kopie.append("westland")
	pruefer.pruefe_falsch(GameState.gebiet_besucht("westland"), "gebiete_besucht() liefert eine Kopie")
	pruefer.pruefe_falsch(GameState.gebiet_wechseln("gibts_nicht"), "unbekanntes Gebiet weiterhin abgelehnt")
	pruefer.pruefe_falsch(GameState.gebiet_besucht("gibts_nicht"), "unbekanntes Gebiet nie besucht")


func test_sammel_logik_raten_und_anwenden() -> void:
	pruefer.pruefe_gleich(SammelLogik.konfiguration().size(), 3, "SammelLogik kennt drei Spots")
	var info: Dictionary = SammelLogik.spot_info("holzfaellerlager")
	pruefer.pruefe_gleich(str(info.get("name", "")), "Holzfällerlager", "Spot-Name Holzfällerlager")
	pruefer.pruefe_gleich(str(info.get("ressource", "")), "holz", "Holzfällerlager liefert Holz")
	pruefer.pruefe_wahr(is_equal_approx(float(info.get("ertrag_pro_tier_minute", 0.0)), 2.0), "Holz-Rate 2,0 pro Tier und Minute")
	pruefer.pruefe_wahr(is_equal_approx(float(SammelLogik.spot_info("erzmine").get("ertrag_pro_tier_minute", 0.0)), 1.5), "Erz-Rate 1,5 pro Tier und Minute")
	pruefer.pruefe_gleich(str(SammelLogik.spot_info("erzmine").get("ressource", "")), "erz", "Erzmine liefert Erz")
	pruefer.pruefe_wahr(is_equal_approx(float(SammelLogik.spot_info("steinbruch").get("ertrag_pro_tier_minute", 0.0)), 2.0), "Stein-Rate 2,0 pro Tier und Minute")
	pruefer.pruefe_gleich(str(SammelLogik.spot_info("steinbruch").get("ressource", "")), "stein", "Steinbruch liefert Stein")
	pruefer.pruefe_wahr(SammelLogik.spot_info("garten").is_empty(), "unbekannter Spot liefert leere Info")
	pruefer.pruefe_nahe(SammelLogik.ertrag_pro_minute("erzmine", 2), 3.0, 0.0001, "Erzmine mit 2 Tieren: 3,0 Erz/Minute")
	pruefer.pruefe_nahe(SammelLogik.ertrag_pro_minute("erzmine", 0), 0.0, 0.0001, "0 Tiere: kein Ertrag")
	pruefer.pruefe_nahe(SammelLogik.ertrag_pro_minute("garten", 2), 0.0, 0.0001, "unbekannter Spot: kein Ertrag")
	pruefer.pruefe_nahe(SammelLogik.ertrag("holzfaellerlager", 2, 60.0), 4.0, 0.0001, "2 Tiere, 60 s am Holzfällerlager: 4,0 Holz")
	pruefer.pruefe_nahe(SammelLogik.ertrag("steinbruch", 1, 30.0), 1.0, 0.0001, "1 Tier, 30 s am Steinbruch: 1,0 Stein")
	pruefer.pruefe_nahe(SammelLogik.ertrag("steinbruch", 1, 0.0), 0.0, 0.0001, "0 Sekunden: kein Ertrag")
	pruefer.pruefe_nahe(SammelLogik.ertrag("steinbruch", 1, -5.0), 0.0, 0.0001, "negative Sekunden: kein Ertrag")
	pruefer.pruefe_nahe(SammelLogik.ertrag("garten", 1, 60.0), 0.0, 0.0001, "unbekannter Spot: kein Ertrag")
	var stub: SammelStub = SammelStub.new()
	stub.tiere = {"holzfaellerlager": ["katze", "ziege"], "erzmine": ["ente"]}
	var ergebnis: Dictionary = SammelLogik.anwenden(stub, 60.0)
	pruefer.pruefe_nahe(float(stub.gutschriften.get("holz", 0.0)), 4.0, 0.0001, "anwenden bucht 4,0 Holz für 2 Tiere in 60 s")
	pruefer.pruefe_nahe(float(stub.gutschriften.get("erz", 0.0)), 1.5, 0.0001, "anwenden bucht 1,5 Erz für 1 Tier in 60 s")
	pruefer.pruefe_falsch(stub.gutschriften.has("stein"), "leerer Spot (Steinbruch) wird nicht gutgeschrieben")
	pruefer.pruefe_wahr(ergebnis.has("holzfaellerlager") and ergebnis.has("erzmine"), "Rückgabe nennt die Spots mit Ertrag")
	pruefer.pruefe_falsch(ergebnis.has("steinbruch"), "Rückgabe lässt Spots ohne Ertrag weg")
	pruefer.pruefe_wahr(SammelLogik.anwenden(stub, 0.0).is_empty(), "0 Sekunden liefert leeres Ergebnis")
	pruefer.pruefe_wahr(SammelLogik.anwenden(stub, -10.0).is_empty(), "negative Sekunden liefern leeres Ergebnis")
	pruefer.pruefe_nahe(float(stub.gutschriften.get("holz", 0.0)), 4.0, 0.0001, "0/negative Sekunden buchen nichts")
	pruefer.pruefe_nahe(float(stub.gutschriften.get("erz", 0.0)), 1.5, 0.0001, "Erz bleibt bei 1,5")
	# Zusammenspiel mit GameState: Zuweisung + 60 s Idle-Takt.
	GameState.neues_spiel()
	GameState.tier_hinzufuegen("ziege")
	pruefer.pruefe_wahr(GameState.sammelplatz_tiere_setzen("erzmine", ["katze", "ziege"]), "zwei Tiere an der Erzmine")
	var lauf: Dictionary = SammelLogik.anwenden(GameState, 60.0)
	pruefer.pruefe_nahe(GameState.ressourcen_wert("erz"), 3.0, 0.001, "GameState: 2 Tiere an der Erzmine liefern in 60 s 3,0 Erz")
	pruefer.pruefe_nahe(GameState.ressourcen_wert("holz"), 0.0, 0.001, "GameState: unbesetzter Spot liefert nichts")
	pruefer.pruefe_wahr(lauf.has("erzmine") and not lauf.has("holzfaellerlager"), "GameState: Rückgabe nur mit besetztem Spot")


func test_run_autobattler_aufbau_und_validierung() -> void:
	var gebiete: Array = RunAutobattler.gebiete()
	pruefer.pruefe_gleich(gebiete.size(), 3, "RunAutobattler kennt drei wählbare Gebiete")
	var ids: Array = []
	for g_v: Variant in gebiete:
		ids.append(str((g_v as Dictionary).get("id", "")))
	for soll: String in ["waldlichtung", "kreuzung", "sackgasse"]:
		pruefer.pruefe_wahr(ids.has(soll), "Run-Gebiet '%s' ist wählbar" % soll)
	pruefer.pruefe_wahr(not RunAutobattler.gebiet_info("waldlichtung").is_empty(), "gebiet_info liefert einen Eintrag")
	pruefer.pruefe_wahr(RunAutobattler.gebiet_info("garten").is_empty(), "gebiet_info für unbekanntes Gebiet ist leer")
	pruefer.pruefe_gleich(RunAutobattler.format_zeit(240.0), "4:00", "format_zeit(240) = 4:00")
	pruefer.pruefe_gleich(RunAutobattler.format_zeit(59.0), "0:59", "format_zeit(59) = 0:59")
	pruefer.pruefe_gleich(RunAutobattler.format_zeit(0.0), "0:00", "format_zeit(0) = 0:00")
	pruefer.pruefe_nahe(RunAutobattler.DAUER_SEKUNDEN, 240.0, 0.001, "RunAutobattler.DAUER_SEKUNDEN ist 240,0 (4 Minuten)")
	pruefer.pruefe_gleich(RunAutobattler.MAX_TIERE, 5, "RunAutobattler.MAX_TIERE ist 5")
	pruefer.pruefe_nahe(RunAutobattler.RUNDEN_SEKUNDEN, 3.0, 0.001, "RunAutobattler.RUNDEN_SEKUNDEN ist 3,0")
	pruefer.pruefe_gleich(RunAutobattler.MINIBOSS_ALLE, 5, "RunAutobattler.MINIBOSS_ALLE ist 5")
	pruefer.pruefe_gleich(RunAutobattler.BOSS_ALLE, 10, "RunAutobattler.BOSS_ALLE ist 10")
	pruefer.pruefe_gleich(int(Datenlader.laden("runs").get("dauer_sekunden", 0)), 240, "data/runs.json: dauer_sekunden 240")
	var lauf: RunAutobattler = RunAutobattler.new()
	pruefer.pruefe_falsch(lauf.starte([], "waldlichtung"), "leere Tierauswahl wird abgelehnt")
	pruefer.pruefe_wahr(lauf.letzter_fehler != "", "Ablehnung nennt einen Fehler")
	pruefer.pruefe_falsch(lauf.starte(["katze", "ziege", "ente", "hund", "fuchs", "eule"], "waldlichtung"), "6 Tiere werden abgelehnt (max. 5)")
	pruefer.pruefe_falsch(lauf.starte(["katze", "katze"], "waldlichtung"), "doppeltes Tier wird abgelehnt")
	pruefer.pruefe_falsch(lauf.starte(["katze", "gibts_nicht"], "waldlichtung"), "unbekanntes Tier wird abgelehnt")
	pruefer.pruefe_falsch(lauf.starte(["katze"], "garten"), "unbekanntes Run-Gebiet wird abgelehnt")
	pruefer.pruefe_falsch(lauf.beendet, "nach abgelehntem Start ist nichts gestartet")
	pruefer.pruefe_wahr(lauf.starte(["katze", "ziege", "ente", "hund", "fuchs"], "waldlichtung", 3), "5 Tiere werden angenommen")
	pruefer.pruefe_nahe(lauf.dauer, 240.0, 0.001, "Run dauert 240 s")
	pruefer.pruefe_nahe(lauf.verbleibend, 240.0, 0.001, "Timer startet bei 240 s (4:00)")
	pruefer.pruefe_gleich(lauf.runde, 1, "Run startet in Runde 1")
	pruefer.pruefe_gleich(lauf.gegner_art, "normal", "erster Gegner ist normal")
	var soll_hp: float = 0.0
	for tier_v: Variant in Datenlader.liste("tiere", "tiere"):
		var t: Dictionary = tier_v as Dictionary
		if ["katze", "ziege", "ente", "hund", "fuchs"].has(str(t.get("id", ""))):
			soll_hp += float((t.get("kampf", {}) as Dictionary).get("basis_leben", 0.0))
	pruefer.pruefe_nahe(lauf.team_hp_max, soll_hp, 0.001, "Team-HP ist die Summe der basis_leben")
	pruefer.pruefe_nahe(lauf.team_hp, soll_hp, 0.001, "Team startet mit voller HP")


func test_run_autobattler_vier_minuten_belohnung_und_aufgeben() -> void:
	var lauf: RunAutobattler = RunAutobattler.new()
	pruefer.pruefe_wahr(lauf.starte(SIEG_TEAM, "waldlichtung", 11), "5er-Team startet in der Waldlichtung")
	pruefer.pruefe_falsch(lauf.beendet, "Run läuft am Anfang")
	var arten: Dictionary = {1: lauf.gegner_art}
	# 240 Takte à 1 s wie im UI (80 Runden à 3 s).
	for i: int in 239:
		lauf.tick(1.0)
		arten[lauf.runde] = lauf.gegner_art
	pruefer.pruefe_nahe(lauf.verbleibend, 1.0, 0.01, "nach 239 s läuft der Run noch (1 s übrig)")
	pruefer.pruefe_falsch(lauf.beendet, "vor Ablauf der 4 Minuten nicht beendet")
	lauf.tick(1.0)
	pruefer.pruefe_wahr(lauf.beendet, "nach 240 s (4:00) ist der Run beendet")
	pruefer.pruefe_wahr(lauf.sieg, "5er-Team gewinnt den 4-Minuten-Run")
	pruefer.pruefe_nahe(lauf.verbleibend, 0.0, 0.001, "Timer steht bei 0")
	pruefer.pruefe_wahr(lauf.besiegte >= 10, "mindestens 10 Gegner besiegt (ist %d)" % lauf.besiegte)
	pruefer.pruefe_gleich(str(arten.get(1, "")), "normal", "Runde 1 ist ein normaler Gegner")
	pruefer.pruefe_gleich(str(arten.get(5, "")), "miniboss", "Runde 5 ist ein Miniboss")
	pruefer.pruefe_gleich(str(arten.get(10, "")), "boss", "Runde 10 ist ein Boss")
	var punkte: int = lauf.punkte
	var beute: Dictionary = lauf.beute.duplicate()
	pruefer.pruefe_wahr(punkte > 0, "Run sammelt Punkte (%d)" % punkte)
	var alle_vier: bool = float(beute.get("holz", 0.0)) > 0.0 and float(beute.get("erz", 0.0)) > 0.0 and float(beute.get("stein", 0.0)) > 0.0 and float(beute.get("gold", 0.0)) > 0.0
	pruefer.pruefe_wahr(alle_vier, "Beute enthält Holz, Erz, Stein und Gold")
	# Kein weiterer Tick nach dem Ende.
	var vorher: Dictionary = lauf.ergebnis()
	lauf.tick(10.0)
	pruefer.pruefe_gleich(lauf.ergebnis(), vorher, "tick nach dem Ende ändert nichts")
	# Determinismus: gleicher Seed → identisches Ergebnis (auch bei tick(240) in einem Aufruf), anderer Seed → anders.
	var lauf2: RunAutobattler = RunAutobattler.new()
	pruefer.pruefe_wahr(lauf2.starte(SIEG_TEAM, "waldlichtung", 11), "zweiter Lauf mit gleichem Seed startet")
	lauf2.tick(240.0)
	pruefer.pruefe_gleich(lauf2.ergebnis(), lauf.ergebnis(), "gleicher Seed und gleiche Eingaben → identisches Ergebnis (auch mit tick(240))")
	var lauf3: RunAutobattler = RunAutobattler.new()
	pruefer.pruefe_wahr(lauf3.starte(SIEG_TEAM, "waldlichtung", 99), "dritter Lauf mit anderem Seed startet")
	lauf3.tick(240.0)
	pruefer.pruefe_falsch(lauf3.ergebnis() == lauf.ergebnis(), "anderer Seed → anderes Ergebnis")
	# Gutschrift: Beute + Run-Eintrag genau einmal, erst nach dem Ende.
	GameState.neues_spiel()
	var vor_holz: float = GameState.ressourcen_wert("holz")
	var gebucht: Dictionary = lauf.werte_anwenden(GameState)
	pruefer.pruefe_wahr(not gebucht.is_empty(), "werte_anwenden liefert das Ergebnis")
	pruefer.pruefe_wahr(lauf.eingetragen, "Run ist als eingetragen markiert")
	var rd: Dictionary = GameState.runs_daten()
	pruefer.pruefe_gleich(int(rd.get("gesamt", 0)), 1, "run_eintragen erhöht runs.gesamt auf 1")
	pruefer.pruefe_gleich(int(rd.get("beste_runde", 0)), lauf.besiegte, "beste_runde = besiegte Gegner des Runs")
	pruefer.pruefe_gleich(int(rd.get("beste_punkte", 0)), punkte, "beste_punkte = Punkte des Runs")
	pruefer.pruefe_nahe(GameState.ressourcen_wert("holz"), vor_holz + float(beute.get("holz", 0.0)), 0.001, "Beute Holz wird gutgeschrieben")
	pruefer.pruefe_nahe(GameState.ressourcen_wert("erz"), float(beute.get("erz", 0.0)), 0.001, "Beute Erz wird gutgeschrieben")
	pruefer.pruefe_wahr(lauf.werte_anwenden(GameState).is_empty(), "zweites werte_anwenden wird ignoriert")
	pruefer.pruefe_gleich(int(GameState.runs_daten().get("gesamt", 0)), 1, "kein doppelter Run-Eintrag")
	pruefer.pruefe_nahe(GameState.ressourcen_wert("holz"), vor_holz + float(beute.get("holz", 0.0)), 0.001, "keine doppelte Beute")
	var frisch: RunAutobattler = RunAutobattler.new()
	frisch.starte(["katze"], "waldlichtung", 1)
	frisch.tick(6.0)
	pruefer.pruefe_wahr(frisch.werte_anwenden(GameState).is_empty(), "werte_anwenden vor dem Ende liefert leeres Ergebnis")
	pruefer.pruefe_gleich(int(GameState.runs_daten().get("gesamt", 0)), 1, "vor dem Ende kein Run-Eintrag")
	# Aufgeben beendet und bucht genau einmal.
	var auf: RunAutobattler = RunAutobattler.new()
	pruefer.pruefe_wahr(auf.starte(SIEG_TEAM, "kreuzung", 5), "Lauf zum Aufgeben startet in der Kreuzung")
	auf.tick(30.0)
	pruefer.pruefe_falsch(auf.beendet, "nach 30 s läuft der Run noch")
	var erg: Dictionary = auf.aufgeben(GameState)
	pruefer.pruefe_wahr(auf.beendet, "aufgeben beendet den Run")
	pruefer.pruefe_falsch(auf.sieg, "aufgeben ist kein Sieg")
	pruefer.pruefe_wahr(auf.aufgegeben, "aufgegeben-Flag ist gesetzt")
	pruefer.pruefe_wahr(not erg.is_empty(), "aufgeben liefert das Ergebnis")
	pruefer.pruefe_gleich(int(GameState.runs_daten().get("gesamt", 0)), 2, "aufgeben trägt den Run einmal ein")
	pruefer.pruefe_gleich(int(GameState.runs_daten().get("beste_runde", 0)), maxi(lauf.besiegte, int(erg.get("besiegte", 0))), "beste_runde berücksichtigt beide Runs")
	pruefer.pruefe_wahr(auf.werte_anwenden(GameState).is_empty(), "nach aufgeben kein zweiter Eintrag")
	pruefer.pruefe_gleich(int(GameState.runs_daten().get("gesamt", 0)), 2, "weiterhin zwei Runs")
	pruefer.pruefe_wahr(auf.tick(5.0).is_empty(), "aufgegebener Run tickt nicht weiter")


func test_runde4_migration_und_speichern_laden() -> void:
	_aufraeumen(TEST_PFAD)
	# 1) Alter Spielstand ohne Runde-4-Felder, aktuelles Gebiet Waldsee.
	_datei_schreiben(TEST_PFAD, JSON.stringify({
		"save_version": 1,
		"zuletzt_gesehen_utc": T,
		"uhr_marke_utc": T,
		"gebiet": "waldsee",
		"ressourcen": {"holz": 5.0},
	}))
	GameState.neues_spiel()
	pruefer.pruefe_wahr(SaveManager.laden(TEST_PFAD, T), "alter Spielstand ohne Runde-4-Felder lädt" + _fehler_text())
	pruefer.pruefe_gleich(GameState.runs_daten(), {"gesamt": 0, "beste_runde": 0, "beste_punkte": 0}, "runs wird mit Standardwerten ergänzt")
	pruefer.pruefe_gleich(GameState.sammelplaetze().size(), 3, "sammelplaetze wird mit drei Spots ergänzt")
	for spot: String in GameState.SAMMELPLAETZE:
		pruefer.pruefe_gleich(GameState.sammelplatz_tiere(spot).size(), 0, "Sammelplatz '%s' ist nach Migration leer" % spot)
	pruefer.pruefe_gleich(GameState.gebiete_besucht(), ["hof", "waldsee"], "besuchte Gebiete: Hof und aktuelles Gebiet (waldsee) zählen als besucht")
	pruefer.pruefe_wahr(GameState.fortschritt_erfuellt("waldsee_besucht"), "Waldsee-Besuch bleibt gesetzt")
	# 2) Kaputte/unsaubere Runde-4-Felder werden bereinigt.
	_aufraeumen(TEST_PFAD)
	_datei_schreiben(TEST_PFAD, JSON.stringify({
		"save_version": 1,
		"zuletzt_gesehen_utc": T,
		"uhr_marke_utc": T,
		"gebiet": "hof",
		"tiere": {"katze": {"id": "katze", "level": 1}, "ziege": {"id": "ziege", "level": 1}, "ente": {"id": "ente", "level": 1}},
		"ressourcen": {"holz": 5.0},
		"runs": "kaputt",
		"sammelplaetze": {"holzfaellerlager": ["katze", "katze", "ziege", "ente"], "erzmine": ["ziege", "gibt_es_nicht"], "steinbruch": [], "garten": ["katze"]},
		"gebiete_besucht": ["hof", "hof", "gibt_es_nicht", 5],
	}))
	GameState.neues_spiel()
	pruefer.pruefe_wahr(SaveManager.laden(TEST_PFAD, T), "Spielstand mit unsauberen Runde-4-Feldern lädt" + _fehler_text())
	pruefer.pruefe_gleich(GameState.runs_daten(), {"gesamt": 0, "beste_runde": 0, "beste_punkte": 0}, "kaputtes runs-Feld wird durch Standard ersetzt")
	pruefer.pruefe_gleich(GameState.sammelplatz_tiere("holzfaellerlager"), ["katze", "ziege"], "Holzfällerlager: Doppel entfernt, auf 2 Tiere begrenzt")
	pruefer.pruefe_gleich(GameState.sammelplatz_tiere("erzmine").size(), 0, "Erzmine: bereits vergebenes und unbekanntes Tier entfernt")
	pruefer.pruefe_gleich(GameState.sammelplatz_tiere("steinbruch").size(), 0, "Steinbruch bleibt leer")
	var alle: Dictionary = GameState.sammelplaetze()
	pruefer.pruefe_falsch(alle.has("garten"), "unbekannter Sammelplatz wird entfernt")
	pruefer.pruefe_gleich(alle.size(), 3, "genau drei Sammelplätze nach Bereinigung")
	pruefer.pruefe_gleich(GameState.gebiete_besucht(), ["hof"], "besuchte Gebiete: Doppel, ungültige IDs und Nicht-Strings entfernt")
	# 3) Speichern/Laden-Roundtrip der neuen Felder.
	_aufraeumen(TEST_PFAD)
	GameState.neues_spiel()
	GameState.tier_hinzufuegen("ziege")
	GameState.run_eintragen(17, 250)
	GameState.gebiet_wechseln("kreuzung")
	pruefer.pruefe_wahr(GameState.sammelplatz_tiere_setzen("holzfaellerlager", ["katze", "ziege"]), "Besatz für den Roundtrip gesetzt")
	pruefer.pruefe_wahr(SaveManager.speichern(TEST_PFAD), "Speichern der Runde-4-Felder klappt" + _fehler_text())
	GameState.neues_spiel()
	pruefer.pruefe_wahr(SaveManager.laden(TEST_PFAD), "Laden der Runde-4-Felder klappt" + _fehler_text())
	pruefer.pruefe_gleich(GameState.runs_daten(), {"gesamt": 1, "beste_runde": 17, "beste_punkte": 250}, "runs bleibt nach Speichern/Laden erhalten")
	pruefer.pruefe_gleich(GameState.sammelplatz_tiere("holzfaellerlager"), ["katze", "ziege"], "Sammelplatz-Zuweisung bleibt erhalten")
	pruefer.pruefe_gleich(GameState.gebiete_besucht(), ["hof", "kreuzung"], "besuchte Gebiete bleiben erhalten")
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
