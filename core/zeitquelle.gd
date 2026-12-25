class_name Zeitquelle
extends RefCounted
## Eine Quelle für Zeit (Agent 1).
## Innerhalb einer Sitzung: monotone Ticks. Zwischen Sitzungen: UTC-Wanduhr.
## Alle Rechenfunktionen sind statisch und ohne Szene testbar.

## Standard-Deckel für Offline-Zeit in Sekunden (12 Stunden).
const STANDARD_CAP_SEKUNDEN: int = 12 * 60 * 60
## Rückwärtssprünge bis zu dieser Größe gelten als normale Uhrkorrektur.
const TOLERANZ_RUECKWAERTS_SEKUNDEN: int = 120


## Aktuelle UTC-Zeit in Sekunden (Systemuhr, kann der Nutzer verstellen).
static func jetzt_utc() -> int:
	return int(Time.get_unix_time_from_system())


## Monotone Millisekunden seit Programmierstart (nicht über Neustarts hinweg).
static func monotone_ms() -> int:
	return Time.get_ticks_msec()


## Berechnet die anrechenbare Offline-Zeit.
## Regeln:
## - Nur Zeit, die über der höchsten je akzeptierten Uhrzeit (Marke) liegt, zählt.
## - Rückwärts gestellte Uhr liefert 0 Sekunden und senkt die Marke nicht.
## - Die Gutschrift ist auf cap_sekunden begrenzt.
## - Die neue Marke ist die höchste je akzeptierte Uhrzeit.
## Rückgabe: {"sekunden": int, "neue_marke_utc": int, "uhr_zurueckgedreht": bool}
static func offline_berechnen(
	jetzt_utc: int,
	zuletzt_gesehen_utc: int,
	uhr_marke_utc: int,
	cap_sekunden: int = STANDARD_CAP_SEKUNDEN
) -> Dictionary:
	var marke: int = maxi(uhr_marke_utc, zuletzt_gesehen_utc)
	var differenz: int = jetzt_utc - marke
	var zurueck: bool = jetzt_utc < marke - TOLERANZ_RUECKWAERTS_SEKUNDEN
	var sekunden: int = 0
	var neue_marke: int = marke
	if differenz > 0:
		sekunden = mini(differenz, maxi(cap_sekunden, 0))
		neue_marke = maxi(marke, jetzt_utc)
	return {
		"sekunden": sekunden,
		"neue_marke_utc": neue_marke,
		"uhr_zurueckgedreht": zurueck,
	}
