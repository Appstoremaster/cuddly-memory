extends RefCounted
## Zugriff auf Tier- und Accessoire-Daten für Agent 4 (Tiere, Accessoires).
## Liest res://data/tiere.json, accessoires.json, items.json und kurven.json über den Datenlader.
## Fehlen Datendateien, liefern die Funktionen freundliche Standardwerte (kein Absturz).
## Grafik: austauschbare PNG-Platzhalter unter res://assets/art/tiere/ bzw. res://assets/art/accessoires/.

const SLOT_NAMEN: Dictionary = {"kopf": "Kopf", "hals": "Hals", "ruecken": "Rücken", "pfote": "Pfote"}
const GEBIET_NAMEN: Dictionary = {
	"hof": "Hof",
	"stadt": "Stadt",
	"kolosseum": "Kolosseum",
	"waldsee": "Waldsee",
	"kreuzung": "Kreuzung",
	"nordpfad": "Nordpfad",
	"sackgasse": "Ressourcenlager",
	"waldlichtung": "Waldlichtung",
	"westland": "Unbenanntes Land",
}
const ROLLE_NAMEN: Dictionary = {
	"sammler": "Sammler",
	"arbeiter": "Arbeiter",
	"kaempfer": "Kämpfer",
	"brut": "Brüter",
	"mix": "Allrounder",
}
const SELTENHEIT_NAMEN: Dictionary = {
	"starter": "Starter",
	"gewoehnlich": "Gewöhnlich",
	"selten": "Selten",
	"episch": "Episch",
}


## Tier-Steckbrief aus res://data/tiere.json ({} wenn keine Daten da sind).
static func steckbrief(tier_id: String) -> Dictionary:
	if tier_id == "":
		return {}
	return Datenlader.eintrag("tiere", "tiere", tier_id)


## Anzeigename: aus den Daten, sonst ein freundlicher Name aus der ID.
static func anzeigename(tier_id: String, steckbrief_daten: Dictionary) -> String:
	var name: String = str(steckbrief_daten.get("name", ""))
	if name != "":
		return name
	return schoener_name(tier_id)


## "ziege" -> "Ziege"
static func schoener_name(id: String) -> String:
	if id == "":
		return "Tier"
	return id.substr(0, 1).to_upper() + id.substr(1).replace("_", " ")


static func rolle_text(rolle: String) -> String:
	return str(ROLLE_NAMEN.get(rolle, "Unbekannt"))


static func seltenheit_text(seltenheit: String) -> String:
	return str(SELTENHEIT_NAMEN.get(seltenheit, "—"))


static func beschreibung(steckbrief_daten: Dictionary) -> String:
	var text: String = str(steckbrief_daten.get("beschreibung", ""))
	if text != "":
		return text
	return "Noch keine Beschreibung eingetragen."


## Arbeit als Dictionary ({} wenn keine Arbeit eingetragen ist).
static func arbeit(steckbrief_daten: Dictionary) -> Dictionary:
	var wert: Variant = steckbrief_daten.get("arbeit", null)
	if typeof(wert) == TYPE_DICTIONARY:
		return wert
	return {}


static func passives(steckbrief_daten: Dictionary) -> Array:
	var wert: Variant = steckbrief_daten.get("passive", [])
	if typeof(wert) == TYPE_ARRAY:
		return wert
	return []


## PNG-Pfad des Tierbildes (austauschbarer Platzhalter, 1:1 ueberschreibbar) mit Fallback.
static func bild_pfad(tier_id: String) -> String:
	var pfad: String = "res://assets/art/tiere/%s.png" % tier_id
	if ResourceLoader.exists(pfad):
		return pfad
	return "res://assets/art/tiere/tier_platzhalter.png"


## Nicht mehr verwendet (Rigs sind gestoppt): bleibt nur als leerer Wert fuer alte Aufrufer.
static func rig_pfad(_steckbrief_daten: Dictionary) -> String:
	return ""


static func accessoires_liste() -> Array:
	return Datenlader.liste("accessoires", "accessoires")


## Accessoire-Eintrag aus res://data/accessoires.json ({} wenn unbekannt oder keine Daten).
static func listeneintrag(accessoire_id: String) -> Dictionary:
	if accessoire_id == "":
		return {}
	return Datenlader.eintrag("accessoires", "accessoires", accessoire_id)


## Accessoires, die in einen Slot passen: Haupt-Slot ("slot") oder Ausweich-Slot ("slot_ausweich").
static func accessoires_fuer_slot(slot: String) -> Array:
	var ergebnis: Array = []
	for eintrag: Variant in accessoires_liste():
		if typeof(eintrag) != TYPE_DICTIONARY:
			continue
		var haupt: String = str(eintrag.get("slot", ""))
		var ausweich: String = str(eintrag.get("slot_ausweich", ""))
		if haupt == slot or ausweich == slot:
			ergebnis.append(eintrag)
	return ergebnis


static func item_name(item_id: String) -> String:
	if item_id == "":
		return "—"
	var eintrag: Dictionary = Datenlader.eintrag("items", "items", item_id)
	var name: String = str(eintrag.get("name", ""))
	if name != "":
		return name
	return schoener_name(item_id)


static func gebiet_name(gebiet_id: String) -> String:
	return str(GEBIET_NAMEN.get(gebiet_id, schoener_name(gebiet_id)))


## Name eines Arbeitsorts: Gebiet oder Gebäudetyp (aus data/gebaeude.json, sonst schöne ID).
static func ort_name(ort: String) -> String:
	if ort == "":
		return "—"
	if GEBIET_NAMEN.has(ort):
		return str(GEBIET_NAMEN[ort])
	var gebaeude: Dictionary = Datenlader.eintrag("gebaeude", "gebaeude", ort)
	var name: String = str(gebaeude.get("name", ""))
	if name != "":
		return name
	return schoener_name(ort)


static func _kurve_zuneigung() -> Dictionary:
	var kurven: Dictionary = Datenlader.laden("kurven")
	var wert: Variant = kurven.get("zuneigung", {})
	if typeof(wert) == TYPE_DICTIONARY:
		return wert
	return {}


static func zuneigung_max() -> int:
	return int(_kurve_zuneigung().get("max", 100))


static func zuneigung_pro_streicheln() -> int:
	return int(_kurve_zuneigung().get("xp_pro_streicheln", 2))


static func zuneigung_pro_fuettern() -> int:
	return int(_kurve_zuneigung().get("xp_pro_fuettern", 5))
