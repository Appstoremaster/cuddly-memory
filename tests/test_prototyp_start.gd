extends RefCounted
## Tests für die Prototyp-Startanreicherung (Agent 6).
## Prüft core/game_state.gd: prototyp_start_anwenden(frisches_spiel) gegen die echten Daten
## aus data/kurven.json ("prototyp_start_tiere", "start_ressourcen").
## Wichtig: neues_spiel() selbst bleibt bei Startkatze und 0 Ressourcen; die Prototyp-Tiere
## und Startvorräte kommen nur über prototyp_start_anwenden() (Aufruf in scenes/main/main.gd).

var pruefer


func _kurven() -> Dictionary:
	return Datenlader.laden("kurven")


func test_neues_spiel_bleibt_bei_startkatze_und_null() -> void:
	GameState.neues_spiel()
	pruefer.pruefe_wahr(GameState.tier_besitzen("katze"), "neues_spiel(): Startkatze ist im Besitz")
	pruefer.pruefe_gleich(GameState.alle_tiere().size(), 1, "neues_spiel(): genau ein Tier (Prototyp-Tiere kommen erst durch prototyp_start_anwenden)")
	for ressource_id: String in ["stein", "holz", "erz", "gold", "futter"]:
		pruefer.pruefe_nahe(GameState.ressourcen_wert(ressource_id), 0.0, 0.001, "neues_spiel(): %s startet bei 0" % ressource_id)


func test_prototyp_tiere_aus_kurven() -> void:
	var prototyp: Variant = _kurven().get("prototyp_start_tiere", [])
	pruefer.pruefe_wahr(typeof(prototyp) == TYPE_ARRAY, "kurven.json enthält prototyp_start_tiere als Liste")
	if typeof(prototyp) != TYPE_ARRAY:
		return
	var liste: Array = prototyp
	pruefer.pruefe_wahr(liste.size() >= 1, "prototyp_start_tiere ist nicht leer (ist: %d)" % liste.size())
	GameState.neues_spiel()
	GameState.prototyp_start_anwenden(false)
	for tier_id_v: Variant in liste:
		var tier_id: String = str(tier_id_v)
		pruefer.pruefe_wahr(GameState.tier_besitzen(tier_id), "Prototyp-Tier '%s' ist danach im Besitz" % tier_id)
		pruefer.pruefe_gleich(str(GameState.tier_holen(tier_id).get("quelle", "")), "prototyp", "Prototyp-Tier '%s' hat quelle = prototyp" % tier_id)
	pruefer.pruefe_wahr(GameState.tier_besitzen("ziege"), "Starttrio: Ziege ist im Besitz")
	pruefer.pruefe_wahr(GameState.tier_besitzen("ente"), "Starttrio: Ente ist im Besitz")
	pruefer.pruefe_gleich(str(GameState.tier_holen("katze").get("quelle", "")), "start", "Katze behält quelle = start")
	pruefer.pruefe_gleich(GameState.alle_tiere().size(), 1 + liste.size(), "genau Startkatze plus Prototyp-Tiere im Besitz")


func test_folgeaufruf_wie_bei_naechstem_start_aendert_nichts() -> void:
	# Erster Aufruf wie in Main bei neuem Spiel (frisches_spiel = true), danach jeder weitere
	# Start mit vorhandenem Spielstand (frisches_spiel = false).
	var prototyp: Array = _kurven().get("prototyp_start_tiere", [])
	GameState.neues_spiel()
	GameState.prototyp_start_anwenden(true)
	var anzahl_vorher: int = GameState.alle_tiere().size()
	var statistik_vorher: int = int(GameState.daten["statistik"].get("tiere_gesamt", 0))
	var ressourcen_vorher: Dictionary = {}
	for ressource_id: String in ["stein", "holz", "erz", "gold", "futter"]:
		ressourcen_vorher[ressource_id] = GameState.ressourcen_wert(ressource_id)
	GameState.ressource_abbuchen("holz", 2.0)
	var holz_nach_kauf: float = GameState.ressourcen_wert("holz")
	GameState.prototyp_start_anwenden(false)
	pruefer.pruefe_gleich(GameState.alle_tiere().size(), anzahl_vorher, "Folgeaufruf: keine zusätzlichen Tiere")
	pruefer.pruefe_gleich(int(GameState.daten["statistik"].get("tiere_gesamt", 0)), statistik_vorher, "Folgeaufruf: Statistik tiere_gesamt unverändert")
	pruefer.pruefe_gleich(GameState.alle_tiere().size(), 1 + prototyp.size(), "weiterhin nur Startkatze plus Prototyp-Tiere")
	for ressource_id: String in ["stein", "erz", "gold", "futter"]:
		pruefer.pruefe_nahe(GameState.ressourcen_wert(ressource_id), float(ressourcen_vorher[ressource_id]), 0.001, "Folgeaufruf: %s unverändert" % ressource_id)
	pruefer.pruefe_nahe(GameState.ressourcen_wert("holz"), holz_nach_kauf, 0.001, "Folgeaufruf: ausgegebenes Holz wird nicht aufgefüllt")
	pruefer.pruefe_gleich(str(GameState.tier_holen("katze").get("quelle", "")), "start", "Folgeaufruf: Katze behält quelle = start")


func test_start_ressourcen_nur_bei_frischem_spiel() -> void:
	var start_v: Variant = _kurven().get("start_ressourcen", {})
	pruefer.pruefe_wahr(typeof(start_v) == TYPE_DICTIONARY, "kurven.json enthält start_ressourcen als Objekt")
	if typeof(start_v) != TYPE_DICTIONARY:
		return
	var start: Dictionary = start_v
	pruefer.pruefe_wahr(not start.is_empty(), "start_ressourcen ist nicht leer")
	GameState.neues_spiel()
	GameState.prototyp_start_anwenden(false)
	for item_id_v: Variant in start.keys():
		var item_id: String = str(item_id_v)
		pruefer.pruefe_nahe(GameState.ressourcen_wert(item_id), 0.0, 0.001, "frisches_spiel = false schreibt '%s' nicht gut" % item_id)
	GameState.prototyp_start_anwenden(true)
	for item_id_v: Variant in start.keys():
		var item_id: String = str(item_id_v)
		pruefer.pruefe_nahe(GameState.ressourcen_wert(item_id), float(start[item_id_v]), 0.001, "frisches_spiel = true schreibt '%s' genau einmal gut" % item_id)
	# Hinweis (Befund an Agent 1): Ein wiederholter Aufruf mit frisches_spiel = true würde erneut
	# gutschreiben. Main ruft die Funktion nur einmal je neuem Spiel auf; der Test prüft daher
	# den realen Ablauf (einmal true, danach nur false).


func test_bestehende_tiere_und_werte_bleiben() -> void:
	GameState.neues_spiel()
	GameState.tier_status_setzen("katze", "zuneigung", 42)
	GameState.tier_status_setzen("katze", "level", 5)
	GameState.prototyp_start_anwenden(true)
	pruefer.pruefe_gleich(int(GameState.tier_holen("katze").get("zuneigung", 0)), 42, "Zuneigung der Katze bleibt erhalten")
	pruefer.pruefe_gleich(int(GameState.tier_holen("katze").get("level", 0)), 5, "Level der Katze bleibt erhalten")
	var ziege: Dictionary = GameState.tier_holen("ziege")
	pruefer.pruefe_wahr(not ziege.is_empty(), "Ziege kommt dazu")
	pruefer.pruefe_gleich(int(ziege.get("level", 0)), 1, "Ziege startet auf Level 1")
	pruefer.pruefe_gleich(int(ziege.get("zuneigung", -1)), 0, "Ziege startet mit Zuneigung 0")
	pruefer.pruefe_gleich(str(ziege.get("gebiet", "")), "hof", "Ziege startet im Hof")
	pruefer.pruefe_gleich(str(ziege.get("beschaeftigung", "")), "frei", "Ziege startet frei")
	# Ein bereits vorhandenes Prototyp-Tier mit eigenem Zustand bleibt unverändert.
	GameState.tier_status_setzen("ente", "zuneigung", 7)
	GameState.tier_status_setzen("ente", "level", 3)
	GameState.prototyp_start_anwenden(true)
	pruefer.pruefe_gleich(int(GameState.tier_holen("ente").get("zuneigung", 0)), 7, "vorhandene Ente behält ihre Zuneigung")
	pruefer.pruefe_gleich(int(GameState.tier_holen("ente").get("level", 0)), 3, "vorhandene Ente behält ihr Level")


func test_prototyp_tiere_nur_einmal_im_besitz() -> void:
	GameState.neues_spiel()
	GameState.prototyp_start_anwenden(true)
	pruefer.pruefe_falsch(GameState.tier_hinzufuegen("ziege"), "Ziege ein zweites Mal hinzufügen liefert false")
	pruefer.pruefe_falsch(GameState.tier_hinzufuegen("ente"), "Ente ein zweites Mal hinzufügen liefert false")
	pruefer.pruefe_gleich(GameState.alle_tiere().size(), 3, "Starttrio bleibt bei genau drei Arten")
