extends "res://scenes/ui/welt_panel.gd"
class_name RunPanel
## Test-Run als Auto-Battler (4 Minuten = 240 s; docs/welt_topologie.md 2.8).
## Tickt in _process über RunAutobattler.tick(delta); schreibt Beute/Punkte einmal gut.
## Schnittstelle: docs/schnittstellen_runs.md 4.

const LOG_ZEILEN: int = 4
const BREITE: float = 800.0

var _battler: Variant = null
var _log: Array[String] = []
var _ergebnis: Dictionary = {}
var _abgeschlossen: bool = false
var _gebiet_text: String = ""
var _timer_label: Label = null
var _stand_label: Label = null
var _gegner_label: Label = null
var _log_label: Label = null
var _ergebnis_label: Label = null
var _aufgeben_knopf: Button = null
var _schliessen_knopf: Button = null


func _inhalt_bauen(eltern: VBoxContainer) -> void:
	_timer_label = _text_label("4:00", 46)
	_timer_label.name = "Timer"
	_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eltern.add_child(_timer_label)
	_stand_label = _text_label("", 21)
	_stand_label.name = "Stand"
	_stand_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eltern.add_child(_stand_label)
	_gegner_label = _text_label("", 21)
	_gegner_label.name = "Gegner"
	_gegner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eltern.add_child(_gegner_label)
	_log_label = _text_label("", 17, true)
	_log_label.name = "Log"
	_log_label.custom_minimum_size = Vector2(0.0, 92.0)
	_log_label.add_theme_color_override("font_color", FARBE_TEXT_WEICH)
	eltern.add_child(_log_label)
	_ergebnis_label = _text_label("", 22, true)
	_ergebnis_label.name = "Ergebnis"
	_ergebnis_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ergebnis_label.add_theme_color_override("font_color", FARBE_TEXT)
	_ergebnis_label.visible = false
	eltern.add_child(_ergebnis_label)
	var reihe: HBoxContainer = HBoxContainer.new()
	reihe.name = "Knoepfe"
	reihe.alignment = BoxContainer.ALIGNMENT_CENTER
	reihe.add_theme_constant_override("separation", 12)
	eltern.add_child(reihe)
	_aufgeben_knopf = _knopf("Aufgeben", Vector2(190.0, 54.0))
	_aufgeben_knopf.name = "Aufgeben"
	_aufgeben_knopf.pressed.connect(aufgeben)
	_aufgeben_knopf.visible = false
	reihe.add_child(_aufgeben_knopf)
	_schliessen_knopf = _knopf("Schließen", Vector2(190.0, 54.0))
	_schliessen_knopf.name = "Schliessen"
	_schliessen_knopf.pressed.connect(schliessen)
	_schliessen_knopf.visible = false
	reihe.add_child(_schliessen_knopf)


## Startet einen Run (1–5 Tiere, Gebiets-ID). true = Run läuft, Panel ist offen.
func starten(tier_ids: Array, gebiet_id: String) -> bool:
	var skript: Script = lade_run_skript()
	if skript == null:
		return false
	var neu: Variant = skript.new()
	if neu == null:
		return false
	var saat: int = int(Time.get_ticks_usec() % 2147483647)
	if not bool(neu.starte(tier_ids, gebiet_id, saat)):
		return false
	_battler = neu
	_log.clear()
	_ergebnis = {}
	_abgeschlossen = false
	_gebiet_text = str(run_gebiet_info(gebiet_id).get("name", gebiet_id.capitalize()))
	_oeffnen_grundlegend("Run · %s" % _gebiet_text, BREITE)
	return true


func ist_beendet() -> bool:
	return _battler != null and bool(_battler.get("beendet"))


func timer_text() -> String:
	if _battler == null:
		return run_format_zeit(0.0)
	return run_format_zeit(float(_battler.get("verbleibend")))


func runde() -> int:
	if _battler == null:
		return 0
	return int(_battler.get("runde"))


## Rückt den Run um sekunden vor (von _process im Spiel und von Prüfskripten aufgerufen).
func fortschritt(sekunden: float) -> void:
	if _battler == null or not ist_offen() or _abgeschlossen:
		return
	if bool(_battler.get("beendet")):
		return
	var ereignisse: Variant = _battler.tick(sekunden)
	if typeof(ereignisse) == TYPE_ARRAY:
		for eintrag: Variant in ereignisse as Array:
			_log.append(str(eintrag))
		while _log.size() > LOG_ZEILEN:
			_log.pop_front()
	if bool(_battler.get("beendet")):
		var ergebnis: Variant = _battler.werte_anwenden(GameState)
		_abschluss(ergebnis)
	else:
		_aktualisieren()


## Bricht den laufenden Run ab (Beute/Punkte bis dahin werden gutgeschrieben).
func aufgeben() -> void:
	if _battler == null or not ist_offen() or _abgeschlossen:
		return
	if bool(_battler.get("beendet")):
		return
	var ergebnis: Variant = _battler.aufgeben(GameState)
	_abschluss(ergebnis)


## Ergebnistext (nur nach Ende): Sieg/Niederlage/Aufgegeben, Runde, Punkte, Beute.
func ergebnis_text() -> String:
	if not ist_beendet():
		return ""
	var daten: Dictionary = _ergebnis
	if daten.is_empty() and _battler != null:
		var roh: Variant = _battler.ergebnis()
		if typeof(roh) == TYPE_DICTIONARY:
			daten = roh as Dictionary
	var sieg: bool = bool(daten.get("sieg", false))
	var aufgegeben: bool = bool(daten.get("aufgegeben", false))
	var runde_wert: int = int(daten.get("runde", 0))
	var besiegte: int = int(daten.get("besiegte", 0))
	var punkte: int = int(daten.get("punkte", 0))
	var kopf: String = ""
	if aufgegeben:
		kopf = "Aufgegeben in Runde %d" % runde_wert
	elif sieg:
		kopf = "Sieg! %d Runden geschafft" % besiegte
	else:
		kopf = "Niederlage in Runde %d · %d Gegner besiegt" % [runde_wert, besiegte]
	var text: String = "%s\n%d Punkte" % [kopf, punkte]
	var teile: Array[String] = []
	var beute: Variant = daten.get("beute", {})
	if typeof(beute) == TYPE_DICTIONARY:
		for res_id: String in ["holz", "erz", "stein", "gold"]:
			var menge: float = float((beute as Dictionary).get(res_id, 0.0))
			if menge > 0.0:
				teile.append("%s %s" % [komma1(menge), ressourcen_name(res_id)])
	if not teile.is_empty():
		text += "\nBeute: " + " · ".join(teile)
	return text


func _process(delta: float) -> void:
	if _battler == null or _abgeschlossen or not ist_offen():
		return
	if bool(_battler.get("beendet")):
		return
	fortschritt(delta)


func _abschluss(ergebnis: Variant) -> void:
	if _abgeschlossen:
		return
	_abgeschlossen = true
	if typeof(ergebnis) == TYPE_DICTIONARY and not (ergebnis as Dictionary).is_empty():
		_ergebnis = ergebnis as Dictionary
	elif _battler != null:
		var roh: Variant = _battler.ergebnis()
		if typeof(roh) == TYPE_DICTIONARY:
			_ergebnis = roh as Dictionary
	if automatisch_speichern:
		SaveManager.speichern()
	_aktualisieren()


## Während der Run läuft, schließen X/Escape/Zurück nicht (nur „Aufgeben“ beendet ihn).
func _bei_schliessen_anfrage() -> void:
	if ist_offen() and not ist_beendet():
		return
	schliessen()


func _aktualisieren() -> void:
	if not _gebaut or _timer_label == null:
		return
	if _battler == null:
		_timer_label.text = run_format_zeit(0.0)
		_stand_label.text = ""
		_gegner_label.text = ""
		_log_label.text = ""
		_ergebnis_label.visible = false
		_aufgeben_knopf.visible = false
		_schliessen_knopf.visible = false
		return
	var beendet: bool = bool(_battler.get("beendet"))
	_titel_label.text = "Run · %s" % _gebiet_text
	_timer_label.text = "Ende" if beendet else timer_text()
	var team_hp: float = maxf(0.0, float(_battler.get("team_hp")))
	var team_max: float = maxf(0.0, float(_battler.get("team_hp_max")))
	var runde_text: String = "Runde %d" % int(_battler.get("runde"))
	if beendet:
		runde_text = "Besiegt: %d" % int(_battler.get("besiegte"))
	_stand_label.text = "%s · Team-HP %d/%d" % [runde_text, int(ceil(team_hp)), int(round(team_max))]
	var art_wert: Variant = _battler.get("gegner_art")
	var art: String = str(art_wert) if art_wert != null else "normal"
	var art_text: String = ""
	if art == "miniboss":
		art_text = " (Miniboss)"
	elif art == "boss":
		art_text = " (Boss)"
	var gegner_hp: float = maxf(0.0, float(_battler.get("gegner_hp")))
	var gegner_max: float = maxf(0.0, float(_battler.get("gegner_hp_max")))
	var gegner_name_wert: Variant = _battler.get("gegner_name")
	var gegner_name: String = str(gegner_name_wert) if gegner_name_wert != null else ""
	_gegner_label.text = "Gegner: %s%s · HP %d/%d" % [gegner_name, art_text, int(ceil(gegner_hp)), int(round(gegner_max))]
	_log_label.text = "\n".join(_log)
	var zeige_ergebnis: bool = beendet and _abgeschlossen
	_ergebnis_label.visible = zeige_ergebnis
	_ergebnis_label.text = ergebnis_text() if zeige_ergebnis else ""
	_aufgeben_knopf.visible = not beendet
	_schliessen_knopf.visible = zeige_ergebnis
