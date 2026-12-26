extends RefCounted
## Tests für core/game_state.gd (Agent 6).

var pruefer

const TEST_PFAD: String = "user://test_game_state.json"


func test_startkatze_vorhanden() -> void:
	GameState.neues_spiel()
	pruefer.pruefe_wahr(GameState.tier_besitzen("katze"), "Startkatze ist im Besitz")
	pruefer.pruefe_wahr(not GameState.tier_holen("katze").is_empty(), "tier_holen liefert die Startkatze")
	pruefer.pruefe_gleich(str(GameState.tier_holen("katze").get("quelle", "")), "start", "Startkatze hat quelle = start")
	pruefer.pruefe_wahr(GameState.aktuelles_gebiet() == "hof", "Startgebiet ist der Hof")
	pruefer.pruefe_gleich(GameState.alle_tiere().size(), 1, "genau ein Tier am Anfang")


func test_jede_art_nur_einmal() -> void:
	GameState.neues_spiel()
	pruefer.pruefe_falsch(GameState.tier_hinzufuegen("katze"), "Katze ein zweites Mal hinzufügen liefert false")
	pruefer.pruefe_wahr(GameState.tier_hinzufuegen("ziege"), "Ziege hinzufügen klappt")
	pruefer.pruefe_falsch(GameState.tier_hinzufuegen("ziege"), "Ziege ein zweites Mal liefern false")
	pruefer.pruefe_falsch(GameState.tier_hinzufuegen(""), "leere Tier-ID liefert false")
	pruefer.pruefe_gleich(GameState.alle_tiere().size(), 2, "zwei Arten im Besitz")
	pruefer.pruefe_gleich(int(GameState.daten["statistik"].get("tiere_gesamt", 0)), 2, "Statistik zählt nur erfolgreiche Zugänge")


func test_ressourcen_nie_negativ() -> void:
	GameState.neues_spiel()
	pruefer.pruefe_nahe(GameState.ressource_addieren("holz", 10.0), 10.0, 0.001, "Holz 10 hinzufügen")
	pruefer.pruefe_nahe(GameState.ressource_addieren("holz", -50.0), 0.0, 0.001, "Holz fällt nie unter 0")
	pruefer.pruefe_nahe(GameState.ressourcen_wert("holz"), 0.0, 0.001, "gespeicherter Wert ist 0")
	pruefer.pruefe_nahe(GameState.ressource_addieren("gold", 20.0), 20.0, 0.001, "Gold 20 hinzufügen")
	pruefer.pruefe_falsch(GameState.ressource_abbuchen("gold", 25.0), "abbuchen über dem Bestand liefert false")
	pruefer.pruefe_nahe(GameState.ressourcen_wert("gold"), 20.0, 0.001, "Bestand bleibt nach Fehlversuch 20")
	pruefer.pruefe_wahr(GameState.ressource_abbuchen("gold", 5.0), "abbuchen 5 von 20 klappt")
	pruefer.pruefe_nahe(GameState.ressourcen_wert("gold"), 15.0, 0.001, "Bestand ist danach 15")
	pruefer.pruefe_nahe(GameState.ressource_addieren("erz", -3.0), 0.0, 0.001, "auch negativer Startwert bleibt 0")


func test_gebaeude_verschieben_speichern_laden() -> void:
	_aufraeumen()
	GameState.neues_spiel()
	var instanz_id: String = GameState.gebaeude_hinzufuegen("farmhaus", "hof", Vector2(300.0, 400.0))
	pruefer.pruefe_nicht_gleich(instanz_id, "", "gebaeude_hinzufuegen liefert eine Instanz-ID")
	pruefer.pruefe_wahr(GameState.gebaeude_verschieben(instanz_id, Vector2(512.5, 333.25)), "Verschieben klappt")
	pruefer.pruefe_falsch(GameState.gebaeude_verschieben("gibt_es_nicht", Vector2(1.0, 1.0)), "Verschieben einer unbekannten ID liefert false")
	pruefer.pruefe_gleich(GameState.gebaeude_liste("hof").size(), 1, "ein Gebäude im Hof")
	pruefer.pruefe_gleich(GameState.gebaeude_liste("stadt").size(), 0, "kein Gebäude in der Stadt")
	pruefer.pruefe_wahr(SaveManager.speichern(TEST_PFAD), "Speichern klappt" + _fehler_text())

	GameState.neues_spiel()
	pruefer.pruefe_gleich(GameState.gebaeude_liste().size(), 0, "nach neues_spiel ist die Gebäudeliste leer")
	pruefer.pruefe_wahr(SaveManager.laden(TEST_PFAD), "Laden klappt" + _fehler_text())
	var position: Vector2 = GameState.gebaeude_position(instanz_id)
	pruefer.pruefe_nahe(position.x, 512.5, 0.01, "Gebäude-X bleibt nach Speichern und Laden erhalten")
	pruefer.pruefe_nahe(position.y, 333.25, 0.01, "Gebäude-Y bleibt nach Speichern und Laden erhalten")
	_aufraeumen()


func test_accessoire_je_slot() -> void:
	GameState.neues_spiel()
	pruefer.pruefe_gleich(GameState.ACCESSOIRE_SLOTS, ["kopf", "hals", "ruecken", "pfote"], "Runde 5: vier Slots in fester Reihenfolge")
	var start_acc: Dictionary = GameState.tier_holen("katze").get("accessoires", {})
	pruefer.pruefe_gleich(start_acc.size(), 4, "Startkatze hat vier Slots")
	for slot: String in GameState.ACCESSOIRE_SLOTS:
		pruefer.pruefe_gleich(str(start_acc.get(slot, "x")), "", "Start-Slot %s ist leer" % slot)
	var accessoire_id: String = _erstes_accessoire()
	for slot: String in GameState.ACCESSOIRE_SLOTS:
		pruefer.pruefe_wahr(GameState.accessoire_anlegen("katze", slot, accessoire_id), "Accessoire in Slot %s setzen klappt" % slot)
		var tiere: Dictionary = GameState.tier_holen("katze")
		pruefer.pruefe_gleich(str(tiere["accessoires"].get(slot, "")), accessoire_id, "Slot %s enthält das Accessoire" % slot)
	# Runde 5: Hals-Slot einzeln belegen und wieder leeren.
	var hals_id: String = _accessoire_fuer_slot("hals")
	if hals_id != "":
		pruefer.pruefe_wahr(GameState.accessoire_anlegen("katze", "hals", hals_id), "Hals-Accessoire im Slot hals setzen klappt")
		pruefer.pruefe_gleich(str(GameState.tier_holen("katze")["accessoires"].get("hals", "")), hals_id, "Slot hals enthält das Hals-Accessoire")
	pruefer.pruefe_wahr(GameState.accessoire_anlegen("katze", "hals", ""), "Hals-Slot lässt sich wieder leeren")
	pruefer.pruefe_gleich(str(GameState.tier_holen("katze")["accessoires"].get("hals", "x")), "", "Hals-Slot ist leer")
	pruefer.pruefe_wahr(GameState.accessoire_anlegen("katze", "kopf", ""), "Slot lässt sich wieder leeren")
	pruefer.pruefe_gleich(str(GameState.tier_holen("katze")["accessoires"]["kopf"]), "", "Kopf-Slot ist leer")
	pruefer.pruefe_falsch(GameState.accessoire_anlegen("katze", "schwanz", accessoire_id), "unbekannter Slot liefert false")
	pruefer.pruefe_falsch(GameState.accessoire_anlegen("hund", "kopf", accessoire_id), "unbekanntes Tier liefert false")
	var liste: Array = Datenlader.liste("accessoires", "accessoires")
	if not liste.is_empty():
		pruefer.pruefe_falsch(GameState.accessoire_anlegen("katze", "kopf", "accessoire_gibt_es_nicht_xyz"), "unbekanntes Accessoire liefert false")


func test_tier_arbeit_setzen() -> void:
	GameState.neues_spiel()
	pruefer.pruefe_wahr(GameState.tier_arbeit_setzen("katze", "sackgasse"), "Tier zur Arbeit schicken klappt")
	var katze: Dictionary = GameState.tier_holen("katze")
	pruefer.pruefe_gleich(str(katze.get("arbeitsort", "")), "sackgasse", "arbeitsort ist gesetzt")
	pruefer.pruefe_gleich(str(katze.get("zustand", "")), "arbeiten", "zustand ist arbeiten")
	pruefer.pruefe_gleich(str(katze.get("beschaeftigung", "")), "arbeit", "beschaeftigung ist arbeit")
	pruefer.pruefe_wahr(GameState.tier_arbeit_setzen("katze", ""), "Tier zurück holen klappt")
	katze = GameState.tier_holen("katze")
	pruefer.pruefe_gleich(str(katze.get("arbeitsort", "")), "", "arbeitsort ist geleert")
	pruefer.pruefe_gleich(str(katze.get("zustand", "")), "laufen", "zustand ist wieder laufen")
	pruefer.pruefe_falsch(GameState.tier_arbeit_setzen("hund", "sackgasse"), "unbekanntes Tier liefert false")


func test_gebiet_nur_wenn_freigeschaltet() -> void:
	GameState.neues_spiel()
	pruefer.pruefe_wahr(GameState.gebiet_wechseln("waldsee"), "Wechsel zum freien Gebiet Waldsee klappt")
	pruefer.pruefe_gleich(GameState.aktuelles_gebiet(), "waldsee", "aktuelles Gebiet ist Waldsee")
	GameState.daten["freigeschaltet"]["gebiete"].erase("stadt")
	pruefer.pruefe_falsch(GameState.ist_gebiet_freigeschaltet("stadt"), "Stadt ist jetzt gesperrt")
	pruefer.pruefe_falsch(GameState.gebiet_wechseln("stadt"), "Wechsel in gesperrtes Gebiet liefert false")
	pruefer.pruefe_gleich(GameState.aktuelles_gebiet(), "waldsee", "Gebiet bleibt Waldsee")
	pruefer.pruefe_falsch(GameState.gebiet_wechseln("gibt_es_nicht"), "unbekanntes Gebiet liefert false")
	pruefer.pruefe_wahr(GameState.gebiet_freischalten("stadt"), "Stadt freischalten klappt")
	pruefer.pruefe_wahr(GameState.gebiet_wechseln("stadt"), "Wechsel in freigeschaltete Stadt klappt")
	pruefer.pruefe_gleich(GameState.aktuelles_gebiet(), "stadt", "aktuelles Gebiet ist Stadt")
	pruefer.pruefe_wahr(GameState.gebiet_wechseln("hof"), "Rückkehr in den Hof klappt")


func test_aus_dict_ergaenzt_fehlende_felder() -> void:
	GameState.aus_dict({})
	pruefer.pruefe_wahr(GameState.daten.has("ressourcen"), "aus_dict({}) ergänzt ressourcen")
	pruefer.pruefe_nahe(GameState.ressourcen_wert("holz"), 0.0, 0.001, "Holz ist mit 0 ergänzt")
	pruefer.pruefe_nahe(GameState.ressourcen_wert("futter"), 0.0, 0.001, "Futter ist mit 0 ergänzt")
	pruefer.pruefe_gleich(GameState.alle_tiere().size(), 0, "aus_dict({}) hat keine Tiere")
	pruefer.pruefe_wahr(GameState.daten.has("gebaeude"), "gebaeude ist ergänzt")
	pruefer.pruefe_wahr(GameState.ist_gebiet_freigeschaltet("hof"), "Hof ist freigeschaltet")
	pruefer.pruefe_gleich(GameState.aktuelles_gebiet(), "hof", "Gebiet ist Hof")
	pruefer.pruefe_gleich(int(GameState.daten.get("save_version", 0)), GameState.SAVE_VERSION, "save_version ist gesetzt")
	pruefer.pruefe_wahr(GameState.daten.has("uhr_marke_utc"), "uhr_marke_utc ist ergänzt")
	# Ein alter Stand mit halbem Tier: fehlende Slots werden ergänzt.
	GameState.aus_dict({"tiere": {"katze": {"id": "katze", "level": 3}}, "ressourcen": {"holz": 3}})
	var katze: Dictionary = GameState.tier_holen("katze")
	pruefer.pruefe_gleich(int(katze.get("level", 0)), 3, "vorhandenes Level bleibt erhalten")
	pruefer.pruefe_nahe(GameState.ressourcen_wert("holz"), 3.0, 0.001, "vorhandenes Holz bleibt erhalten")
	pruefer.pruefe_nahe(GameState.ressourcen_wert("stein"), 0.0, 0.001, "fehlender Stein wird mit 0 ergänzt")
	pruefer.pruefe_wahr(typeof(katze.get("accessoires")) == TYPE_DICTIONARY, "accessoires wird ergänzt")
	pruefer.pruefe_gleich(str(katze["accessoires"].get("kopf", "x")), "", "Slot kopf wird als leer ergänzt")
	pruefer.pruefe_gleich(str(katze["accessoires"].get("ruecken", "x")), "", "Slot ruecken wird als leer ergänzt")
	pruefer.pruefe_gleich(str(katze["accessoires"].get("pfote", "x")), "", "Slot pfote wird als leer ergänzt")
	# Ein kaputter Tiereintrag (kein Objekt) wird entfernt.
	GameState.aus_dict({"tiere": {"kaputt": "kein_objekt", "ziege": {"id": "ziege"}}})
	pruefer.pruefe_falsch(GameState.tier_besitzen("kaputt"), "kaputter Tiereintrag wird entfernt")
	pruefer.pruefe_wahr(GameState.tier_besitzen("ziege"), "gültiger Tiereintrag bleibt")
	# Falsche Typen werden ersetzt.
	GameState.aus_dict({"gebaeude": "kaputt", "ressourcen": [], "freigeschaltet": {"gebiete": "nein", "quests": 5}})
	pruefer.pruefe_wahr(typeof(GameState.daten["gebaeude"]) == TYPE_ARRAY, "gebaeude wird bei falschem Typ zur Liste")
	pruefer.pruefe_wahr(typeof(GameState.daten["ressourcen"]) == TYPE_DICTIONARY, "ressourcen wird bei falschem Typ zum Objekt")
	pruefer.pruefe_wahr(GameState.ist_gebiet_freigeschaltet("hof"), "freigeschaltet.gebiete wird bei falschem Typ mit Basis gefüllt")


func test_als_dict_ist_kopie() -> void:
	GameState.neues_spiel()
	GameState.ressource_addieren("holz", 12.0)
	var kopie: Dictionary = GameState.als_dict()
	kopie["ressourcen"]["holz"] = 999.0
	kopie["tiere"]["katze"]["level"] = 99
	kopie["tiere"].erase("katze")
	pruefer.pruefe_nahe(GameState.ressourcen_wert("holz"), 12.0, 0.001, "Kopie ändert den echten Ressourcenwert nicht")
	pruefer.pruefe_wahr(GameState.tier_besitzen("katze"), "Kopie entfernt die Katze nicht aus dem echten Stand")
	pruefer.pruefe_gleich(int(GameState.tier_holen("katze").get("level", 0)), 1, "Kopie ändert das echte Tierlevel nicht")


# --- Helfer -----------------------------------------------------------------

func _erstes_accessoire() -> String:
	var liste: Array = Datenlader.liste("accessoires", "accessoires")
	if liste.is_empty():
		return "strohhut"
	return str(liste[0].get("id", "strohhut"))


## Erstes Accessoire, dessen Haupt-Slot passt (z. B. "hals"); "" wenn keins gefunden.
func _accessoire_fuer_slot(slot: String) -> String:
	for eintrag_v: Variant in Datenlader.liste("accessoires", "accessoires"):
		if typeof(eintrag_v) == TYPE_DICTIONARY and str((eintrag_v as Dictionary).get("slot", "")) == slot:
			return str((eintrag_v as Dictionary).get("id", ""))
	return ""


func _fehler_text() -> String:
	if SaveManager.letzter_fehler == "":
		return ""
	return " [SaveManager: %s]" % SaveManager.letzter_fehler


func _aufraeumen() -> void:
	for pfad: String in [TEST_PFAD, TEST_PFAD + ".tmp"]:
		if FileAccess.file_exists(pfad):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(pfad))
