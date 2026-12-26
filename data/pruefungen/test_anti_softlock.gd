extends RefCounted
## Automatischer Anti-Softlock-Test (Agent 5).
## Prüft die Datendateien unter res://data/ gegen data/schema/schema.md:
## 1. Erreichbarkeit ab der Startkatze (Fixpunkt über Quellen, Arbeit, Produkte, Rezepte, Ausgänge)
## 2. Genau eine Pflichtquelle je Tierart, gültige Ei-Quellen, gültige Referenzen
## 3. Vor- und Nachteile der Accessoires, Passive genau auf Stufe 3/6/10
## 4. Welt-Topologie (Runde 4): 9 Gebiete inkl. Unbenanntes Land und Nordpfad, beidseitige Ausgänge, Anker,
##    Tor-Sperre (Stadt-Nordtor zum Kolosseum bis Waldsee-Besuch), kein Brunnen im Waldsee, PNG-Platzhalter
## 5. Runs und Sammelplätze (data/runs.json): 4 Minuten (240 s), max. 5 Tiere, 3 Run-Gebiete, 3 Sammel-Spots
## 6. Gegenprobe: absichtlich kaputte Daten werden erkannt
## 7. Tutorials (Runde 5, data/tutorials.json): 9 Gebiete, Mechaniken inkl. gebündelter Sammel-Übersicht,
##    vier Accessoire-Slots (kopf, hals, ruecken, pfote)
## Läuft über tests/run_tests.gd; der Runner setzt "pruefer".

var pruefer

const ROLLEN: Array[String] = ["sammler", "arbeiter", "kaempfer", "brut", "mix"]
const SELTENHEITEN: Array[String] = ["starter", "gewoehnlich", "selten", "episch"]
const GEBIET_ORTE: Array[String] = ["hof", "stadt", "kolosseum", "waldsee", "westland", "kreuzung", "nordpfad", "sackgasse", "waldlichtung", "ueberall"]
const KAMPF_STILE: Array[String] = ["flink", "tank", "staerke", "zauber", "unterstuetzung"]
const EFFEKT_TYPEN: Array[String] = ["ertrag_prozent", "tempo_prozent", "angriff_prozent", "leben_prozent", "fund_garantie", "offline_prozent", "zuneigung_pro_aktion", "spezial_abklingzeit", "gold_prozent", "seltener_fund_prozent"]
const SLOTS: Array[String] = ["kopf", "hals", "ruecken", "pfote"]
const ACCESSOIRE_SELTENHEITEN: Array[String] = ["gewoehnlich", "selten", "episch", "legendaer"]
const FUNDORTE: Array[String] = ["dungeon", "eierladen", "ausstatter", "quest"]
const WERT_NAMEN: Array[String] = ["angriff", "leben", "tempo", "verteidigung", "spezial_abklingzeit", "ertrag_prozent", "gold_prozent"]
const GEB_KATEGORIEN: Array[String] = ["haus", "stall", "lager", "stadt", "betrieb", "deko"]
const TOPOLOGIE_IDS: Array[String] = ["hof", "stadt", "kolosseum", "waldsee", "westland", "kreuzung", "nordpfad", "sackgasse", "waldlichtung"]
const TOPOLOGIE_GROESSEN: Dictionary = {
	"hof": [3200, 2000],
	"stadt": [3200, 1800],
	"kolosseum": [1600, 1000],
	"waldsee": [2400, 1400],
	"westland": [1920, 1080],
	"kreuzung": [1920, 1080],
	"nordpfad": [1920, 1080],
	"sackgasse": [1920, 1080],
	"waldlichtung": [1600, 1000],
}
## Fortschritts-Schlüssel für Tor-Sperren (Runde 3); Voraussetzung ist der Besuch des Waldsees.
const FORTSCHRITT_SCHLUESSEL: Array[String] = ["waldsee_besucht"]
const SEITEN: Array[String] = ["links", "rechts", "oben", "unten", "tor"]
const QUELL_TYPEN: Array[String] = ["start", "ei", "fund", "quest"]
const PFICHT_QUELL_TYPEN: Array[String] = ["start", "ei", "fund"]
const ITEM_KATEGORIEN: Array[String] = ["ressource", "tierprodukt", "ei", "material", "waehrung", "verbrauch", "spezial"]
const DIENSTE: Array[String] = ["brutkasten", "eierladen", "ausstatter", "rathaus"]
const BASIS_RESSOURCEN: Array[String] = ["stein", "holz", "erz", "gold", "futter"]


# --- Daten laden ------------------------------------------------------------

func _daten() -> Dictionary:
	return {
		"kurven": Datenlader.laden("kurven"),
		"tiere": Datenlader.laden("tiere"),
		"items": Datenlader.laden("items"),
		"accessoires": Datenlader.laden("accessoires"),
		"gebiete": Datenlader.laden("gebiete"),
		"gebaeude": Datenlader.laden("gebaeude"),
		"quellen": Datenlader.laden("quellen"),
		"rezepte": Datenlader.laden("rezepte"),
		"runs": Datenlader.laden("runs"),
		"tutorials": Datenlader.laden("tutorials"),
	}


func _datei(daten: Dictionary, name: String) -> Dictionary:
	var inhalt: Variant = daten.get(name, {})
	if typeof(inhalt) != TYPE_DICTIONARY:
		return {}
	return inhalt


func _liste(daten: Dictionary, name: String, schluessel: String) -> Array:
	var wert: Variant = _datei(daten, name).get(schluessel, [])
	if typeof(wert) != TYPE_ARRAY:
		return []
	return wert


func _index(liste: Array) -> Dictionary:
	var ergebnis: Dictionary = {}
	for eintrag: Variant in liste:
		if typeof(eintrag) == TYPE_DICTIONARY:
			var id: String = str(eintrag.get("id", ""))
			if id != "" and not ergebnis.has(id):
				ergebnis[id] = eintrag
	return ergebnis


func _finde(liste: Array, gesuchte_id: String) -> Dictionary:
	var index: Dictionary = _index(liste)
	if index.has(gesuchte_id):
		var eintrag: Dictionary = index[gesuchte_id]
		return eintrag
	return {}


## Sucht den Ausgang eines Gebiets, dessen Ziel die angegebene Gebiets-ID ist.
func _finde_ausgang(gebiet: Dictionary, ziel_id: String) -> Dictionary:
	var ausgaenge: Variant = gebiet.get("ausgaenge", [])
	if typeof(ausgaenge) != TYPE_ARRAY:
		return {}
	for a_v: Variant in ausgaenge:
		if typeof(a_v) == TYPE_DICTIONARY and str((a_v as Dictionary).get("ziel", "")) == ziel_id:
			return a_v
	return {}


# --- Erreichbarkeit (Fixpunkt) ----------------------------------------------

func _erreichbarkeit(daten: Dictionary) -> Dictionary:
	var kurven: Dictionary = _datei(daten, "kurven")
	var tiere_index: Dictionary = _index(_liste(daten, "tiere", "tiere"))
	var items_index: Dictionary = _index(_liste(daten, "items", "items"))
	var gebiete_index: Dictionary = _index(_liste(daten, "gebiete", "gebiete"))
	var gebaeude_index: Dictionary = _index(_liste(daten, "gebaeude", "gebaeude"))
	var quellen: Array = _liste(daten, "quellen", "quellen")
	var rezepte: Array = _liste(daten, "rezepte", "rezepte")

	# Quests gelten im Prototyp als erreichbar, sobald das Startgebiet offen ist.
	# Keine Pflichtquelle, kein Rezept und kein Ausgang darf im Datensatz eine Quest verlangen,
	# die nicht in kurven.quests steht (das prüfen die Referenztests).
	var quests: Dictionary = {}
	var quest_liste: Variant = kurven.get("quests", [])
	if typeof(quest_liste) == TYPE_ARRAY:
		for quest: Variant in quest_liste:
			if typeof(quest) == TYPE_DICTIONARY:
				quests[str(quest.get("id", ""))] = true

	var erreicht_tiere: Dictionary = {}
	var erreicht_items: Dictionary = {}
	var erreicht_gebiete: Dictionary = {}
	var erreicht_rezepte: Dictionary = {}

	# Starttier und Zufallsfunde der Startkatze
	var start_tier: String = str(kurven.get("start_tier", ""))
	if tiere_index.has(start_tier):
		erreicht_tiere[start_tier] = true
	var pool: Variant = kurven.get("start_katze_pool", [])
	if typeof(pool) == TYPE_ARRAY:
		for pool_item: Variant in pool:
			erreicht_items[str(pool_item)] = true
	# Startgebiet
	var start_gebiet: String = str(_datei(daten, "gebiete").get("start_gebiet", "hof"))
	if gebiete_index.has(start_gebiet):
		erreicht_gebiete[start_gebiet] = true

	var geaendert: bool = true
	var durchlauf: int = 0
	while geaendert and durchlauf < 50:
		geaendert = false
		durchlauf += 1

		# 1. Gebiete über Ausgänge erreichen
		var gebiete_kopie: Array = erreicht_gebiete.keys()
		for gebiet_id_var: Variant in gebiete_kopie:
			var gebiet_id: String = str(gebiet_id_var)
			if not gebiete_index.has(gebiet_id):
				continue
			var gebiet: Dictionary = gebiete_index[gebiet_id]
			var ausgaenge: Variant = gebiet.get("ausgaenge", [])
			if typeof(ausgaenge) != TYPE_ARRAY:
				continue
			for ausgang_v: Variant in ausgaenge:
				if typeof(ausgang_v) != TYPE_DICTIONARY:
					continue
				var ausgang: Dictionary = ausgang_v
				var ziel: String = str(ausgang.get("ziel", ""))
				if ziel == "" or erreicht_gebiete.has(ziel) or not gebiete_index.has(ziel):
					continue
				if not _sperre_erfuellbar(str(ausgang.get("sperre", "")), erreicht_gebiete):
					continue
				if _quest_offen(str(ausgang.get("quest", "")), quests):
					erreicht_gebiete[ziel] = true
					geaendert = true

		# 2. Quellen: Tierart und Ei-Item erreichen
		for quelle_v: Variant in quellen:
			if typeof(quelle_v) != TYPE_DICTIONARY:
				continue
			var quelle: Dictionary = quelle_v
			var typ: String = str(quelle.get("typ", ""))
			var tier_id: String = str(quelle.get("tier_id", ""))
			var quelle_gebiet: String = str(quelle.get("gebiet", ""))
			var item_id: String = str(quelle.get("item_id", ""))
			if not PFICHT_QUELL_TYPEN.has(typ) or not tiere_index.has(tier_id):
				continue
			if not erreicht_gebiete.has(quelle_gebiet):
				continue
			if erreicht_tiere.has(tier_id):
				continue
			erreicht_tiere[tier_id] = true
			geaendert = true
			if typ == "ei" and item_id != "" and not erreicht_items.has(item_id):
				erreicht_items[item_id] = true

		# 3. Arbeit und Produkte erreichter Tiere
		var tiere_kopie: Array = erreicht_tiere.keys()
		for tier_id_var: Variant in tiere_kopie:
			var tier_id2: String = str(tier_id_var)
			if not tiere_index.has(tier_id2):
				continue
			var tier: Dictionary = tiere_index[tier_id2]
			var arbeit: Variant = tier.get("arbeit")
			if typeof(arbeit) == TYPE_DICTIONARY:
				var arbeit_dict: Dictionary = arbeit
				var ressource: String = str(arbeit_dict.get("ressource", ""))
				if ressource != "" and not erreicht_items.has(ressource):
					erreicht_items[ressource] = true
					geaendert = true
			var produkt: Variant = tier.get("produkt")
			if typeof(produkt) == TYPE_DICTIONARY:
				var produkt_dict: Dictionary = produkt
				var produkt_item: String = str(produkt_dict.get("item", ""))
				if produkt_item != "" and not erreicht_items.has(produkt_item):
					erreicht_items[produkt_item] = true
					geaendert = true

		# 4. Gold: Währung aus Kolosseum (Stadt), Runs (Waldlichtung) und Quests
		if erreicht_gebiete.has("stadt") and erreicht_gebiete.has("waldlichtung") and not erreicht_items.has("gold"):
			erreicht_items["gold"] = true
			geaendert = true

		# 5. Rezepte mit erfüllbaren Zutaten und erreichbarem Gebäude/Dienst
		for rezept_v: Variant in rezepte:
			if typeof(rezept_v) != TYPE_DICTIONARY:
				continue
			var rezept: Dictionary = rezept_v
			var rid: String = str(rezept.get("id", ""))
			if rid == "" or erreicht_rezepte.has(rid):
				continue
			var freischaltung: Variant = rezept.get("freischaltung")
			var quest_id: String = ""
			if typeof(freischaltung) == TYPE_DICTIONARY:
				var freischaltung_dict: Dictionary = freischaltung
				quest_id = str(freischaltung_dict.get("quest", ""))
			if not _quest_offen(quest_id, quests):
				continue
			if not _rezept_gebaeude_erreichbar(rezept, gebaeude_index, erreicht_gebiete):
				continue
			var inputs: Variant = rezept.get("inputs")
			if typeof(inputs) != TYPE_DICTIONARY:
				continue
			var inputs_dict: Dictionary = inputs
			var alle_zutaten_da: bool = true
			for zutat: Variant in inputs_dict.keys():
				if not erreicht_items.has(str(zutat)):
					alle_zutaten_da = false
					break
			if not alle_zutaten_da:
				continue
			erreicht_rezepte[rid] = true
			geaendert = true
			var outputs: Variant = rezept.get("outputs")
			if typeof(outputs) == TYPE_DICTIONARY:
				var outputs_dict: Dictionary = outputs
				for produkt_id: Variant in outputs_dict.keys():
					if not erreicht_items.has(str(produkt_id)):
						erreicht_items[str(produkt_id)] = true

	return {
		"tiere": erreicht_tiere,
		"items": erreicht_items,
		"gebiete": erreicht_gebiete,
		"quests": quests,
		"rezepte": erreicht_rezepte,
	}


func _quest_offen(quest_id: String, quests: Dictionary) -> bool:
	return quest_id == "" or quests.has(quest_id)


## Tor-Sperren (Runde 3): "waldsee_besucht" ist erfüllbar, sobald der Waldsee erreicht ist.
## Andere oder unbekannte Schlüssel gelten als nicht erfüllbar (konservativ).
func _sperre_erfuellbar(sperre: String, erreicht_gebiete: Dictionary) -> bool:
	if sperre == "":
		return true
	if sperre == "waldsee_besucht":
		return erreicht_gebiete.has("waldsee")
	return false


func _rezept_gebaeude_erreichbar(rezept: Dictionary, gebaeude_index: Dictionary, erreicht_gebiete: Dictionary) -> bool:
	var gebaeude_id: String = str(rezept.get("gebaeude", ""))
	if gebaeude_id == "":
		return false
	if gebaeude_id == "brutkasten":
		return true
	if gebaeude_id == "eierladen" or gebaeude_id == "ausstatter" or gebaeude_id == "rathaus":
		return erreicht_gebiete.has("stadt")
	if not gebaeude_index.has(gebaeude_id):
		return false
	var gebaeude: Dictionary = gebaeude_index[gebaeude_id]
	var gebiet: String = str(gebaeude.get("gebiet", ""))
	if gebiet == "alle":
		return true
	return erreicht_gebiete.has(gebiet)


# --- Tests -------------------------------------------------------------------

func test_01_datendateien_vollstaendig() -> void:
	var daten: Dictionary = _daten()
	pruefer.pruefe_wahr(not _datei(daten, "kurven").is_empty(), "kurven.json ist vorhanden und gültig")
	for name: String in ["tiere", "items", "accessoires", "gebiete", "gebaeude", "quellen", "rezepte"]:
		pruefer.pruefe_wahr(not _datei(daten, name).is_empty(), "%s.json ist vorhanden und gültig" % name)
	var tiere: Array = _liste(daten, "tiere", "tiere")
	pruefer.pruefe_wahr(tiere.size() >= 12 and tiere.size() <= 20, "Tierliste hat 12–20 Arten (ist: %d)" % tiere.size())
	pruefer.pruefe_gleich(tiere.size(), 16, "Tierliste hat 16 Arten")
	pruefer.pruefe_wahr(not _datei(daten, "runs").is_empty(), "runs.json ist vorhanden und gültig")
	pruefer.pruefe_wahr(not _datei(daten, "tutorials").is_empty(), "tutorials.json ist vorhanden und gültig")
	pruefer.pruefe_wahr(_liste(daten, "accessoires", "accessoires").size() >= 18, "mindestens 18 Accessoires (19 mit Hals-Slot)")
	pruefer.pruefe_gleich(_liste(daten, "gebiete", "gebiete").size(), 9, "neun Gebiete")
	pruefer.pruefe_wahr(_liste(daten, "rezepte", "rezepte").size() >= 6, "mindestens 6 Rezepte")


func test_02_alle_tierarten_erreichbar() -> void:
	var daten: Dictionary = _daten()
	var ergebnis: Dictionary = _erreichbarkeit(daten)
	var tiere: Array = _liste(daten, "tiere", "tiere")
	pruefer.pruefe_wahr(tiere.size() > 0, "Tierliste ist nicht leer")
	var erreichbar: Dictionary = ergebnis["tiere"]
	for eintrag: Variant in tiere:
		var id: String = str(eintrag.get("id", ""))
		pruefer.pruefe_wahr(erreichbar.has(id), "Tierart '%s' ist ab der Startkatze erreichbar" % id)
	pruefer.pruefe_gleich(erreichbar.size(), tiere.size(), "alle Tierarten zusammen sind erreichbar")


func test_03_alle_gebiete_erreichbar() -> void:
	var daten: Dictionary = _daten()
	var ergebnis: Dictionary = _erreichbarkeit(daten)
	var gebiete: Array = _liste(daten, "gebiete", "gebiete")
	var erreichbar: Dictionary = ergebnis["gebiete"]
	pruefer.pruefe_wahr(erreichbar.has("hof"), "Der Hof ist ab Start erreichbar")
	for g_v: Variant in gebiete:
		var id: String = str(g_v.get("id", ""))
		pruefer.pruefe_wahr(erreichbar.has(id), "Gebiet '%s' ist über Ausgänge erreichbar" % id)


func test_04_rezepte_herstellbar() -> void:
	var daten: Dictionary = _daten()
	var ergebnis: Dictionary = _erreichbarkeit(daten)
	var erreicht_items: Dictionary = ergebnis["items"]
	var erreicht_rezepte: Dictionary = ergebnis["rezepte"]
	var rezepte: Array = _liste(daten, "rezepte", "rezepte")
	pruefer.pruefe_wahr(not rezepte.is_empty(), "Rezepte vorhanden")
	for r_v: Variant in rezepte:
		if typeof(r_v) != TYPE_DICTIONARY:
			continue
		var rezept: Dictionary = r_v
		var rid: String = str(rezept.get("id", ""))
		pruefer.pruefe_wahr(erreicht_rezepte.has(rid), "Rezept '%s' ist ab Start herstellbar" % rid)
		var inputs: Variant = rezept.get("inputs")
		if typeof(inputs) == TYPE_DICTIONARY:
			var inputs_dict: Dictionary = inputs
			for zutat: Variant in inputs_dict.keys():
				pruefer.pruefe_wahr(erreicht_items.has(str(zutat)), "Zutat '%s' für Rezept '%s' ist erreichbar" % [str(zutat), rid])


func test_05_pflichtmaterialien_erreichbar() -> void:
	var daten: Dictionary = _daten()
	var ergebnis: Dictionary = _erreichbarkeit(daten)
	var erreicht_items: Dictionary = ergebnis["items"]
	var benoetigt: Dictionary = {}
	for basis: String in BASIS_RESSOURCEN:
		benoetigt[basis] = true
	var pool: Variant = _datei(daten, "kurven").get("start_katze_pool", [])
	if typeof(pool) == TYPE_ARRAY:
		for p: Variant in pool:
			benoetigt[str(p)] = true
	for r_v: Variant in _liste(daten, "rezepte", "rezepte"):
		if typeof(r_v) != TYPE_DICTIONARY:
			continue
		var inputs: Variant = r_v.get("inputs")
		if typeof(inputs) == TYPE_DICTIONARY:
			var inputs_dict: Dictionary = inputs
			for zutat: Variant in inputs_dict.keys():
				benoetigt[str(zutat)] = true
	for t_v: Variant in _liste(daten, "tiere", "tiere"):
		if typeof(t_v) != TYPE_DICTIONARY:
			continue
		var arbeit: Variant = t_v.get("arbeit")
		if typeof(arbeit) == TYPE_DICTIONARY:
			var arbeit_dict: Dictionary = arbeit
			if str(arbeit_dict.get("ressource", "")) != "":
				benoetigt[str(arbeit_dict.get("ressource", ""))] = true
		var produkt: Variant = t_v.get("produkt")
		if typeof(produkt) == TYPE_DICTIONARY:
			var produkt_dict: Dictionary = produkt
			if str(produkt_dict.get("item", "")) != "":
				benoetigt[str(produkt_dict.get("item", ""))] = true
	pruefer.pruefe_wahr(benoetigt.size() >= 10, "genügend Pflichtmaterialien gesammelt (ist: %d)" % benoetigt.size())
	for item_id: Variant in benoetigt.keys():
		pruefer.pruefe_wahr(erreicht_items.has(str(item_id)), "Pflichtmaterial '%s' ist ab der Startkatze erreichbar" % str(item_id))


func test_06_genau_eine_pflichtquelle_je_tier() -> void:
	var daten: Dictionary = _daten()
	var tiere: Array = _liste(daten, "tiere", "tiere")
	var quellen: Array = _liste(daten, "quellen", "quellen")
	var tiere_index: Dictionary = _index(tiere)
	var anzahl: Dictionary = {}
	for q_v: Variant in quellen:
		if typeof(q_v) != TYPE_DICTIONARY:
			continue
		var quelle: Dictionary = q_v
		var typ: String = str(quelle.get("typ", ""))
		if not PFICHT_QUELL_TYPEN.has(typ):
			continue
		var tid: String = str(quelle.get("tier_id", ""))
		anzahl[tid] = int(anzahl.get(tid, 0)) + 1
		pruefer.pruefe_wahr(tiere_index.has(tid), "Pflichtquelle '%s' verweist auf bekannte Tierart '%s'" % [str(quelle.get("id", "")), tid])
	for t_v: Variant in tiere:
		if typeof(t_v) != TYPE_DICTIONARY:
			continue
		var tier: Dictionary = t_v
		var id: String = str(tier.get("id", ""))
		pruefer.pruefe_gleich(int(anzahl.get(id, 0)), 1, "Tierart '%s' hat genau eine Pflichtquelle (start/ei/fund)" % id)
		var quellen_id: String = str(tier.get("quelle", ""))
		var quelle_eintrag: Dictionary = _finde(quellen, quellen_id)
		pruefer.pruefe_wahr(not quelle_eintrag.is_empty(), "Quelle '%s' von '%s' existiert in quellen.json" % [quellen_id, id])
		if not quelle_eintrag.is_empty():
			pruefer.pruefe_gleich(str(quelle_eintrag.get("tier_id", "")), id, "Quelle '%s' gehört zu Tierart '%s'" % [quellen_id, id])
			pruefer.pruefe_wahr(PFICHT_QUELL_TYPEN.has(str(quelle_eintrag.get("typ", ""))), "Quelle '%s' von '%s' ist eine Pflichtquelle" % [quellen_id, id])


func test_07_quellen_regeln() -> void:
	var daten: Dictionary = _daten()
	var quellen: Array = _liste(daten, "quellen", "quellen")
	var items_index: Dictionary = _index(_liste(daten, "items", "items"))
	var tiere_index: Dictionary = _index(_liste(daten, "tiere", "tiere"))
	var gebiete_index: Dictionary = _index(_liste(daten, "gebiete", "gebiete"))
	var ids: Dictionary = {}
	pruefer.pruefe_wahr(quellen.size() >= 16, "mindestens 16 Quellen-Einträge (ist: %d)" % quellen.size())
	for q_v: Variant in quellen:
		if typeof(q_v) != TYPE_DICTIONARY:
			pruefer.pruefe_wahr(false, "Quellen-Eintrag ist ein Objekt")
			continue
		var quelle: Dictionary = q_v
		var qid: String = str(quelle.get("id", ""))
		pruefer.pruefe_wahr(qid != "" and not ids.has(qid), "Quellen-ID '%s' ist eindeutig und nicht leer" % qid)
		ids[qid] = true
		var typ: String = str(quelle.get("typ", ""))
		pruefer.pruefe_wahr(QUELL_TYPEN.has(typ), "Quelle '%s' hat gültigen Typ (ist: '%s')" % [qid, typ])
		pruefer.pruefe_wahr(tiere_index.has(str(quelle.get("tier_id", ""))), "Quelle '%s' verweist auf bekannte Tierart" % qid)
		pruefer.pruefe_wahr(gebiete_index.has(str(quelle.get("gebiet", ""))), "Quelle '%s' verweist auf bekanntes Gebiet (ist: '%s')" % [qid, str(quelle.get("gebiet", ""))])
		var min_menge: int = int(quelle.get("menge_min", 0))
		var max_menge: int = int(quelle.get("menge_max", 0))
		pruefer.pruefe_wahr(min_menge >= 1 and max_menge >= min_menge, "Quelle '%s' hat sinnvolle Mengen (min %d, max %d)" % [qid, min_menge, max_menge])
		var garantie: int = int(quelle.get("garantie_n", 0))
		if typ == "ei" or typ == "fund":
			pruefer.pruefe_wahr(garantie >= 1, "Zufallsquelle '%s' hat garantie_n >= 1 (ist: %d)" % [qid, garantie])
		if typ == "ei":
			var item_id: String = str(quelle.get("item_id", ""))
			pruefer.pruefe_wahr(item_id != "", "Ei-Quelle '%s' hat eine item_id" % qid)
			pruefer.pruefe_wahr(items_index.has(item_id), "Ei-Quelle '%s' verweist auf vorhandenes Ei-Item '%s'" % [qid, item_id])
			if items_index.has(item_id):
				var ei_item: Dictionary = items_index[item_id]
				pruefer.pruefe_gleich(str(ei_item.get("kategorie", "")), "ei", "Item '%s' von Ei-Quelle '%s' hat Kategorie ei" % [item_id, qid])
			pruefer.pruefe_wahr(int(quelle.get("brutzeit_sekunden", 0)) > 0, "Ei-Quelle '%s' hat eine Brutzeit > 0" % qid)


func test_08_ei_items_haben_quelle() -> void:
	var daten: Dictionary = _daten()
	var items: Array = _liste(daten, "items", "items")
	var quellen: Array = _liste(daten, "quellen", "quellen")
	var ei_items: Array[String] = []
	for item_v: Variant in items:
		if typeof(item_v) == TYPE_DICTIONARY and str(item_v.get("kategorie", "")) == "ei":
			ei_items.append(str(item_v.get("id", "")))
	pruefer.pruefe_gleich(ei_items.size(), 9, "neun brütbare Eier in items.json")
	for ei_id: String in ei_items:
		var anzahl: int = 0
		for q_v: Variant in quellen:
			if typeof(q_v) == TYPE_DICTIONARY and str(q_v.get("item_id", "")) == ei_id:
				anzahl += 1
		pruefer.pruefe_gleich(anzahl, 1, "Ei-Item '%s' hat genau einen Eintrag in quellen.json" % ei_id)


func test_09_accessoires_vor_nachteil() -> void:
	var daten: Dictionary = _daten()
	var liste: Array = _liste(daten, "accessoires", "accessoires")
	var ids: Dictionary = {}
	var slots_abgedeckt: Dictionary = {}
	pruefer.pruefe_wahr(liste.size() >= 18, "mindestens 18 Accessoires (ist: %d)" % liste.size())
	pruefer.pruefe_gleich(SLOTS.size(), 4, "vier Accessoire-Slots (kopf, hals, ruecken, pfote)")
	for a_v: Variant in liste:
		if typeof(a_v) != TYPE_DICTIONARY:
			pruefer.pruefe_wahr(false, "Accessoire-Eintrag ist ein Objekt")
			continue
		var acc: Dictionary = a_v
		var id: String = str(acc.get("id", ""))
		pruefer.pruefe_wahr(id != "" and not ids.has(id), "Accessoire-ID '%s' ist eindeutig und nicht leer" % id)
		ids[id] = true
		var slot: String = str(acc.get("slot", ""))
		pruefer.pruefe_wahr(SLOTS.has(slot), "Accessoire '%s' hat gültigen Slot (ist: '%s')" % [id, slot])
		slots_abgedeckt[slot] = true
		var ausweich: String = str(acc.get("slot_ausweich", ""))
		pruefer.pruefe_wahr(ausweich == "" or (SLOTS.has(ausweich) and ausweich != slot), "Ausweich-Slot von '%s' ist leer oder ein anderer gültiger Slot" % id)
		pruefer.pruefe_wahr(ACCESSOIRE_SELTENHEITEN.has(str(acc.get("seltenheit", ""))), "Seltenheit von '%s' ist gültig" % id)
		pruefer.pruefe_wahr(FUNDORTE.has(str(acc.get("fundort", ""))), "Fundort von '%s' ist gültig" % id)
		var vorteil: String = str(acc.get("vorteil", "")).strip_edges()
		var nachteil: String = str(acc.get("nachteil", "")).strip_edges()
		pruefer.pruefe_wahr(vorteil.length() >= 5, "Accessoire '%s' hat einen Vorteil-Text" % id)
		pruefer.pruefe_wahr(nachteil.length() >= 5, "Accessoire '%s' hat einen Nachteil-Text" % id)
		var werte: Variant = acc.get("werte")
		if typeof(werte) != TYPE_DICTIONARY:
			pruefer.pruefe_wahr(false, "Accessoire '%s' hat ein werte-Objekt" % id)
			continue
		var werte_dict: Dictionary = werte
		var positiv: int = 0
		var negativ: int = 0
		for schluessel: Variant in werte_dict.keys():
			var name: String = str(schluessel)
			pruefer.pruefe_wahr(WERT_NAMEN.has(name), "Accessoire '%s' nutzt nur erlaubte Werte-Namen (gefunden: '%s')" % [id, name])
			var wert: float = float(werte_dict.get(schluessel, 0.0))
			if wert > 0.0:
				positiv += 1
			elif wert < 0.0:
				negativ += 1
		pruefer.pruefe_wahr(positiv >= 1, "Accessoire '%s' hat mindestens einen positiven Wert" % id)
		pruefer.pruefe_wahr(negativ >= 1, "Accessoire '%s' hat mindestens einen negativen Wert (Nachteil)" % id)
		var preis: Variant = acc.get("preis")
		if typeof(preis) == TYPE_DICTIONARY:
			var preis_dict: Dictionary = preis
			pruefer.pruefe_wahr(float(preis_dict.get("gold", 0.0)) >= 0.0, "Preis von '%s' ist nicht negativ" % id)
		else:
			pruefer.pruefe_wahr(false, "Accessoire '%s' hat ein Preis-Objekt" % id)
		var grafik: String = str(acc.get("grafik", ""))
		if grafik != "":
			pruefer.pruefe_wahr(FileAccess.file_exists(grafik), "Grafik von '%s' existiert: %s" % [id, grafik])
	for slot_name: String in SLOTS:
		pruefer.pruefe_wahr(slots_abgedeckt.has(slot_name), "Slot '%s' ist mit mindestens einem Accessoire abgedeckt" % slot_name)


func test_10_tiere_felder() -> void:
	var daten: Dictionary = _daten()
	var tiere: Array = _liste(daten, "tiere", "tiere")
	var items_index: Dictionary = _index(_liste(daten, "items", "items"))
	var gebiete_index: Dictionary = _index(_liste(daten, "gebiete", "gebiete"))
	var gebaeude_index: Dictionary = _index(_liste(daten, "gebaeude", "gebaeude"))
	var ids: Dictionary = {}
	var special_ids: Dictionary = {}
	var passiv_ids: Dictionary = {}
	for t_v: Variant in tiere:
		if typeof(t_v) != TYPE_DICTIONARY:
			pruefer.pruefe_wahr(false, "Tier-Eintrag ist ein Objekt")
			continue
		var tier: Dictionary = t_v
		var id: String = str(tier.get("id", ""))
		pruefer.pruefe_wahr(id != "" and not ids.has(id), "Tier-ID '%s' ist eindeutig und nicht leer" % id)
		ids[id] = true
		pruefer.pruefe_wahr(str(tier.get("name", "")) != "", "Tier '%s' hat einen Namen" % id)
		pruefer.pruefe_wahr(ROLLEN.has(str(tier.get("rolle", ""))), "Tier '%s' hat gültige Rolle (ist: '%s')" % [id, str(tier.get("rolle", ""))])
		pruefer.pruefe_wahr(SELTENHEITEN.has(str(tier.get("seltenheit", ""))), "Tier '%s' hat gültige Seltenheit" % id)
		pruefer.pruefe_wahr(GEBIET_ORTE.has(str(tier.get("gebiet", ""))), "Tier '%s' hat gültiges Gebiet" % id)
		pruefer.pruefe_wahr(str(tier.get("beschreibung", "")).length() >= 10, "Tier '%s' hat eine Beschreibung" % id)
		pruefer.pruefe_wahr(str(tier.get("quelle", "")) != "", "Tier '%s' hat eine Quelle" % id)
		# Arbeit (Objekt oder null)
		var arbeit: Variant = tier.get("arbeit")
		if arbeit != null:
			if typeof(arbeit) != TYPE_DICTIONARY:
				pruefer.pruefe_wahr(false, "arbeit von '%s' ist Objekt oder null" % id)
			else:
				var arbeit_dict: Dictionary = arbeit
				var ressource: String = str(arbeit_dict.get("ressource", ""))
				pruefer.pruefe_wahr(items_index.has(ressource), "Tier '%s' arbeitet für bekannte Ressource '%s'" % [id, ressource])
				if items_index.has(ressource):
					var res_item: Dictionary = items_index[ressource]
					var res_kat: String = str(res_item.get("kategorie", ""))
					pruefer.pruefe_wahr(res_kat == "ressource" or res_kat == "tierprodukt", "Arbeits-Ressource '%s' von '%s' hat Kategorie ressource oder tierprodukt" % [ressource, id])
				pruefer.pruefe_wahr(float(arbeit_dict.get("menge_pro_minute", 0.0)) > 0.0, "Tier '%s' hat positives Arbeitstempo" % id)
				var ort: String = str(arbeit_dict.get("arbeitsort", ""))
				pruefer.pruefe_wahr(gebiete_index.has(ort) or gebaeude_index.has(ort), "Arbeitsort '%s' von '%s' ist ein Gebiet oder Gebäude" % [ort, id])
		# Produkt (Objekt oder null)
		var produkt: Variant = tier.get("produkt")
		if produkt != null:
			if typeof(produkt) != TYPE_DICTIONARY:
				pruefer.pruefe_wahr(false, "produkt von '%s' ist Objekt oder null" % id)
			else:
				var produkt_dict: Dictionary = produkt
				var prod_item: String = str(produkt_dict.get("item", ""))
				pruefer.pruefe_wahr(items_index.has(prod_item), "Tier '%s' hat bekanntes Produkt-Item '%s'" % [id, prod_item])
				if items_index.has(prod_item):
					var prod_daten: Dictionary = items_index[prod_item]
					pruefer.pruefe_gleich(str(prod_daten.get("kategorie", "")), "tierprodukt", "Produkt '%s' von '%s' hat Kategorie tierprodukt" % [prod_item, id])
				pruefer.pruefe_wahr(float(produkt_dict.get("menge_pro_stunde", 0.0)) > 0.0, "Tier '%s' hat positive Produktmenge" % id)
				pruefer.pruefe_wahr(int(produkt_dict.get("braucht_zuneigung", 0)) >= 0, "Tier '%s' hat gültige Zuneigungsschwelle" % id)
		# Kampf
		var kampf: Variant = tier.get("kampf")
		if typeof(kampf) != TYPE_DICTIONARY:
			pruefer.pruefe_wahr(false, "Tier '%s' hat ein kampf-Objekt" % id)
		else:
			var kampf_dict: Dictionary = kampf
			pruefer.pruefe_wahr(KAMPF_STILE.has(str(kampf_dict.get("stil", ""))), "Tier '%s' hat gültigen Kampfstil" % id)
			pruefer.pruefe_wahr(float(kampf_dict.get("basis_angriff", 0.0)) > 0.0, "Tier '%s' hat Basis-Angriff > 0" % id)
			pruefer.pruefe_wahr(float(kampf_dict.get("basis_leben", 0.0)) > 0.0, "Tier '%s' hat Basis-Leben > 0" % id)
			pruefer.pruefe_wahr(float(kampf_dict.get("geschwindigkeit", 0.0)) > 0.0, "Tier '%s' hat Geschwindigkeit > 0" % id)
			var special: Variant = kampf_dict.get("special")
			if typeof(special) != TYPE_DICTIONARY:
				pruefer.pruefe_wahr(false, "Tier '%s' hat ein special-Objekt" % id)
			else:
				var special_dict: Dictionary = special
				var sid: String = str(special_dict.get("id", ""))
				pruefer.pruefe_wahr(sid != "" and not special_ids.has(sid), "Special-ID '%s' von '%s' ist eindeutig" % [sid, id])
				special_ids[sid] = true
				pruefer.pruefe_wahr(float(special_dict.get("schaden_faktor", 0.0)) > 1.0, "Special '%s' von '%s' hat Schadensfaktor > 1" % [sid, id])
				pruefer.pruefe_wahr(int(special_dict.get("abklingzeit_runden", 0)) >= 1, "Special '%s' von '%s' hat Abklingzeit >= 1" % [sid, id])
		# Passive
		var passive: Variant = tier.get("passive")
		if typeof(passive) != TYPE_ARRAY:
			pruefer.pruefe_wahr(false, "Tier '%s' hat eine passive-Liste" % id)
		else:
			var passiv_liste: Array = passive
			pruefer.pruefe_gleich(passiv_liste.size(), 3, "Tier '%s' hat genau 3 Passive" % id)
			var stufen: Array = []
			for p_v: Variant in passiv_liste:
				if typeof(p_v) != TYPE_DICTIONARY:
					pruefer.pruefe_wahr(false, "Passiv von '%s' ist ein Objekt" % id)
					continue
				var passiv: Dictionary = p_v
				var pid: String = str(passiv.get("id", ""))
				pruefer.pruefe_wahr(pid != "" and not passiv_ids.has(pid), "Passiv-ID '%s' (Tier '%s') ist eindeutig" % [pid, id])
				passiv_ids[pid] = true
				stufen.append(int(passiv.get("stufe", 0)))
				var effekt: Variant = passiv.get("effekt")
				if typeof(effekt) != TYPE_DICTIONARY:
					pruefer.pruefe_wahr(false, "Passiv '%s' hat ein effekt-Objekt" % pid)
				else:
					var effekt_dict: Dictionary = effekt
					pruefer.pruefe_wahr(EFFEKT_TYPEN.has(str(effekt_dict.get("typ", ""))), "Passiv '%s' hat gültigen Effekt-Typ (ist: '%s')" % [pid, str(effekt_dict.get("typ", ""))])
					pruefer.pruefe_wahr(float(effekt_dict.get("wert", 0.0)) > 0.0, "Passiv '%s' hat einen positiven Wert" % pid)
			stufen.sort()
			pruefer.pruefe_gleich(stufen, [3, 6, 10], "Tier '%s' hat Passive genau auf Stufe 3, 6 und 10" % id)
		# Sockets, Größe, Rig
		var sockets: Variant = tier.get("sockets")
		if typeof(sockets) != TYPE_ARRAY:
			pruefer.pruefe_wahr(false, "Tier '%s' hat mindestens einen Socket" % id)
		else:
			var socket_liste: Array = sockets
			pruefer.pruefe_wahr(not socket_liste.is_empty(), "Tier '%s' hat mindestens einen Socket" % id)
			for sockel: Variant in socket_liste:
				pruefer.pruefe_wahr(SLOTS.has(str(sockel)), "Socket '%s' von '%s' ist gültig" % [str(sockel), id])
		for feld: String in ["groesse_px", "fussabdruck_px"]:
			var masse: Variant = tier.get(feld)
			var masse_ok: bool = false
			if typeof(masse) == TYPE_ARRAY:
				var masse_liste: Array = masse
				masse_ok = masse_liste.size() == 2 and float(masse_liste[0]) > 0.0 and float(masse_liste[1]) > 0.0
			pruefer.pruefe_wahr(masse_ok, "Tier '%s' hat gültige %s" % [id, feld])
		# Vektor-Rigs sind entfernt: Tiere laufen als Sprite2D mit PNG-Platzhalter (res://assets/art/tiere/<id>.png).
		var rig: String = str(tier.get("rig", ""))
		pruefer.pruefe_gleich(rig, "", "Tier '%s' hat kein Vektor-Rig mehr (Sprite2D-Platzhalter)" % id)
	# Die drei Starttiere (Katze, Ziege, Ente) haben eine eigene PNG-Größe laut Topologie.
	var start_groessen: Dictionary = {"katze": [140, 120], "ziege": [150, 130], "ente": [110, 100]}
	for start_tier: String in start_groessen.keys():
		var start_eintrag: Dictionary = _finde(tiere, start_tier)
		pruefer.pruefe_gleich(start_eintrag.get("groesse_px", []), start_groessen[start_tier], "Tier '%s' hat die PNG-Größe laut Topologie" % start_tier)


func test_11_gebiete_und_gebaeude() -> void:
	var daten: Dictionary = _daten()
	var gebiete_datei: Dictionary = _datei(daten, "gebiete")
	var gebiete: Array = _liste(daten, "gebiete", "gebiete")
	var gebiete_index: Dictionary = _index(gebiete)
	var kurven: Dictionary = _datei(daten, "kurven")
	var quest_ids: Dictionary = {}
	var quests_v: Variant = kurven.get("quests")
	if typeof(quests_v) == TYPE_ARRAY:
		var quest_liste: Array = quests_v
		for q_v: Variant in quest_liste:
			if typeof(q_v) == TYPE_DICTIONARY:
				quest_ids[str(q_v.get("id", ""))] = true
	var start_gebiet: String = str(gebiete_datei.get("start_gebiet", ""))
	pruefer.pruefe_wahr(gebiete_index.has(start_gebiet), "start_gebiet '%s' existiert in gebiete.json" % start_gebiet)
	var ids: Dictionary = {}
	for g_v: Variant in gebiete:
		if typeof(g_v) != TYPE_DICTIONARY:
			pruefer.pruefe_wahr(false, "Gebiet-Eintrag ist ein Objekt")
			continue
		var gebiet: Dictionary = g_v
		var id: String = str(gebiet.get("id", ""))
		pruefer.pruefe_wahr(id != "" and not ids.has(id), "Gebiets-ID '%s' ist eindeutig" % id)
		ids[id] = true
		pruefer.pruefe_wahr(str(gebiet.get("name", "")) != "", "Gebiet '%s' hat einen Namen" % id)
		pruefer.pruefe_wahr(str(gebiet.get("szene", "")).begins_with("res://"), "Gebiet '%s' hat einen Szenenpfad" % id)
		var freischaltung: Variant = gebiet.get("freischaltung")
		var quest: String = ""
		if typeof(freischaltung) == TYPE_DICTIONARY:
			var freischaltung_dict: Dictionary = freischaltung
			quest = str(freischaltung_dict.get("quest", ""))
		pruefer.pruefe_wahr(quest == "" or quest_ids.has(quest), "Freischaltungs-Quest '%s' von '%s' existiert" % [quest, id])
		var ausgaenge: Variant = gebiet.get("ausgaenge")
		if typeof(ausgaenge) != TYPE_ARRAY:
			pruefer.pruefe_wahr(false, "Gebiet '%s' hat eine Ausgangsliste" % id)
			continue
		var ausgang_liste: Array = ausgaenge
		pruefer.pruefe_wahr(not ausgang_liste.is_empty(), "Gebiet '%s' hat mindestens einen Ausgang" % id)
		for a_v: Variant in ausgang_liste:
			if typeof(a_v) != TYPE_DICTIONARY:
				pruefer.pruefe_wahr(false, "Ausgang von '%s' ist ein Objekt" % id)
				continue
			var ausgang: Dictionary = a_v
			pruefer.pruefe_wahr(SEITEN.has(str(ausgang.get("seite", ""))), "Ausgang von '%s' hat gültige Seite" % id)
			var ziel: String = str(ausgang.get("ziel", ""))
			if ziel == "":
				pruefer.pruefe_wahr(str(ausgang.get("hinweis", "")) != "", "Ausgang von '%s' ohne Ziel hat einen Hinweis" % id)
			else:
				pruefer.pruefe_wahr(gebiete_index.has(ziel), "Ausgang von '%s' zeigt auf bekanntes Gebiet (ist: '%s')" % [id, ziel])
				pruefer.pruefe_nicht_gleich(ziel, id, "Ausgang von '%s' zeigt nicht auf sich selbst" % id)
				pruefer.pruefe_wahr(not _finde_ausgang(gebiete_index.get(ziel, {}), id).is_empty(), "Ausgang von '%s' nach '%s' hat einen Rückweg" % [id, ziel])
			pruefer.pruefe_wahr(str(ausgang.get("label", "")) != "", "Ausgang von '%s' hat eine Beschriftung" % id)
			var art: String = str(ausgang.get("art", "tor"))
			pruefer.pruefe_wahr(art == "tor" or art == "f150", "Ausgang von '%s' hat gültige Art '%s'" % [id, art])
			var anker_ok: bool = false
			var anker: Variant = ausgang.get("anker")
			var groesse_v: Variant = gebiet.get("groesse_px")
			if typeof(anker) == TYPE_ARRAY and (anker as Array).size() == 2 and typeof(groesse_v) == TYPE_ARRAY and (groesse_v as Array).size() == 2:
				var ax: float = float((anker as Array)[0])
				var ay: float = float((anker as Array)[1])
				anker_ok = ax >= 0.0 and ay >= 0.0 and ax <= float((groesse_v as Array)[0]) and ay <= float((groesse_v as Array)[1])
			pruefer.pruefe_wahr(anker_ok, "Ausgang von '%s' hat einen Anker innerhalb der Gebietsgröße" % id)
			var ausgang_quest: String = str(ausgang.get("quest", ""))
			pruefer.pruefe_wahr(ausgang_quest == "" or quest_ids.has(ausgang_quest), "Ausgangs-Quest '%s' von '%s' existiert" % [ausgang_quest, id])
			var sperre: String = str(ausgang.get("sperre", ""))
			pruefer.pruefe_wahr(sperre == "" or FORTSCHRITT_SCHLUESSEL.has(sperre), "Ausgang von '%s' hat gültige Sperre '%s'" % [id, sperre])
			var hinweis_gesperrt: String = str(ausgang.get("hinweis_gesperrt", ""))
			pruefer.pruefe_wahr(sperre == "" or hinweis_gesperrt != "", "Gesperrter Ausgang von '%s' hat einen Hinweis" % id)
			pruefer.pruefe_falsch(hinweis_gesperrt.length() > 120, "Hinweis bei gesperrtem Tor von '%s' ist kurz (kein Textwand)" % id)
	# Hof braucht die drei Ausgänge links, rechts, unten (Auftrag).
	var hof: Dictionary = gebiete_index.get("hof", {})
	var hof_seiten: Dictionary = {}
	var hof_ausgaenge: Variant = hof.get("ausgaenge")
	if typeof(hof_ausgaenge) == TYPE_ARRAY:
		var hof_liste: Array = hof_ausgaenge
		for a_v: Variant in hof_liste:
			if typeof(a_v) == TYPE_DICTIONARY:
				hof_seiten[str(a_v.get("seite", ""))] = str(a_v.get("ziel", ""))
	for seite: String in ["links", "rechts", "unten"]:
		pruefer.pruefe_wahr(hof_seiten.has(seite), "Der Hof hat einen Ausgang '%s'" % seite)

	# Gebäude
	var gebaeude: Array = _liste(daten, "gebaeude", "gebaeude")
	var items_index: Dictionary = _index(_liste(daten, "items", "items"))
	var geb_ids: Dictionary = {}
	for gb_v: Variant in gebaeude:
		if typeof(gb_v) != TYPE_DICTIONARY:
			pruefer.pruefe_wahr(false, "Gebäude-Eintrag ist ein Objekt")
			continue
		var geb: Dictionary = gb_v
		var gid: String = str(geb.get("id", ""))
		pruefer.pruefe_wahr(gid != "" and not geb_ids.has(gid), "Gebäude-ID '%s' ist eindeutig" % gid)
		geb_ids[gid] = true
		pruefer.pruefe_wahr(GEB_KATEGORIEN.has(str(geb.get("kategorie", ""))), "Gebäude '%s' hat gültige Kategorie" % gid)
		var geb_gebiet: String = str(geb.get("gebiet", ""))
		pruefer.pruefe_wahr(geb_gebiet == "alle" or gebiete_index.has(geb_gebiet), "Gebäude '%s' hat gültiges Gebiet (ist: '%s')" % [gid, geb_gebiet])
		var geb_platzierbar: bool = bool(geb.get("platzierbar", false))
		var kosten: Variant = geb.get("kosten")
		if typeof(kosten) != TYPE_DICTIONARY:
			pruefer.pruefe_wahr(false, "Gebäude '%s' hat Kosten als Objekt" % gid)
		else:
			var kosten_dict: Dictionary = kosten
			if geb_platzierbar:
				pruefer.pruefe_wahr(not kosten_dict.is_empty(), "Platzierbares Gebäude '%s' hat Kosten" % gid)
			for item_id: Variant in kosten_dict.keys():
				pruefer.pruefe_wahr(items_index.has(str(item_id)), "Kosten-Item '%s' von Gebäude '%s' existiert" % [str(item_id), gid])
				pruefer.pruefe_wahr(float(kosten_dict.get(item_id, 0.0)) > 0.0, "Kosten von Gebäude '%s' für '%s' sind positiv" % [gid, str(item_id)])
		for feld: String in ["groesse_px", "fussabdruck_px"]:
			var masse: Variant = geb.get(feld)
			var masse_ok: bool = false
			if typeof(masse) == TYPE_ARRAY:
				var masse_liste: Array = masse
				masse_ok = masse_liste.size() == 2 and float(masse_liste[0]) > 0.0 and float(masse_liste[1]) > 0.0
			pruefer.pruefe_wahr(masse_ok, "Gebäude '%s' hat gültige %s" % [gid, feld])
		var grafik: String = str(geb.get("grafik", ""))
		pruefer.pruefe_wahr(grafik.begins_with("res://assets/art/") and grafik.ends_with(".png"), "Gebäude '%s' nutzt eine PNG-Platzhaltergrafik (ist: '%s')" % [gid, grafik])
		if grafik != "":
			pruefer.pruefe_wahr(FileAccess.file_exists(grafik), "Grafik von Gebäude '%s' existiert: %s" % [gid, grafik])
	pruefer.pruefe_gleich(geb_ids.size(), gebaeude.size(), "alle Gebäude-IDs sind eindeutig")
	for pflicht_id: String in ["farmhaus", "stall", "lager", "zaun", "baum", "busch", "blumenbeet", "stein", "heuballen", "brunnen", "rathaus", "kolosseum", "eierladen", "ausstatter", "holzfaellerlager", "erzmine", "steinbruch", "speerwache", "runstein", "kolosseum_fern", "wachen_gekreuzt", "angelplatz", "tanne", "bruecke", "lagerfeuer", "schild_guide", "schild_run"]:
		pruefer.pruefe_wahr(geb_ids.has(pflicht_id), "Gebäude-ID '%s' ist vorhanden" % pflicht_id)
	for art: String in ["farmhaus", "stall"]:
		var geb_eintrag: Dictionary = _finde(gebaeude, art)
		pruefer.pruefe_wahr(str(geb_eintrag.get("grafik", "")) != "", "Gebäude '%s' nutzt seine vorhandene Grafik" % art)


func test_12_kurven_items_rezepte() -> void:
	var daten: Dictionary = _daten()
	var kurven: Dictionary = _datei(daten, "kurven")
	var tiere_index: Dictionary = _index(_liste(daten, "tiere", "tiere"))
	var items_index: Dictionary = _index(_liste(daten, "items", "items"))
	var gebaeude_index: Dictionary = _index(_liste(daten, "gebaeude", "gebaeude"))
	pruefer.pruefe_gleich(str(kurven.get("start_tier", "")), "katze", "Starttier ist die Katze")
	pruefer.pruefe_wahr(tiere_index.has(str(kurven.get("start_tier", ""))), "Starttier existiert in tiere.json")
	pruefer.pruefe_wahr(float(kurven.get("offline_cap_stunden", 0.0)) > 0.0, "offline_cap_stunden > 0")
	pruefer.pruefe_wahr(float(kurven.get("offline_cap_stunden", 0.0)) <= 24.0, "offline_cap_stunden höchstens 24 Stunden")
	var pool: Variant = kurven.get("start_katze_pool")
	if typeof(pool) != TYPE_ARRAY:
		pruefer.pruefe_wahr(false, "start_katze_pool ist eine Liste")
	else:
		var pool_liste: Array = pool
		pruefer.pruefe_gleich(pool_liste.size(), 3, "Startkatze hat einen Pool aus genau 3 Items")
		var pool_ids: Dictionary = {}
		for p_v: Variant in pool_liste:
			var pid: String = str(p_v)
			pruefer.pruefe_wahr(items_index.has(pid), "Pool-Item '%s' existiert in items.json" % pid)
			pruefer.pruefe_wahr(not pool_ids.has(pid), "Pool-Item '%s' ist eindeutig" % pid)
			pool_ids[pid] = true
	var menge: Variant = kurven.get("start_katze_menge")
	if typeof(menge) == TYPE_DICTIONARY:
		var menge_dict: Dictionary = menge
		var min_wert: int = int(menge_dict.get("min", 0))
		var max_wert: int = int(menge_dict.get("max", 0))
		pruefer.pruefe_wahr(min_wert >= 1 and max_wert >= min_wert, "start_katze_menge ist sinnvoll (min %d, max %d)" % [min_wert, max_wert])
	else:
		pruefer.pruefe_wahr(false, "start_katze_menge ist ein Objekt")
	var run: Variant = kurven.get("run")
	if typeof(run) == TYPE_DICTIONARY:
		var run_dict: Dictionary = run
		pruefer.pruefe_gleich(int(run_dict.get("zeitlimit_sekunden", 0)), 240, "Run-Zeitlimit beträgt 4 Minuten (Runde 4)")
		pruefer.pruefe_gleich(int(run_dict.get("zeitlimit_erweiterbar_sekunden", 0)), 0, "Run-Zeitlimit ist nicht verlängerbar (4 Minuten Maximum)")
		pruefer.pruefe_gleich(int(run_dict.get("miniboss_alle", 0)), 5, "Miniboss alle 5 Runden")
		pruefer.pruefe_gleich(int(run_dict.get("boss_alle", 0)), 10, "Boss alle 10 Runden")
	else:
		pruefer.pruefe_wahr(false, "run ist ein Objekt")
	var quests: Variant = kurven.get("quests")
	var quest_ids: Dictionary = {}
	if typeof(quests) == TYPE_ARRAY:
		var quest_liste: Array = quests
		pruefer.pruefe_wahr(not quest_liste.is_empty(), "mindestens eine Quest ist definiert")
		for q_v: Variant in quest_liste:
			if typeof(q_v) == TYPE_DICTIONARY:
				var qid: String = str(q_v.get("id", ""))
				pruefer.pruefe_wahr(qid != "" and not quest_ids.has(qid), "Quest-ID '%s' ist eindeutig" % qid)
				quest_ids[qid] = true
		pruefer.pruefe_wahr(quest_ids.has("q_kolosseum"), "Quest q_kolosseum ist definiert")
	else:
		pruefer.pruefe_wahr(false, "quests ist eine Liste")
	# Items
	var item_ids: Dictionary = {}
	for item_v: Variant in _liste(daten, "items", "items"):
		if typeof(item_v) != TYPE_DICTIONARY:
			pruefer.pruefe_wahr(false, "Item-Eintrag ist ein Objekt")
			continue
		var item: Dictionary = item_v
		var iid: String = str(item.get("id", ""))
		pruefer.pruefe_wahr(iid != "" and not item_ids.has(iid), "Item-ID '%s' ist eindeutig" % iid)
		item_ids[iid] = true
		pruefer.pruefe_wahr(ITEM_KATEGORIEN.has(str(item.get("kategorie", ""))), "Item '%s' hat gültige Kategorie" % iid)
		pruefer.pruefe_wahr(int(item.get("max_stack", 0)) >= 1, "Item '%s' hat max_stack >= 1" % iid)
		pruefer.pruefe_wahr(float(item.get("wert", -1.0)) >= 0.0, "Item '%s' hat Wert >= 0" % iid)
	for basis: String in BASIS_RESSOURCEN:
		pruefer.pruefe_wahr(item_ids.has(basis), "Basis-Item '%s' existiert" % basis)
	# Rezepte
	var rezepte: Array = _liste(daten, "rezepte", "rezepte")
	var rezept_ids: Dictionary = {}
	for r_v: Variant in rezepte:
		if typeof(r_v) != TYPE_DICTIONARY:
			pruefer.pruefe_wahr(false, "Rezept-Eintrag ist ein Objekt")
			continue
		var rezept: Dictionary = r_v
		var rid: String = str(rezept.get("id", ""))
		pruefer.pruefe_wahr(rid != "" and not rezept_ids.has(rid), "Rezept-ID '%s' ist eindeutig" % rid)
		rezept_ids[rid] = true
		var geb: String = str(rezept.get("gebaeude", ""))
		pruefer.pruefe_wahr(DIENSTE.has(geb) or gebaeude_index.has(geb), "Rezept '%s' hat gültiges Gebäude oder Dienst (ist: '%s')" % [rid, geb])
		var freischaltung: Variant = rezept.get("freischaltung")
		var quest: String = ""
		if typeof(freischaltung) == TYPE_DICTIONARY:
			var freischaltung_dict: Dictionary = freischaltung
			quest = str(freischaltung_dict.get("quest", ""))
		pruefer.pruefe_wahr(quest == "" or quest_ids.has(quest), "Rezept '%s' verweist auf bekannte Quest" % rid)
		for seite: String in ["inputs", "outputs"]:
			var eintraege: Variant = rezept.get(seite)
			if typeof(eintraege) != TYPE_DICTIONARY:
				pruefer.pruefe_wahr(false, "Rezept '%s' hat %s als Objekt" % [rid, seite])
				continue
			var eintraege_dict: Dictionary = eintraege
			pruefer.pruefe_wahr(not eintraege_dict.is_empty(), "Rezept '%s' hat Einträge in %s" % [rid, seite])
			for item_id: Variant in eintraege_dict.keys():
				pruefer.pruefe_wahr(item_ids.has(str(item_id)), "Rezept '%s' nutzt bekanntes Item '%s' in %s" % [rid, str(item_id), seite])
				pruefer.pruefe_wahr(float(eintraege_dict.get(item_id, 0.0)) > 0.0, "Menge von '%s' in Rezept '%s' (%s) ist positiv" % [str(item_id), rid, seite])


func test_14_topologie_und_png_platzhalter() -> void:
	var daten: Dictionary = _daten()
	var gebiete: Array = _liste(daten, "gebiete", "gebiete")
	var gebiete_index: Dictionary = _index(gebiete)
	for id: String in TOPOLOGIE_IDS:
		pruefer.pruefe_wahr(gebiete_index.has(id), "Gebiet '%s' ist in gebiete.json vorhanden" % id)
	pruefer.pruefe_gleich(gebiete.size(), TOPOLOGIE_IDS.size(), "genau neun Gebiete laut Welt-Topologie")
	for id: String in TOPOLOGIE_IDS:
		var gebiet: Dictionary = gebiete_index.get(id, {})
		pruefer.pruefe_gleich(gebiet.get("groesse_px", []), TOPOLOGIE_GROESSEN[id], "Gebiet '%s' hat die Topologie-Größe" % id)
		pruefer.pruefe_gleich(str(gebiet.get("szene", "")), "res://scenes/world/%s.tscn" % id, "Gebiet '%s' hat seine Szene" % id)
		pruefer.pruefe_wahr(gebiet.has("kamera_start"), "Gebiet '%s' hat einen Kamera-Startfokus" % id)
	# Hof: links (F150) zur Stadt, rechts zur Kreuzung, unten Platzhalterweg
	var hof: Dictionary = gebiete_index.get("hof", {})
	var hof_links: Dictionary = _finde_ausgang(hof, "stadt")
	var hof_rechts: Dictionary = _finde_ausgang(hof, "kreuzung")
	pruefer.pruefe_wahr(not hof_links.is_empty(), "Hof hat einen Ausgang zur Stadt")
	pruefer.pruefe_gleich(str(hof_links.get("art", "")), "f150", "Hof → Stadt wird mit dem Ford F150 befahren")
	pruefer.pruefe_wahr(not hof_rechts.is_empty(), "Hof hat einen Ausgang zur Kreuzung")
	var suedweg_ok: bool = false
	var hof_ausgaenge: Variant = hof.get("ausgaenge", [])
	if typeof(hof_ausgaenge) == TYPE_ARRAY:
		for a_v: Variant in hof_ausgaenge:
			if typeof(a_v) == TYPE_DICTIONARY and str((a_v as Dictionary).get("seite", "")) == "unten":
				suedweg_ok = str((a_v as Dictionary).get("ziel", "")) == "" and str((a_v as Dictionary).get("hinweis", "")) != ""
	pruefer.pruefe_wahr(suedweg_ok, "Hof-Ausgang Süden ist der freie Platzhalterweg mit Hinweis")
	# Runde 4: Kreuzung mit kleinem Fluss und begehbarer Brücke, 4 echte Ausgänge (Hof, Waldlichtung, Ressourcenlager, Nordpfad)
	var kreuzung: Dictionary = gebiete_index.get("kreuzung", {})
	pruefer.pruefe_gleich(kreuzung.get("kamera_start", []), [900, 560], "Kreuzung hat Kamera-Start [900, 560]")
	var kreuzung_ausgaenge: Array = []
	if typeof(kreuzung.get("ausgaenge")) == TYPE_ARRAY:
		kreuzung_ausgaenge = kreuzung["ausgaenge"]
	pruefer.pruefe_gleich(kreuzung_ausgaenge.size(), 4, "Kreuzung hat genau 4 Ausgänge")
	var kreuzung_hof: Dictionary = _finde_ausgang(kreuzung, "hof")
	pruefer.pruefe_gleich(kreuzung_hof.get("anker", []), [90, 600], "Kreuzung → Hof sitzt links bei [90, 600]")
	pruefer.pruefe_gleich(str(kreuzung_hof.get("seite", "")), "links", "Kreuzung → Hof ist ein linker Ausgang")
	var kreuzung_lichtung: Dictionary = _finde_ausgang(kreuzung, "waldlichtung")
	pruefer.pruefe_gleich(kreuzung_lichtung.get("anker", []), [1830, 600], "Kreuzung → Waldlichtung sitzt rechts bei [1830, 600]")
	pruefer.pruefe_gleich(str(kreuzung_lichtung.get("seite", "")), "rechts", "Kreuzung → Waldlichtung ist ein rechter Ausgang")
	var kreuzung_lager: Dictionary = _finde_ausgang(kreuzung, "sackgasse")
	pruefer.pruefe_gleich(kreuzung_lager.get("anker", []), [900, 1010], "Kreuzung → Ressourcenlager sitzt unten bei [900, 1010]")
	pruefer.pruefe_gleich(str(kreuzung_lager.get("seite", "")), "unten", "Kreuzung → Ressourcenlager ist ein unterer Ausgang")
	pruefer.pruefe_gleich(str(kreuzung_lager.get("label", "")), "Ressourcenlager", "Kreuzung → Ressourcenlager ist mit 'Ressourcenlager' beschriftet")
	var kreuzung_nord: Dictionary = _finde_ausgang(kreuzung, "nordpfad")
	pruefer.pruefe_gleich(kreuzung_nord.get("anker", []), [900, 70], "Kreuzung → Nordpfad sitzt oben bei [900, 70]")
	pruefer.pruefe_gleich(str(kreuzung_nord.get("seite", "")), "oben", "Kreuzung → Nordpfad ist ein oberer Ausgang")
	pruefer.pruefe_gleich(str(kreuzung_nord.get("label", "")), "Nordpfad", "Kreuzung → Nordpfad ist mit 'Nordpfad' beschriftet")
	var kreuzung_offen: bool = true
	for a_v: Variant in kreuzung_ausgaenge:
		if typeof(a_v) == TYPE_DICTIONARY:
			var a: Dictionary = a_v
			if str(a.get("ziel", "")) == "" or str(a.get("sperre", "")) != "" or str(a.get("art", "")) != "tor":
				kreuzung_offen = false
	pruefer.pruefe_wahr(kreuzung_offen, "Alle Kreuzung-Ausgänge sind echte, offene Tor-Ausgänge (kein Platzhalter, keine Sperre)")
	# Nordpfad (neu Runde 4): Platzhalter-Nordweg, genau ein Ausgang zurück zur Kreuzung
	var nordpfad: Dictionary = gebiete_index.get("nordpfad", {})
	pruefer.pruefe_gleich(str(nordpfad.get("name", "")), "Nordpfad", "Nordpfad heißt 'Nordpfad'")
	pruefer.pruefe_gleich(nordpfad.get("kamera_start", []), [900, 600], "Nordpfad hat Kamera-Start [900, 600]")
	var nord_ausgaenge: Variant = nordpfad.get("ausgaenge", [])
	pruefer.pruefe_gleich((nord_ausgaenge as Array).size() if typeof(nord_ausgaenge) == TYPE_ARRAY else 0, 1, "Nordpfad hat genau einen Ausgang")
	var nord_zurueck: Dictionary = _finde_ausgang(nordpfad, "kreuzung")
	pruefer.pruefe_gleich(nord_zurueck.get("anker", []), [900, 1010], "Nordpfad → Kreuzung sitzt unten bei [900, 1010]")
	pruefer.pruefe_gleich(str(nord_zurueck.get("seite", "")), "unten", "Nordpfad → Kreuzung ist ein unterer Ausgang")
	pruefer.pruefe_wahr((nordpfad.get("besonderheiten", []) as Array).has("platzhalter"), "Nordpfad ist als Platzhalter markiert")
	# Ressourcenlager (Sackgasse): Endgebiet mit genau einem Ausgang zurück zur Kreuzung
	var sackgasse: Dictionary = gebiete_index.get("sackgasse", {})
	pruefer.pruefe_gleich(str(sackgasse.get("name", "")), "Ressourcenlager", "Sackgasse heißt 'Ressourcenlager'")
	pruefer.pruefe_gleich(sackgasse.get("kamera_start", []), [1000, 540], "Ressourcenlager hat Kamera-Start [1000, 540]")
	var sack_ausgaenge: Variant = sackgasse.get("ausgaenge", [])
	pruefer.pruefe_gleich((sack_ausgaenge as Array).size() if typeof(sack_ausgaenge) == TYPE_ARRAY else 0, 1, "Ressourcenlager (Sackgasse) hat genau einen Ausgang")
	var sack_zurueck: Dictionary = _finde_ausgang(sackgasse, "kreuzung")
	pruefer.pruefe_gleich(sack_zurueck.get("anker", []), [1790, 70], "Ressourcenlager → Kreuzung sitzt oben rechts bei [1790, 70]")
	pruefer.pruefe_gleich(str(sack_zurueck.get("seite", "")), "rechts", "Ressourcenlager → Kreuzung ist ein rechter Ausgang")
	for punkt: String in ["holzfaellerlager", "erzmine", "steinbruch", "sammelplaetze"]:
		pruefer.pruefe_wahr((sackgasse.get("besonderheiten", []) as Array).has(punkt), "Ressourcenlager-Besonderheit '%s' ist vorhanden" % punkt)
	# Waldlichtung: Dämmerung, Lagerfeuer, zwei Schilder (Guide/Run), kein Runstein mehr platziert
	var waldlichtung: Dictionary = gebiete_index.get("waldlichtung", {})
	pruefer.pruefe_gleich(waldlichtung.get("kamera_start", []), [800, 360], "Waldlichtung hat Kamera-Start [800, 360]")
	var waldlichtung_zurueck: Dictionary = _finde_ausgang(waldlichtung, "kreuzung")
	pruefer.pruefe_gleich(waldlichtung_zurueck.get("anker", []), [90, 820], "Waldlichtung → Kreuzung sitzt links bei [90, 820]")
	pruefer.pruefe_gleich(str(waldlichtung_zurueck.get("seite", "")), "links", "Waldlichtung → Kreuzung ist ein linker Ausgang")
	for punkt: String in ["daemmerung", "lagerfeuer", "schild_guide", "schild_run", "start_run"]:
		pruefer.pruefe_wahr((waldlichtung.get("besonderheiten", []) as Array).has(punkt), "Waldlichtung-Besonderheit '%s' ist vorhanden" % punkt)
	pruefer.pruefe_falsch((waldlichtung.get("besonderheiten", []) as Array).has("runstein"), "Waldlichtung hat keinen Runstein mehr platziert")
	# Nur der Hof-Südweg ist ein Platzhalter-Ausgang ohne Ziel.
	var leere_ziele: int = 0
	var leer_in_hof: bool = false
	for g_v: Variant in gebiete:
		if typeof(g_v) != TYPE_DICTIONARY:
			continue
		var g: Dictionary = g_v
		var ausg: Variant = g.get("ausgaenge", [])
		if typeof(ausg) != TYPE_ARRAY:
			continue
		for a_v: Variant in ausg:
			if typeof(a_v) == TYPE_DICTIONARY and str((a_v as Dictionary).get("ziel", "")) == "":
				leere_ziele += 1
				if str(g.get("id", "")) == "hof":
					leer_in_hof = true
	pruefer.pruefe_gleich(leere_ziele, 1, "genau ein Ausgang ohne Ziel im ganzen Datensatz (Hof-Südweg)")
	pruefer.pruefe_wahr(leer_in_hof, "der einzige Ausgang ohne Ziel gehört zum Hof")
	# Stadt: Nordweg Kolosseum (gesperrt bis Waldsee), Südwestweg Waldsee, offener Westweg ins Unbenannte Land, Rückfahrt Hof mit F150
	var stadt: Dictionary = gebiete_index.get("stadt", {})
	var stadt_kolosseum: Dictionary = _finde_ausgang(stadt, "kolosseum")
	pruefer.pruefe_wahr(not stadt_kolosseum.is_empty(), "Stadt hat einen Nordweg zum Kolosseum")
	pruefer.pruefe_gleich(str(stadt_kolosseum.get("sperre", "")), "waldsee_besucht", "Stadt-Nordtor zum Kolosseum ist bis zum Waldsee-Besuch gesperrt")
	pruefer.pruefe_wahr(str(stadt_kolosseum.get("hinweis_gesperrt", "")) != "", "Gesperrtes Nordtor hat einen kurzen Hinweis")
	pruefer.pruefe_gleich(stadt_kolosseum.get("anker", []), [1460, 100], "Stadt-Nordtor sitzt am Ende des gewundenen Nordwegs")
	var stadt_waldsee: Dictionary = _finde_ausgang(stadt, "waldsee")
	pruefer.pruefe_wahr(not stadt_waldsee.is_empty(), "Stadt hat einen Südwestweg zum Waldsee")
	pruefer.pruefe_gleich(str(stadt_waldsee.get("sperre", "")), "", "Stadt → Waldsee ist ohne Sperre begehbar (Sperre ist aufhebbar)")
	var stadt_west: Dictionary = _finde_ausgang(stadt, "westland")
	pruefer.pruefe_wahr(not stadt_west.is_empty(), "Stadt hat einen offenen Westweg ins Unbenannte Land")
	pruefer.pruefe_gleich(str(stadt_west.get("ziel", "")), "westland", "Stadt-Westweg führt ins Unbenannte Land")
	pruefer.pruefe_gleich(str(stadt_west.get("sperre", "")), "", "Stadt-Westweg ist offen")
	pruefer.pruefe_wahr(not _finde_ausgang(stadt, "hof").is_empty(), "Stadt hat eine Rückfahrt zum Hof")
	pruefer.pruefe_gleich(str(_finde_ausgang(stadt, "hof").get("art", "")), "f150", "Stadt → Hof nutzt den Ford F150")
	var stadt_ohne_leeres_ziel: bool = true
	var stadt_ausgaenge: Variant = stadt.get("ausgaenge", [])
	if typeof(stadt_ausgaenge) == TYPE_ARRAY:
		for a_v: Variant in stadt_ausgaenge:
			if typeof(a_v) == TYPE_DICTIONARY and str((a_v as Dictionary).get("ziel", "")) == "":
				stadt_ohne_leeres_ziel = false
	pruefer.pruefe_wahr(stadt_ohne_leeres_ziel, "Stadt hat keinen Platzhalter-Ausgang ohne Ziel mehr")
	# Unbenanntes Land (Westland): begehbarer Platzhalter-Bereich mit offenem Rückweg
	var westland: Dictionary = gebiete_index.get("westland", {})
	pruefer.pruefe_gleich(str(westland.get("name", "")), "Unbenanntes Land", "Westland heißt 'Unbenanntes Land'")
	pruefer.pruefe_wahr(not _finde_ausgang(westland, "stadt").is_empty(), "Unbenanntes Land führt zurück zur Stadt")
	pruefer.pruefe_gleich(str(_finde_ausgang(westland, "stadt").get("sperre", "")), "", "Rückweg aus dem Unbenannten Land ist offen")
	# Waldsee: Waldgebiet mit großem See, Teich, Fluss, Angelplatz – kein Brunnen
	var waldsee: Dictionary = gebiete_index.get("waldsee", {})
	var waldsee_besonderheiten: Array = waldsee.get("besonderheiten", [])
	pruefer.pruefe_falsch(waldsee_besonderheiten.has("brunnen"), "Waldsee hat keinen Brunnen mehr")
	for punkt: String in ["grosser_see", "teich", "fluss", "angelplatz"]:
		pruefer.pruefe_wahr(waldsee_besonderheiten.has(punkt), "Waldsee-Besonderheit '%s' ist vorhanden" % punkt)
	# Betriebe im Ressourcenlager (Sackgasse)
	var gebaeude: Array = _liste(daten, "gebaeude", "gebaeude")
	for ort: String in ["holzfaellerlager", "erzmine", "steinbruch"]:
		var eintrag: Dictionary = _finde(gebaeude, ort)
		pruefer.pruefe_wahr(not eintrag.is_empty(), "Gebäude '%s' ist vorhanden" % ort)
		pruefer.pruefe_gleich(str(eintrag.get("gebiet", "")), "sackgasse", "Gebäude '%s' steht im Ressourcenlager (sackgasse)" % ort)
		pruefer.pruefe_wahr(not bool(eintrag.get("platzierbar", true)), "Gebäude '%s' ist fest stehend (nicht platzierbar)" % ort)
	# Speer-Wachen am Kolosseum, Runstein an der Waldlichtung (Eintrag bleibt, nicht mehr platziert)
	pruefer.pruefe_gleich(str(_finde(gebaeude, "speerwache").get("gebiet", "")), "kolosseum", "Speer-Wache steht im Kolosseum")
	pruefer.pruefe_gleich(str(_finde(gebaeude, "runstein").get("gebiet", "")), "waldlichtung", "Runstein-Eintrag gehört zur Waldlichtung")
	# Runde 4: Brücke (Kreuzung), Lagerfeuer und die zwei Schilder (Waldlichtung) als feste Deko mit PNG
	var runde4_deko: Dictionary = {"bruecke": "kreuzung", "lagerfeuer": "waldlichtung", "schild_guide": "waldlichtung", "schild_run": "waldlichtung"}
	for deko_id: String in runde4_deko.keys():
		var deko: Dictionary = _finde(gebaeude, deko_id)
		pruefer.pruefe_wahr(not deko.is_empty(), "Runde-4-Deko '%s' ist vorhanden" % deko_id)
		pruefer.pruefe_gleich(str(deko.get("gebiet", "")), runde4_deko[deko_id], "Deko '%s' steht im Gebiet '%s'" % [deko_id, runde4_deko[deko_id]])
		pruefer.pruefe_wahr(not bool(deko.get("platzierbar", true)), "Deko '%s' ist fest stehend (nicht platzierbar)" % deko_id)
		pruefer.pruefe_gleich(str(deko.get("grafik", "")), "res://assets/art/deko/%s.png" % deko_id, "Deko '%s' nutzt ihre PNG-Grafik" % deko_id)
	# Runde 3: ferner Kolosseum-Blick + gekreuzte Wachen (Stadt), Angelplatz (Waldsee), Tanne (Wald)
	pruefer.pruefe_gleich(str(_finde(gebaeude, "kolosseum_fern").get("gebiet", "")), "stadt", "Kolosseum-Fernblick steht in der Stadt")
	pruefer.pruefe_gleich(str(_finde(gebaeude, "wachen_gekreuzt").get("gebiet", "")), "stadt", "Gekreuzte Wachen stehen in der Stadt")
	pruefer.pruefe_gleich(str(_finde(gebaeude, "angelplatz").get("gebiet", "")), "waldsee", "Angelplatz steht im Waldsee")
	pruefer.pruefe_gleich(str(_finde(gebaeude, "tanne").get("gebiet", "")), "waldsee", "Tanne gehört zum Waldsee")
	pruefer.pruefe_gleich(str(_finde(gebaeude, "brunnen").get("gebiet", "")), "hof", "Brunnen ist nur noch Hof-Deko")
	# Arbeitsorte aller Tiere sind gültige Gebiete oder Gebäude
	var gebaeude_index: Dictionary = _index(gebaeude)
	for t_v: Variant in _liste(daten, "tiere", "tiere"):
		if typeof(t_v) != TYPE_DICTIONARY:
			continue
		var arbeit: Variant = (t_v as Dictionary).get("arbeit")
		if typeof(arbeit) == TYPE_DICTIONARY:
			var ort2: String = str((arbeit as Dictionary).get("arbeitsort", ""))
			pruefer.pruefe_wahr(gebiete_index.has(ort2) or gebaeude_index.has(ort2), "Arbeitsort '%s' von '%s' ist ein Gebiet oder Gebäude" % [ort2, str((t_v as Dictionary).get("id", ""))])
	# Alle Accessoires ohne Vektor-Rig-Pfade
	for a_v: Variant in _liste(daten, "accessoires", "accessoires"):
		if typeof(a_v) == TYPE_DICTIONARY:
			var grafik2: String = str((a_v as Dictionary).get("grafik", ""))
			pruefer.pruefe_wahr(grafik2 == "" or grafik2.begins_with("res://assets/art/"), "Accessoire '%s' hat keinen Vektor-Rig-Pfad mehr" % str((a_v as Dictionary).get("id", "")))


func test_13_gegenprobe_kaputte_daten() -> void:
	var daten: Dictionary = _daten()
	var original: Dictionary = _erreichbarkeit(daten)
	var original_tiere: Dictionary = original["tiere"]
	pruefer.pruefe_wahr(original_tiere.has("ente"), "Ente ist in den echten Daten erreichbar")
	# 1) Quelle der Ente entfernen → Ente und Daunenfeder werden unerreichbar.
	var ohne_ente: Dictionary = daten.duplicate(true)
	var quellen: Array = ohne_ente["quellen"]["quellen"]
	for i: int in range(quellen.size() - 1, -1, -1):
		var q: Dictionary = quellen[i]
		if str(q.get("tier_id", "")) == "ente":
			quellen.remove_at(i)
	var ergebnis1: Dictionary = _erreichbarkeit(ohne_ente)
	var tiere1: Dictionary = ergebnis1["tiere"]
	var items1: Dictionary = ergebnis1["items"]
	pruefer.pruefe_falsch(tiere1.has("ente"), "Ohne Quelle ist die Ente nicht mehr erreichbar (Gegenprobe)")
	pruefer.pruefe_falsch(items1.has("daunenfeder"), "Ohne Ente fehlt auch die Daunenfeder (Gegenprobe)")
	# 2) Rezept mit unerreichbarer Zutat → darf nicht als herstellbar gelten.
	var mit_luecke: Dictionary = daten.duplicate(true)
	var rezepte: Array = mit_luecke["rezepte"]["rezepte"]
	rezepte.append({"id": "gegenprobe_rezept", "name": "Unmögliches Rezept", "gebaeude": "ausstatter", "materialbasiert": true, "inputs": {"mondstein": 1}, "outputs": {"wollstoff": 1}, "freischaltung": {"quest": ""}, "beschreibung": ""})
	var ergebnis2: Dictionary = _erreichbarkeit(mit_luecke)
	var rezepte2: Dictionary = ergebnis2["rezepte"]
	pruefer.pruefe_falsch(rezepte2.has("gegenprobe_rezept"), "Rezept mit unerreichbarer Zutat gilt nicht als herstellbar (Gegenprobe)")
	# 3) Hof-Ausgang zur Stadt entfernen → Stadt und Kuh werden unerreichbar.
	var ohne_stadt: Dictionary = daten.duplicate(true)
	var gebiete: Array = ohne_stadt["gebiete"]["gebiete"]
	for g_v: Variant in gebiete:
		var gebiet: Dictionary = g_v
		if str(gebiet.get("id", "")) == "hof":
			var neue_ausgaenge: Array = []
			var alte: Array = gebiet.get("ausgaenge", [])
			for a_v: Variant in alte:
				var ausgang: Dictionary = a_v
				if str(ausgang.get("ziel", "")) != "stadt":
					neue_ausgaenge.append(ausgang)
			gebiet["ausgaenge"] = neue_ausgaenge
	var ergebnis3: Dictionary = _erreichbarkeit(ohne_stadt)
	var gebiete3: Dictionary = ergebnis3["gebiete"]
	var tiere3: Dictionary = ergebnis3["tiere"]
	pruefer.pruefe_falsch(gebiete3.has("stadt"), "Ohne Ausgang zur Stadt ist die Stadt nicht erreichbar (Gegenprobe)")
	pruefer.pruefe_falsch(tiere3.has("kuh"), "Ohne Stadt ist die Kuh nicht erreichbar (Gegenprobe)")
	# 4) Südwestweg der Stadt zum Waldsee entfernen → Waldsee fehlt, das Nordtor zum Kolosseum bleibt gesperrt.
	var ohne_waldsee: Dictionary = daten.duplicate(true)
	var gebiete4: Array = ohne_waldsee["gebiete"]["gebiete"]
	for g_v: Variant in gebiete4:
		var gebiet4: Dictionary = g_v
		if str(gebiet4.get("id", "")) == "stadt":
			var neue_ausgaenge4: Array = []
			var alte4: Array = gebiet4.get("ausgaenge", [])
			for a_v: Variant in alte4:
				var ausgang4: Dictionary = a_v
				if str(ausgang4.get("ziel", "")) != "waldsee":
					neue_ausgaenge4.append(ausgang4)
			gebiet4["ausgaenge"] = neue_ausgaenge4
	var ergebnis4: Dictionary = _erreichbarkeit(ohne_waldsee)
	var gebiete4_erreicht: Dictionary = ergebnis4["gebiete"]
	pruefer.pruefe_falsch(gebiete4_erreicht.has("waldsee"), "Ohne Südwestweg ist der Waldsee nicht erreichbar (Gegenprobe)")
	pruefer.pruefe_falsch(gebiete4_erreicht.has("kolosseum"), "Ohne Waldsee-Besuch bleibt das Kolosseum gesperrt (Gegenprobe)")

func test_15_runs_und_sammelplaetze() -> void:
	var daten: Dictionary = _daten()
	var runs: Dictionary = _datei(daten, "runs")
	pruefer.pruefe_wahr(not runs.is_empty(), "runs.json ist vorhanden und gültig")
	pruefer.pruefe_gleich(int(runs.get("dauer_sekunden", 0)), 240, "Run-Dauer beträgt 4 Minuten (240 s)")
	pruefer.pruefe_gleich(int(runs.get("max_tiere", 0)), 5, "Run-Team hat höchstens 5 Tiere")
	pruefer.pruefe_wahr(is_equal_approx(float(runs.get("runden_sekunden", 0.0)), 3.0), "Rundentakt beträgt 3,0 Sekunden (80 Takte in 240 s)")
	pruefer.pruefe_gleich(int(runs.get("miniboss_alle", 0)), 5, "Miniboss alle 5 Runden (runs.json)")
	pruefer.pruefe_gleich(int(runs.get("boss_alle", 0)), 10, "Boss alle 10 Runden (runs.json)")
	pruefer.pruefe_gleich(int(runs.get("sammel_max_tiere_pro_spot", 0)), 2, "höchstens 2 Tiere je Sammel-Spot")
	# Abweichung Runde 4: 4 Minuten statt früherer 3 Minuten, überall gleich (kurven.json und runs.json).
	var kurven: Dictionary = _datei(daten, "kurven")
	var kurven_run: Variant = kurven.get("run")
	if typeof(kurven_run) == TYPE_DICTIONARY:
		var krun: Dictionary = kurven_run
		pruefer.pruefe_gleich(int(krun.get("zeitlimit_sekunden", 0)), int(runs.get("dauer_sekunden", -1)), "kurven.run.zeitlimit_sekunden passt zu runs.dauer_sekunden (240)")
		pruefer.pruefe_gleich(int(krun.get("zeitlimit_erweiterbar_sekunden", -1)), 0, "Run-Zeitlimit ist nicht verlängerbar (4 Minuten sind das Maximum)")
		pruefer.pruefe_gleich(int(krun.get("miniboss_alle", 0)), int(runs.get("miniboss_alle", -1)), "Miniboss-Takt stimmt zwischen kurven.json und runs.json überein")
		pruefer.pruefe_gleich(int(krun.get("boss_alle", 0)), int(runs.get("boss_alle", -1)), "Boss-Takt stimmt zwischen kurven.json und runs.json überein")
	else:
		pruefer.pruefe_wahr(false, "kurven.run ist ein Objekt")
	# Drei wählbare Run-Gebiete, alle als echte Gebiete vorhanden.
	var gebiete_index: Dictionary = _index(_liste(daten, "gebiete", "gebiete"))
	var items_index: Dictionary = _index(_liste(daten, "items", "items"))
	var run_gebiete: Variant = runs.get("gebiete", [])
	var run_gebiet_ids: Array = []
	if typeof(run_gebiete) == TYPE_ARRAY:
		pruefer.pruefe_gleich((run_gebiete as Array).size(), 3, "runs.json hat genau 3 wählbare Run-Gebiete")
		for rg_v: Variant in run_gebiete:
			if typeof(rg_v) != TYPE_DICTIONARY:
				pruefer.pruefe_wahr(false, "Run-Gebiet ist ein Objekt")
				continue
			var rg: Dictionary = rg_v
			var rg_id: String = str(rg.get("id", ""))
			run_gebiet_ids.append(rg_id)
			pruefer.pruefe_wahr(gebiete_index.has(rg_id), "Run-Gebiet '%s' existiert in gebiete.json" % rg_id)
			pruefer.pruefe_wahr(str(rg.get("name", "")) != "", "Run-Gebiet '%s' hat einen Namen" % rg_id)
			pruefer.pruefe_wahr(float(rg.get("punkte_faktor", 0.0)) > 0.0, "Run-Gebiet '%s' hat einen positiven punkte_faktor" % rg_id)
			var faktoren: Variant = rg.get("beute_faktor")
			if typeof(faktoren) == TYPE_DICTIONARY:
				for res: String in ["holz", "erz", "stein", "gold"]:
					pruefer.pruefe_wahr(float((faktoren as Dictionary).get(res, 0.0)) > 0.0, "Run-Gebiet '%s' hat positiven beute_faktor für '%s'" % [rg_id, res])
			else:
				pruefer.pruefe_wahr(false, "Run-Gebiet '%s' hat beute_faktor als Objekt" % rg_id)
	else:
		pruefer.pruefe_wahr(false, "runs.gebiete ist eine Liste")
	for erwartet: String in ["waldlichtung", "kreuzung", "sackgasse"]:
		pruefer.pruefe_wahr(run_gebiet_ids.has(erwartet), "Run-Gebiet '%s' ist wählbar" % erwartet)
	# Drei Sammel-Spots im Ressourcenlager mit den Raten laut Schnittstellenvertrag.
	var sammel: Variant = runs.get("sammelplaetze")
	if typeof(sammel) == TYPE_DICTIONARY:
		var sammel_dict: Dictionary = sammel
		pruefer.pruefe_gleich(sammel_dict.size(), 3, "runs.json hat genau 3 Sammelplätze")
		var erwartete_raten: Dictionary = {"holzfaellerlager": ["holz", 2.0], "erzmine": ["erz", 1.5], "steinbruch": ["stein", 2.0]}
		for spot: String in erwartete_raten.keys():
			pruefer.pruefe_wahr(sammel_dict.has(spot), "Sammelplatz '%s' ist konfiguriert" % spot)
			var eintrag_v: Variant = sammel_dict.get(spot, {})
			if typeof(eintrag_v) != TYPE_DICTIONARY:
				pruefer.pruefe_wahr(false, "Sammelplatz '%s' ist ein Objekt" % spot)
				continue
			var eintrag: Dictionary = eintrag_v
			pruefer.pruefe_wahr(str(eintrag.get("name", "")) != "", "Sammelplatz '%s' hat einen Namen" % spot)
			var ressource: String = str(eintrag.get("ressource", ""))
			pruefer.pruefe_gleich(ressource, erwartete_raten[spot][0], "Sammelplatz '%s' liefert die richtige Ressource" % spot)
			pruefer.pruefe_wahr(items_index.has(ressource), "Ressource '%s' von '%s' existiert in items.json" % [ressource, spot])
			pruefer.pruefe_wahr(is_equal_approx(float(eintrag.get("ertrag_pro_tier_minute", 0.0)), float(erwartete_raten[spot][1])), "Sammelplatz '%s' hat die Rate %s pro Tier und Minute" % [spot, str(erwartete_raten[spot][1])])
	else:
		pruefer.pruefe_wahr(false, "runs.sammelplaetze ist ein Objekt")


func test_16_tutorials() -> void:
	var daten: Dictionary = _daten()
	var quelle: Dictionary = _datei(daten, "tutorials")
	pruefer.pruefe_wahr(not quelle.is_empty(), "tutorials.json ist vorhanden und gültig")
	var liste: Array = _liste(daten, "tutorials", "tutorials")
	pruefer.pruefe_wahr(liste.size() >= 15, "mindestens 15 Tutorials (ist: %d)" % liste.size())
	var ids: Dictionary = {}
	var gebiet_tutorials: Dictionary = {}
	var mechanik_tutorials: Dictionary = {}
	for t_v: Variant in liste:
		if typeof(t_v) != TYPE_DICTIONARY:
			pruefer.pruefe_wahr(false, "Tutorial-Eintrag ist ein Objekt")
			continue
		var t: Dictionary = t_v
		var id: String = str(t.get("id", ""))
		pruefer.pruefe_wahr(id != "" and not ids.has(id), "Tutorial-ID '%s' ist eindeutig und nicht leer" % id)
		ids[id] = true
		var gruppe: String = str(t.get("gruppe", ""))
		pruefer.pruefe_wahr(gruppe == "gebiet" or gruppe == "mechanik", "Tutorial '%s' hat gültige Gruppe (ist: '%s')" % [id, gruppe])
		var titel: String = str(t.get("titel", "")).strip_edges()
		pruefer.pruefe_wahr(titel != "" and titel.length() <= 40, "Tutorial '%s' hat einen kurzen Titel (ist: '%s')" % [id, titel])
		var text: String = str(t.get("text", "")).strip_edges()
		pruefer.pruefe_wahr(text != "" and text.length() <= 160, "Tutorial '%s': Text 1–160 Zeichen (ist %d)" % [id, text.length()])
		var schritte_wert: Variant = t.get("schritte")
		if typeof(schritte_wert) != TYPE_ARRAY:
			pruefer.pruefe_wahr(false, "Tutorial '%s' hat schritte als Liste" % id)
			continue
		var schritte: Array = schritte_wert
		pruefer.pruefe_wahr(schritte.size() >= 2 and schritte.size() <= 4, "Tutorial '%s' hat 2–4 Schritte (ist %d)" % [id, schritte.size()])
		for s_v: Variant in schritte:
			var schritt: String = str(s_v).strip_edges()
			pruefer.pruefe_wahr(schritt != "" and schritt.length() <= 100, "Tutorial '%s': Schritt nicht leer und höchstens 100 Zeichen (ist %d)" % [id, schritt.length()])
		if gruppe == "gebiet":
			gebiet_tutorials[id] = t
		elif gruppe == "mechanik":
			mechanik_tutorials[id] = t
	# Alle 9 Gebiete haben einen eigenen Eintrag mit dem Gebietsnamen als Titel.
	var gebiete: Array = _liste(daten, "gebiete", "gebiete")
	pruefer.pruefe_gleich(gebiet_tutorials.size(), 9, "genau 9 Gebiets-Tutorials")
	for gebiet_v: Variant in gebiete:
		if typeof(gebiet_v) != TYPE_DICTIONARY:
			continue
		var gebiet: Dictionary = gebiet_v
		var gebiet_id: String = str(gebiet.get("id", ""))
		var tid: String = "gebiet_" + gebiet_id
		pruefer.pruefe_wahr(gebiet_tutorials.has(tid), "Gebiets-Tutorial '%s' existiert" % tid)
		if gebiet_tutorials.has(tid):
			pruefer.pruefe_gleich(str((gebiet_tutorials[tid] as Dictionary).get("titel", "")), str(gebiet.get("name", "")), "Tutorial '%s' trägt den Gebietsnamen" % tid)
	# Mechanik-Einträge inklusive gebündelter Sammel-Übersicht.
	for mechanik: String in ["mechanik_tiere", "mechanik_arbeit", "mechanik_accessoires", "mechanik_wege", "mechanik_runs", "mechanik_sammeln"]:
		pruefer.pruefe_wahr(mechanik_tutorials.has(mechanik), "Mechanik-Tutorial '%s' existiert" % mechanik)
	if mechanik_tutorials.has("mechanik_accessoires"):
		var acc_tut: Dictionary = mechanik_tutorials["mechanik_accessoires"]
		var acc_text: String = str(acc_tut.get("text", "")) + " " + " ".join(PackedStringArray(acc_tut.get("schritte", []) as Array))
		for slot_name: String in ["Kopf", "Hals", "Rücken", "Pfote"]:
			pruefer.pruefe_wahr(acc_text.contains(slot_name), "Accessoire-Tutorial nennt den Slot '%s'" % slot_name)
	if mechanik_tutorials.has("mechanik_sammeln"):
		var sammeln: Dictionary = mechanik_tutorials["mechanik_sammeln"]
		var runs: Dictionary = _datei(daten, "runs")
		var sammel_wert: Variant = runs.get("sammelplaetze")
		var spot_wert: Variant = sammeln.get("spots")
		var text_alles: String = str(sammeln.get("text", ""))
		var schritte_sammeln: Variant = sammeln.get("schritte", [])
		if typeof(schritte_sammeln) == TYPE_ARRAY:
			for s_v: Variant in schritte_sammeln:
				text_alles += "\n" + str(s_v)
		if typeof(spot_wert) == TYPE_ARRAY and typeof(sammel_wert) == TYPE_DICTIONARY:
			var spots: Array = spot_wert
			var sammel: Dictionary = sammel_wert
			pruefer.pruefe_gleich(spots.size(), 3, "Sammel-Tutorial bündelt genau die drei Sammel-Spots")
			pruefer.pruefe_gleich(sammel.size(), 3, "runs.json hat genau 3 Sammelplätze")
			var items_index: Dictionary = _index(_liste(daten, "items", "items"))
			for spot: String in ["holzfaellerlager", "erzmine", "steinbruch"]:
				pruefer.pruefe_wahr(spots.has(spot), "Sammel-Tutorial führt Spot '%s' in spots" % spot)
				pruefer.pruefe_wahr(sammel.has(spot), "Spot '%s' ist in runs.json konfiguriert" % spot)
				if not sammel.has(spot) or typeof(sammel[spot]) != TYPE_DICTIONARY:
					continue
				var info: Dictionary = sammel[spot]
				var spot_name: String = str(info.get("name", ""))
				var rate: float = float(info.get("ertrag_pro_tier_minute", 0.0))
				var rate_komma: String = ("%.1f" % rate).replace(".", ",")
				var rate_punkt: String = "%.1f" % rate
				pruefer.pruefe_wahr(spot_name != "" and text_alles.contains(spot_name), "Sammel-Tutorial nennt den Spot '%s'" % spot_name)
				pruefer.pruefe_wahr(text_alles.contains(rate_komma) or text_alles.contains(rate_punkt), "Sammel-Tutorial nennt die Rate %s für '%s'" % [rate_komma, spot])
				var ressource: String = str(info.get("ressource", ""))
				if items_index.has(ressource) and typeof(items_index[ressource]) == TYPE_DICTIONARY:
					var res_name: String = str((items_index[ressource] as Dictionary).get("name", ""))
					pruefer.pruefe_wahr(res_name != "" and text_alles.contains(res_name), "Sammel-Tutorial nennt die Ressource '%s'" % res_name)
			pruefer.pruefe_wahr(text_alles.contains("2") and text_alles.to_lower().contains("tier"), "Sammel-Tutorial nennt die Tier-Grenze (höchstens 2 Tiere je Spot)")
		else:
			pruefer.pruefe_wahr(false, "Sammel-Tutorial hat spots als Liste und runs.json sammelplaetze als Objekt")
	# Keine erfundenen Gebiets-IDs in den Texten (jedes gebiet-Tutorial hat ein echtes Gebiet).
	var gebiet_index: Dictionary = _index(gebiete)
	for tid: Variant in gebiet_tutorials.keys():
		var gid: String = str(tid).trim_prefix("gebiet_")
		pruefer.pruefe_wahr(gebiet_index.has(gid), "Gebiets-Tutorial '%s' verweist auf ein echtes Gebiet" % str(tid))
