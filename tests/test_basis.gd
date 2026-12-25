extends RefCounted
## Kleines Test-Framework für Farming Fighters (Agent 6).
## Wird vom Runner (tests/run_tests.gd) als Eigenschaft "pruefer" in jede Testklasse gesetzt.
## Testklassen deklarieren:  var pruefer   und Methoden  test_*() -> void.
## Kein class_name, damit der Runner die Datei direkt laden kann.

## Alle Fehlermeldungen dieses Testlaufs.
var fehler: Array[String] = []
## Anzahl der durchgeführten Prüfungen.
var anzahl_pruefungen: int = 0


## Prüft, ob bedingung wahr ist. Gibt das Ergebnis zurück.
func pruefe_wahr(bedingung: bool, meldung: String) -> bool:
	anzahl_pruefungen += 1
	if not bedingung:
		fehler.append(meldung)
		return false
	return true


## Prüft, ob bedingung falsch ist.
func pruefe_falsch(bedingung: bool, meldung: String) -> bool:
	return pruefe_wahr(not bedingung, meldung)


## Prüft, ob ist gleich soll ist (Vergleich über ==, Zahlen int/float zählen als gleich).
func pruefe_gleich(ist: Variant, soll: Variant, meldung: String) -> bool:
	anzahl_pruefungen += 1
	if not _gleich(ist, soll):
		fehler.append("%s (ist: %s, soll: %s)" % [meldung, _text(ist), _text(soll)])
		return false
	return true


## Prüft, ob ist nicht gleich soll ist.
func pruefe_nicht_gleich(ist: Variant, soll: Variant, meldung: String) -> bool:
	anzahl_pruefungen += 1
	if _gleich(ist, soll):
		fehler.append("%s (ist unerwartet: %s)" % [meldung, _text(ist)])
		return false
	return true


## Prüft, ob ist innerhalb der Toleranz bei soll liegt.
func pruefe_nahe(ist: float, soll: float, toleranz: float, meldung: String) -> bool:
	anzahl_pruefungen += 1
	if absf(ist - soll) > toleranz:
		fehler.append("%s (ist: %s, soll: %s ± %s)" % [meldung, str(ist), str(soll), str(toleranz)])
		return false
	return true


## Anzahl der Fehler dieses Testlaufs.
func fehler_zaehler() -> int:
	return fehler.size()


# --- Intern -----------------------------------------------------------------

func _gleich(ist: Variant, soll: Variant) -> bool:
	var ist_zahl: bool = typeof(ist) == TYPE_INT or typeof(ist) == TYPE_FLOAT
	var soll_zahl: bool = typeof(soll) == TYPE_INT or typeof(soll) == TYPE_FLOAT
	if ist_zahl and soll_zahl:
		return is_equal_approx(float(ist), float(soll))
	if typeof(ist) == TYPE_ARRAY and typeof(soll) == TYPE_ARRAY:
		var a: Array = ist
		var b: Array = soll
		if a.size() != b.size():
			return false
		for i: int in a.size():
			if not _gleich(a[i], b[i]):
				return false
		return true
	return ist == soll


func _text(wert: Variant) -> String:
	var text: String = str(wert)
	if text.length() > 200:
		text = text.substr(0, 200) + "…"
	return text
