extends SceneTree
## Headless-Prüfung Runde 4: Auto-Battler-Run (4 Minuten, max. 5 Tiere) und Sammel-Logik.
## Aufruf: Godot --headless --path . --script res://scripts/runs/pruefung_runs.gd
## Nutzt nur Test-Stubs, nicht den echten Spielstand. Ausgabe: PRUEFUNG_RUNS_OK <n> oder PRUEFUNG_RUNS_FEHLER <n>.

const Autobattler = preload("res://scripts/runs/run_autobattler.gd")
const Sammeln = preload("res://scripts/runs/sammel_logik.gd")

const TEAM_TOP: Array = ["fuchs", "eule", "hund", "fledermaus", "frosch"]
const TEAM_MIX: Array = ["fuchs", "eule", "esel", "kuh", "ziege"]
const TEAM_START5: Array = ["katze", "ziege", "ente", "hund", "frosch"]
const TEAM_START3: Array = ["katze", "ziege", "ente"]
const TEAM_6: Array = ["katze", "ziege", "ente", "hund", "frosch", "fuchs"]
const SPOTS: Array = ["holzfaellerlager", "erzmine", "steinbruch"]


class SpielstandStub extends RefCounted:
	var beute_aufrufe: int = 0
	var run_aufrufe: int = 0
	var letzte_beute: Dictionary = {}
	var letzter_run: Array = []
	var spots: Dictionary = {"holzfaellerlager": [], "erzmine": [], "steinbruch": []}
	var ressourcen: Dictionary = {"holz": 0.0, "erz": 0.0, "stein": 0.0, "gold": 0.0}

	func beute_gutschreiben(beute: Dictionary) -> void:
		beute_aufrufe += 1
		letzte_beute = beute.duplicate(true)
		for id: Variant in beute.keys():
			if ressourcen.has(str(id)):
				ressourcen[str(id)] = float(ressourcen[str(id)]) + float(beute[id])

	func run_eintragen(runde: int, punkte: int) -> void:
		run_aufrufe += 1
		letzter_run = [runde, punkte]

	func sammelplatz_tiere(spot_id: String) -> Array:
		var wert: Variant = spots.get(spot_id, [])
		if typeof(wert) != TYPE_ARRAY:
			return []
		return (wert as Array).duplicate()

	func ressource_addieren(ressource_id: String, menge: float) -> float:
		ressourcen[ressource_id] = float(ressourcen.get(ressource_id, 0.0)) + menge
		return float(ressourcen[ressource_id])


var _pruefungen: int = 0
var _fehler: int = 0


func _init() -> void:
	_teste_format_zeit()
	_teste_gebiete()
	_teste_start_validierung()
	_teste_start_zustand()
	_teste_runden_takt()
	_teste_gegner_arten()
	_teste_voller_lauf()
	_teste_gebiete_faktoren()
	_teste_grosse_delta_und_teilschritte()
	_teste_schwache_teams()
	_teste_determinismus()
	_teste_werte_anwenden()
	_teste_aufgeben()
	_teste_neustart()
	_teste_sammel_konfiguration()
	_teste_sammel_anwenden()
	_teste_sammel_akkumulation()
	if _fehler == 0:
		print("PRUEFUNG_RUNS_OK %d" % _pruefungen)
		quit(0)
	else:
		print("PRUEFUNG_RUNS_FEHLER %d von %d" % [_fehler, _pruefungen])
		quit(1)


func _pruefe(bedingung: bool, text: String) -> void:
	_pruefungen += 1
	if not bedingung:
		_fehler += 1
		print("  FEHLER: " + text)


func _nahe(a: float, b: float, text: String, toleranz: float = 0.0001) -> void:
	_pruefe(absf(a - b) <= toleranz, "%s (ist %.6f, soll %.6f)" % [text, a, b])


func _gleich(a: Variant, b: Variant) -> bool:
	return JSON.stringify(a) == JSON.stringify(b)


func _bis_ende(aut: RefCounted, schritt: float = 3.0, max_schritte: int = 200) -> void:
	var schutz: int = 0
	while not bool(aut.get("beendet")) and schutz < max_schritte:
		aut.call("tick", schritt)
		schutz += 1


func _teste_format_zeit() -> void:
	_pruefe(Autobattler.format_zeit(240.0) == "4:00", "format_zeit(240) = 4:00")
	_pruefe(Autobattler.format_zeit(59.0) == "0:59", "format_zeit(59) = 0:59")
	_pruefe(Autobattler.format_zeit(0.0) == "0:00", "format_zeit(0) = 0:00")
	_pruefe(Autobattler.format_zeit(-5.0) == "0:00", "format_zeit(-5) = 0:00")
	_pruefe(Autobattler.format_zeit(239.2) == "4:00", "format_zeit(239.2) rundet auf 4:00 auf")
	_pruefe(Autobattler.format_zeit(3.0) == "0:03", "format_zeit(3) = 0:03")


func _teste_gebiete() -> void:
	var gebiete: Array = Autobattler.gebiete()
	_pruefe(gebiete.size() == 3, "3 Run-Gebiete vorhanden (%d)" % gebiete.size())
	var ids: Array = []
	for g: Variant in gebiete:
		if typeof(g) == TYPE_DICTIONARY:
			ids.append(str((g as Dictionary).get("id", "")))
			_pruefe(str((g as Dictionary).get("name", "")) != "", "Gebiet hat einen Namen")
			_pruefe(typeof((g as Dictionary).get("beute_faktor", null)) == TYPE_DICTIONARY, "Gebiet hat beute_faktor")
			_pruefe(float((g as Dictionary).get("punkte_faktor", 0.0)) > 0.0, "Gebiet hat punkte_faktor > 0")
			for res: String in ["holz", "erz", "stein", "gold"]:
				_pruefe((g as Dictionary).get("beute_faktor", {}).has(res), "beute_faktor enthält %s" % res)
	for id: String in ["waldlichtung", "kreuzung", "sackgasse"]:
		_pruefe(ids.has(id), "Gebiet %s vorhanden" % id)
	_pruefe(str(Autobattler.gebiet_info("kreuzung").get("id", "")) == "kreuzung", "gebiet_info(kreuzung) liefert Eintrag")
	_pruefe(Autobattler.gebiet_info("gibt_es_nicht").is_empty(), "gebiet_info(unbekannt) ist leer")


func _teste_start_validierung() -> void:
	var aut: RefCounted = Autobattler.new()
	_pruefe(not aut.starte([], "waldlichtung", 1), "0 Tiere werden abgelehnt")
	_pruefe(str(aut.get("letzter_fehler")) != "", "letzter_fehler ist bei 0 Tieren gesetzt")
	_pruefe(not aut.starte(TEAM_6, "waldlichtung", 1), "6 Tiere werden abgelehnt (max. 5)")
	_pruefe(str(aut.get("letzter_fehler")) != "", "letzter_fehler ist bei 6 Tieren gesetzt")
	_pruefe(not aut.starte(["katze", "katze"], "waldlichtung", 1), "doppelte Tier-ID wird abgelehnt")
	_pruefe(not aut.starte(["katze", "gibt_es_nicht"], "waldlichtung", 1), "unbekanntes Tier wird abgelehnt")
	_pruefe(not aut.starte(["katze"], "unbekanntes_gebiet", 1), "unbekanntes Gebiet wird abgelehnt")
	_pruefe(not aut.starte(["katze"], "", 1), "leeres Gebiet wird abgelehnt")
	_pruefe(aut.tick(3.0).is_empty(), "nach abgelehntem Start läuft kein Run")
	_pruefe(not bool(aut.get("beendet")), "nach abgelehntem Start ist beendet false")
	_pruefe(aut.starte(["katze"], "waldlichtung", 1), "1 Tier wird akzeptiert")
	_pruefe(aut.starte(TEAM_TOP, "waldlichtung", 1), "5 Tiere werden akzeptiert")
	_pruefe(aut.starte(TEAM_START3, "sackgasse", 1), "3 Tiere (Starttrio) werden akzeptiert")
	# Gegenprüfung Combat/Idle: ein abgelehnter Start darf einen laufenden Run nicht einfrieren.
	var laufend: RefCounted = Autobattler.new()
	_pruefe(laufend.starte(TEAM_START3, "waldlichtung", 2), "Starttrio startet für den Robustheits-Test")
	laufend.tick(3.0)
	var vorher_verbleibend: float = float(laufend.get("verbleibend"))
	_pruefe(not laufend.starte(TEAM_6, "waldlichtung", 2), "6 Tiere werden auf laufender Instanz abgelehnt")
	_pruefe(not laufend.tick(3.0).is_empty(), "laufender Run tickt nach abgelehntem Start weiter")
	_nahe(float(laufend.get("verbleibend")), vorher_verbleibend - 3.0, "laufender Run verliert nach abgelehntem Start 3 s")
	_pruefe(not bool(laufend.get("beendet")), "laufender Run bleibt nach abgelehntem Start offen")
	_pruefe(str(laufend.get("gebiet_id")) == "waldlichtung", "Gebiet des laufenden Runs bleibt unverändert")
	_pruefe(int(laufend.get("runde")) >= 1, "Runde des laufenden Runs bleibt gültig")


func _teste_start_zustand() -> void:
	var aut: RefCounted = Autobattler.new()
	_pruefe(aut.starte(TEAM_START3, "waldlichtung", 1), "Start mit Starttrio klappt")
	_nahe(float(aut.get("dauer")), 240.0, "dauer = 240 s (4 Minuten)")
	_nahe(float(aut.get("verbleibend")), 240.0, "verbleibend startet bei 240 s")
	_nahe(float(aut.get("team_hp_max")), 345.0, "Team-HP max = 110+150+85 = 345")
	_nahe(float(aut.get("team_hp")), 345.0, "Team-HP startet voll")
	_pruefe(int(aut.get("runde")) == 1, "Start in Runde 1")
	_pruefe(int(aut.get("besiegte")) == 0, "besiegte startet bei 0")
	_pruefe(int(aut.get("punkte")) == 0, "punkte startet bei 0")
	_pruefe(str(aut.get("gegner_art")) == "normal", "Runde 1 ist ein normaler Gegner")
	_nahe(float(aut.get("gegner_hp_max")), 48.0, "Gegner Runde 1: HP = 40+8 = 48")
	_nahe(float(aut.get("gegner_hp")), 48.0, "Gegner startet mit voller HP")
	_pruefe(not bool(aut.get("beendet")) and not bool(aut.get("sieg")), "Run ist offen")
	_pruefe(not bool(aut.get("eingetragen")), "noch nichts eingetragen")
	var beute: Dictionary = aut.get("beute")
	for res: String in ["holz", "erz", "stein", "gold"]:
		_nahe(float(beute.get(res, -1.0)), 0.0, "Beute %s startet bei 0" % res)
	var ergebnis: Dictionary = aut.ergebnis()
	for schluessel: String in [
		"beendet", "sieg", "aufgegeben", "runde", "besiegte", "punkte", "beute",
		"gebiet_id", "tier_ids", "dauer", "verbleibend",
	]:
		_pruefe(ergebnis.has(schluessel), "ergebnis() enthält %s" % schluessel)
	_pruefe(str(ergebnis.get("gebiet_id")) == "waldlichtung", "ergebnis.gebiet_id = waldlichtung")
	_pruefe((ergebnis.get("tier_ids") as Array).size() == 3, "ergebnis.tier_ids hat 3 Tiere")
	_pruefe(not aut.werte_anwenden(SpielstandStub.new()).size() > 0, "werte_anwenden vor beendet liefert {}")


func _teste_runden_takt() -> void:
	var aut: RefCounted = Autobattler.new()
	aut.starte(TEAM_START3, "waldlichtung", 3)
	var ereignisse: Array = aut.tick(1.0)
	_pruefe(ereignisse.is_empty(), "nach 1 s noch keine Runde gekämpft")
	_nahe(float(aut.get("verbleibend")), 239.0, "nach 1 s sind 239 s übrig")
	_nahe(float(aut.get("gegner_hp")), 48.0, "nach 1 s Gegner noch unverletzt")
	ereignisse = aut.tick(2.0)
	_pruefe(not ereignisse.is_empty(), "nach 3 s ist eine Runde gekämpft (Ereignis)")
	_pruefe(float(aut.get("gegner_hp")) < 48.0 or int(aut.get("runde")) == 2, "Gegner hat Schaden oder ist besiegt")
	_pruefe(float(aut.get("team_hp")) < 345.0, "Starttrio wird in Runde 1 getroffen")
	_nahe(float(aut.get("verbleibend")), 237.0, "nach 3 s sind 237 s übrig")
	_pruefe(aut.tick(0.0).is_empty(), "tick(0) tut nichts")
	_pruefe(aut.tick(-4.0).is_empty(), "negativer tick tut nichts")


func _teste_gegner_arten() -> void:
	var aut: RefCounted = Autobattler.new()
	_pruefe(aut.starte(TEAM_MIX, "waldlichtung", 7), "5er-Team startet")
	var arten: Dictionary = {int(aut.get("runde")): str(aut.get("gegner_art"))}
	var hps: Dictionary = {int(aut.get("runde")): float(aut.get("gegner_hp_max"))}
	var namen: Dictionary = {int(aut.get("runde")): str(aut.get("gegner_name"))}
	var schutz: int = 0
	while not bool(aut.get("beendet")) and int(aut.get("runde")) <= 21 and schutz < 100:
		aut.tick(3.0)
		schutz += 1
		if not bool(aut.get("beendet")):
			arten[int(aut.get("runde"))] = str(aut.get("gegner_art"))
			hps[int(aut.get("runde"))] = float(aut.get("gegner_hp_max"))
			namen[int(aut.get("runde"))] = str(aut.get("gegner_name"))
	_pruefe(int(aut.get("runde")) > 21 or bool(aut.get("sieg")), "5er-Team erreicht Runde 21")
	_pruefe(str(arten.get(4, "")) == "normal", "Runde 4 ist normal")
	_pruefe(str(arten.get(5, "")) == "miniboss", "Runde 5 ist Miniboss")
	_pruefe(str(arten.get(6, "")) == "normal", "Runde 6 ist wieder normal")
	_pruefe(str(arten.get(10, "")) == "boss", "Runde 10 ist Boss")
	_pruefe(str(arten.get(15, "")) == "miniboss", "Runde 15 ist Miniboss")
	_pruefe(str(arten.get(20, "")) == "boss", "Runde 20 ist Boss")
	_nahe(float(hps.get(5, -1.0)), 160.0, "Miniboss Runde 5: HP = 110+50 = 160")
	_nahe(float(hps.get(10, -1.0)), 360.0, "Boss Runde 10: HP = 220+140 = 360")
	_nahe(float(hps.get(15, -1.0)), 260.0, "Miniboss Runde 15: HP = 110+150 = 260")
	_nahe(float(hps.get(20, -1.0)), 500.0, "Boss Runde 20: HP = 220+280 = 500")
	_nahe(float(hps.get(4, -1.0)), 72.0, "Normaler Gegner Runde 4: HP = 40+32 = 72")
	_pruefe(str(namen.get(5, "")) == "Alpha-Wolf", "Miniboss heißt Alpha-Wolf")
	_pruefe(str(namen.get(10, "")) == "Waldtroll", "Boss heißt Waldtroll")


func _teste_voller_lauf() -> void:
	var aut: RefCounted = Autobattler.new()
	_pruefe(aut.starte(TEAM_START5, "waldlichtung", 0), "5er-Team (Starttrio+Hund+Frosch) startet")
	var schutz: int = 0
	while not bool(aut.get("beendet")) and schutz < 100:
		aut.tick(3.0)
		schutz += 1
	_pruefe(schutz == 80, "voller Lauf dauert genau 80 Rundentakte zu 3 s (%d)" % schutz)
	_pruefe(bool(aut.get("beendet")), "Run ist beendet")
	_pruefe(bool(aut.get("sieg")), "5er-Team gewinnt den 4-Minuten-Lauf")
	_pruefe(not bool(aut.get("aufgegeben")), "nicht aufgegeben")
	# 80 Rundentakte in 240 s; nicht jeder Takt besiegt einen Gegner (steigende Gegner-HP).
	# Start+5-Team (Seed 0) besiegt 30 Gegner: 24 normale, 3 Minibosse (5,15,25), 3 Bosse (10,20,30).
	_pruefe(int(aut.get("besiegte")) == 30, "besiegte = 30 (ist %d)" % int(aut.get("besiegte")))
	_pruefe(int(aut.get("runde")) == 31, "runde = 31 (aktueller Gegner nach 30 Siegen, ist %d)" % int(aut.get("runde")))
	_nahe(float(aut.get("verbleibend")), 0.0, "verbleibend = 0")
	_pruefe(int(aut.get("punkte")) == 420, "Punkte Waldlichtung = 24×10 + 3×20 + 3×40 = 420 (ist %d)" % int(aut.get("punkte")))
	var beute: Dictionary = aut.get("beute")
	_nahe(float(beute.get("holz", -1.0)), 42.0, "Beute Holz = 24 + 3×2 + 3×4 = 42")
	_nahe(float(beute.get("erz", -1.0)), 42.0, "Beute Erz = 42")
	_nahe(float(beute.get("stein", -1.0)), 42.0, "Beute Stein = 42")
	_nahe(float(beute.get("gold", -1.0)), 21.0, "Beute Gold = 24×0,5 + 3×1 + 3×2 = 21")
	_pruefe(aut.tick(3.0).is_empty(), "tick nach beendet liefert keine Ereignisse")
	_pruefe(int(aut.get("runde")) == 31, "tick nach beendet ändert nichts")


func _teste_gebiete_faktoren() -> void:
	var aut: RefCounted = Autobattler.new()
	_pruefe(aut.starte(TEAM_MIX, "kreuzung", 0), "5er-Team startet in der Kreuzung")
	_bis_ende(aut)
	_pruefe(bool(aut.get("sieg")), "5er-Team gewinnt auch in der Kreuzung")
	# 5er-Mix (Seed 0) besiegt 34 Gegner: 28 normale, 3 Minibosse (5,15,25), 3 Bosse (10,20,30).
	_pruefe(int(aut.get("besiegte")) == 34, "Mix-Team besiegt 34 Gegner (ist %d)" % int(aut.get("besiegte")))
	_pruefe(int(aut.get("punkte")) == 561, "Punkte Kreuzung = 28×12 + 3×25 + 3×50 = 561 (ist %d)" % int(aut.get("punkte")))
	var beute: Dictionary = aut.get("beute")
	_nahe(float(beute.get("holz", -1.0)), 36.8, "Kreuzung Holz = (28 + 3×2 + 3×4) × 0,8 = 36,8")
	_nahe(float(beute.get("gold", -1.0)), 27.6, "Kreuzung Gold = (28×0,5 + 3×1 + 3×2) × 1,2 = 27,6")
	var aut2: RefCounted = Autobattler.new()
	_pruefe(aut2.starte(TEAM_MIX, "sackgasse", 0), "5er-Team startet im Ressourcenlager")
	_bis_ende(aut2)
	_pruefe(bool(aut2.get("sieg")), "5er-Team gewinnt im Ressourcenlager")
	_pruefe(int(aut2.get("besiegte")) == 34, "Mix-Team besiegt auch im Ressourcenlager 34 Gegner")
	_pruefe(int(aut2.get("punkte")) == 414, "Punkte Ressourcenlager = 28×9 + 3×18 + 3×36 = 414 (ist %d)" % int(aut2.get("punkte")))
	var beute2: Dictionary = aut2.get("beute")
	_nahe(float(beute2.get("holz", -1.0)), 64.4, "Ressourcenlager Holz = 46 × 1,4 = 64,4")
	_nahe(float(beute2.get("gold", -1.0)), 16.1, "Ressourcenlager Gold = 23 × 0,7 = 16,1")


func _teste_grosse_delta_und_teilschritte() -> void:
	var a: RefCounted = Autobattler.new()
	a.starte(TEAM_START5, "waldlichtung", 0)
	for i: int in 80:
		a.tick(3.0)
	var b: RefCounted = Autobattler.new()
	b.starte(TEAM_START5, "waldlichtung", 0)
	b.tick(240.0)
	_pruefe(_gleich(a.ergebnis(), b.ergebnis()), "tick(240) am Stück = 80 × tick(3)")
	_nahe(float(b.get("team_hp")), float(a.get("team_hp")), "Team-HP nach einem 240-s-Tick identisch")
	var c: RefCounted = Autobattler.new()
	c.starte(TEAM_START5, "waldlichtung", 0)
	for i: int in 960:
		c.tick(0.25)
	_pruefe(_gleich(a.ergebnis(), c.ergebnis()), "960 × tick(0,25) = 80 × tick(3)")
	_nahe(float(c.get("team_hp")), float(a.get("team_hp")), "Team-HP nach 0,25-s-Schritten identisch")
	_pruefe(bool(c.get("sieg")) and int(c.get("besiegte")) == 30, "0,25-s-Schritte enden regulär nach 80 Rundentakten")
	var d: RefCounted = Autobattler.new()
	d.starte(TEAM_START5, "waldlichtung", 0)
	d.tick(7.0)
	d.tick(500.0)
	_pruefe(bool(d.get("beendet")) and bool(d.get("sieg")), "großer Überhang (500 s) nach 7 s endet regulär")
	_nahe(float(d.get("verbleibend")), 0.0, "verbleibend bleibt bei 0 (kein Unterlauf)")
	_pruefe(int(d.get("besiegte")) == 30, "Überhang erzeugt keine Runden nach Run-Ende")
	_pruefe(_gleich(a.ergebnis(), d.ergebnis()), "7 s + 500 s ergibt dasselbe Ergebnis wie 80 × 3 s")


func _teste_schwache_teams() -> void:
	var einzel: RefCounted = Autobattler.new()
	_pruefe(einzel.starte(["katze"], "waldlichtung", 0), "Einzeltier startet")
	_bis_ende(einzel)
	_pruefe(bool(einzel.get("beendet")), "Einzeltier-Run endet")
	_pruefe(not bool(einzel.get("sieg")), "Einzeltier verliert")
	_nahe(float(einzel.get("team_hp")), 0.0, "Team-HP fällt auf 0")
	_pruefe(int(einzel.get("besiegte")) <= 7, "Einzeltier besiegt höchstens 7 Gegner (ist %d)" % int(einzel.get("besiegte")))
	_pruefe(float(einzel.get("verbleibend")) >= 120.0, "Einzeltier verliert früh (verbleibend ≥ 120 s, ist %.0f)" % float(einzel.get("verbleibend")))
	_pruefe(int(einzel.get("runde")) <= 8, "Einzeltier fällt vor Runde 9 (ist Runde %d)" % int(einzel.get("runde")))
	_pruefe(einzel.werte_anwenden(SpielstandStub.new()).size() > 0, "Niederlage ist ein gültiges Ergebnis")
	var trio: RefCounted = Autobattler.new()
	_pruefe(trio.starte(TEAM_START3, "waldlichtung", 0), "Starttrio startet")
	_bis_ende(trio)
	_pruefe(bool(trio.get("beendet")) and not bool(trio.get("sieg")), "Starttrio allein gewinnt den 4-Minuten-Lauf nicht")
	_pruefe(int(trio.get("besiegte")) >= 10 and int(trio.get("besiegte")) < 80, "Starttrio schafft eine mittlere Strecke (ist %d)" % int(trio.get("besiegte")))
	var top: RefCounted = Autobattler.new()
	_pruefe(top.starte(TEAM_TOP, "waldlichtung", 3), "Kampf-Team startet")
	_bis_ende(top)
	_pruefe(bool(top.get("sieg")), "5er-Kampfteam gewinnt (seed 3)")
	_pruefe(top.starte(["fuchs"], "waldlichtung", 0), "Einzelstarkes Tier startet")
	_bis_ende(top)
	_pruefe(not bool(top.get("sieg")), "Einzeltier (Fuchs) verliert")
	_pruefe(int(top.get("besiegte")) <= 10, "Einzeltier (Fuchs) fällt früh (besiegte %d)" % int(top.get("besiegte")))


func _teste_determinismus() -> void:
	var a: RefCounted = Autobattler.new()
	var b: RefCounted = Autobattler.new()
	a.starte(TEAM_MIX, "waldlichtung", 12345)
	b.starte(TEAM_MIX, "waldlichtung", 12345)
	a.tick(45.0)
	for i: int in 15:
		b.tick(3.0)
	_pruefe(_gleich(a.ergebnis(), b.ergebnis()), "gleicher seed + gleiche Eingaben → identisches Ergebnis")
	_nahe(float(a.get("team_hp")), float(b.get("team_hp")), "gleicher seed → gleiche Team-HP")
	_pruefe(int(a.get("besiegte")) == int(b.get("besiegte")), "gleicher seed → gleiche Rundenzahl")
	var hp_werte: Array = []
	for seed: int in [0, 1, 2, 3, 4]:
		var aut: RefCounted = Autobattler.new()
		aut.starte(TEAM_MIX, "waldlichtung", seed)
		aut.tick(45.0)
		var wert: float = snappedf(float(aut.get("team_hp")), 0.01)
		if not hp_werte.has(wert):
			hp_werte.append(wert)
	_pruefe(hp_werte.size() >= 2, "verschiedene seeds erzeugen verschiedene Verläufe (%d Werte)" % hp_werte.size())


func _teste_werte_anwenden() -> void:
	var aut: RefCounted = Autobattler.new()
	aut.starte(TEAM_START5, "waldlichtung", 0)
	aut.tick(30.0)
	var stub: SpielstandStub = SpielstandStub.new()
	_pruefe(aut.werte_anwenden(stub).is_empty(), "werte_anwenden während des Laufs liefert {}")
	_pruefe(stub.beute_aufrufe == 0 and stub.run_aufrufe == 0, "während des Laufs keine Buchung")
	_bis_ende(aut)
	var ergebnis: Dictionary = aut.werte_anwenden(stub)
	_pruefe(not ergebnis.is_empty(), "werte_anwenden nach Ende liefert Ergebnis")
	_pruefe(stub.beute_aufrufe == 1, "beute_gutschreiben genau einmal (%d)" % stub.beute_aufrufe)
	_pruefe(stub.run_aufrufe == 1, "run_eintragen genau einmal (%d)" % stub.run_aufrufe)
	_pruefe(stub.letzter_run.size() == 2 and int(stub.letzter_run[0]) == 30 and int(stub.letzter_run[1]) == 420, "Run-Eintrag = (30 besiegte Gegner, 420 Punkte)")
	_nahe(float(stub.letzte_beute.get("holz", -1.0)), 42.0, "gutgeschriebene Beute Holz = 42")
	_nahe(float(stub.ressourcen.get("holz", -1.0)), 42.0, "Stub-Ressource Holz = 42")
	_nahe(float(stub.ressourcen.get("gold", -1.0)), 21.0, "Stub-Ressource Gold = 21")
	_pruefe(bool(aut.get("eingetragen")), "eingetragen ist true")
	_pruefe(aut.werte_anwenden(stub).is_empty(), "zweiter Aufruf liefert {}")
	_pruefe(stub.beute_aufrufe == 1 and stub.run_aufrufe == 1, "zweiter Aufruf bucht nicht erneut")
	_nahe(float(stub.ressourcen.get("holz", -1.0)), 42.0, "Holz bleibt nach zweitem Aufruf 42")


func _teste_aufgeben() -> void:
	var stub: SpielstandStub = SpielstandStub.new()
	var leer: RefCounted = Autobattler.new()
	_pruefe(leer.aufgeben(stub).is_empty(), "aufgeben ohne Start liefert {}")
	_pruefe(stub.beute_aufrufe == 0 and stub.run_aufrufe == 0, "aufgeben ohne Start bucht nicht")
	var aut: RefCounted = Autobattler.new()
	aut.starte(TEAM_MIX, "waldlichtung", 5)
	aut.tick(12.0)
	var besiegte_vorher: int = int(aut.get("besiegte"))
	var punkte_vorher: int = int(aut.get("punkte"))
	_pruefe(besiegte_vorher >= 3 and punkte_vorher > 0, "nach 12 s sind schon Gegner besiegt (%d, %d Punkte)" % [besiegte_vorher, punkte_vorher])
	var ergebnis: Dictionary = aut.aufgeben(stub)
	_pruefe(bool(aut.get("beendet")), "aufgeben beendet den Run")
	_pruefe(not bool(aut.get("sieg")), "aufgeben ist eine Niederlage")
	_pruefe(bool(aut.get("aufgegeben")), "aufgegeben ist true")
	_pruefe(not ergebnis.is_empty() and bool(ergebnis.get("aufgegeben", false)), "aufgeben liefert Ergebnis mit aufgegeben=true")
	_pruefe(stub.beute_aufrufe == 1 and stub.run_aufrufe == 1, "aufgeben bucht genau einmal")
	_pruefe(stub.letzter_run.size() == 2 and int(stub.letzter_run[0]) == besiegte_vorher and int(stub.letzter_run[1]) == punkte_vorher, "aufgeben trägt bisherige Runden/Punkte ein")
	_nahe(float(stub.letzte_beute.get("holz", -1.0)), float(aut.get("beute").get("holz", 0.0)), "aufgeben schreibt bisherige Beute gut")
	_pruefe(aut.tick(3.0).is_empty(), "nach aufgeben keine Ereignisse mehr")
	_pruefe(int(aut.get("besiegte")) == besiegte_vorher, "nach aufgeben keine neuen Runden")
	_pruefe(aut.werte_anwenden(stub).is_empty(), "werte_anwenden nach aufgeben liefert {}")
	_pruefe(stub.beute_aufrufe == 1 and stub.run_aufrufe == 1, "nach aufgeben keine Doppelbuchung")
	var nochmal: Dictionary = aut.aufgeben(stub)
	_pruefe(not nochmal.is_empty() and bool(nochmal.get("aufgegeben", false)), "zweites aufgeben liefert Ergebnis erneut")
	_pruefe(stub.beute_aufrufe == 1 and stub.run_aufrufe == 1, "zweites aufgeben bucht nicht erneut")


func _teste_neustart() -> void:
	var stub: SpielstandStub = SpielstandStub.new()
	var aut: RefCounted = Autobattler.new()
	aut.starte(TEAM_START3, "waldlichtung", 2)
	aut.tick(9.0)
	aut.aufgeben(stub)
	_pruefe(aut.starte(TEAM_MIX, "kreuzung", 4), "Neustart auf derselben Instanz klappt")
	_pruefe(int(aut.get("runde")) == 1 and int(aut.get("besiegte")) == 0, "Neustart setzt Runde und besiegte zurück")
	_pruefe(int(aut.get("punkte")) == 0, "Neustart setzt Punkte zurück")
	_pruefe(not bool(aut.get("beendet")) and not bool(aut.get("sieg")) and not bool(aut.get("aufgegeben")), "Neustart setzt Endflags zurück")
	_pruefe(not bool(aut.get("eingetragen")), "Neustart setzt eingetragen zurück")
	_nahe(float(aut.get("verbleibend")), 240.0, "Neustart setzt Timer auf 240 s")
	_nahe(float(aut.get("team_hp_max")), 715.0, "Neustart setzt Team-HP auf 715 (5 Tiere)")
	_nahe(float(aut.get("gegner_hp_max")), 48.0, "Neustart erzeugt Gegner Runde 1 (48 HP)")
	var beute: Dictionary = aut.get("beute")
	_nahe(float(beute.get("holz", -1.0)), 0.0, "Neustart leert die Beute")
	_pruefe(str(aut.get("gebiet_id")) == "kreuzung", "Neustart übernimmt neues Gebiet")
	_pruefe(int(aut.get("tier_ids").size()) == 5, "Neustart übernimmt neues Team (5 Tiere)")
	_pruefe(aut.starte(TEAM_MIX, "kreuzung", 4) and not bool(aut.get("beendet")), "erneuter Start auf beendeter Instanz klappt")


func _teste_sammel_konfiguration() -> void:
	var konf: Dictionary = Sammeln.konfiguration()
	_pruefe(konf.size() == 3, "3 Sammel-Spots konfiguriert (%d)" % konf.size())
	for spot: String in SPOTS:
		_pruefe(konf.has(spot), "Spot %s vorhanden" % spot)
	var holz: Dictionary = Sammeln.spot_info("holzfaellerlager")
	_pruefe(str(holz.get("name", "")) == "Holzfällerlager", "Holzfällerlager-Name stimmt")
	_pruefe(str(holz.get("ressource", "")) == "holz", "Holzfällerlager liefert Holz")
	_nahe(float(holz.get("ertrag_pro_tier_minute", 0.0)), 2.0, "Holz-Rate 2,0 pro Tier/Minute")
	var erz: Dictionary = Sammeln.spot_info("erzmine")
	_pruefe(str(erz.get("ressource", "")) == "erz", "Erzmine liefert Erz")
	_nahe(float(erz.get("ertrag_pro_tier_minute", 0.0)), 1.5, "Erz-Rate 1,5 pro Tier/Minute")
	var stein: Dictionary = Sammeln.spot_info("steinbruch")
	_pruefe(str(stein.get("ressource", "")) == "stein", "Steinbruch liefert Stein")
	_nahe(float(stein.get("ertrag_pro_tier_minute", 0.0)), 2.0, "Stein-Rate 2,0 pro Tier/Minute")
	_pruefe(Sammeln.spot_info("gibt_es_nicht").is_empty(), "spot_info(unbekannt) ist leer")
	_nahe(Sammeln.ertrag_pro_minute("holzfaellerlager", 2), 4.0, "Holz mit 2 Tieren: 4,0/min")
	_nahe(Sammeln.ertrag_pro_minute("erzmine", 1), 1.5, "Erz mit 1 Tier: 1,5/min")
	_nahe(Sammeln.ertrag_pro_minute("steinbruch", 2), 4.0, "Stein mit 2 Tieren: 4,0/min")
	_nahe(Sammeln.ertrag_pro_minute("holzfaellerlager", 0), 0.0, "0 Tiere → 0 Ertrag")
	_nahe(Sammeln.ertrag_pro_minute("holzfaellerlager", -1), 0.0, "negative Tierzahl → 0 Ertrag")
	_nahe(Sammeln.ertrag_pro_minute("unbekannt", 2), 0.0, "unbekannter Spot → 0 Ertrag")
	_nahe(Sammeln.ertrag("holzfaellerlager", 2, 60.0), 4.0, "60 s mit 2 Tieren Holz = 4,0")
	_nahe(Sammeln.ertrag("erzmine", 2, 60.0), 3.0, "60 s mit 2 Tieren Erz = 3,0")
	_nahe(Sammeln.ertrag("steinbruch", 2, 120.0), 8.0, "120 s mit 2 Tieren Stein = 8,0")
	_nahe(Sammeln.ertrag("holzfaellerlager", 2, 30.0), 2.0, "30 s mit 2 Tieren Holz = 2,0")
	_nahe(Sammeln.ertrag("holzfaellerlager", 2, 0.0), 0.0, "0 s → 0 Ertrag")
	_nahe(Sammeln.ertrag("holzfaellerlager", 2, -10.0), 0.0, "negative Zeit → 0 Ertrag")
	_nahe(Sammeln.ertrag("unbekannt", 2, 60.0), 0.0, "unbekannter Spot → 0 Ertrag")


func _teste_sammel_anwenden() -> void:
	var stub: SpielstandStub = SpielstandStub.new()
	stub.spots["holzfaellerlager"] = ["katze", "ziege"]
	stub.spots["erzmine"] = ["ente"]
	var ergebnis: Dictionary = Sammeln.anwenden(stub, 60.0)
	_pruefe(ergebnis.has("holzfaellerlager") and ergebnis.has("erzmine"), "anwenden meldet besetzte Spots")
	_pruefe(not ergebnis.has("steinbruch"), "leerer Spot wird nicht gemeldet")
	_nahe(float(ergebnis.get("holzfaellerlager", {}).get("menge", -1.0)), 4.0, "Holz: 2 Tiere × 2,0/min × 1 min = 4,0")
	_pruefe(str(ergebnis.get("holzfaellerlager", {}).get("ressource", "")) == "holz", "Holz-Spot bucht Ressource holz")
	_nahe(float(ergebnis.get("erzmine", {}).get("menge", -1.0)), 1.5, "Erz: 1 Tier × 1,5/min × 1 min = 1,5")
	_nahe(float(stub.ressourcen.get("holz", -1.0)), 4.0, "Stub-Holz = 4,0")
	_nahe(float(stub.ressourcen.get("erz", -1.0)), 1.5, "Stub-Erz = 1,5")
	_nahe(float(stub.ressourcen.get("stein", -1.0)), 0.0, "Stub-Stein bleibt 0,0")
	_pruefe(Sammeln.anwenden(stub, 0.0).is_empty(), "anwenden mit 0 s liefert {}")
	_pruefe(Sammeln.anwenden(stub, -5.0).is_empty(), "anwenden mit negativen Sekunden liefert {}")
	_pruefe(Sammeln.anwenden(stub, NAN).is_empty(), "anwenden mit NAN liefert {}")
	_nahe(float(stub.ressourcen.get("holz", -1.0)), 4.0, "keine Gutschrift bei 0/negativ/NAN")
	var leer: SpielstandStub = SpielstandStub.new()
	_pruefe(Sammeln.anwenden(leer, 60.0).is_empty(), "ohne Tiere liefert anwenden {}")
	_nahe(float(leer.ressourcen.get("holz", -1.0)), 0.0, "ohne Tiere keine Gutschrift")
	_pruefe(Sammeln.anwenden(null, 60.0).is_empty(), "anwenden(null) liefert {}")
	var halb: SpielstandStub = SpielstandStub.new()
	halb.spots["holzfaellerlager"] = ["katze", "ziege"]
	_pruefe(Sammeln.anwenden(halb, 0.5).has("holzfaellerlager"), "0,5 s werden gutgeschrieben")
	_nahe(float(halb.ressourcen.get("holz", -1.0)), 4.0 * 0.5 / 60.0, "0,5 s mit 2 Tieren Holz = 0,0333")


func _teste_sammel_akkumulation() -> void:
	var stub: SpielstandStub = SpielstandStub.new()
	stub.spots["holzfaellerlager"] = ["katze"]
	stub.spots["erzmine"] = ["ziege", "ente"]
	stub.spots["steinbruch"] = ["hund", "frosch"]
	var summe: Dictionary = {"holz": 0.0, "erz": 0.0, "stein": 0.0}
	for i: int in 60:
		var schritt: Dictionary = Sammeln.anwenden(stub, 1.0)
		for spot: Variant in schritt.keys():
			var eintrag: Dictionary = schritt[spot]
			var res: String = str(eintrag.get("ressource", ""))
			summe[res] = float(summe.get(res, 0.0)) + float(eintrag.get("menge", 0.0))
	_nahe(float(stub.ressourcen.get("holz", -1.0)), 2.0, "60 × 1 s mit 1 Tier Holz = 2,0")
	_nahe(float(stub.ressourcen.get("erz", -1.0)), 3.0, "60 × 1 s mit 2 Tieren Erz = 3,0")
	_nahe(float(stub.ressourcen.get("stein", -1.0)), 4.0, "60 × 1 s mit 2 Tieren Stein = 4,0")
	_nahe(float(summe.get("holz", -1.0)), 2.0, "Summe der Rückgaben Holz = 2,0")
	_nahe(float(summe.get("erz", -1.0)), 3.0, "Summe der Rückgaben Erz = 3,0")
	_nahe(float(summe.get("stein", -1.0)), 4.0, "Summe der Rückgaben Stein = 4,0")
	_pruefe(not stub.ressourcen.has("gold") or float(stub.ressourcen.get("gold", 0.0)) == 0.0, "Gold wird nicht gesammelt")
