extends RefCounted
## Tests für core/zeitquelle.gd (Agent 6).

var pruefer

const T: int = 1_700_000_000

# --- offline_berechnen ------------------------------------------------------

func test_null_differenz() -> void:
	var e: Dictionary = Zeitquelle.offline_berechnen(T, T, T)
	pruefer.pruefe_gleich(int(e["sekunden"]), 0, "0 Differenz ergibt 0 Sekunden")
	pruefer.pruefe_gleich(int(e["neue_marke_utc"]), T, "Marke bleibt bei 0 Differenz")
	pruefer.pruefe_falsch(bool(e["uhr_zurueckgedreht"]), "keine Uhr-Rückwärtsdrehung bei 0 Differenz")


func test_normale_dauer() -> void:
	var e: Dictionary = Zeitquelle.offline_berechnen(T + 3600, T, T)
	pruefer.pruefe_gleich(int(e["sekunden"]), 3600, "1 Stunde Abwesenheit ergibt 3600 Sekunden")
	pruefer.pruefe_gleich(int(e["neue_marke_utc"]), T + 3600, "Marke rückt auf die aktuelle Zeit vor")
	pruefer.pruefe_falsch(bool(e["uhr_zurueckgedreht"]), "normale Dauer ist keine Rückwärtsdrehung")


func test_cap_standard_12_stunden() -> void:
	var e: Dictionary = Zeitquelle.offline_berechnen(T + 30 * 3600, T, T)
	pruefer.pruefe_gleich(int(e["sekunden"]), 12 * 3600, "30 h Abwesenheit werden auf 12 h begrenzt")
	pruefer.pruefe_gleich(Zeitquelle.STANDARD_CAP_SEKUNDEN, 43200, "Standard-Cap ist 12 h = 43200 s")
	pruefer.pruefe_gleich(int(e["neue_marke_utc"]), T + 30 * 3600, "Marke steht danach auf der aktuellen Zeit")


func test_eigener_cap() -> void:
	var e: Dictionary = Zeitquelle.offline_berechnen(T + 100, T, T, 60)
	pruefer.pruefe_gleich(int(e["sekunden"]), 60, "eigener Cap 60 begrenzt 100 s auf 60 s")


func test_cap_null_oder_negativ_ergibt_null() -> void:
	var e0: Dictionary = Zeitquelle.offline_berechnen(T + 500, T, T, 0)
	pruefer.pruefe_gleich(int(e0["sekunden"]), 0, "Cap 0 ergibt 0 Sekunden")
	var en: Dictionary = Zeitquelle.offline_berechnen(T + 500, T, T, -10)
	pruefer.pruefe_gleich(int(en["sekunden"]), 0, "negativer Cap ergibt 0 Sekunden")


func test_uhr_zurueck_ergibt_null_und_marke_bleibt() -> void:
	var e: Dictionary = Zeitquelle.offline_berechnen(T - 3600, T, T)
	pruefer.pruefe_gleich(int(e["sekunden"]), 0, "Uhr 1 Stunde zurück ergibt 0 Sekunden")
	pruefer.pruefe_gleich(int(e["neue_marke_utc"]), T, "Marke wird nicht gesenkt")
	pruefer.pruefe_wahr(bool(e["uhr_zurueckgedreht"]), "Uhr 1 Stunde zurück wird erkannt")


func test_toleranz_kleine_rueckwaertsabweichung() -> void:
	var innerhalb: Dictionary = Zeitquelle.offline_berechnen(T - 120, T, T)
	pruefer.pruefe_gleich(int(innerhalb["sekunden"]), 0, "120 s zurück ergibt 0 Sekunden")
	pruefer.pruefe_falsch(bool(innerhalb["uhr_zurueckgedreht"]), "120 s zurück gelten noch als Uhrkorrektur")
	var knapp: Dictionary = Zeitquelle.offline_berechnen(T - 119, T, T)
	pruefer.pruefe_falsch(bool(knapp["uhr_zurueckgedreht"]), "119 s zurück gelten als Uhrkorrektur")
	var ausserhalb: Dictionary = Zeitquelle.offline_berechnen(T - 121, T, T)
	pruefer.pruefe_wahr(bool(ausserhalb["uhr_zurueckgedreht"]), "121 s zurück gelten als Rückwärtsdrehung")
	pruefer.pruefe_gleich(int(ausserhalb["sekunden"]), 0, "auch 121 s zurück ergeben 0 Sekunden")
	pruefer.pruefe_gleich(int(ausserhalb["neue_marke_utc"]), T, "Marke bleibt auch bei 121 s Rückstand")


func test_marke_nie_gesenkt() -> void:
	# uhr_marke_utc liegt über zuletzt_gesehen_utc: die höhere Marke gilt.
	var e: Dictionary = Zeitquelle.offline_berechnen(T + 100, T, T + 500)
	pruefer.pruefe_gleich(int(e["sekunden"]), 0, "Zeit unter der Marke ergibt 0 Sekunden")
	pruefer.pruefe_gleich(int(e["neue_marke_utc"]), T + 500, "höhere Marke bleibt erhalten")
	# zuletzt_gesehen_utc liegt über uhr_marke_utc: auch dann wird nichts gesenkt.
	var e2: Dictionary = Zeitquelle.offline_berechnen(T + 150, T + 100, T)
	pruefer.pruefe_gleich(int(e2["sekunden"]), 50, "Differenz zählt ab der höheren der beiden Marken")
	pruefer.pruefe_gleich(int(e2["neue_marke_utc"]), T + 150, "Marke steigt auf die aktuelle Zeit")


func test_erneutes_berechnen_gibt_nichts_doppelt() -> void:
	var erst: Dictionary = Zeitquelle.offline_berechnen(T + 3600, T, T)
	var marke: int = int(erst["neue_marke_utc"])
	var zweit: Dictionary = Zeitquelle.offline_berechnen(T + 3600, marke, marke)
	pruefer.pruefe_gleich(int(erst["sekunden"]), 3600, "erste Berechnung liefert 3600 s")
	pruefer.pruefe_gleich(int(zweit["sekunden"]), 0, "zweite Berechnung mit gleicher Zeit liefert 0 s")
