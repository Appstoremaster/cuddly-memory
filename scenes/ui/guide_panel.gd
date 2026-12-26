extends "res://scenes/ui/welt_panel.gd"
class_name GuidePanel
## Schild 1 in der Waldlichtung: kompakte Mechanik-Übersicht + Fortschrittsstand (wenig Text).
## Schnittstelle: docs/schnittstellen_runs.md 4.

const TITEL: String = "Guide & Fortschritt"
## Höchstens 4 kurze Mechanik-Zeilen (docs/welt_topologie.md 2.8).
const MECHANIK_ZEILEN: Array[String] = [
	"Tiere: antippen für Infos. Im Ressourcenlager sammeln sie automatisch.",
	"F150 im Hof fährt in die Stadt. Wege und Tore führen zu neuen Gebieten.",
	"Run: 1–5 Tiere, 4:00 Auto-Kampf, Beute kommt automatisch in den Spielstand.",
	"Schilder in der Waldlichtung: dieses Guide-Schild und daneben der Run-Start.",
]
const BREITE: float = 720.0

var _fortschritt_label: Label = null
var _mechanik_zeilen: Array[String] = MECHANIK_ZEILEN.duplicate()


func _inhalt_bauen(eltern: VBoxContainer) -> void:
	for text: String in _mechanik_zeilen:
		var zeile: Label = _text_label(text, 19, true)
		eltern.add_child(zeile)
	var trenner: ColorRect = ColorRect.new()
	trenner.color = Color(0.48, 0.29, 0.16, 0.25)
	trenner.custom_minimum_size = Vector2(0.0, 2.0)
	eltern.add_child(trenner)
	_fortschritt_label = _text_label("", 20, true)
	_fortschritt_label.name = "Fortschritt"
	_fortschritt_label.add_theme_color_override("font_color", FARBE_TEXT_WEICH)
	eltern.add_child(_fortschritt_label)
	var fertig: Button = _knopf("Schließen", Vector2(220.0, 54.0))
	fertig.name = "Fertig"
	fertig.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fertig.pressed.connect(schliessen)
	eltern.add_child(fertig)
	EventBus.runs_geaendert.connect(_bei_daten_geaendert)
	EventBus.fortschritt_geaendert.connect(_bei_fortschritt_geaendert)
	EventBus.spielstand_geladen.connect(_bei_daten_geaendert)


## Öffnet das Guide-Panel (Titel „Guide & Fortschritt“).
func oeffnen() -> void:
	_oeffnen_grundlegend(TITEL, BREITE)


## Angezeigte Textzeilen: die Mechanik-Zeilen (max. 4) plus die Fortschrittszeile.
func text_zeilen() -> Array:
	var zeilen: Array = []
	for text: String in _mechanik_zeilen:
		zeilen.append(text)
	zeilen.append(fortschritt_text())
	return zeilen


## Fortschrittszeile aus dem Spielstand (Gebiete besucht, Tiere, Runs, bester Run).
func fortschritt_text() -> String:
	var gebiete: int = GameState.gebiete_besucht().size()
	var gebiete_gesamt: int = GameState.GEBIETE_BASIS.size()
	var tiere: int = GameState.alle_tiere().size()
	var runs: Dictionary = GameState.runs_daten()
	var gesamt: int = int(runs.get("gesamt", 0))
	var beste_runde: int = int(runs.get("beste_runde", 0))
	var beste_punkte: int = int(runs.get("beste_punkte", 0))
	var zeile: String = "Gebiete %d/%d · Tiere %d · Runs %d" % [gebiete, gebiete_gesamt, tiere, gesamt]
	if gesamt > 0:
		zeile += " · Bester Run: %d Gegner / %d Punkte" % [beste_runde, beste_punkte]
	else:
		zeile += " · Bester Run: 0 Gegner / 0 Punkte"
	return zeile


func _aktualisieren() -> void:
	if _fortschritt_label != null:
		_fortschritt_label.text = fortschritt_text()


func _bei_daten_geaendert() -> void:
	_aktualisieren()


func _bei_fortschritt_geaendert(_schluessel: String) -> void:
	_aktualisieren()
