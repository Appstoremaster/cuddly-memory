extends RefCounted
## Tests Runde 5 (Abschluss/Final Gate): vier Accessoire-Slots inkl. Save/Load-Migration,
## Daten (accessoires.json, tutorials.json) und Einstellungen-Panel mit Tutorials (Agent 6).
## Prüft core/game_state.gd (ACCESSOIRE_SLOTS, accessoire_anlegen, aus_dict, _standardwerte_nachtragen),
## core/datenlader.gd, core/save_manager.gd, data/accessoires.json, data/tutorials.json und
## scenes/ui/einstellungen_panel.gd.

var pruefer

const TEST_PFAD: String = "user://test_abschluss.json"
const T: int = 1_700_000_000
const SLOT_REIHENFOLGE: Array[String] = ["kopf", "hals", "ruecken", "pfote"]
const EinstellungenPanelSkript = preload("res://scenes/ui/einstellungen_panel.gd")


# --- 1. Vier Slots und Anlegen ----------------------------------------------

func test_vier_slots_und_anlegen() -> void:
	pruefer.pruefe_gleich(GameState.ACCESSOIRE_SLOTS, SLOT_REIHENFOLGE, "GameState hat genau vier Accessoire-Slots in fester Reihenfolge")
	GameState.neues_spiel()
	var katze: Dictionary = GameState.tier_holen("katze")
	pruefer.pruefe_wahr(typeof(katze.get("accessoires")) == TYPE_DICTIONARY, "Katze hat ein accessoires-Objekt")
	var start_acc: Dictionary = katze.get("accessoires", {})
	pruefer.pruefe_gleich(start_acc.size(), 4, "Katze startet mit genau vier Slots")
	for slot: String in SLOT_REIHENFOLGE:
		pruefer.pruefe_wahr(start_acc.has(slot), "Start-Slot '%s' ist vorhanden" % slot)
		pruefer.pruefe_gleich(str(start_acc.get(slot, "x")), "", "Start-Slot '%s' ist leer (kein Default-Accessoire)" % slot)
	pruefer.pruefe_wahr(GameState.tier_hinzufuegen("ziege"), "Ziege dazuholen klappt")
	var ziege_acc: Dictionary = GameState.tier_holen("ziege").get("accessoires", {})
	pruefer.pruefe_gleich(ziege_acc.size(), 4, "Auch neue Tiere haben vier Slots")
	for slot: String in SLOT_REIHENFOLGE:
		pruefer.pruefe_gleich(str(ziege_acc.get(slot, "x")), "", "Neues Tier: Slot '%s' ist leer" % slot)
	# Hals-Accessoire aus den Daten in den neuen Slot legen.
	var hals_id: String = _accessoire_fuer_slot("hals")
	pruefer.pruefe_wahr(hals_id != "", "data/accessoires.json hat ein Accessoire für Slot 'hals' (gefunden: '%s')" % hals_id)
	pruefer.pruefe_wahr(GameState.accessoire_anlegen("katze", "hals", hals_id), "Hals-Accessoire lässt sich in Slot 'hals' legen")
	pruefer.pruefe_gleich(str(GameState.tier_holen("katze")["accessoires"].get("hals", "")), hals_id, "Slot 'hals' enthält das Hals-Accessoire")
	# Alle vier Slots gleichzeitig belegen (je Slot ein passendes Teil aus den Daten).
	var soll: Dictionary = {}
	for slot: String in SLOT_REIHENFOLGE:
		var id: String = _accessoire_fuer_slot(slot)
		pruefer.pruefe_wahr(id != "", "Accessoire für Slot '%s' vorhanden" % slot)
		pruefer.pruefe_wahr(GameState.accessoire_anlegen("katze", slot, id), "Slot '%s' lässt sich belegen" % slot)
		soll[slot] = id
	var acc: Dictionary = GameState.tier_holen("katze")["accessoires"]
	for slot: String in SLOT_REIHENFOLGE:
		pruefer.pruefe_gleich(str(acc.get(slot, "")), str(soll.get(slot, "")), "Alle vier Slots gleichzeitig: '%s' stimmt" % slot)
	pruefer.pruefe_wahr(str(acc.get("hals", "")) == hals_id and str(acc.get("kopf", "")) != "" and str(acc.get("ruecken", "")) != "" and str(acc.get("pfote", "")) != "", "Hals-Accessoire bleibt neben den anderen drei Slots erhalten")
	# Einen Slot leeren, die anderen bleiben.
	pruefer.pruefe_wahr(GameState.accessoire_anlegen("katze", "hals", ""), "Hals-Slot lässt sich leeren")
	pruefer.pruefe_gleich(str(GameState.tier_holen("katze")["accessoires"].get("hals", "x")), "", "Hals-Slot ist leer")
	pruefer.pruefe_gleich(str(GameState.tier_holen("katze")["accessoires"].get("kopf", "")), str(soll["kopf"]), "Kopf-Slot bleibt beim Leeren von 'hals' erhalten")
	# Unbekannter fünfter Slot und unbekanntes Accessoire/Tier werden abgelehnt.
	pruefer.pruefe_falsch(GameState.accessoire_anlegen("katze", "schwanz", hals_id), "unbekannter fünfter Slot 'schwanz' wird abgelehnt")
	pruefer.pruefe_falsch(GameState.accessoire_anlegen("katze", "", hals_id), "leerer Slot-Name wird abgelehnt")
	pruefer.pruefe_falsch(GameState.accessoire_anlegen("katze", "hals", "accessoire_gibt_es_nicht_xyz"), "unbekanntes Accessoire im Hals-Slot wird abgelehnt")
	pruefer.pruefe_gleich(str(GameState.tier_holen("katze")["accessoires"].get("hals", "x")), "", "abgelehntes Accessoire ändert den Hals-Slot nicht")
	pruefer.pruefe_falsch(GameState.accessoire_anlegen("hund", "hals", hals_id), "nicht besessenes Tier wird abgelehnt")


# --- 2. Accessoire-Daten ----------------------------------------------------

func test_accessoires_daten() -> void:
	var liste: Array = Datenlader.liste("accessoires", "accessoires")
	pruefer.pruefe_gleich(liste.size(), 19, "data/accessoires.json hat 19 Einträge (6 Kopf, 3 Hals, 6 Rücken, 4 Pfote)")
	var ids: Dictionary = {}
	var pro_slot: Dictionary = {"kopf": 0, "hals": 0, "ruecken": 0, "pfote": 0}
	for eintrag_v: Variant in liste:
		if typeof(eintrag_v) != TYPE_DICTIONARY:
			pruefer.pruefe_wahr(false, "Accessoire-Eintrag ist ein Objekt")
			continue
		var eintrag: Dictionary = eintrag_v
		var id: String = str(eintrag.get("id", ""))
		pruefer.pruefe_wahr(id != "", "Accessoire-ID ist nicht leer")
		pruefer.pruefe_falsch(ids.has(id), "Accessoire-ID '%s' ist eindeutig" % id)
		ids[id] = true
		var slot: String = str(eintrag.get("slot", ""))
		pruefer.pruefe_wahr(SLOT_REIHENFOLGE.has(slot), "Accessoire '%s' hat gültigen Slot (ist '%s')" % [id, slot])
		if pro_slot.has(slot):
			pro_slot[slot] = int(pro_slot[slot]) + 1
		var ausweich: String = str(eintrag.get("slot_ausweich", ""))
		pruefer.pruefe_wahr(ausweich == "" or (SLOT_REIHENFOLGE.has(ausweich) and ausweich != slot), "Ausweich-Slot von '%s' ist leer oder ein anderer gültiger Slot" % id)
		pruefer.pruefe_wahr(str(eintrag.get("vorteil", "")).strip_edges() != "", "Accessoire '%s' hat Vorteil-Text" % id)
		pruefer.pruefe_wahr(str(eintrag.get("nachteil", "")).strip_edges() != "", "Accessoire '%s' hat Nachteil-Text" % id)
		var werte: Variant = eintrag.get("werte", {})
		var positiv: int = 0
		var negativ: int = 0
		if typeof(werte) == TYPE_DICTIONARY:
			for schluessel: Variant in (werte as Dictionary).keys():
				var wert: float = float((werte as Dictionary).get(schluessel, 0.0))
				if wert > 0.0:
					positiv += 1
				elif wert < 0.0:
					negativ += 1
		pruefer.pruefe_wahr(positiv >= 1 and negativ >= 1, "Accessoire '%s' hat mindestens einen positiven und einen negativen Wert" % id)
	for slot: String in SLOT_REIHENFOLGE:
		pruefer.pruefe_wahr(int(pro_slot.get(slot, 0)) >= 1, "Slot '%s' ist mit mindestens einem Accessoire belegt (ist %d)" % [slot, int(pro_slot.get(slot, 0))])
	pruefer.pruefe_gleich(int(pro_slot.get("hals", 0)), 3, "drei neue Hals-Accessoires (Halstuch, Glockenhalsband, Kräuterbeutel)")
	for hals_id: String in ["halstuch", "halsband", "kraeuterbeutel"]:
		pruefer.pruefe_wahr(ids.has(hals_id), "Hals-Accessoire '%s' ist vorhanden" % hals_id)


# --- 3. Migration aus altem Drei-Slot-Spielstand (aus_dict) ------------------

func test_migration_drei_zu_vier_slots_aus_dict() -> void:
	var alt: Dictionary = {
		"save_version": 1,
		"zuletzt_gesehen_utc": T,
		"uhr_marke_utc": T,
		"gebiet": "hof",
		"ressourcen": {"holz": 5.0},
		"tiere": {
			"katze": {"id": "katze", "level": 1, "accessoires": {"kopf": "strohhut", "ruecken": "wollschal", "pfote": "gloeckchen"}},
			"ziege": {"id": "ziege", "level": 1},
			"ente": {"id": "ente", "level": 1, "accessoires": "kaputt"},
			"hund": {"id": "hund", "level": 1, "accessoires": ["falsch"]},
			"frosch": {"id": "frosch", "level": 1, "accessoires": {"hals": "halstuch"}},
		},
	}
	GameState.aus_dict(alt)
	var katze: Dictionary = GameState.tier_holen("katze")
	pruefer.pruefe_wahr(typeof(katze.get("accessoires")) == TYPE_DICTIONARY, "Katze hat nach Migration ein accessoires-Objekt")
	var k_acc: Dictionary = katze.get("accessoires", {})
	pruefer.pruefe_wahr(k_acc.has("hals"), "alter Drei-Slot-Stand bekommt Slot 'hals' ergänzt")
	pruefer.pruefe_gleich(str(k_acc.get("hals", "x")), "", "neuer Slot 'hals' ist leer")
	pruefer.pruefe_gleich(str(k_acc.get("kopf", "")), "strohhut", "alter Kopf-Slot bleibt erhalten (strohhut)")
	pruefer.pruefe_gleich(str(k_acc.get("ruecken", "")), "wollschal", "alter Rücken-Slot bleibt erhalten (wollschal)")
	pruefer.pruefe_gleich(str(k_acc.get("pfote", "")), "gloeckchen", "alter Pfote-Slot bleibt erhalten (gloeckchen)")
	for slot: String in SLOT_REIHENFOLGE:
		pruefer.pruefe_wahr(k_acc.has(slot), "migrierte Katze hat Slot '%s'" % slot)
	# Tiere ohne bzw. mit kaputtem accessoires-Feld bekommen vier leere Slots.
	for tier_id: String in ["ziege", "ente", "hund"]:
		var t_acc: Variant = GameState.tier_holen(tier_id).get("accessoires", null)
		pruefer.pruefe_wahr(typeof(t_acc) == TYPE_DICTIONARY, "Tier '%s' hat nach Migration ein accessoires-Objekt" % tier_id)
		if typeof(t_acc) == TYPE_DICTIONARY:
			pruefer.pruefe_gleich((t_acc as Dictionary).size(), 4, "Tier '%s' hat nach Migration vier Slots" % tier_id)
			for slot: String in SLOT_REIHENFOLGE:
				pruefer.pruefe_gleich(str((t_acc as Dictionary).get(slot, "x")), "", "Tier '%s': Slot '%s' ist leer" % [tier_id, slot])
	# Bereits vorhandener Hals-Wert bleibt erhalten, die übrigen drei Slots werden ergänzt.
	var frosch_acc: Dictionary = GameState.tier_holen("frosch").get("accessoires", {})
	pruefer.pruefe_gleich(str(frosch_acc.get("hals", "")), "halstuch", "vorhandener Hals-Wert bleibt erhalten")
	for slot: String in SLOT_REIHENFOLGE:
		pruefer.pruefe_wahr(frosch_acc.has(slot), "Frosch hat Slot '%s'" % slot)


# --- 4. Migration und Save/Load-Roundtrip über Datei + SaveManager ----------

func test_migration_und_roundtrip_ueber_datei() -> void:
	_aufraeumen(TEST_PFAD)
	var alt: Dictionary = {
		"save_version": 1,
		"zuletzt_gesehen_utc": T,
		"uhr_marke_utc": T,
		"gebiet": "hof",
		"ressourcen": {"holz": 12.0, "gold": 3.0},
		"tiere": {
			"katze": {"id": "katze", "level": 2, "zuneigung": 5, "accessoires": {"kopf": "strohhut", "ruecken": "wollschal", "pfote": "gloeckchen"}},
			"ziege": {"id": "ziege", "level": 1},
		},
	}
	_datei_schreiben(TEST_PFAD, JSON.stringify(alt))
	GameState.neues_spiel()
	pruefer.pruefe_wahr(SaveManager.laden(TEST_PFAD, T), "alter Drei-Slot-Spielstand lädt über SaveManager" + _fehler_text())
	var k_acc: Dictionary = GameState.tier_holen("katze").get("accessoires", {})
	pruefer.pruefe_wahr(k_acc.has("hals"), "Datei-Migration ergänzt Slot 'hals'")
	pruefer.pruefe_gleich(str(k_acc.get("hals", "x")), "", "Datei-Migration: 'hals' ist leer")
	pruefer.pruefe_gleich(str(k_acc.get("kopf", "")), "strohhut", "Datei-Migration: Kopf bleibt strohhut")
	pruefer.pruefe_gleich(str(k_acc.get("ruecken", "")), "wollschal", "Datei-Migration: Rücken bleibt wollschal")
	pruefer.pruefe_gleich(str(k_acc.get("pfote", "")), "gloeckchen", "Datei-Migration: Pfote bleibt gloeckchen")
	var z_acc: Dictionary = GameState.tier_holen("ziege").get("accessoires", {})
	pruefer.pruefe_gleich(z_acc.size(), 4, "Datei-Migration: Tier ohne accessoires-Feld bekommt vier leere Slots")
	pruefer.pruefe_gleich(str(z_acc.get("hals", "x")), "", "Datei-Migration: Ziege 'hals' ist leer")
	pruefer.pruefe_nahe(GameState.ressourcen_wert("holz"), 12.0, 0.001, "Ressourcen bleiben bei der Migration erhalten")
	# Hals-Accessoire anlegen, speichern, zurücksetzen, laden → alle vier Slots bleiben erhalten.
	var hals_id: String = _accessoire_fuer_slot("hals")
	pruefer.pruefe_wahr(GameState.accessoire_anlegen("katze", "hals", hals_id), "Hals-Accessoire am migrierten Stand anlegen")
	pruefer.pruefe_wahr(SaveManager.speichern(TEST_PFAD), "Speichern mit vier Slots klappt" + _fehler_text())
	GameState.neues_spiel()
	pruefer.pruefe_wahr(SaveManager.laden(TEST_PFAD), "Laden mit vier Slots klappt" + _fehler_text())
	var nach: Dictionary = GameState.tier_holen("katze").get("accessoires", {})
	pruefer.pruefe_gleich(nach.size(), 4, "nach Speichern/Laden weiterhin vier Slots")
	pruefer.pruefe_gleich(str(nach.get("kopf", "")), "strohhut", "Roundtrip: Kopf bleibt erhalten")
	pruefer.pruefe_gleich(str(nach.get("hals", "")), hals_id, "Roundtrip: Hals-Accessoire bleibt erhalten")
	pruefer.pruefe_gleich(str(nach.get("ruecken", "")), "wollschal", "Roundtrip: Rücken bleibt erhalten")
	pruefer.pruefe_gleich(str(nach.get("pfote", "")), "gloeckchen", "Roundtrip: Pfote bleibt erhalten")
	var z_nach: Dictionary = GameState.tier_holen("ziege").get("accessoires", {})
	pruefer.pruefe_gleich(z_nach.size(), 4, "Roundtrip: Ziege behält vier Slots")
	pruefer.pruefe_gleich(str(z_nach.get("hals", "x")), "", "Roundtrip: Ziege 'hals' bleibt leer")
	_aufraeumen(TEST_PFAD)


# --- 5. Tutorial-Daten ------------------------------------------------------

func test_tutorials_daten() -> void:
	pruefer.pruefe_wahr(Datenlader.DATEIEN.has("tutorials"), "Datenlader.DATEIEN kennt 'tutorials'")
	var tutorials: Array = Datenlader.liste("tutorials", "tutorials")
	pruefer.pruefe_gleich(tutorials.size(), 15, "data/tutorials.json hat 15 Einträge (9 Gebiete, 6 Mechaniken)")
	var ids: Dictionary = {}
	var pro_gruppe: Dictionary = {"gebiet": 0, "mechanik": 0}
	var gebiet_eintraege: Dictionary = {}
	var mechanik_ids: Dictionary = {}
	var sammel_eintrag: Dictionary = {}
	var accessoire_text: String = ""
	for eintrag_v: Variant in tutorials:
		if typeof(eintrag_v) != TYPE_DICTIONARY:
			pruefer.pruefe_wahr(false, "Tutorial-Eintrag ist ein Objekt")
			continue
		var eintrag: Dictionary = eintrag_v
		var id: String = str(eintrag.get("id", ""))
		var gruppe: String = str(eintrag.get("gruppe", ""))
		var titel: String = str(eintrag.get("titel", ""))
		var text: String = str(eintrag.get("text", ""))
		pruefer.pruefe_wahr(id != "", "Tutorial-ID ist nicht leer")
		pruefer.pruefe_falsch(ids.has(id), "Tutorial-ID '%s' ist eindeutig" % id)
		ids[id] = true
		pruefer.pruefe_wahr(gruppe == "gebiet" or gruppe == "mechanik", "Tutorial '%s' hat gültige Gruppe (ist '%s')" % [id, gruppe])
		if pro_gruppe.has(gruppe):
			pro_gruppe[gruppe] = int(pro_gruppe[gruppe]) + 1
		pruefer.pruefe_wahr(titel.strip_edges() != "", "Tutorial '%s' hat einen Titel" % id)
		pruefer.pruefe_wahr(text.strip_edges() != "", "Tutorial '%s' hat einen Text" % id)
		pruefer.pruefe_wahr(text.length() <= 160, "Tutorial '%s': Text höchstens 160 Zeichen (ist %d)" % [id, text.length()])
		var schritte: Variant = eintrag.get("schritte", [])
		pruefer.pruefe_wahr(typeof(schritte) == TYPE_ARRAY, "Tutorial '%s' hat eine Schrittliste" % id)
		if typeof(schritte) == TYPE_ARRAY:
			var schritt_liste: Array = schritte
			pruefer.pruefe_wahr(schritt_liste.size() >= 2 and schritt_liste.size() <= 4, "Tutorial '%s': 2 bis 4 Schritte (ist %d)" % [id, schritt_liste.size()])
			for schritt_v: Variant in schritt_liste:
				var zeile: String = str(schritt_v)
				pruefer.pruefe_wahr(zeile.strip_edges() != "", "Tutorial '%s': Schritt ist nicht leer" % id)
				pruefer.pruefe_wahr(zeile.length() <= 100, "Tutorial '%s': Schritt höchstens 100 Zeichen (ist %d)" % [id, zeile.length()])
		if gruppe == "gebiet":
			gebiet_eintraege[id] = eintrag
		elif gruppe == "mechanik":
			mechanik_ids[id] = true
		if id == "mechanik_sammeln":
			sammel_eintrag = eintrag
		if id == "mechanik_accessoires":
			accessoire_text = text + "\n" + "\n".join(PackedStringArray(_text_liste(eintrag.get("schritte", []))))
	pruefer.pruefe_gleich(int(pro_gruppe.get("gebiet", 0)), 9, "genau 9 Gebiets-Tutorials")
	pruefer.pruefe_gleich(int(pro_gruppe.get("mechanik", 0)), 6, "genau 6 Mechanik-Tutorials")
	# Alle 9 Gebiete haben einen Eintrag mit passendem Namen aus data/gebiete.json.
	for gebiet_id: String in GameState.GEBIETE_BASIS:
		var eintrag_id: String = "gebiet_" + gebiet_id
		pruefer.pruefe_wahr(gebiet_eintraege.has(eintrag_id), "Gebiets-Tutorial '%s' existiert" % eintrag_id)
		if gebiet_eintraege.has(eintrag_id):
			var geb_eintrag: Dictionary = gebiet_eintraege[eintrag_id]
			var gebiets_name: String = str(Datenlader.eintrag("gebiete", "gebiete", gebiet_id).get("name", ""))
			pruefer.pruefe_gleich(str(geb_eintrag.get("titel", "")), gebiets_name, "Titel von '%s' entspricht dem Gebietsnamen '%s'" % [eintrag_id, gebiets_name])
			pruefer.pruefe_falsch(geb_eintrag.has("spots"), "Gebiets-Tutorial '%s' hat keine Sammel-Spots" % eintrag_id)
	pruefer.pruefe_gleich(gebiet_eintraege.size(), 9, "keine überzähligen Gebiets-Tutorials")
	# Geforderte Mechaniken.
	for mechanik_id: String in ["mechanik_tiere", "mechanik_arbeit", "mechanik_accessoires", "mechanik_wege", "mechanik_runs", "mechanik_sammeln"]:
		pruefer.pruefe_wahr(mechanik_ids.has(mechanik_id), "Mechanik-Tutorial '%s' existiert" % mechanik_id)
	for slot_name: String in ["Kopf", "Hals", "Rücken", "Pfote"]:
		pruefer.pruefe_wahr(accessoire_text.contains(slot_name), "Accessoire-Tutorial nennt den Slot '%s'" % slot_name)
	# Gebündelte Sammel-Übersicht: Holzfällerlager, Erzmine, Steinbruch mit Raten aus data/runs.json.
	pruefer.pruefe_wahr(not sammel_eintrag.is_empty(), "Sammel-Tutorial 'mechanik_sammeln' existiert")
	pruefer.pruefe_gleich(str(sammel_eintrag.get("titel", "")), "Ressourcen sammeln", "Sammel-Tutorial heißt 'Ressourcen sammeln'")
	var spots: Variant = sammel_eintrag.get("spots", [])
	pruefer.pruefe_wahr(typeof(spots) == TYPE_ARRAY, "Sammel-Tutorial hat eine spots-Liste")
	pruefer.pruefe_gleich(spots, GameState.SAMMELPLAETZE, "spots entspricht den drei Sammelplätzen aus GameState")
	var sammel_zeilen: Array = _text_liste(sammel_eintrag.get("schritte", []))
	var sammel_gesamt: String = "\n".join(PackedStringArray(sammel_zeilen))
	var runs: Dictionary = Datenlader.laden("runs")
	var sammel_daten: Dictionary = runs.get("sammelplaetze", {})
	for spot_id: String in GameState.SAMMELPLAETZE:
		var info: Dictionary = sammel_daten.get(spot_id, {})
		var spot_name: String = str(info.get("name", ""))
		var ressource_id: String = str(info.get("ressource", ""))
		var rate: float = float(info.get("ertrag_pro_tier_minute", 0.0))
		var rate_text: String = ("%.1f" % rate).replace(".", ",")
		var ressource_name: String = str(Datenlader.eintrag("items", "items", ressource_id).get("name", ressource_id.capitalize()))
		pruefer.pruefe_wahr(spot_name != "" and rate > 0.0, "runs.json kennt Spot '%s' mit Rate" % spot_id)
		var treffer: bool = false
		for zeile: String in sammel_zeilen:
			if zeile.contains(spot_name) and zeile.contains(ressource_name) and zeile.contains(rate_text):
				treffer = true
				break
		pruefer.pruefe_wahr(treffer, "Sammel-Schritte nennen '%s' mit %s und Rate %s" % [spot_name, ressource_name, rate_text])
	pruefer.pruefe_wahr(sammel_gesamt.contains("2 Tiere"), "Sammel-Übersicht nennt die 2-Tiere-Grenze")


# --- 6. Einstellungen-Panel mit Tutorials (ohne Szene) ----------------------

func test_einstellungen_panel_tutorials() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	pruefer.pruefe_wahr(tree != null and tree.root != null, "SceneTree ist im Testrunner verfügbar")
	if tree == null or tree.root == null:
		return
	var root: Window = tree.root
	var panel: Variant = EinstellungenPanelSkript.new()
	pruefer.pruefe_wahr(panel is CanvasLayer, "EinstellungenPanel ist ein CanvasLayer")
	if not (panel is CanvasLayer):
		return
	root.add_child(panel as Node)
	pruefer.pruefe_falsch(bool(panel.call("ist_offen")), "Panel ist vor dem Öffnen geschlossen")
	panel.call("oeffnen")
	pruefer.pruefe_wahr(bool(panel.call("ist_offen")), "oeffnen() öffnet das Panel")
	pruefer.pruefe_gleich(str(panel.call("titel_text")), "Einstellungen", "Panel-Titel ist 'Einstellungen'")
	pruefer.pruefe_gleich(panel.call("tabs"), ["gebiet", "mechanik"], "zwei Reiter: Gebiete und Mechaniken")
	pruefer.pruefe_gleich(str(panel.call("tab_text", "gebiet")), "Gebiete", "Reitertext 'Gebiete'")
	pruefer.pruefe_gleich(str(panel.call("tab_text", "mechanik")), "Mechaniken", "Reitertext 'Mechaniken'")
	pruefer.pruefe_gleich(int(panel.call("anzahl")), 15, "Panel kennt 15 Tutorials")
	var gebiet_slots: Array = panel.call("slots", "gebiet")
	pruefer.pruefe_gleich(gebiet_slots.size(), 9, "9 Gebiets-Slots im Panel")
	for gebiet_id: String in GameState.GEBIETE_BASIS:
		pruefer.pruefe_wahr(gebiet_slots.has("gebiet_" + gebiet_id), "Gebiets-Slot 'gebiet_%s' vorhanden" % gebiet_id)
	var mechanik_slots: Array = panel.call("slots", "mechanik")
	pruefer.pruefe_gleich(mechanik_slots.size(), 6, "6 Mechanik-Slots im Panel")
	pruefer.pruefe_wahr(mechanik_slots.has("mechanik_sammeln"), "Mechanik-Slot 'mechanik_sammeln' vorhanden")
	pruefer.pruefe_falsch(bool(panel.call("tab_wechseln", "gibt_es_nicht")), "unbekannter Reiter liefert false")
	pruefer.pruefe_falsch(bool(panel.call("slot_waehlen", "slot_gibt_es_nicht")), "unbekannter Slot liefert false")
	# Sammel-Übersicht: Reiterwechsel, Inhalt mit drei Spots und Raten.
	pruefer.pruefe_wahr(bool(panel.call("slot_waehlen", "mechanik_sammeln")), "Slot 'mechanik_sammeln' ist wählbar")
	pruefer.pruefe_gleich(str(panel.call("aktueller_tab")), "mechanik", "Sammel-Slot wechselt auf den Reiter Mechaniken")
	pruefer.pruefe_gleich(str(panel.call("aktueller_slot")), "mechanik_sammeln", "aktueller Slot ist mechanik_sammeln")
	pruefer.pruefe_gleich(str(panel.call("inhalt_titel")), "Ressourcen sammeln", "Inhaltstitel 'Ressourcen sammeln'")
	var zeilen: Array = panel.call("inhalt_zeilen")
	var zusammen: String = "\n".join(PackedStringArray(_text_liste(zeilen)))
	for name_teil: String in ["Holzfällerlager", "Erzmine", "Steinbruch"]:
		pruefer.pruefe_wahr(zusammen.contains(name_teil), "Sammel-Inhalt nennt '%s'" % name_teil)
	for rate_teil: String in ["2,0", "1,5"]:
		pruefer.pruefe_wahr(zusammen.contains(rate_teil), "Sammel-Inhalt nennt Rate '%s'" % rate_teil)
	pruefer.pruefe_wahr(zusammen.contains("Holz") and zusammen.contains("Erz") and zusammen.contains("Stein"), "Sammel-Inhalt nennt Holz, Erz und Stein")
	# Gebiets-Slot und Reiterwechsel.
	pruefer.pruefe_wahr(bool(panel.call("tab_wechseln", "gebiet")), "zurück zum Reiter Gebiete")
	pruefer.pruefe_gleich(str(panel.call("aktueller_tab")), "gebiet", "aktueller Reiter ist wieder Gebiete")
	pruefer.pruefe_wahr(bool(panel.call("slot_waehlen", "gebiet_hof")), "Slot 'gebiet_hof' ist wählbar")
	pruefer.pruefe_gleich(str(panel.call("inhalt_titel")), "Hof", "Gebiets-Slot Hof zeigt Titel 'Hof'")
	pruefer.pruefe_wahr(str(panel.call("inhalt_text")).length() > 5, "Gebiets-Slot Hof hat Text")
	pruefer.pruefe_falsch((panel.call("inhalt_zeilen") as Array).is_empty(), "Gebiets-Slot Hof hat Schrittzeilen")
	# Schließen und aufräumen.
	panel.call("schliessen")
	pruefer.pruefe_falsch(bool(panel.call("ist_offen")), "schliessen() schließt das Panel")
	(panel as Node).free()


# --- Helfer -----------------------------------------------------------------

func _accessoire_fuer_slot(slot: String) -> String:
	for eintrag_v: Variant in Datenlader.liste("accessoires", "accessoires"):
		if typeof(eintrag_v) == TYPE_DICTIONARY and str((eintrag_v as Dictionary).get("slot", "")) == slot:
			return str((eintrag_v as Dictionary).get("id", ""))
	return ""


func _text_liste(wert: Variant) -> Array[String]:
	var ergebnis: Array[String] = []
	if typeof(wert) == TYPE_ARRAY:
		for eintrag: Variant in wert:
			ergebnis.append(str(eintrag))
	return ergebnis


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
