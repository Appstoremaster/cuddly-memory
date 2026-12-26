class_name RunAutobattler
extends RefCounted
## Auto-Battler-Test-Run für Runde 4 (4 Minuten = 240 s, Rundentakt alle 3 s → 80 Takte;
## Runde = 1-basierte Gegner-Nummer, Miniboss jeder 5., Boss jeder 10. Gegner).
## Deterministisch über einen Seed, ohne UI und ohne Szenen-Zugriff.
## Konfiguration: data/runs.json (Gebiete mit Beute-/Punktefaktor), Tier-Werte aus data/tiere.json
## (kampf.basis_angriff, kampf.basis_leben). Schnittstelle: docs/schnittstellen_runs.md.

const DAUER_SEKUNDEN: float = 240.0
const MAX_TIERE: int = 5
const RUNDEN_SEKUNDEN: float = 3.0
const MINIBOSS_ALLE: int = 5
const BOSS_ALLE: int = 10
const RUNS_PFAD: String = "res://data/runs.json"
const TIERE_PFAD: String = "res://data/tiere.json"
const EPS: float = 0.0001

const RESSOURCEN: Array[String] = ["holz", "erz", "stein", "gold"]
const BEUTE_BASIS: Dictionary = {"holz": 1.0, "erz": 1.0, "stein": 1.0, "gold": 0.5}
const PUNKTE_BASIS: float = 10.0
const TEAM_SKALIERUNG: float = 0.03
## Balancing (Abweichung vom Schnittstellen-Entwurf, siehe Bericht): Gegner-Rückschlag
## (2.0 + runde * 0.3) statt (6.0 + runde * 0.8), damit ein 5-Tier-Team den 240-s-Lauf gewinnen kann.
const GEGNER_ANGRIFF_BASIS: float = 2.0
const GEGNER_ANGRIFF_PRO_RUNDE: float = 0.3
const MINIBOSS_FAKTOR: float = 1.5
const BOSS_FAKTOR: float = 2.2
const BEUTE_MINIBOSS: float = 2.0
const BEUTE_BOSS: float = 4.0
const GEGNER_NAMEN: Array[String] = ["Wildschwein", "Dachs", "Wolf", "Schlange", "Igel", "Krähe", "Waschbär"]
const MINIBOSS_NAME: String = "Alpha-Wolf"
const BOSS_NAME: String = "Waldtroll"

const FALLBACK_GEBIETE: Array = [
	{
		"id": "waldlichtung",
		"name": "Waldlichtung",
		"beschreibung": "Ausgewogen.",
		"beute_faktor": {"holz": 1.0, "erz": 1.0, "stein": 1.0, "gold": 1.0},
		"punkte_faktor": 1.0,
	},
	{
		"id": "kreuzung",
		"name": "Wald-Kreuzung",
		"beschreibung": "Mehr Begegnungen, mehr Punkte.",
		"beute_faktor": {"holz": 0.8, "erz": 0.8, "stein": 0.8, "gold": 1.2},
		"punkte_faktor": 1.25,
	},
	{
		"id": "sackgasse",
		"name": "Ressourcenlager",
		"beschreibung": "Mehr Rohstoffe.",
		"beute_faktor": {"holz": 1.4, "erz": 1.4, "stein": 1.4, "gold": 0.7},
		"punkte_faktor": 0.9,
	},
]

# --- Laufzustand (von der UI gelesen) ---------------------------------------
var dauer: float = DAUER_SEKUNDEN
var verbleibend: float = DAUER_SEKUNDEN
var gebiet_id: String = ""
var tier_ids: Array = []
## 1-basiert: Nummer des aktuellen Gegners (nach jedem Sieg +1).
var runde: int = 0
var besiegte: int = 0
var team_hp: float = 0.0
var team_hp_max: float = 0.0
var gegner_name: String = ""
var gegner_hp: float = 0.0
var gegner_hp_max: float = 0.0
## "normal" | "miniboss" | "boss"
var gegner_art: String = "normal"
var punkte: int = 0
var beute: Dictionary = {"holz": 0.0, "erz": 0.0, "stein": 0.0, "gold": 0.0}
var beendet: bool = false
var sieg: bool = false
var aufgegeben: bool = false
var letzter_fehler: String = ""
var eingetragen: bool = false

var _gestartet: bool = false
var _runden_zeit: float = 0.0
var _team_angriff: float = 0.0
var _beute_faktor: Dictionary = {"holz": 1.0, "erz": 1.0, "stein": 1.0, "gold": 1.0}
var _punkte_faktor: float = 1.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


# --- Statische Konfiguration -------------------------------------------------

static func gebiete() -> Array:
	var daten: Variant = _lade_json(RUNS_PFAD)
	if typeof(daten) == TYPE_DICTIONARY:
		var roh: Variant = (daten as Dictionary).get("gebiete", [])
		if typeof(roh) == TYPE_ARRAY and not (roh as Array).is_empty():
			var liste: Array = []
			var gesehen: Array = []
			for eintrag: Variant in roh:
				if typeof(eintrag) != TYPE_DICTIONARY:
					continue
				var gebiet: Dictionary = _norm_gebiet(eintrag)
				if str(gebiet["id"]) == "" or gesehen.has(gebiet["id"]):
					continue
				gesehen.append(gebiet["id"])
				liste.append(gebiet)
			if not liste.is_empty():
				return liste
	var fallback: Array = []
	for eintrag: Variant in FALLBACK_GEBIETE:
		if typeof(eintrag) == TYPE_DICTIONARY:
			fallback.append(_norm_gebiet(eintrag))
	return fallback


static func gebiet_info(gebiet_id_wert: String) -> Dictionary:
	for eintrag: Variant in gebiete():
		if typeof(eintrag) == TYPE_DICTIONARY and str((eintrag as Dictionary).get("id", "")) == gebiet_id_wert:
			return (eintrag as Dictionary).duplicate(true)
	return {}


## "M:SS", aufgerundet: 240.0 → "4:00", 59.0 → "0:59", 0.0 → "0:00".
static func format_zeit(sekunden: float) -> String:
	var gesamt: int = int(ceil(maxf(0.0, sekunden)))
	return "%d:%02d" % [gesamt / 60, gesamt % 60]


# --- Laufsteuerung -----------------------------------------------------------

## Startet einen Run. Akzeptiert 1..5 eindeutige, bekannte Tier-IDs und ein Gebiet aus runs.gebiete.
## Gibt false + letzter_fehler zurück, wenn etwas ungültig ist (dann bleibt nichts gestartet).
func starte(neue_tier_ids: Array, neues_gebiet: String, seed: int = 0) -> bool:
	# Erst prüfen, dann zurücksetzen: ein abgelehnter Start lässt einen laufenden Run unangetastet.
	if neue_tier_ids.is_empty():
		letzter_fehler = "Mindestens ein Tier auswählen."
		return false
	if neue_tier_ids.size() > MAX_TIERE:
		letzter_fehler = "Höchstens %d Tiere auswählen." % MAX_TIERE
		return false
	var kampf: Dictionary = _tier_kampf()
	var sauber: Array = []
	var angriff: float = 0.0
	var leben: float = 0.0
	for eintrag: Variant in neue_tier_ids:
		var id: String = str(eintrag)
		if id == "" or sauber.has(id):
			letzter_fehler = "Ungültige oder doppelte Tier-Auswahl."
			return false
		if not kampf.has(id):
			letzter_fehler = "Unbekanntes Tier: %s" % id
			return false
		sauber.append(id)
		angriff += float(kampf[id].get("angriff", 10.0))
		leben += float(kampf[id].get("leben", 100.0))
	var info: Dictionary = gebiet_info(neues_gebiet)
	if info.is_empty():
		letzter_fehler = "Unbekanntes Run-Gebiet: %s" % neues_gebiet
		return false
	# Alles gültig: Zustand zurücksetzen und Runde 1 erzeugen.
	letzter_fehler = ""
	_gestartet = false
	dauer = DAUER_SEKUNDEN
	verbleibend = dauer
	gebiet_id = neues_gebiet
	tier_ids = sauber.duplicate()
	runde = 1
	besiegte = 0
	team_hp_max = maxf(1.0, leben)
	team_hp = team_hp_max
	punkte = 0
	beute = {"holz": 0.0, "erz": 0.0, "stein": 0.0, "gold": 0.0}
	beendet = false
	sieg = false
	aufgegeben = false
	eingetragen = false
	_runden_zeit = 0.0
	_team_angriff = angriff
	_beute_faktor = (info.get("beute_faktor", {}) as Dictionary).duplicate(true)
	_punkte_faktor = float(info.get("punkte_faktor", 1.0))
	_rng = RandomNumberGenerator.new()
	_rng.seed = seed
	_gestartet = true
	_gegner_spawnen(runde)
	return true


## Lässt den Run um delta Sekunden weiterlaufen. Gibt kurze Ereignis-Texte zurück.
## Zerlegt große delta selbstständig in Rundentakte und Timer-Schritte.
func tick(delta: float) -> Array:
	var ereignisse: Array = []
	if not _gestartet or beendet or delta <= 0.0 or not is_finite(delta):
		return ereignisse
	var rest: float = delta
	while rest > 0.000001 and not beendet:
		if RUNDEN_SEKUNDEN - _runden_zeit <= EPS:
			_runden_zeit = 0.0
			_runde_kaempfen(ereignisse)
			continue
		if verbleibend <= EPS:
			_timer_ende(ereignisse)
			break
		var schritt: float = minf(rest, minf(RUNDEN_SEKUNDEN - _runden_zeit, verbleibend))
		if schritt <= 0.0:
			break
		_runden_zeit += schritt
		verbleibend -= schritt
		rest -= schritt
		if _runden_zeit >= RUNDEN_SEKUNDEN - EPS:
			_runden_zeit = 0.0
			_runde_kaempfen(ereignisse)
		if beendet:
			break
		if verbleibend <= EPS:
			_timer_ende(ereignisse)
			break
	return ereignisse


## Kopie des Ergebnisses (auch während des Laufs lesbar).
func ergebnis() -> Dictionary:
	return {
		"beendet": beendet,
		"sieg": sieg,
		"aufgegeben": aufgegeben,
		"runde": runde,
		"besiegte": besiegte,
		"punkte": punkte,
		"beute": beute.duplicate(true),
		"gebiet_id": gebiet_id,
		"tier_ids": tier_ids.duplicate(),
		"dauer": dauer,
		"verbleibend": verbleibend,
	}


## Schreibt Beute und Run-Eintrag genau einmal in den Spielstand (game_state = GameState oder Stub).
## Vor beendet oder bei erneutem Aufruf: leeres Dictionary, keine Buchung.
func werte_anwenden(game_state: Object) -> Dictionary:
	if not _gestartet or not beendet or eingetragen or game_state == null:
		return {}
	if not game_state.has_method("beute_gutschreiben") or not game_state.has_method("run_eintragen"):
		return {}
	eingetragen = true
	game_state.beute_gutschreiben(beute.duplicate(true))
	game_state.run_eintragen(besiegte, punkte)
	return ergebnis()


## Bricht den Run ab (Niederlage) und schreibt die bis dahin gesammelten Werte einmal gut.
func aufgeben(game_state: Object) -> Dictionary:
	if not _gestartet:
		return {}
	if beendet:
		if not eingetragen:
			return werte_anwenden(game_state)
		return ergebnis()
	beendet = true
	sieg = false
	aufgegeben = true
	_runden_zeit = 0.0
	return werte_anwenden(game_state)


# --- Intern ------------------------------------------------------------------

func _timer_ende(ereignisse: Array) -> void:
	verbleibend = 0.0
	if beendet:
		return
	beendet = true
	sieg = true
	ereignisse.append("Zeit abgelaufen – das Team hält durch!")


func _gegner_spawnen(runde_nummer: int) -> void:
	var art: String = "normal"
	if runde_nummer % BOSS_ALLE == 0:
		art = "boss"
	elif runde_nummer % MINIBOSS_ALLE == 0:
		art = "miniboss"
	gegner_art = art
	if art == "boss":
		gegner_name = BOSS_NAME
		gegner_hp_max = 220.0 + float(runde_nummer) * 14.0
	elif art == "miniboss":
		gegner_name = MINIBOSS_NAME
		gegner_hp_max = 110.0 + float(runde_nummer) * 10.0
	else:
		var index: int = _rng.randi_range(0, GEGNER_NAMEN.size() - 1)
		gegner_name = GEGNER_NAMEN[index]
		gegner_hp_max = 40.0 + float(runde_nummer) * 8.0
	gegner_hp = gegner_hp_max


func _gegner_art_text() -> String:
	if gegner_art == "boss":
		return "Boss"
	if gegner_art == "miniboss":
		return "Miniboss"
	return "Gegner"


func _runde_kaempfen(ereignisse: Array) -> void:
	if beendet:
		return
	# Team schlägt zu.
	var skalierung: float = 1.0 + TEAM_SKALIERUNG * float(runde - 1)
	var team_schaden: float = round(_team_angriff * skalierung * _rng.randf_range(0.9, 1.1))
	gegner_hp = maxf(0.0, gegner_hp - team_schaden)
	if gegner_hp <= 0.0:
		var mult: float = 1.0
		if gegner_art == "boss":
			mult = BEUTE_BOSS
		elif gegner_art == "miniboss":
			mult = BEUTE_MINIBOSS
		for res: String in RESSOURCEN:
			var basis: float = float(BEUTE_BASIS.get(res, 0.0))
			var faktor: float = float(_beute_faktor.get(res, 1.0))
			beute[res] = float(beute.get(res, 0.0)) + basis * faktor * mult
		var punkte_gewinn: int = int(floor(PUNKTE_BASIS * _punkte_faktor * mult + 0.0001))
		punkte += punkte_gewinn
		besiegte += 1
		ereignisse.append("Runde %d: %s besiegt (+%d Punkte)" % [runde, gegner_name, punkte_gewinn])
		runde += 1
		_gegner_spawnen(runde)
		if gegner_art != "normal":
			ereignisse.append("Runde %d: %s (%s) erscheint!" % [runde, gegner_name, _gegner_art_text()])
		return
	# Gegner schlägt zurück.
	var angriff_mult: float = 1.0
	if gegner_art == "boss":
		angriff_mult = BOSS_FAKTOR
	elif gegner_art == "miniboss":
		angriff_mult = MINIBOSS_FAKTOR
	var basis_schaden: float = GEGNER_ANGRIFF_BASIS + float(runde) * GEGNER_ANGRIFF_PRO_RUNDE
	var gegner_schaden: float = round(basis_schaden * angriff_mult * _rng.randf_range(0.9, 1.1))
	team_hp = maxf(0.0, team_hp - gegner_schaden)
	ereignisse.append("Runde %d: %s trifft das Team (-%d)" % [runde, gegner_name, int(gegner_schaden)])
	if team_hp <= 0.0:
		team_hp = 0.0
		beendet = true
		sieg = false
		ereignisse.append("Team besiegt – Run beendet in Runde %d." % runde)


static func _norm_gebiet(eintrag: Dictionary) -> Dictionary:
	var id: String = str(eintrag.get("id", ""))
	var bf_roh: Variant = eintrag.get("beute_faktor", {})
	var bf: Dictionary = {}
	for res: String in RESSOURCEN:
		var wert: float = 1.0
		if typeof(bf_roh) == TYPE_DICTIONARY and (bf_roh as Dictionary).has(res):
			wert = maxf(0.0, float((bf_roh as Dictionary)[res]))
		bf[res] = wert
	return {
		"id": id,
		"name": str(eintrag.get("name", id)),
		"beschreibung": str(eintrag.get("beschreibung", "")),
		"beute_faktor": bf,
		"punkte_faktor": maxf(0.0, float(eintrag.get("punkte_faktor", 1.0))),
	}


static func _tier_kampf() -> Dictionary:
	var ergebnis: Dictionary = {}
	var daten: Variant = _lade_json(TIERE_PFAD)
	if typeof(daten) == TYPE_DICTIONARY:
		var roh: Variant = (daten as Dictionary).get("tiere", [])
		if typeof(roh) == TYPE_ARRAY:
			for eintrag: Variant in roh:
				if typeof(eintrag) != TYPE_DICTIONARY:
					continue
				var id: String = str((eintrag as Dictionary).get("id", ""))
				var kampf: Variant = (eintrag as Dictionary).get("kampf", {})
				if id == "" or typeof(kampf) != TYPE_DICTIONARY:
					continue
				ergebnis[id] = {
					"name": str((eintrag as Dictionary).get("name", id)),
					"angriff": maxf(0.0, float((kampf as Dictionary).get("basis_angriff", 10.0))),
					"leben": maxf(1.0, float((kampf as Dictionary).get("basis_leben", 100.0))),
				}
	if not ergebnis.is_empty():
		return ergebnis
	# Notfall-Fallback (nur Starttrio), falls data/tiere.json fehlt.
	return {
		"katze": {"name": "Katze", "angriff": 12.0, "leben": 110.0},
		"ziege": {"name": "Ziege", "angriff": 10.0, "leben": 150.0},
		"ente": {"name": "Ente", "angriff": 9.0, "leben": 85.0},
	}


static func _lade_json(pfad: String) -> Variant:
	if not FileAccess.file_exists(pfad):
		return null
	var datei: FileAccess = FileAccess.open(pfad, FileAccess.READ)
	if datei == null:
		return null
	var inhalt: String = datei.get_as_text()
	datei.close()
	return JSON.parse_string(inhalt)
