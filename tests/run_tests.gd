extends SceneTree
## Test-Runner für Farming Fighters (Agent 6).
## Aufruf: godot --headless --path . --script res://tests/run_tests.gd
## Exit-Code 0 = alle Tests grün, 1 = mindestens ein Fehler.
##
## Hinweis: Im --script-Modus startet Godot KEINE Autoloads. Der Runner hängt
## EventBus, GameState und SaveManager selbst unter root, bevor Tests laufen.
## (Vorher einmal "godot --headless --path . --import" ausführen, damit der
## class_name-Cache für Zeitquelle und Datenlader existiert.)
##
## Testdateien: res://tests/test_*.gd und res://data/pruefungen/test_*.gd,
## jeweils "extends RefCounted" mit Methoden "test_*() -> void".
## Jede Testklasse deklariert "var pruefer"; der Runner setzt sie vor jedem Test neu.

const TEST_BASIS: String = "res://tests/test_basis.gd"
const TEST_ORDNER: Array[String] = ["res://tests", "res://data/pruefungen"]
const AUSGESCHLOSSEN: Array[String] = ["test_basis.gd", "run_tests.gd"]
const AUTOLOADS: Array[String] = ["EventBus", "GameState", "SaveManager"]

var _fehler: Array[String] = []
var _anzahl_tests: int = 0
var _anzahl_pruefungen: int = 0
var _anzahl_dateien: int = 0
var _autoload_fehler: Array[String] = []
var _erwartete_tests: int = 0


func _initialize() -> void:
	print("=== Farming Fighters – Tests ===")
	_autoloads_einrichten()
	if not _autoload_fehler.is_empty():
		for meldung: String in _autoload_fehler:
			print("FEHLER: " + meldung)
			_fehler.append(meldung)
		print("TESTS_FEHLER %d" % _fehler.size())
		quit(1)
		return
	_tests_ausfuehren()
	quit(1 if _fehler.size() > 0 else 0)


# --- Autoloads selbst einrichten -------------------------------------------

func _autoloads_einrichten() -> void:
	for name: String in AUTOLOADS:
		if root.get_node_or_null(NodePath(name)) != null:
			continue
		var pfad: String = "res://core/%s.gd" % name.to_snake_case()
		var skript: Script = load(pfad) as Script
		if skript == null:
			_autoload_fehler.append("Autoload-Skript nicht ladbar: " + pfad)
			continue
		var instanz: Variant = skript.new()
		if not (instanz is Node):
			_autoload_fehler.append("Autoload-Skript erbt nicht von Node: " + pfad)
			continue
		var knoten: Node = instanz as Node
		knoten.name = name
		root.add_child(knoten)


# --- Tests sammeln und ausführen -------------------------------------------

func _tests_ausfuehren() -> void:
	var basis_skript: Script = load(TEST_BASIS) as Script
	if basis_skript == null:
		_fehler.append("Test-Basis nicht ladbar: " + TEST_BASIS)
		_abschluss()
		return
	var test_dateien: Array[String] = _test_dateien_sammeln()
	if test_dateien.is_empty():
		_fehler.append("Keine Testdateien gefunden in: " + ", ".join(TEST_ORDNER))
	for pfad: String in test_dateien:
		var vorher: int = _anzahl_tests
		_erwartete_tests = 0
		_datei_ausfuehren(pfad, basis_skript)
		# Schutz gegen stille Laufzeitfehler: Wenn eine Datei weniger Tests ausführt als sie hat,
		# ist die Ausführung mittendrin abgebrochen (GDScript hat kein try/catch).
		var ausgefuehrt: int = _anzahl_tests - vorher
		if _erwartete_tests > 0 and ausgefuehrt < _erwartete_tests:
			var meldung: String = "%s: nur %d von %d Tests ausgeführt (Laufzeitfehler in der Datei?)" % [pfad, ausgefuehrt, _erwartete_tests]
			_fehler.append(meldung)
			print("FEHLER " + meldung)
	_abschluss()


func _test_dateien_sammeln() -> Array[String]:
	var ergebnis: Array[String] = []
	for ordner_pfad: String in TEST_ORDNER:
		var ordner: DirAccess = DirAccess.open(ordner_pfad)
		if ordner == null:
			continue
		var namen: PackedStringArray = ordner.get_files()
		namen.sort()
		for dateiname: String in namen:
			if not dateiname.begins_with("test_") or not dateiname.ends_with(".gd"):
				continue
			if AUSGESCHLOSSEN.has(dateiname):
				continue
			var pfad: String = ordner_pfad + "/" + dateiname
			if not ergebnis.has(pfad):
				ergebnis.append(pfad)
	return ergebnis


func _datei_ausfuehren(pfad: String, basis_skript: Script) -> void:
	_anzahl_dateien += 1
	var skript: Script = load(pfad) as Script
	# can_instantiate() faengt Parse-Fehler ab: ein kaputtes GDScript liefert sonst ein Objekt, dessen new()
	# zur Laufzeit abbricht – die Datei wuerde dann still uebersprungen (Runde 4, QA-Befund).
	if skript == null or not skript.can_instantiate():
		_fehler.append("%s: Skript nicht ladbar oder nicht instanziierbar (Parse-Fehler?)" % pfad)
		print("DATEI FEHLER  %s (nicht ladbar)" % pfad)
		return
	var instanz: Variant = skript.new()
	if instanz == null:
		_fehler.append("%s: Testklasse nicht instanziierbar" % pfad)
		print("DATEI FEHLER  %s (nicht instanziierbar)" % pfad)
		return
	var methoden: Array[String] = _test_methoden(instanz)
	if methoden.is_empty():
		_fehler.append("%s: keine test_*-Methoden gefunden" % pfad)
		print("DATEI FEHLER  %s (keine Tests)" % pfad)
		return
	_erwartete_tests = methoden.size()
	for methoden_name: String in methoden:
		var pruefer: Variant = basis_skript.new()
		_anzahl_tests += 1
		if not _hat_eigenschaft(instanz, "pruefer"):
			_fehler.append("%s :: %s: Testklasse hat keine Eigenschaft 'pruefer' (var pruefer fehlt)" % [pfad, methoden_name])
			print("FEHLER %s :: %s (Eigenschaft pruefer fehlt)" % [pfad, methoden_name])
			continue
		instanz.set("pruefer", pruefer)
		instanz.call(methoden_name)
		var pruefungen: int = int(pruefer.get("anzahl_pruefungen"))
		_anzahl_pruefungen += pruefungen
		var fehler_liste: Array = pruefer.get("fehler")
		if pruefungen == 0 and fehler_liste.is_empty():
			_fehler.append("%s :: %s: keine Prüfung gelaufen (Laufzeitfehler in der Testmethode?)" % [pfad, methoden_name])
			print("FEHLER %s :: %s (0 Prüfungen)" % [pfad, methoden_name])
		elif fehler_liste.is_empty():
			print("OK     %s :: %s (%d Prüfungen)" % [pfad, methoden_name, pruefungen])
		else:
			for meldung: Variant in fehler_liste:
				_fehler.append("%s :: %s: %s" % [pfad, methoden_name, str(meldung)])
			print("FEHLER %s :: %s (%d Fehler)" % [pfad, methoden_name, fehler_liste.size()])


func _hat_eigenschaft(instanz: Object, name: String) -> bool:
	for eintrag: Dictionary in instanz.get_property_list():
		if str(eintrag.get("name", "")) == name:
			return true
	return false


func _test_methoden(instanz: Object) -> Array[String]:
	var namen: Array[String] = []
	for eintrag: Dictionary in instanz.get_method_list():
		var name: String = str(eintrag.get("name", ""))
		if name.begins_with("test_") and not namen.has(name):
			namen.append(name)
	namen.sort()
	return namen


func _abschluss() -> void:
	print("")
	for meldung: String in _fehler:
		print("FEHLER: " + meldung)
	print("Dateien: %d · Tests: %d · Prüfungen: %d · Fehler: %d" % [_anzahl_dateien, _anzahl_tests, _anzahl_pruefungen, _fehler.size()])
	if _fehler.is_empty():
		print("TESTS_OK %d" % _anzahl_tests)
	else:
		print("TESTS_FEHLER %d" % _fehler.size())
