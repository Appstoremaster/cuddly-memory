extends RefCounted
## Tests für die Welt-Topologie und die PNG-Platzhalter-Pipeline (Runde 3, Agent 6).
## Prüft docs/welt_topologie.md gegen data/*.json, Szenen, PNG-Platzhalter und den Spielcode.
## Statische Prüfungen lesen Dateien direkt (FileAccess) und brauchen keine externen Werkzeuge.

var pruefer

## Sollwerte aus docs/welt_topologie.md (Abschnitt 2, Runde 3).
const TOPOLOGIE_GROESSEN: Dictionary = {
	"hof": Vector2(3200, 2000),
	"stadt": Vector2(3200, 1800),
	"kolosseum": Vector2(1600, 1000),
	"waldsee": Vector2(2400, 1400),
	"westland": Vector2(1920, 1080),
	"kreuzung": Vector2(1920, 1080),
	"sackgasse": Vector2(1920, 1080),
	"waldlichtung": Vector2(1600, 1000),
}
## Kamera-Start laut Topologie-Doku (Runde 3) für die umgebauten Gebiete: [x, y].
const KAMERA_START_SOLL: Dictionary = {
	"hof": [900, 1100],
	"stadt": [1600, 900],
	"waldsee": [1150, 760],
	"westland": [1200, 760],
}
## Erwartete Ausgänge laut Topologie-Doku: [ziel, anker_x, anker_y, seite, art].
const AUSGAENGE_SOLL: Dictionary = {
	"hof": [
		["stadt", 150, 1200, "links", "f150"],
		["kreuzung", 3030, 1080, "rechts", "tor"],
		["", 1600, 1960, "unten", "tor"],
	],
	"stadt": [
		["westland", 70, 960, "links", "tor"],
		["hof", 3140, 1460, "rechts", "f150"],
		["waldsee", 880, 1720, "unten", "tor"],
		["kolosseum", 1460, 100, "oben", "tor"],
	],
	"kolosseum": [
		["stadt", 800, 960, "unten", "tor"],
	],
	"waldsee": [
		["stadt", 2220, 80, "rechts", "tor"],
	],
	"westland": [
		["stadt", 1840, 960, "rechts", "tor"],
	],
	"kreuzung": [
		["hof", 90, 600, "links", "tor"],
		["waldlichtung", 1830, 600, "rechts", "tor"],
		["sackgasse", 900, 1010, "unten", "tor"],
		["", 900, 70, "oben", "tor"],
	],
	"sackgasse": [
		["kreuzung", 1760, 90, "rechts", "tor"],
	],
	"waldlichtung": [
		["kreuzung", 90, 820, "links", "tor"],
	],
}
## Tor-Sperren laut Topologie-Doku (Runde 3): "gebiet→ziel" → Fortschritts-Schlüssel.
const ERWARTETE_SPERREN: Dictionary = {
	"stadt→kolosseum": "waldsee_besucht",
}
const ALTE_IDS: Array[String] = ["wildpfad", "bergwerk", "lichtung"]
const SEITEN: Array[String] = ["links", "rechts", "oben", "unten", "tor"]
const ZAUN_MAX_ALPHA: float = 0.551


func test_gebiete_vollstaendig_und_groessen() -> void:
	var gebiete: Array = Datenlader.liste("gebiete", "gebiete")
	pruefer.pruefe_gleich(gebiete.size(), 8, "acht Gebiete in data/gebiete.json")
	pruefer.pruefe_gleich(str(Datenlader.laden("gebiete").get("start_gebiet", "")), "hof", "Startgebiet ist hof")
	var ids: Dictionary = {}
	for g_v: Variant in gebiete:
		var g: Dictionary = g_v as Dictionary
		var id: String = str(g.get("id", ""))
		ids[id] = true
		if not pruefer.pruefe_wahr(TOPOLOGIE_GROESSEN.has(id), "Gebiet '%s' ist in der Topologie-Doku definiert" % id):
			continue
		pruefer.pruefe_wahr(str(g.get("name", "")) != "", "Gebiet '%s' hat einen Namen" % id)
		pruefer.pruefe_wahr(str(g.get("beschreibung", "")).length() >= 10, "Gebiet '%s' hat eine Beschreibung" % id)
		var soll: Vector2 = TOPOLOGIE_GROESSEN[id]
		var groesse: Variant = g.get("groesse_px", [])
		var ist: Vector2 = Vector2(-1.0, -1.0)
		if typeof(groesse) == TYPE_ARRAY and (groesse as Array).size() >= 2:
			ist = Vector2(float((groesse as Array)[0]), float((groesse as Array)[1]))
		pruefer.pruefe_wahr(ist.distance_to(soll) <= 0.01, "Größe von '%s' ist %s (ist %s)" % [id, str(soll), str(ist)])
		var szene: String = str(g.get("szene", ""))
		pruefer.pruefe_gleich(szene, "res://scenes/world/%s.tscn" % id, "Szenenpfad von '%s'" % id)
		pruefer.pruefe_wahr(ResourceLoader.exists(szene), "Szene existiert: " + szene)
		var ks: Variant = g.get("kamera_start", null)
		if pruefer.pruefe_wahr(typeof(ks) == TYPE_ARRAY and (ks as Array).size() >= 2, "kamera_start von '%s' ist ein Punkt" % id):
			var kx: float = float((ks as Array)[0])
			var ky: float = float((ks as Array)[1])
			pruefer.pruefe_wahr(kx >= 0.0 and kx <= soll.x and ky >= 0.0 and ky <= soll.y, "kamera_start von '%s' liegt in der Welt (%s)" % [id, str(Vector2(kx, ky))])
			if KAMERA_START_SOLL.has(id):
				var ksoll: Array = KAMERA_START_SOLL[id]
				pruefer.pruefe_wahr(is_equal_approx(kx, float(ksoll[0])) and is_equal_approx(ky, float(ksoll[1])), "kamera_start von '%s' ist %s (ist %s)" % [id, str(ksoll), str(Vector2(kx, ky))])
	for id2: String in TOPOLOGIE_GROESSEN.keys():
		pruefer.pruefe_wahr(ids.has(id2), "Gebiet '%s' fehlt in data/gebiete.json" % id2)
	pruefer.pruefe_gleich(str(Datenlader.eintrag("gebiete", "gebiete", "westland").get("name", "")), "Unbenanntes Land", "westland heißt im Spiel 'Unbenanntes Land'")
	pruefer.pruefe_wahr(str(Datenlader.eintrag("gebiete", "gebiete", "stadt").get("name", "")) == "Stadt", "stadt heißt 'Stadt'")
	pruefer.pruefe_gleich(str(Datenlader.eintrag("gebiete", "gebiete", "sackgasse").get("name", "")), "Waldlager", "sackgasse heißt im Spiel 'Waldlager'")
	for alt: String in ALTE_IDS:
		pruefer.pruefe_falsch(ids.has(alt), "altes Gebiet '%s' ist nicht mehr in data/gebiete.json" % alt)
		pruefer.pruefe_falsch(ResourceLoader.exists("res://scenes/world/%s.tscn" % alt), "alte Szene scenes/world/%s.tscn ist gelöscht" % alt)


func test_ausgaenge_und_anker_stimmen_mit_topologie() -> void:
	var index: Dictionary = _gebiete_index()
	for gebiet_id: String in AUSGAENGE_SOLL.keys():
		if not pruefer.pruefe_wahr(index.has(gebiet_id), "Gebiet '%s' vorhanden" % gebiet_id):
			continue
		var gebiet: Dictionary = index[gebiet_id]
		var soll_liste: Array = AUSGAENGE_SOLL[gebiet_id]
		var ist_liste: Array = _ausgaenge_von(gebiet)
		pruefer.pruefe_gleich(ist_liste.size(), soll_liste.size(), "Anzahl Ausgänge von '%s'" % gebiet_id)
		var groesse: Vector2 = TOPOLOGIE_GROESSEN[gebiet_id]
		for a_v: Variant in ist_liste:
			var a: Dictionary = a_v as Dictionary
			var ziel: String = str(a.get("ziel", ""))
			pruefer.pruefe_wahr(SEITEN.has(str(a.get("seite", ""))), "Ausgang %s→'%s' hat gültige Seite (ist '%s')" % [gebiet_id, ziel, str(a.get("seite", ""))])
			pruefer.pruefe_wahr(str(a.get("label", "")) != "", "Ausgang %s→'%s' hat ein Label" % [gebiet_id, ziel])
			pruefer.pruefe_wahr(str(a.get("quest", "x")) == "", "Ausgang %s→'%s' ist im Prototyp nicht per Quest gesperrt" % [gebiet_id, ziel])
			pruefer.pruefe_wahr(["tor", "f150"].has(str(a.get("art", ""))), "Ausgang %s→'%s' hat art tor oder f150 (ist '%s')" % [gebiet_id, ziel, str(a.get("art", ""))])
			pruefer.pruefe_wahr(typeof(a.get("sperre")) == TYPE_STRING, "Ausgang %s→'%s' hat das Feld sperre" % [gebiet_id, ziel])
			pruefer.pruefe_wahr(typeof(a.get("hinweis_gesperrt")) == TYPE_STRING, "Ausgang %s→'%s' hat das Feld hinweis_gesperrt" % [gebiet_id, ziel])
			var sperre_ist: String = str(a.get("sperre", ""))
			var sperre_soll: String = str(ERWARTETE_SPERREN.get("%s→%s" % [gebiet_id, ziel], ""))
			pruefer.pruefe_gleich(sperre_ist, sperre_soll, "Sperre von %s→'%s'" % [gebiet_id, ziel])
			if sperre_ist != "":
				var hg: String = str(a.get("hinweis_gesperrt", ""))
				pruefer.pruefe_wahr(hg.length() >= 10 and hg.length() <= 140, "gesperrter Ausgang %s→'%s' hat einen kurzen Hinweis (%d Zeichen)" % [gebiet_id, ziel, hg.length()])
			else:
				pruefer.pruefe_gleich(str(a.get("hinweis_gesperrt", "")), "", "offener Ausgang %s→'%s' hat keinen Sperr-Hinweis" % [gebiet_id, ziel])
			var anker_v: Variant = a.get("anker", null)
			if pruefer.pruefe_wahr(typeof(anker_v) == TYPE_ARRAY and (anker_v as Array).size() >= 2, "Ausgang %s→'%s' hat einen Anker" % [gebiet_id, ziel]):
				var ax: float = float((anker_v as Array)[0])
				var ay: float = float((anker_v as Array)[1])
				pruefer.pruefe_wahr(ax >= 0.0 and ax <= groesse.x and ay >= 0.0 and ay <= groesse.y, "Anker %s→'%s' liegt in der Welt (%s)" % [gebiet_id, ziel, str(Vector2(ax, ay))])
			if ziel == "":
				pruefer.pruefe_wahr(str(a.get("hinweis", "")).length() >= 10, "Ausgang %s (leeres Ziel) hat einen Hinweis" % gebiet_id)
		for soll_v: Variant in soll_liste:
			var soll: Array = soll_v as Array
			var ziel_soll: String = str(soll[0])
			var treffer: Dictionary = _finde_ausgang(gebiet, ziel_soll)
			if not pruefer.pruefe_wahr(not treffer.is_empty(), "Ausgang %s→'%s' existiert" % [gebiet_id, ziel_soll]):
				continue
			pruefer.pruefe_gleich(str(treffer.get("seite", "")), str(soll[3]), "Seite von %s→'%s'" % [gebiet_id, ziel_soll])
			pruefer.pruefe_gleich(str(treffer.get("art", "")), str(soll[4]), "art von %s→'%s'" % [gebiet_id, ziel_soll])
			var anker: Variant = treffer.get("anker", [])
			var ok_anker: bool = typeof(anker) == TYPE_ARRAY and (anker as Array).size() >= 2 and is_equal_approx(float((anker as Array)[0]), float(soll[1])) and is_equal_approx(float((anker as Array)[1]), float(soll[2]))
			pruefer.pruefe_wahr(ok_anker, "Anker %s→'%s' ist [%d, %d] (ist %s)" % [gebiet_id, ziel_soll, int(soll[1]), int(soll[2]), str(anker)])


func test_verbindungen_beidseitig_und_f150() -> void:
	var index: Dictionary = _gebiete_index()
	var f150_liste: Array = []
	for gebiet_id_v: Variant in index.keys():
		var gebiet_id: String = str(gebiet_id_v)
		var gebiet: Dictionary = index[gebiet_id]
		for a_v: Variant in _ausgaenge_von(gebiet):
			var a: Dictionary = a_v as Dictionary
			var ziel: String = str(a.get("ziel", ""))
			if ziel == "":
				continue
			pruefer.pruefe_wahr(index.has(ziel), "Ziel '%s' von '%s' existiert als Gebiet" % [ziel, gebiet_id])
			pruefer.pruefe_nicht_gleich(ziel, gebiet_id, "Ausgang von '%s' führt nicht auf sich selbst" % gebiet_id)
			if index.has(ziel):
				var gegen: Dictionary = _finde_ausgang(index[ziel], gebiet_id)
				pruefer.pruefe_wahr(not gegen.is_empty(), "Gegenrichtung %s→%s existiert" % [ziel, gebiet_id])
			if str(a.get("art", "")) == "f150":
				f150_liste.append("%s→%s" % [gebiet_id, ziel])
	f150_liste.sort()
	pruefer.pruefe_gleich(f150_liste, ["hof→stadt", "stadt→hof"], "F150 fährt nur zwischen Hof und Stadt")
	# Erreichbarkeit ab Hof (alle Quest-Felder sind im Prototyp leer).
	var gesehen: Dictionary = {"hof": true}
	var offen: Array = ["hof"]
	while not offen.is_empty():
		var akt: String = str(offen.pop_back())
		if not index.has(akt):
			continue
		for a2_v: Variant in _ausgaenge_von(index[akt]):
			var ziel2: String = str((a2_v as Dictionary).get("ziel", ""))
			if ziel2 != "" and not gesehen.has(ziel2):
				gesehen[ziel2] = true
				offen.append(ziel2)
	pruefer.pruefe_gleich(gesehen.size(), index.size(), "alle Gebiete sind ab Hof über Ausgänge erreichbar")
	for ziel3_v: Variant in index.keys():
		pruefer.pruefe_wahr(gesehen.has(str(ziel3_v)), "Gebiet '%s' ist ab Hof erreichbar" % str(ziel3_v))
	# Runde 3: Genau eine Tor-Sperre (Stadt→Kolosseum). Der Schlüssel ist aufhebbar, weil der Waldsee ohne Sperre
	# erreichbar ist; ohne gesperrte Ausgänge bleibt das Kolosseum zu.
	var sperren_gefunden: int = 0
	for gid_v: Variant in index.keys():
		for a3_v: Variant in _ausgaenge_von(index[str(gid_v)]):
			if str((a3_v as Dictionary).get("sperre", "")) != "":
				sperren_gefunden += 1
	pruefer.pruefe_gleich(sperren_gefunden, ERWARTETE_SPERREN.size(), "genau eine Tor-Sperre im Prototyp")
	var ohne_gesperrte: Dictionary = _erreichbar(index, true)
	pruefer.pruefe_wahr(ohne_gesperrte.has("waldsee"), "Waldsee ist ohne Sperre ab Hof erreichbar (Sperre aufhebbar)")
	pruefer.pruefe_falsch(ohne_gesperrte.has("kolosseum"), "Kolosseum ist gesperrt, solange waldsee_besucht fehlt")
	var mit_gesperrten: Dictionary = _erreichbar(index, false)
	pruefer.pruefe_wahr(mit_gesperrten.has("kolosseum"), "Kolosseum ist über das Stadt-Nordtor erreichbar")
	pruefer.pruefe_wahr(mit_gesperrten.has("westland"), "Unbenanntes Land ist über das Stadt-Westtor erreichbar")


func test_keine_alten_gebiets_ids_in_daten() -> void:
	var gueltig: Dictionary = {}
	for id: String in TOPOLOGIE_GROESSEN.keys():
		gueltig[id] = true
	for datei: String in ["gebiete", "quellen", "tiere", "kurven", "items", "accessoires", "rezepte"]:
		var pfad: String = "res://data/%s.json" % datei
		var text: String = FileAccess.get_file_as_string(pfad)
		pruefer.pruefe_wahr(text.length() > 0, "Datendatei lesbar: data/%s.json" % datei)
		for alt: String in ALTE_IDS:
			pruefer.pruefe_falsch(text.contains("\"%s\"" % alt), "data/%s.json enthält keine alte Gebiets-ID \"%s\"" % [datei, alt])
	var quellen: Array = Datenlader.liste("quellen", "quellen")
	pruefer.pruefe_wahr(quellen.size() >= 16, "mindestens 16 Quellen (ist %d)" % quellen.size())
	for q_v: Variant in quellen:
		var q: Dictionary = q_v as Dictionary
		pruefer.pruefe_wahr(gueltig.has(str(q.get("gebiet", ""))), "Quelle '%s' nutzt ein gültiges Gebiet (ist '%s')" % [str(q.get("id", "")), str(q.get("gebiet", ""))])
	var tiere: Array = Datenlader.liste("tiere", "tiere")
	pruefer.pruefe_gleich(tiere.size(), 16, "16 Tierarten")
	for t_v: Variant in tiere:
		var t: Dictionary = t_v as Dictionary
		var tid: String = str(t.get("id", ""))
		var tg: String = str(t.get("gebiet", ""))
		pruefer.pruefe_wahr(tg == "ueberall" or gueltig.has(tg), "Tier '%s' hat ein gültiges Gebiet (ist '%s')" % [tid, tg])
		var arbeit: Variant = t.get("arbeit")
		if typeof(arbeit) == TYPE_DICTIONARY:
			var ort: String = str((arbeit as Dictionary).get("arbeitsort", ""))
			pruefer.pruefe_wahr(ort == "" or ort == "ueberall" or gueltig.has(ort), "Arbeitsort von '%s' ist gültig (ist '%s')" % [tid, ort])


func test_gebaeude_grafik_ist_png_mit_passender_groesse() -> void:
	var gebaeude: Array = Datenlader.liste("gebaeude", "gebaeude")
	pruefer.pruefe_gleich(gebaeude.size(), 23, "23 Gebäude/Deko-Einträge in data/gebaeude.json")
	var ids: Dictionary = {}
	for g_v: Variant in gebaeude:
		var g: Dictionary = g_v as Dictionary
		var id: String = str(g.get("id", ""))
		ids[id] = true
		pruefer.pruefe_wahr(TOPOLOGIE_GROESSEN.has(str(g.get("gebiet", ""))), "Gebäude '%s' hat ein gültiges Gebiet (ist '%s')" % [id, str(g.get("gebiet", ""))])
		pruefer.pruefe_wahr(str(g.get("name", "")) != "", "Gebäude '%s' hat einen Namen" % id)
		var grafik: String = str(g.get("grafik", ""))
		pruefer.pruefe_wahr(grafik.begins_with("res://assets/art/") and grafik.ends_with(".png"), "grafik von '%s' ist ein PNG-Pfad (ist '%s')" % [id, grafik])
		pruefer.pruefe_falsch(grafik.contains(".tscn") or grafik.contains(".gd"), "grafik von '%s' ist keine Szene und kein Skript" % id)
		pruefer.pruefe_wahr(_ist_png(grafik), "PNG-Platzhalter existiert und ist ein PNG: " + grafik)
		var groesse: Variant = g.get("groesse_px", [])
		if pruefer.pruefe_wahr(typeof(groesse) == TYPE_ARRAY and (groesse as Array).size() >= 2, "groesse_px von '%s' ist ein Paar" % id):
			var gw: int = int((groesse as Array)[0])
			var gh: int = int((groesse as Array)[1])
			pruefer.pruefe_gleich(_png_groesse(grafik), Vector2i(gw, gh), "PNG-Größe von '%s' passt zu groesse_px" % id)
	for pflicht: String in ["farmhaus", "stall", "lager", "rathaus", "ausstatter", "eierladen", "kolosseum", "holzfaellerlager", "erzmine", "steinbruch", "speerwache", "runstein", "brunnen", "kolosseum_fern", "wachen_gekreuzt", "angelplatz", "tanne"]:
		pruefer.pruefe_wahr(ids.has(pflicht), "Gebäude-ID '%s' vorhanden" % pflicht)
	for neu_id: String in ["kolosseum_fern", "wachen_gekreuzt", "angelplatz", "tanne"]:
		var neu: Dictionary = Datenlader.eintrag("gebaeude", "gebaeude", neu_id)
		pruefer.pruefe_gleich(str(neu.get("kategorie", "")), "deko", "%s ist Deko" % neu_id)
		pruefer.pruefe_gleich(str(neu.get("platzierbar", true)), "false", "%s ist nicht frei platzierbar" % neu_id)
		pruefer.pruefe_gleich(str(neu.get("grafik", "")), "res://assets/art/deko/%s.png" % neu_id, "%s nutzt deko/%s.png" % [neu_id, neu_id])
	pruefer.pruefe_gleich(str(Datenlader.eintrag("gebaeude", "gebaeude", "wachen_gekreuzt").get("gebiet", "")), "stadt", "wachen_gekreuzt gehört zur Stadt")
	pruefer.pruefe_gleich(str(Datenlader.eintrag("gebaeude", "gebaeude", "kolosseum_fern").get("gebiet", "")), "stadt", "kolosseum_fern gehört zur Stadt")
	pruefer.pruefe_gleich(str(Datenlader.eintrag("gebaeude", "gebaeude", "angelplatz").get("gebiet", "")), "waldsee", "angelplatz gehört zum Waldsee")
	pruefer.pruefe_gleich(str(Datenlader.eintrag("gebaeude", "gebaeude", "tanne").get("gebiet", "")), "waldsee", "tanne gehört zum Waldsee")
	pruefer.pruefe_gleich(str(Datenlader.eintrag("gebaeude", "gebaeude", "brunnen").get("gebiet", "")), "hof", "brunnen ist Hof-Deko (nicht Waldsee)")
	for g2_v: Variant in gebaeude:
		var g2: Dictionary = g2_v as Dictionary
		pruefer.pruefe_falsch(str(g2.get("gebiet", "")) == "waldsee" and str(g2.get("grafik", "")).ends_with("/brunnen.png"), "kein Brunnen-Eintrag im Waldsee (Gebäude '%s')" % str(g2.get("id", "")))
	var ausstatter: Dictionary = Datenlader.eintrag("gebaeude", "gebaeude", "ausstatter")
	pruefer.pruefe_gleich(str(ausstatter.get("name", "")), "Ausrüstungsladen", "ausstatter heißt im Spiel 'Ausrüstungsladen'")
	var eierladen: Dictionary = Datenlader.eintrag("gebaeude", "gebaeude", "eierladen")
	pruefer.pruefe_gleich(str(eierladen.get("gebiet", "")), "stadt", "Eierladen steht in der Stadt")
	pruefer.pruefe_gleich(str(eierladen.get("grafik", "")), "res://assets/art/gebaeude/eierladen.png", "Eierladen nutzt das Eiform-PNG")
	var kolosseum: Dictionary = Datenlader.eintrag("gebaeude", "gebaeude", "kolosseum")
	pruefer.pruefe_gleich(str(kolosseum.get("gebiet", "")), "kolosseum", "Arena liegt im Gebiet kolosseum")


func test_accessoires_ohne_rig_grafik() -> void:
	var liste: Array = Datenlader.liste("accessoires", "accessoires")
	pruefer.pruefe_wahr(liste.size() >= 12, "mindestens 12 Accessoires (ist %d)" % liste.size())
	for a_v: Variant in liste:
		var a: Dictionary = a_v as Dictionary
		var aid: String = str(a.get("id", ""))
		var grafik: String = str(a.get("grafik", ""))
		pruefer.pruefe_falsch(grafik.contains("assets/rigs") or grafik.contains(".tscn") or grafik.contains(".gd") or grafik.contains("comic"), "Accessoire '%s' nutzt keine Rig-/Vektor-Grafik (ist '%s')" % [aid, grafik])
		if grafik != "":
			pruefer.pruefe_wahr(grafik.ends_with(".png") and FileAccess.file_exists(grafik), "Accessoire-Grafik von '%s' ist ein vorhandenes PNG" % aid)
	var acc_png: String = "res://assets/art/accessoires/platzhalter.png"
	pruefer.pruefe_wahr(_ist_png(acc_png), "Accessoire-Platzhalter-PNG existiert")
	pruefer.pruefe_gleich(_png_groesse(acc_png), Vector2i(72, 72), "Accessoire-Platzhalter ist 72×72")


func test_alte_vektor_pipeline_entfernt() -> void:
	for ordner: String in ["res://assets/art/vektor", "res://assets/art/stiltest", "res://assets/rigs"]:
		pruefer.pruefe_falsch(DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(ordner)), "alter Vektor-/Rig-Ordner ist entfernt: " + ordner)
	for datei: String in ["res://assets/art/gebaeude/farmhaus.tscn", "res://assets/art/gebaeude/stall.tscn", "res://assets/art/hof/hof_hintergrund.tscn", "res://assets/art/hof/hof_hintergrund.gd", "res://assets/art/deko/baum_comic.gd", "res://assets/art/gebaeude/gebaeude_comic.gd"]:
		pruefer.pruefe_falsch(FileAccess.file_exists(datei), "alte Vektor-Datei ist entfernt: " + datei)
	for datei2: String in ["res://docs/welt_topologie.md", "res://assets/art/PLATZHALTER.md", "res://docs/stil_leitfaden.md", "res://assets/art/referenz_stil.png"]:
		pruefer.pruefe_wahr(FileAccess.file_exists(datei2), "Datei existiert: " + datei2)
	pruefer.pruefe_gleich(_png_groesse("res://assets/art/referenz_stil.png"), Vector2i(1392, 752), "Stil-Referenz ist 1392×752")
	pruefer.pruefe_wahr(FileAccess.get_file_as_string("res://docs/welt_topologie.md").find("3/4") >= 0, "Topologie-Doku beschreibt die 3/4-Perspektive")
	for tscn: String in _dateien_mit_endung("res://scenes", ".tscn"):
		var inhalt: String = FileAccess.get_file_as_string(tscn)
		for verboten: String in ["type=\"Polygon2D\"", "type=\"Line2D\"", "type=\"Skeleton2D\"", "type=\"Bone2D\""]:
			pruefer.pruefe_falsch(inhalt.contains(verboten), "%s enthält keinen Knoten %s" % [tscn, verboten])
	for kunst: String in _dateien_mit_endung("res://assets/art", ".tscn"):
		pruefer.pruefe_wahr(false, "assets/art enthält keine Szenen mehr: " + kunst)
	pruefer.pruefe_wahr(_dateien_mit_endung("res://assets/art", ".gd").is_empty(), "assets/art enthält keine Skripte mehr")
	var welt_skripte: Array[String] = _dateien_mit_endung("res://scenes/world", ".gd")
	pruefer.pruefe_wahr(welt_skripte.size() >= 3, "Welt-Skripte gefunden (ist %d)" % welt_skripte.size())


func test_spielcode_ohne_polygon_rigs_und_hut() -> void:
	var skripte: Array[String] = []
	for ordner: String in ["res://core", "res://scenes", "res://scripts"]:
		for pfad: String in _dateien_mit_endung(ordner, ".gd"):
			skripte.append(pfad)
	pruefer.pruefe_wahr(skripte.size() >= 10, "Spielskripte gefunden (ist %d)" % skripte.size())
	var geprueft: int = 0
	for pfad2: String in skripte:
		var dateiname: String = pfad2.get_file()
		if dateiname.begins_with("pruefung_") or dateiname.begins_with("vorschau_"):
			continue
		geprueft += 1
		var code: String = _quelltext_ohne_kommentare(pfad2)
		for verboten: String in ["Polygon2D", "Line2D", "Skeleton2D", "Bone2D", "assets/rigs", "assets/art/vektor", "comic_zeichner"]:
			pruefer.pruefe_falsch(code.contains(verboten), "%s nutzt im Code kein '%s'" % [pfad2, verboten])
	pruefer.pruefe_wahr(geprueft >= 8, "Spielskripte statisch geprüft (ist %d)" % geprueft)
	var tier_code: String = _quelltext_ohne_kommentare("res://scripts/animals/tier.gd")
	pruefer.pruefe_falsch(tier_code.contains("strohhut"), "tier.gd enthält keinen Strohhut")
	pruefer.pruefe_falsch(tier_code.contains("Skeleton2D") or tier_code.contains("Bone2D"), "tier.gd enthält keine Skelett-Rigs")
	pruefer.pruefe_wahr(tier_code.contains("res://assets/art/tiere/"), "tier.gd lädt Tier-PNGs aus assets/art/tiere/")
	pruefer.pruefe_wahr(tier_code.contains("tier_platzhalter.png"), "tier.gd nutzt tier_platzhalter.png als Fallback")
	var welt_code: String = _quelltext_ohne_kommentare("res://scenes/world/gebiet_layout.gd")
	pruefer.pruefe_wahr(welt_code.contains("res://assets/art/hintergrund/"), "Welt lädt Hintergrund-PNGs")
	pruefer.pruefe_wahr(welt_code.contains("res://assets/art/wege/weg_"), "Welt lädt Wegkachel-PNGs")
	pruefer.pruefe_wahr(welt_code.contains("res://assets/art/fahrzeuge/f150.png"), "Welt lädt das F150-PNG")
	pruefer.pruefe_falsch(welt_code.contains("Polygon2D") or welt_code.contains("Line2D"), "Welt-Code enthält keine Polygon-Grafik")
	var hud_code: String = _quelltext_ohne_kommentare("res://scenes/ui/hud.gd")
	pruefer.pruefe_falsch(hud_code.contains("Polygon2D") or hud_code.contains("Line2D"), "HUD-Code enthält keine Polygon-Grafik")
	pruefer.pruefe_wahr(hud_code.contains("weg_werkzeug_setzen") or hud_code.contains("weg_werkzeug"), "HUD bedient das Wege-Werkzeug über GameState.weg_werkzeug")


func test_png_platzhalter_groessen() -> void:
	var erwartet: Dictionary = {
		"res://assets/art/tiere/katze.png": Vector2i(140, 120),
		"res://assets/art/tiere/ziege.png": Vector2i(150, 130),
		"res://assets/art/tiere/ente.png": Vector2i(110, 100),
		"res://assets/art/tiere/tier_platzhalter.png": Vector2i(120, 120),
		"res://assets/art/tiere/schatten.png": Vector2i(110, 36),
		"res://assets/art/tiere/hinweis_fressen.png": Vector2i(48, 48),
		"res://assets/art/tiere/hinweis_schlafen.png": Vector2i(48, 48),
		"res://assets/art/tiere/hinweis_spielen.png": Vector2i(48, 48),
		"res://assets/art/tiere/hinweis_arbeiten.png": Vector2i(48, 48),
		"res://assets/art/fahrzeuge/f150.png": Vector2i(260, 120),
		"res://assets/art/deko/tor.png": Vector2i(160, 120),
		"res://assets/art/deko/speerwache.png": Vector2i(110, 180),
		"res://assets/art/deko/runstein.png": Vector2i(160, 140),
		"res://assets/art/deko/brunnen.png": Vector2i(140, 140),
		"res://assets/art/deko/tanne.png": Vector2i(200, 260),
		"res://assets/art/deko/kolosseum_fern.png": Vector2i(320, 190),
		"res://assets/art/deko/wachen_gekreuzt.png": Vector2i(240, 190),
		"res://assets/art/deko/angelplatz.png": Vector2i(140, 80),
		"res://assets/art/hof/zaun_segment.png": Vector2i(192, 96),
		"res://assets/art/wege/weg_gerade.png": Vector2i(96, 96),
		"res://assets/art/wege/weg_kurve.png": Vector2i(96, 96),
		"res://assets/art/wege/weg_kreuzung.png": Vector2i(96, 96),
		"res://assets/art/wege/weg_ende.png": Vector2i(96, 96),
	}
	for pfad: String in erwartet.keys():
		pruefer.pruefe_gleich(_png_groesse(pfad), erwartet[pfad], "PNG-Platzhalter %s hat die Sollgröße" % pfad)
	for id: String in TOPOLOGIE_GROESSEN.keys():
		var bg: String = "res://assets/art/hintergrund/%s.png" % id
		var soll: Vector2 = TOPOLOGIE_GROESSEN[id]
		pruefer.pruefe_gleich(_png_groesse(bg), Vector2i(int(soll.x), int(soll.y)), "Hintergrund-PNG %s hat die Weltgröße" % id)
	# Runde 3: 48 Platzhalter-PNGs unter assets/art (ohne die Stil-Referenz referenz_stil.png).
	var anzahl: int = 0
	for p: String in _dateien_mit_endung("res://assets/art", ".png"):
		if not p.ends_with("/referenz_stil.png"):
			anzahl += 1
	pruefer.pruefe_gleich(anzahl, 48, "48 Platzhalter-PNGs unter assets/art (ohne Stil-Referenz)")


func test_runde3_stadt_waldsee_westland() -> void:
	var stadt: Dictionary = Datenlader.eintrag("gebiete", "gebiete", "stadt")
	pruefer.pruefe_gleich(str(stadt.get("name", "")), "Stadt", "Stadt heißt 'Stadt'")
	pruefer.pruefe_gleich(AUSGAENGE_SOLL["stadt"].size(), 4, "Stadt hat vier Ausgänge (Westland, Hof, Waldsee, Kolosseum)")
	pruefer.pruefe_falsch(_finde_ausgang(stadt, "").size() > 0, "Stadt hat keinen leeren Hinweis-Ausgang mehr")
	var west_ausgang: Dictionary = _finde_ausgang(stadt, "westland")
	pruefer.pruefe_gleich(str(west_ausgang.get("sperre", "")), "", "Stadt→Westland ist offen")
	var sued_ausgang: Dictionary = _finde_ausgang(stadt, "waldsee")
	pruefer.pruefe_gleich(str(sued_ausgang.get("sperre", "")), "", "Stadt→Waldsee ist offen")
	var nord_ausgang: Dictionary = _finde_ausgang(stadt, "kolosseum")
	pruefer.pruefe_gleich(str(nord_ausgang.get("sperre", "")), "waldsee_besucht", "Stadt→Kolosseum ist an waldsee_besucht gebunden")
	pruefer.pruefe_wahr(str(nord_ausgang.get("hinweis_gesperrt", "")).length() >= 10, "Stadt→Kolosseum hat einen kurzen Sperr-Hinweis")
	var waldsee: Dictionary = Datenlader.eintrag("gebiete", "gebiete", "waldsee")
	var besonderheiten: Variant = waldsee.get("besonderheiten", [])
	pruefer.pruefe_wahr(typeof(besonderheiten) == TYPE_ARRAY, "Waldsee hat eine besonderheiten-Liste")
	if typeof(besonderheiten) == TYPE_ARRAY:
		var bs: Array = besonderheiten as Array
		pruefer.pruefe_falsch(bs.has("brunnen"), "Waldsee hat keinen Brunnen in den Besonderheiten")
		for pflicht: String in ["grosser_see", "teich", "fluss", "angelplatz"]:
			pruefer.pruefe_wahr(bs.has(pflicht), "Waldsee-Besonderheit '%s' vorhanden" % pflicht)
	var westland: Dictionary = Datenlader.eintrag("gebiete", "gebiete", "westland")
	pruefer.pruefe_gleich(str(westland.get("name", "")), "Unbenanntes Land", "westland heißt 'Unbenanntes Land'")
	pruefer.pruefe_gleich(_finde_ausgang(westland, "stadt").size() > 0, true, "Unbenanntes Land führt zurück zur Stadt")
	pruefer.pruefe_gleich(str(_finde_ausgang(westland, "stadt").get("sperre", "")), "", "Rückweg aus dem Unbenannten Land ist offen")
	pruefer.pruefe_wahr(FileAccess.file_exists("res://scenes/world/westland.tscn"), "westland.tscn existiert")
	pruefer.pruefe_wahr(FileAccess.file_exists("res://scenes/world/waldsee.tscn"), "waldsee.tscn existiert")


func test_zaun_durchsichtig() -> void:
	var pfad: String = "res://assets/art/hof/zaun_segment.png"
	var bild: Image = Image.load_from_file(ProjectSettings.globalize_path(pfad))
	if not pruefer.pruefe_wahr(bild != null, "Zaun-PNG ladbar"):
		return
	pruefer.pruefe_gleich(Vector2i(bild.get_width(), bild.get_height()), Vector2i(192, 96), "Zaun-PNG ist 192×96")
	var max_a: float = 0.0
	var sichtbar: int = 0
	for y: int in bild.get_height():
		for x: int in bild.get_width():
			var a: float = bild.get_pixel(x, y).a
			if a > max_a:
				max_a = a
			if a > 0.02:
				sichtbar += 1
	pruefer.pruefe_wahr(max_a > 0.05, "Zaun ist sichtbar (max. Alpha %.3f)" % max_a)
	pruefer.pruefe_wahr(max_a <= ZAUN_MAX_ALPHA, "Zaun ist durchsichtig: max. Alpha %.3f ≤ 0,55" % max_a)
	pruefer.pruefe_wahr(sichtbar > 0 and sichtbar < 192 * 96, "Zaun hat transparente Zwischenräume (%d von %d Pixeln sichtbar)" % [sichtbar, 192 * 96])


func test_keine_default_accessoires_an_tieren() -> void:
	GameState.neues_spiel()
	GameState.prototyp_start_anwenden(true)
	for tier_id: String in ["katze", "ziege", "ente"]:
		pruefer.pruefe_wahr(GameState.tier_besitzen(tier_id), "Starttier '%s' vorhanden" % tier_id)
		var tier: Dictionary = GameState.tier_holen(tier_id)
		var acc: Variant = tier.get("accessoires", {})
		var anzahl: int = 0
		if typeof(acc) == TYPE_DICTIONARY:
			for slot: Variant in (acc as Dictionary).keys():
				if str((acc as Dictionary)[slot]) != "":
					anzahl += 1
		pruefer.pruefe_gleich(anzahl, 0, "Tier '%s' startet ohne Accessoire (kein Strohhut, keine Standard-Deko)" % tier_id)


# --- Helfer -----------------------------------------------------------------

## Erreichbare Gebiete ab Hof. ueberspringe_gesperrte=true ignoriert Ausgänge mit Sperre (Tor noch zu).
func _erreichbar(index: Dictionary, ueberspringe_gesperrte: bool) -> Dictionary:
	var gesehen: Dictionary = {"hof": true}
	var offen: Array = ["hof"]
	while not offen.is_empty():
		var akt: String = str(offen.pop_back())
		if not index.has(akt):
			continue
		for a_v: Variant in _ausgaenge_von(index[akt]):
			var a: Dictionary = a_v as Dictionary
			var ziel: String = str(a.get("ziel", ""))
			if ziel == "":
				continue
			if ueberspringe_gesperrte and str(a.get("sperre", "")) != "":
				continue
			if not gesehen.has(ziel):
				gesehen[ziel] = true
				offen.append(ziel)
	return gesehen


func _gebiete_index() -> Dictionary:
	var index: Dictionary = {}
	for g_v: Variant in Datenlader.liste("gebiete", "gebiete"):
		if typeof(g_v) == TYPE_DICTIONARY:
			index[str((g_v as Dictionary).get("id", ""))] = g_v
	return index


func _ausgaenge_von(gebiet: Dictionary) -> Array:
	var wert: Variant = gebiet.get("ausgaenge", [])
	if typeof(wert) == TYPE_ARRAY:
		return wert as Array
	return []


func _finde_ausgang(gebiet: Dictionary, ziel: String) -> Dictionary:
	for a_v: Variant in _ausgaenge_von(gebiet):
		if typeof(a_v) == TYPE_DICTIONARY and str((a_v as Dictionary).get("ziel", "")) == ziel:
			return a_v as Dictionary
	return {}


## Prüft die PNG-Signatur und liest Breite/Höhe aus dem IHDR-Chunk (Bytes 16..23, Big-Endian).
func _ist_png(pfad: String) -> bool:
	if pfad == "" or not FileAccess.file_exists(pfad):
		return false
	var kopf: PackedByteArray = FileAccess.get_file_as_bytes(pfad)
	return kopf.size() >= 24 and kopf[0] == 0x89 and kopf[1] == 0x50 and kopf[2] == 0x4E and kopf[3] == 0x47


func _png_groesse(pfad: String) -> Vector2i:
	if not _ist_png(pfad):
		return Vector2i(-1, -1)
	var kopf: PackedByteArray = FileAccess.get_file_as_bytes(pfad)
	var w: int = (kopf[16] << 24) | (kopf[17] << 16) | (kopf[18] << 8) | kopf[19]
	var h: int = (kopf[20] << 24) | (kopf[21] << 16) | (kopf[22] << 8) | kopf[23]
	return Vector2i(w, h)


## Quelltext ohne Kommentare (alles ab "#" je Zeile), damit Kommentare keine Treffer auslösen.
func _quelltext_ohne_kommentare(pfad: String) -> String:
	var text: String = FileAccess.get_file_as_string(pfad)
	var zeilen: PackedStringArray = text.split("\n")
	var ergebnis: PackedStringArray = PackedStringArray()
	for zeile: String in zeilen:
		var pos: int = zeile.find("#")
		ergebnis.append(zeile if pos < 0 else zeile.substr(0, pos))
	return "\n".join(ergebnis)


func _dateien_mit_endung(ordner_pfad: String, endung: String) -> Array[String]:
	var ergebnis: Array[String] = []
	var ordner: DirAccess = DirAccess.open(ordner_pfad)
	if ordner == null:
		return ergebnis
	ordner.list_dir_begin()
	var name: String = ordner.get_next()
	while name != "":
		if ordner.current_is_dir():
			if not name.begins_with("."):
				for unter: String in _dateien_mit_endung(ordner_pfad + "/" + name, endung):
					ergebnis.append(unter)
		elif name.ends_with(endung):
			ergebnis.append(ordner_pfad + "/" + name)
		name = ordner.get_next()
	ordner.list_dir_end()
	return ergebnis
