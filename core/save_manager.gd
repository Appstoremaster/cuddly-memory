extends Node
## Speichert und lädt den Spielstand als JSON (Autoload "SaveManager", Agent 1).
## - Versioniert über "save_version" (GameState.SAVE_VERSION)
## - Atomar: erst in eine .tmp-Datei schreiben, dann umbenennen
## - Nur unter user:// oder in Testpfaden
## - Berechnet beim Laden die Offline-Zeit (Cap + High-Water-Mark)

const STANDARD_PFAD: String = "user://spielstand.json"

## Letzte Fehlermeldung ("" = kein Fehler).
var letzter_fehler: String = ""


## Speichert den aktuellen GameState. Gibt true bei Erfolg zurück.
func speichern(pfad: String = STANDARD_PFAD) -> bool:
	letzter_fehler = ""
	var jetzt: int = Zeitquelle.jetzt_utc()
	_zeitstempel_setzen(jetzt)
	GameState.daten["save_version"] = GameState.SAVE_VERSION
	if not _datei_schreiben(pfad, JSON.stringify(GameState.daten, "\t")):
		return false
	EventBus.spielstand_gespeichert.emit()
	return true


## Lädt einen Spielstand. Gibt false zurück, wenn keine Datei da ist oder sie ungültig ist.
## danach: GameState enthält den Stand, GameState.letzter_offline_gewinn_sekunden die Offline-Zeit.
## jetzt_utc < 0 bedeutet: aktuelle Systemzeit verwenden (Tests geben sie fest vor).
func laden(pfad: String = STANDARD_PFAD, jetzt_utc: int = -1) -> bool:
	letzter_fehler = ""
	if not FileAccess.file_exists(pfad):
		letzter_fehler = "Kein Spielstand vorhanden: " + pfad
		return false
	var datei: FileAccess = FileAccess.open(pfad, FileAccess.READ)
	if datei == null:
		letzter_fehler = "Spielstand nicht lesbar: %s (Fehler %d)" % [pfad, FileAccess.get_open_error()]
		push_warning("SaveManager: " + letzter_fehler)
		return false
	var text: String = datei.get_as_text()
	datei.close()
	var geladen: Variant = JSON.parse_string(text)
	if typeof(geladen) != TYPE_DICTIONARY:
		letzter_fehler = "Spielstand ist kein gültiges JSON-Objekt: " + pfad
		push_warning("SaveManager: " + letzter_fehler)
		return false
	GameState.aus_dict(geladen)
	var jetzt: int = jetzt_utc if jetzt_utc >= 0 else Zeitquelle.jetzt_utc()
	var zuletzt: int = int(GameState.daten.get("zuletzt_gesehen_utc", jetzt))
	var marke: int = int(GameState.daten.get("uhr_marke_utc", zuletzt))
	var ergebnis: Dictionary = Zeitquelle.offline_berechnen(jetzt, zuletzt, marke, _cap_sekunden())
	var neue_marke: int = int(ergebnis["neue_marke_utc"])
	GameState.daten["uhr_marke_utc"] = neue_marke
	GameState.daten["zuletzt_gesehen_utc"] = maxi(zuletzt, neue_marke)
	GameState.offline_gutschreiben(int(ergebnis["sekunden"]))
	# Neue Uhr-Marke sofort auf die Datei schreiben. Sonst würde ein zweites Laden derselben
	# Datei (z. B. App-Kill vor dem nächsten Autosave) dieselbe Offline-Zeit noch einmal gutschreiben.
	# Bewusst ohne _zeitstempel_setzen: Es gelten die übergebenen Zeitstempel (auch im Test).
	if not _datei_schreiben(pfad, JSON.stringify(GameState.daten, "\t")):
		push_warning("SaveManager: Uhr-Marke nicht zurückgeschrieben: " + letzter_fehler)
	EventBus.spielstand_geladen.emit()
	return true


func spielstand_existiert(pfad: String = STANDARD_PFAD) -> bool:
	return FileAccess.file_exists(pfad)


## Löscht einen Spielstand (z. B. für Tests oder "Neu starten").
func loeschen(pfad: String = STANDARD_PFAD) -> bool:
	if not FileAccess.file_exists(pfad):
		return true
	return DirAccess.remove_absolute(ProjectSettings.globalize_path(pfad)) == OK


## Nur für Tests: setzt den Zeitstempel des Spielstands fest, ohne zu speichern.
func zeitstempel_fuer_test(zuletzt_gesehen_utc: int, uhr_marke_utc: int) -> void:
	GameState.daten["zuletzt_gesehen_utc"] = zuletzt_gesehen_utc
	GameState.daten["uhr_marke_utc"] = uhr_marke_utc


# --- Intern -----------------------------------------------------------------

## Schreibt Text atomar: erst .tmp, dann umbenennen. Setzt bei Fehler letzter_fehler.
func _datei_schreiben(pfad: String, text: String) -> bool:
	var temp_pfad: String = pfad + ".tmp"
	var datei: FileAccess = FileAccess.open(temp_pfad, FileAccess.WRITE)
	if datei == null:
		letzter_fehler = "Temp-Datei nicht schreibbar: %s (Fehler %d)" % [temp_pfad, FileAccess.get_open_error()]
		push_warning("SaveManager: " + letzter_fehler)
		return false
	datei.store_string(text)
	datei.close()
	var absolut_temp: String = ProjectSettings.globalize_path(temp_pfad)
	var absolut_ziel: String = ProjectSettings.globalize_path(pfad)
	var ziel_ordner: String = absolut_ziel.get_base_dir()
	if not DirAccess.dir_exists_absolute(ziel_ordner):
		DirAccess.make_dir_recursive_absolute(ziel_ordner)
	var fehler: int = DirAccess.rename_absolute(absolut_temp, absolut_ziel)
	if fehler != OK:
		letzter_fehler = "Umbenennen fehlgeschlagen: %d" % fehler
		push_warning("SaveManager: " + letzter_fehler)
		return false
	return true


func _zeitstempel_setzen(jetzt: int) -> void:
	var marke: int = int(GameState.daten.get("uhr_marke_utc", jetzt))
	# Marke nie senken (High-Water-Mark), aber bei normalem Voranschreiten mitziehen.
	GameState.daten["uhr_marke_utc"] = maxi(marke, jetzt)
	GameState.daten["zuletzt_gesehen_utc"] = maxi(int(GameState.daten.get("zuletzt_gesehen_utc", jetzt)), jetzt)


func _cap_sekunden() -> int:
	var kurven: Dictionary = Datenlader.laden("kurven")
	var stunden: float = float(kurven.get("offline_cap_stunden", 12.0))
	return int(maxf(0.0, stunden) * 3600.0)
