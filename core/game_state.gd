extends Node
## Zentraler Spielzustand (Autoload "GameState"). Gehört Agent 1.
## Reine Daten, keine Darstellung, keine Szenen-Referenzen.
## Alle Zustandsänderungen laufen über diese Methoden und melden sich am EventBus.

const SAVE_VERSION: int = 1
const KAPAZITAET_STANDARD: float = 1000.0
const RESSOURCEN_BASIS: Array[String] = ["stein", "holz", "erz", "gold", "futter"]
## Gebiete laut docs/welt_topologie.md (alle ab Start freigeschaltet, Quests sperren im Prototyp nichts).
const GEBIETE_BASIS: Array[String] = ["hof", "stadt", "kolosseum", "waldsee", "kreuzung", "nordpfad", "sackgasse", "waldlichtung", "westland"]
## Runde 4: Sammelplaetze im Ressourcenlager, Run-Grenzen (Spiegel der Werte aus data/runs.json).
const SAMMELPLAETZE: Array[String] = ["holzfaellerlager", "erzmine", "steinbruch"]
const SAMMEL_MAX_TIERE: int = 2
const RUN_DAUER_SEKUNDEN: float = 240.0
const RUN_MAX_TIERE: int = 5
## Standard-Fortschritt (Runde 3): Flags für Sperren wie das Stadt-Nordtor zum Kolosseum.
const FORTSCHRITT_STANDARD: Dictionary = {"waldsee_besucht": false}
## Platzierbare Wegkacheln (Hay-Day-Prinzip), Rotation in 90-Grad-Schritten (0..3).
const WEG_TYPEN: Array[String] = ["gerade", "kurve", "kreuzung", "ende"]
## Runde 5: Ausruestung mit vier Slots (Kopf, Hals, Ruecken, Pfote).
const ACCESSOIRE_SLOTS: Array[String] = ["kopf", "hals", "ruecken", "pfote"]
const TIER_ZUSTAENDE: Array[String] = ["laufen", "fressen", "schlafen", "spielen", "arbeiten"]
const START_TIER_STANDARD: String = "katze"
## Startpositionen (Fußpunkt) der Prototyp-Tiere im Hof, damit sie sich nicht überdecken.
const START_POSITIONEN: Dictionary = {
	"katze": [900.0, 1420.0],
	"ziege": [1350.0, 1500.0],
	"ente": [2250.0, 1420.0],
}
const STANDARD_POSITION: Array = [640.0, 420.0]

## Gesamter Spielstand. Struktur siehe core/game_state.gd und data/schema/schema.md.
var daten: Dictionary = {}
## Offline-Sekunden, die beim letzten Laden gutgeschrieben wurden (0 = keine).
var letzter_offline_gewinn_sekunden: int = 0


func _ready() -> void:
	neues_spiel()


## Setzt einen frischen Spielstand mit Startkatze und aktueller Zeitmarke.
func neues_spiel() -> void:
	var jetzt: int = Zeitquelle.jetzt_utc()
	daten = _standard_daten(jetzt)
	letzter_offline_gewinn_sekunden = 0
	var kurven: Dictionary = Datenlader.laden("kurven")
	var start_tier: String = str(kurven.get("start_tier", START_TIER_STANDARD))
	tier_hinzufuegen(start_tier, {"quelle": "start"})


## Lädt einen Spielstand aus einem Dictionary (z. B. aus JSON).
## Fehlende Felder werden mit Standardwerten ergänzt. Meldet kein Signal.
func aus_dict(quelle: Dictionary) -> void:
	var jetzt: int = int(quelle.get("zuletzt_gesehen_utc", Zeitquelle.jetzt_utc()))
	var ziel: Dictionary = _standard_daten(jetzt)
	_zusammenfuehren(ziel, quelle)
	_standardwerte_nachtragen(ziel)
	ziel["save_version"] = SAVE_VERSION
	daten = ziel
	letzter_offline_gewinn_sekunden = 0


## Nur für den Prototyp (Auflage: Hauptszene ruft das beim Start auf, nicht neues_spiel()):
## Ergänzt Starttiere und Startressourcen aus data/kurven.json
## ("prototyp_start_tiere", "start_ressourcen"). Fehlende Tiere werden mit quelle "prototyp"
## hinzugefügt, damit Katze, Ziege und Ente sofort im Hof sichtbar sind. Ressourcen gibt es
## nur bei einem frischen Spiel (frisches_spiel = true). Im fertigen Spiel sind beide Listen leer.
func prototyp_start_anwenden(frisches_spiel: bool) -> void:
	var kurven: Dictionary = Datenlader.laden("kurven")
	var tiere: Variant = kurven.get("prototyp_start_tiere", [])
	if typeof(tiere) == TYPE_ARRAY:
		for tier_id: Variant in tiere:
			var id: String = str(tier_id)
			if id != "" and not tier_besitzen(id):
				tier_hinzufuegen(id, {"quelle": "prototyp"})
	# Startvorräte nur einmal auszahlen (auch bei mehrfachem Aufruf mit frisches_spiel = true).
	if frisches_spiel and not bool(daten.get("prototyp_start_vergeben", false)):
		var start: Variant = kurven.get("start_ressourcen", {})
		if typeof(start) == TYPE_DICTIONARY:
			for item_id: Variant in start.keys():
				ressource_addieren(str(item_id), float(start[item_id]))
		daten["prototyp_start_vergeben"] = true


## Gibt eine tiefe Kopie des Spielstands zurück (z. B. zum Speichern).
func als_dict() -> Dictionary:
	return daten.duplicate(true)


# --- Ressourcen -------------------------------------------------------------

func ressourcen_wert(ressource_id: String) -> float:
	return float(daten["ressourcen"].get(ressource_id, 0.0))


## Addiert (oder zieht ab) eine Ressource. Sie fällt nie unter 0. Gibt den neuen Wert zurück.
func ressource_addieren(ressource_id: String, menge: float) -> float:
	if ressource_id == "" or is_zero_approx(menge):
		return ressourcen_wert(ressource_id)
	var neu: float = maxf(0.0, ressourcen_wert(ressource_id) + menge)
	daten["ressourcen"][ressource_id] = neu
	EventBus.ressourcen_geaendert.emit(ressource_id, neu)
	return neu


## Zieht eine Ressource ab, wenn genug vorhanden ist. Gibt true bei Erfolg zurück.
func ressource_abbuchen(ressource_id: String, menge: float) -> bool:
	if menge <= 0.0:
		return true
	if ressourcen_wert(ressource_id) < menge:
		return false
	ressource_addieren(ressource_id, -menge)
	return true


# --- Tiere ------------------------------------------------------------------

func tier_holen(tier_id: String) -> Dictionary:
	var eintrag: Variant = daten["tiere"].get(tier_id, {})
	if typeof(eintrag) != TYPE_DICTIONARY:
		return {}
	return eintrag


func tier_besitzen(tier_id: String) -> bool:
	return daten["tiere"].has(tier_id)


func alle_tiere() -> Array:
	return daten["tiere"].values()


## Fügt eine Tierart hinzu. Jede Art gibt es im Besitz genau einmal.
## Gibt false zurück, wenn die Art schon vorhanden ist oder die ID leer ist.
func tier_hinzufuegen(tier_id: String, extra: Dictionary = {}) -> bool:
	if tier_id == "" or tier_besitzen(tier_id):
		return false
	var eintrag: Dictionary = {
		"id": tier_id,
		"name": "",
		"level": 1,
		"zuneigung": 0,
		"zustand": "laufen",
		"beschaeftigung": "frei",
		"arbeitsort": "",
		"gebiet": str(daten.get("gebiet", "hof")),
		"position": (START_POSITIONEN.get(tier_id, STANDARD_POSITION) as Array).duplicate(),
		"quelle": "",
		"accessoires": {"kopf": "", "hals": "", "ruecken": "", "pfote": ""},
	}
	for schluessel: Variant in extra.keys():
		eintrag[schluessel] = extra[schluessel]
	daten["tiere"][tier_id] = eintrag
	daten["statistik"]["tiere_gesamt"] = int(daten["statistik"].get("tiere_gesamt", 0)) + 1
	EventBus.tier_hinzugefuegt.emit(tier_id)
	EventBus.tier_geaendert.emit(tier_id)
	return true


## Setzt ein Feld eines Tieres, z. B. "zustand" oder "arbeitsort".
func tier_status_setzen(tier_id: String, feld: String, wert: Variant) -> bool:
	if not tier_besitzen(tier_id) or feld == "id":
		return false
	daten["tiere"][tier_id][feld] = wert
	EventBus.tier_geaendert.emit(tier_id)
	return true


## Schickt ein Tier zur Arbeit an einen Ort (z. B. "sackgasse") oder holt es zurück (ort = "").
func tier_arbeit_setzen(tier_id: String, ort: String) -> bool:
	if not tier_besitzen(tier_id):
		return false
	var eintrag: Dictionary = daten["tiere"][tier_id]
	eintrag["arbeitsort"] = ort
	eintrag["beschaeftigung"] = "arbeit" if ort != "" else "frei"
	eintrag["zustand"] = "arbeiten" if ort != "" else "laufen"
	EventBus.tier_geaendert.emit(tier_id)
	return true


## Legt ein Accessoire in einen Socket-Slot ("kopf", "hals", "ruecken", "pfote") oder leert ihn (id = "").
## Prüft die Accessoire-ID gegen res://data/accessoires.json, sofern die Datei Einträge hat.
func accessoire_anlegen(tier_id: String, slot: String, accessoire_id: String) -> bool:
	if not tier_besitzen(tier_id) or not ACCESSOIRE_SLOTS.has(slot):
		return false
	if accessoire_id != "" and not accessoire_ist_bekannt(accessoire_id):
		return false
	daten["tiere"][tier_id]["accessoires"][slot] = accessoire_id
	EventBus.tier_geaendert.emit(tier_id)
	return true


## True, wenn die Accessoire-ID leer ist, in den Daten steht oder die Datendatei fehlt.
func accessoire_ist_bekannt(accessoire_id: String) -> bool:
	if accessoire_id == "":
		return true
	var liste: Array = Datenlader.liste("accessoires", "accessoires")
	if liste.is_empty():
		return true
	return not Datenlader.eintrag("accessoires", "accessoires", accessoire_id).is_empty()


# --- Gebäude und Deko -------------------------------------------------------

func gebaeude_liste(gebiet: String = "") -> Array:
	var ergebnis: Array = []
	for eintrag: Variant in daten["gebaeude"]:
		if typeof(eintrag) == TYPE_DICTIONARY and (gebiet == "" or str(eintrag.get("gebiet", "")) == gebiet):
			ergebnis.append(eintrag)
	return ergebnis


func gebaeude_holen(instanz_id: String) -> Dictionary:
	for eintrag: Variant in daten["gebaeude"]:
		if typeof(eintrag) == TYPE_DICTIONARY and str(eintrag.get("instanz_id", "")) == instanz_id:
			return eintrag
	return {}


## Fügt ein Gebäude hinzu und gibt die neue Instanz-ID zurück.
func gebaeude_hinzufuegen(
	typ: String,
	gebiet: String,
	position: Vector2,
	extra: Dictionary = {}
) -> String:
	var instanz_id: String = "%s_%d" % [typ, _naechste_instanz_nummer(typ)]
	var eintrag: Dictionary = {
		"instanz_id": instanz_id,
		"typ": typ,
		"gebiet": gebiet,
		"position": [position.x, position.y],
	}
	for schluessel: Variant in extra.keys():
		eintrag[schluessel] = extra[schluessel]
	daten["gebaeude"].append(eintrag)
	EventBus.gebaeude_geaendert.emit(instanz_id)
	return instanz_id


## Verschiebt ein Gebäude (Position wird bei nächstem Speichern gesichert).
func gebaeude_verschieben(instanz_id: String, position: Vector2) -> bool:
	var eintrag: Dictionary = gebaeude_holen(instanz_id)
	if eintrag.is_empty():
		return false
	eintrag["position"] = [position.x, position.y]
	EventBus.gebaeude_geaendert.emit(instanz_id)
	return true


func gebaeude_position(instanz_id: String) -> Vector2:
	var eintrag: Dictionary = gebaeude_holen(instanz_id)
	if eintrag.is_empty():
		return Vector2.ZERO
	var p: Variant = eintrag.get("position", [0.0, 0.0])
	if typeof(p) == TYPE_ARRAY and p.size() >= 2:
		return Vector2(float(p[0]), float(p[1]))
	return Vector2.ZERO


func gebaeude_entfernen(instanz_id: String) -> bool:
	for i: int in daten["gebaeude"].size():
		var eintrag: Variant = daten["gebaeude"][i]
		if typeof(eintrag) == TYPE_DICTIONARY and str(eintrag.get("instanz_id", "")) == instanz_id:
			daten["gebaeude"].remove_at(i)
			EventBus.gebaeude_geaendert.emit(instanz_id)
			return true
	return false


# --- Wege (platzierbare Dekorationswege, Hay-Day-Prinzip) ------------------

## UI-Zustand des Wege-Werkzeugs (nicht im Spielstand): HUD setzt es, die Hof-Szene liest es.
## Keys: aktiv (bool), typ (String aus WEG_TYPEN), rotation (0..3), entfernen (bool).
var weg_werkzeug: Dictionary = {"aktiv": false, "typ": "gerade", "rotation": 0, "entfernen": false}
## Ankunfts-Merker für die F150-Fahrt (nicht im Spielstand): "" | "hof_von_stadt" | "stadt_von_hof".
var letzte_ankunft: String = ""


func weg_werkzeug_setzen(aktiv: bool, typ: String = "", rotation: int = -1, entfernen: bool = false) -> void:
	weg_werkzeug["aktiv"] = aktiv
	if WEG_TYPEN.has(typ):
		weg_werkzeug["typ"] = typ
	if rotation >= 0:
		weg_werkzeug["rotation"] = posmod(rotation, 4)
	weg_werkzeug["entfernen"] = entfernen
	EventBus.weg_werkzeug_geaendert.emit()


## Alle Wegkacheln eines Gebiets (oder alle, wenn gebiet == "").
func wege_liste(gebiet: String = "") -> Array:
	var ergebnis: Array = []
	for eintrag: Variant in daten.get("wege", []):
		if typeof(eintrag) == TYPE_DICTIONARY and (gebiet == "" or str(eintrag.get("gebiet", "")) == gebiet):
			ergebnis.append(eintrag)
	return ergebnis


func weg_holen(instanz_id: String) -> Dictionary:
	for eintrag: Variant in daten.get("wege", []):
		if typeof(eintrag) == TYPE_DICTIONARY and str(eintrag.get("instanz_id", "")) == instanz_id:
			return eintrag
	return {}


## Fügt eine Wegkachel hinzu. typ in WEG_TYPEN, rotation 0..3 (90-Grad-Schritte).
## Gibt die neue Instanz-ID zurück ("" bei ungültigem Typ).
func weg_hinzufuegen(typ: String, gebiet: String, position: Vector2, rotation: int = 0) -> String:
	if not WEG_TYPEN.has(typ) or gebiet == "":
		return ""
	if typeof(daten.get("wege")) != TYPE_ARRAY:
		daten["wege"] = []
	var instanz_id: String = "%s_%d" % [typ, _naechste_weg_nummer(typ)]
	daten["wege"].append({
		"instanz_id": instanz_id,
		"typ": typ,
		"gebiet": gebiet,
		"position": [position.x, position.y],
		"rotation": posmod(rotation, 4),
	})
	EventBus.weg_geaendert.emit(instanz_id)
	return instanz_id


## Verschiebt (und optional dreht) eine Wegkachel. rotation < 0 lässt die Drehung unverändert.
func weg_verschieben(instanz_id: String, position: Vector2, rotation: int = -1) -> bool:
	var eintrag: Dictionary = weg_holen(instanz_id)
	if eintrag.is_empty():
		return false
	eintrag["position"] = [position.x, position.y]
	if rotation >= 0:
		eintrag["rotation"] = posmod(rotation, 4)
	EventBus.weg_geaendert.emit(instanz_id)
	return true


func weg_position(instanz_id: String) -> Vector2:
	var eintrag: Dictionary = weg_holen(instanz_id)
	if eintrag.is_empty():
		return Vector2.ZERO
	var p: Variant = eintrag.get("position", [0.0, 0.0])
	if typeof(p) == TYPE_ARRAY and p.size() >= 2:
		return Vector2(float(p[0]), float(p[1]))
	return Vector2.ZERO


func weg_rotation(instanz_id: String) -> int:
	return int(weg_holen(instanz_id).get("rotation", 0))


func weg_entfernen(instanz_id: String) -> bool:
	var liste: Variant = daten.get("wege", [])
	if typeof(liste) != TYPE_ARRAY:
		return false
	for i: int in (liste as Array).size():
		var eintrag: Variant = (liste as Array)[i]
		if typeof(eintrag) == TYPE_DICTIONARY and str(eintrag.get("instanz_id", "")) == instanz_id:
			(liste as Array).remove_at(i)
			EventBus.weg_geaendert.emit(instanz_id)
			return true
	return false


# --- Gebiete und Freischaltungen -------------------------------------------

func aktuelles_gebiet() -> String:
	return str(daten.get("gebiet", "hof"))


## Wechselt das Gebiet, wenn es freigeschaltet ist. Meldet gebiet_gewechselt.
func gebiet_wechseln(gebiet_id: String) -> bool:
	if not ist_gebiet_freigeschaltet(gebiet_id):
		return false
	if aktuelles_gebiet() == gebiet_id:
		return true
	daten["gebiet"] = gebiet_id
	_gebiet_als_besucht_markieren(gebiet_id)
	# Der Besuch des Waldsees öffnet das Nordtor der Stadt zum Kolosseum.
	if gebiet_id == "waldsee" and not fortschritt_erfuellt("waldsee_besucht"):
		fortschritt_setzen("waldsee_besucht", true)
	EventBus.gebiet_gewechselt.emit(gebiet_id)
	return true


func fortschritt_erfuellt(schluessel: String) -> bool:
	if schluessel == "":
		return true
	var fortschritt: Variant = daten.get("fortschritt", {})
	if typeof(fortschritt) != TYPE_DICTIONARY:
		return false
	return bool((fortschritt as Dictionary).get(schluessel, false))


func fortschritt_setzen(schluessel: String, wert: bool = true) -> void:
	if schluessel == "":
		return
	if typeof(daten.get("fortschritt")) != TYPE_DICTIONARY:
		daten["fortschritt"] = FORTSCHRITT_STANDARD.duplicate()
	daten["fortschritt"][schluessel] = wert
	EventBus.fortschritt_geaendert.emit(schluessel)


func ist_gebiet_freigeschaltet(gebiet_id: String) -> bool:
	var gebiete: Variant = daten["freigeschaltet"].get("gebiete", [])
	return typeof(gebiete) == TYPE_ARRAY and gebiete.has(gebiet_id)


func gebiet_freischalten(gebiet_id: String) -> bool:
	if gebiet_id == "" or ist_gebiet_freigeschaltet(gebiet_id):
		return false
	var gebiete: Array = daten["freigeschaltet"]["gebiete"]
	gebiete.append(gebiet_id)
	return true


func quest_abgeschlossen(quest_id: String) -> bool:
	var quests: Variant = daten["freigeschaltet"].get("quests", [])
	return typeof(quests) == TYPE_ARRAY and quests.has(quest_id)


func quest_freischalten(quest_id: String) -> bool:
	if quest_id == "" or quest_abgeschlossen(quest_id):
		return false
	daten["freigeschaltet"]["quests"].append(quest_id)
	return true


# --- Runs, Sammelplaetze, besuchte Gebiete (Runde 4) -------------------------

func runs_daten() -> Dictionary:
	var laufend: Variant = daten.get("runs", {})
	if typeof(laufend) != TYPE_DICTIONARY:
		return {"gesamt": 0, "beste_runde": 0, "beste_punkte": 0}
	return {
		"gesamt": int(laufend.get("gesamt", 0)),
		"beste_runde": int(laufend.get("beste_runde", 0)),
		"beste_punkte": int(laufend.get("beste_punkte", 0)),
	}


## Trägt einen beendeten Run ein (Anzahl + Bestwerte). Meldet EventBus.runs_geaendert.
func run_eintragen(runde: int, punkte: int) -> void:
	if typeof(daten.get("runs")) != TYPE_DICTIONARY:
		daten["runs"] = {"gesamt": 0, "beste_runde": 0, "beste_punkte": 0}
	var laufend: Dictionary = daten["runs"]
	laufend["gesamt"] = int(laufend.get("gesamt", 0)) + 1
	laufend["beste_runde"] = maxi(int(laufend.get("beste_runde", 0)), runde)
	laufend["beste_punkte"] = maxi(int(laufend.get("beste_punkte", 0)), punkte)
	EventBus.runs_geaendert.emit()


## Schreibt eine Run-Beute dem Spielstand gut (nur bekannte Ressourcen-IDs, nur positive Mengen).
func beute_gutschreiben(beute: Dictionary) -> void:
	for roh_id: Variant in beute.keys():
		var id: String = str(roh_id)
		if not RESSOURCEN_BASIS.has(id):
			continue
		var menge: float = float(beute[roh_id])
		if menge > 0.0:
			ressource_addieren(id, menge)


## Kopie aller Sammelplatz-Zuweisungen: {spot_id: [tier_id, ...]}.
func sammelplaetze() -> Dictionary:
	var ergebnis: Dictionary = {}
	for spot: String in SAMMELPLAETZE:
		ergebnis[spot] = sammelplatz_tiere(spot)
	return ergebnis


func sammelplatz_tiere(spot_id: String) -> Array:
	if not SAMMELPLAETZE.has(spot_id):
		return []
	var plaetze: Variant = daten.get("sammelplaetze", {})
	if typeof(plaetze) != TYPE_DICTIONARY or typeof((plaetze as Dictionary).get(spot_id)) != TYPE_ARRAY:
		return []
	return ((plaetze as Dictionary)[spot_id] as Array).duplicate()


## Setzt die Tiere eines Sammelplatzes (max. SAMMEL_MAX_TIERE). Ein Tier sammelt immer nur an einem Ort:
## es wird vorher aus allen anderen Plätzen entfernt. false bei ungültigem Ort, unbekanntem Tier,
## Doppelung in der Liste oder zu vielen Tieren.
func sammelplatz_tiere_setzen(spot_id: String, tier_ids: Array) -> bool:
	if not SAMMELPLAETZE.has(spot_id):
		return false
	var neu: Array = []
	for eintrag: Variant in tier_ids:
		var id: String = str(eintrag)
		if id == "" or neu.has(id) or not tier_besitzen(id):
			return false
		neu.append(id)
	if neu.size() > SAMMEL_MAX_TIERE:
		return false
	if typeof(daten.get("sammelplaetze")) != TYPE_DICTIONARY:
		daten["sammelplaetze"] = {"holzfaellerlager": [], "erzmine": [], "steinbruch": []}
	for spot: String in SAMMELPLAETZE:
		if typeof(daten["sammelplaetze"].get(spot)) != TYPE_ARRAY:
			daten["sammelplaetze"][spot] = []
		if spot != spot_id:
			var rest: Array = []
			for vorhanden: Variant in daten["sammelplaetze"][spot]:
				if not neu.has(str(vorhanden)):
					rest.append(str(vorhanden))
			daten["sammelplaetze"][spot] = rest
	daten["sammelplaetze"][spot_id] = neu
	EventBus.sammelplaetze_geaendert.emit()
	return true


func gebiete_besucht() -> Array:
	var besucht: Variant = daten.get("gebiete_besucht", [])
	if typeof(besucht) != TYPE_ARRAY:
		return []
	return (besucht as Array).duplicate()


func gebiet_besucht(gebiet_id: String) -> bool:
	return gebiete_besucht().has(gebiet_id)


func _gebiet_als_besucht_markieren(gebiet_id: String) -> void:
	if gebiet_id == "" or not GEBIETE_BASIS.has(gebiet_id):
		return
	if typeof(daten.get("gebiete_besucht")) != TYPE_ARRAY:
		daten["gebiete_besucht"] = []
	if not daten["gebiete_besucht"].has(gebiet_id):
		daten["gebiete_besucht"].append(gebiet_id)
		EventBus.fortschritt_geaendert.emit("gebiet:" + gebiet_id)


# --- Offline ----------------------------------------------------------------

## Merkt sich die beim Laden gutgeschriebenen Offline-Sekunden (Anzeige/Speicherung).
func offline_gutschreiben(sekunden: int) -> void:
	letzter_offline_gewinn_sekunden = maxi(0, sekunden)


# --- Intern -----------------------------------------------------------------

func _standard_daten(jetzt: int) -> Dictionary:
	var ressourcen: Dictionary = {}
	for ressource_id: String in RESSOURCEN_BASIS:
		ressourcen[ressource_id] = 0.0
	return {
		"save_version": SAVE_VERSION,
		"gebiet": "hof",
		"ressourcen": ressourcen,
		"tiere": {},
		"gebaeude": [],
		"deko": [],
		"wege": [],
		"fortschritt": FORTSCHRITT_STANDARD.duplicate(),
		"runs": {"gesamt": 0, "beste_runde": 0, "beste_punkte": 0},
		"sammelplaetze": {"holzfaellerlager": [], "erzmine": [], "steinbruch": []},
		"gebiete_besucht": ["hof"],
		"freigeschaltet": {"gebiete": GEBIETE_BASIS.duplicate(), "quests": []},
		"zuletzt_gesehen_utc": jetzt,
		"uhr_marke_utc": jetzt,
		"statistik": {"spielzeit_sekunden": 0.0, "tiere_gesamt": 0},
	}


func _zusammenfuehren(ziel: Dictionary, quelle: Dictionary) -> void:
	for schluessel: Variant in quelle.keys():
		var wert: Variant = quelle[schluessel]
		if (
			ziel.has(schluessel)
			and typeof(ziel[schluessel]) == TYPE_DICTIONARY
			and typeof(wert) == TYPE_DICTIONARY
		):
			_zusammenfuehren(ziel[schluessel], wert)
		else:
			ziel[schluessel] = wert


func _standardwerte_nachtragen(ziel: Dictionary) -> void:
	# Ressourcen, Tiere und Gebäude nach einem alten oder unvollständigen Stand absichern.
	if typeof(ziel.get("ressourcen")) != TYPE_DICTIONARY:
		ziel["ressourcen"] = {}
	for ressource_id: String in RESSOURCEN_BASIS:
		if not ziel["ressourcen"].has(ressource_id):
			ziel["ressourcen"][ressource_id] = 0.0
	if typeof(ziel.get("tiere")) != TYPE_DICTIONARY:
		ziel["tiere"] = {}
	for tier_id: Variant in ziel["tiere"].keys():
		var tier: Variant = ziel["tiere"][tier_id]
		if typeof(tier) != TYPE_DICTIONARY:
			ziel["tiere"].erase(tier_id)
			continue
		# Runde 5: alte Spielstaende mit drei Slots bekommen den vierten Slot "hals" automatisch dazu.
		if typeof(tier.get("accessoires")) != TYPE_DICTIONARY:
			tier["accessoires"] = {}
		for slot: String in ACCESSOIRE_SLOTS:
			if not tier["accessoires"].has(slot):
				tier["accessoires"][slot] = ""
	if typeof(ziel.get("gebaeude")) != TYPE_ARRAY:
		ziel["gebaeude"] = []
	if typeof(ziel.get("deko")) != TYPE_ARRAY:
		ziel["deko"] = []
	if typeof(ziel.get("wege")) != TYPE_ARRAY:
		ziel["wege"] = []
	# Fortschritt (Runde 3): fehlende Flags mit Standard auffüllen.
	if typeof(ziel.get("fortschritt")) != TYPE_DICTIONARY:
		ziel["fortschritt"] = FORTSCHRITT_STANDARD.duplicate()
	else:
		for schluessel: String in FORTSCHRITT_STANDARD.keys():
			if not ziel["fortschritt"].has(schluessel):
				ziel["fortschritt"][schluessel] = FORTSCHRITT_STANDARD[schluessel]
	# Wer im alten Spielstand gerade im Waldsee steht, hat ihn bereits besucht.
	if str(ziel.get("gebiet", "")) == "waldsee":
		ziel["fortschritt"]["waldsee_besucht"] = true
	if typeof(ziel.get("freigeschaltet")) != TYPE_DICTIONARY:
		ziel["freigeschaltet"] = {}
	if typeof(ziel["freigeschaltet"].get("gebiete")) != TYPE_ARRAY:
		ziel["freigeschaltet"]["gebiete"] = GEBIETE_BASIS.duplicate()
	else:
		# Alte Spielstände kennen neue Gebiete nicht: bekannte IDs behalten, fehlende Basis-Gebiete ergänzen.
		var bekannte: Array = []
		for eintrag: Variant in ziel["freigeschaltet"]["gebiete"]:
			if typeof(eintrag) == TYPE_STRING and GEBIETE_BASIS.has(eintrag) and not bekannte.has(eintrag):
				bekannte.append(eintrag)
		for eintrag: String in GEBIETE_BASIS:
			if not bekannte.has(eintrag):
				bekannte.append(eintrag)
		ziel["freigeschaltet"]["gebiete"] = bekannte
	if typeof(ziel["freigeschaltet"].get("quests")) != TYPE_ARRAY:
		ziel["freigeschaltet"]["quests"] = []
	# Altes oder unbekanntes aktuelles Gebiet (z. B. "wildpfad") auf den Hof umstellen.
	if not GEBIETE_BASIS.has(str(ziel.get("gebiet", ""))):
		ziel["gebiet"] = "hof"
	# Runs (Runde 4): Zähler mit Standard auffüllen.
	if typeof(ziel.get("runs")) != TYPE_DICTIONARY:
		ziel["runs"] = {"gesamt": 0, "beste_runde": 0, "beste_punkte": 0}
	else:
		for schluessel: String in ["gesamt", "beste_runde", "beste_punkte"]:
			if not ziel["runs"].has(schluessel):
				ziel["runs"][schluessel] = 0
	# Besuchte Gebiete: nur gültige IDs, ohne Doppel, aktuelles Gebiet zählt als besucht.
	if typeof(ziel.get("gebiete_besucht")) != TYPE_ARRAY:
		ziel["gebiete_besucht"] = []
	else:
		var besucht: Array = []
		for eintrag: Variant in ziel["gebiete_besucht"]:
			if typeof(eintrag) == TYPE_STRING and GEBIETE_BASIS.has(eintrag) and not besucht.has(eintrag):
				besucht.append(eintrag)
		ziel["gebiete_besucht"] = besucht
	if not ziel["gebiete_besucht"].has(str(ziel["gebiet"])):
		ziel["gebiete_besucht"].append(str(ziel["gebiet"]))
	# Sammelplätze: nur eigene Tiere, höchstens SAMMEL_MAX_TIERE je Spot, jedes Tier nur an einem Ort.
	if typeof(ziel.get("sammelplaetze")) != TYPE_DICTIONARY:
		ziel["sammelplaetze"] = {"holzfaellerlager": [], "erzmine": [], "steinbruch": []}
	else:
		var gesehen: Array = []
		var besitz: Variant = ziel.get("tiere", {})
		for spot: String in SAMMELPLAETZE:
			var sauber: Array = []
			var roh: Variant = ziel["sammelplaetze"].get(spot, [])
			if typeof(roh) == TYPE_ARRAY:
				for eintrag: Variant in roh:
					var id: String = str(eintrag)
					if id == "" or sauber.size() >= SAMMEL_MAX_TIERE or gesehen.has(id):
						continue
					if typeof(besitz) != TYPE_DICTIONARY or not (besitz as Dictionary).has(id):
						continue
					sauber.append(id)
					gesehen.append(id)
			ziel["sammelplaetze"][spot] = sauber
	if typeof(ziel.get("statistik")) != TYPE_DICTIONARY:
		ziel["statistik"] = {"spielzeit_sekunden": 0.0, "tiere_gesamt": ziel["tiere"].size()}


func _naechste_weg_nummer(typ: String) -> int:
	var hoechste: int = 0
	var praefix: String = "weg_%s_" % typ
	for eintrag: Variant in daten.get("wege", []):
		if typeof(eintrag) != TYPE_DICTIONARY:
			continue
		var id: String = str(eintrag.get("instanz_id", ""))
		if id.begins_with(praefix):
			var zahl: String = id.substr(praefix.length())
			if zahl.is_valid_int():
				hoechste = maxi(hoechste, int(zahl))
	return hoechste + 1


func _naechste_instanz_nummer(typ: String) -> int:
	var hoechste: int = 0
	var praefix: String = typ + "_"
	for eintrag: Variant in daten["gebaeude"]:
		if typeof(eintrag) != TYPE_DICTIONARY:
			continue
		var id: String = str(eintrag.get("instanz_id", ""))
		if id.begins_with(praefix):
			var zahl: String = id.substr(praefix.length())
			if zahl.is_valid_int():
				hoechste = maxi(hoechste, int(zahl))
	return hoechste + 1
