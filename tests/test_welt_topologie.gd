extends RefCounted
## Tests für die Welt-Topologie und die PNG-Platzhalter-Pipeline (Runde 3/4, Agent 6).
## Prüft docs/welt_topologie.md gegen data/*.json, Szenen, PNG-Platzhalter und den Spielcode.
## Statische Prüfungen lesen Dateien direkt (FileAccess) und brauchen keine externen Werkzeuge.

var pruefer

## Sollwerte aus docs/welt_topologie.md (Abschnitt 2, Runde 3/4).
const TOPOLOGIE_GROESSEN: Dictionary = {
	"hof": Vector2(3200, 2000),
	"stadt": Vector2(3200, 1800),
	"kolosseum": Vector2(1600, 1000),
	"waldsee": Vector2(2400, 1400),
	"westland": Vector2(1920, 1080),
	"kreuzung": Vector2(1920, 1080),
	"nordpfad": Vector2(1920, 1080),
	"sackgasse": Vector2(1920, 1080),
	"waldlichtung": Vector2(1600, 1000),
}
## Kamera-Start laut Topologie-Doku (Runde 3/4) für die umgebauten Gebiete: [x, y].
const KAMERA_START_SOLL: Dictionary = {
	"hof": [900, 1100],
	"stadt": [1600, 900],
	"waldsee": [1150, 760],
	"westland": [1200, 760],
	"kreuzung": [900, 560],
	"nordpfad": [900, 600],
	"sackgasse": [1000, 540],
	"waldlichtung": [800, 360],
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
		["nordpfad", 900, 70, "oben", "tor"],
	],
	"nordpfad": [
		["kreuzung", 900, 1010, "unten", "tor"],
	],
	"sackgasse": [
		["kreuzung", 1790, 70, "rechts", "tor"],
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
	pruefer.pruefe_gleich(gebiete.size(), 9, "neun Gebiete in data/gebiete.json")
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
	pruefer.pruefe_gleich(str(Datenlader.eintrag("gebiete", "gebiete", "sackgasse").get("name", "")), "Ressourcenlager", "sackgasse heißt im Spiel 'Ressourcenlager'")
	pruefer.pruefe_gleich(str(Datenlader.eintrag("gebiete", "gebiete", "kreuzung").get("name", "")), "Kreuzung", "kreuzung heißt 'Kreuzung'")
	pruefer.pruefe_gleich(str(Datenlader.eintrag("gebiete", "gebiete", "nordpfad").get("name", "")), "Nordpfad", "nordpfad heißt 'Nordpfad'")
	pruefer.pruefe_gleich(str(Datenlader.eintrag("gebiete", "gebiete", "waldlichtung").get("name", "")), "Waldlichtung", "waldlichtung heißt 'Waldlichtung'")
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
	pruefer.pruefe_gleich(gebaeude.size(), 27, "27 Gebäude/Deko-Einträge in data/gebaeude.json (Runde 4: +4)")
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
	for pflicht: String in ["farmhaus", "stall", "lager", "rathaus", "ausstatter", "eierladen", "kolosseum", "holzfaellerlager", "erzmine", "steinbruch", "speerwache", "runstein", "brunnen", "kolosseum_fern", "wachen_gekreuzt", "angelplatz", "tanne", "bruecke", "lagerfeuer", "schild_guide", "schild_run"]:
		pruefer.pruefe_wahr(ids.has(pflicht), "Gebäude-ID '%s' vorhanden" % pflicht)
	for neu_id: String in ["kolosseum_fern", "wachen_gekreuzt", "angelplatz", "tanne", "bruecke", "lagerfeuer", "schild_guide", "schild_run"]:
		var neu: Dictionary = Datenlader.eintrag("gebaeude", "gebaeude", neu_id)
		pruefer.pruefe_gleich(str(neu.get("kategorie", "")), "deko", "%s ist Deko" % neu_id)
		pruefer.pruefe_gleich(str(neu.get("platzierbar", true)), "false", "%s ist nicht frei platzierbar" % neu_id)
		pruefer.pruefe_gleich(str(neu.get("grafik", "")), "res://assets/art/deko/%s.png" % neu_id, "%s nutzt deko/%s.png" % [neu_id, neu_id])
	pruefer.pruefe_gleich(str(Datenlader.eintrag("gebaeude", "gebaeude", "wachen_gekreuzt").get("gebiet", "")), "stadt", "wachen_gekreuzt gehört zur Stadt")
	pruefer.pruefe_gleich(str(Datenlader.eintrag("gebaeude", "gebaeude", "kolosseum_fern").get("gebiet", "")), "stadt", "kolosseum_fern gehört zur Stadt")
	pruefer.pruefe_gleich(str(Datenlader.eintrag("gebaeude", "gebaeude", "angelplatz").get("gebiet", "")), "waldsee", "angelplatz gehört zum Waldsee")
	pruefer.pruefe_gleich(str(Datenlader.eintrag("gebaeude", "gebaeude", "tanne").get("gebiet", "")), "waldsee", "tanne gehört zum Waldsee")
	pruefer.pruefe_gleich(str(Datenlader.eintrag("gebaeude", "gebaeude", "brunnen").get("gebiet", "")), "hof", "brunnen ist Hof-Deko (nicht Waldsee)")
	pruefer.pruefe_gleich(str(Datenlader.eintrag("gebaeude", "gebaeude", "bruecke").get("gebiet", "")), "kreuzung", "bruecke gehört zur Kreuzung")
	for wald_id: String in ["lagerfeuer", "schild_guide", "schild_run"]:
		pruefer.pruefe_gleich(str(Datenlader.eintrag("gebaeude", "gebaeude", wald_id).get("gebiet", "")), "waldlichtung", "%s gehört zur Waldlichtung" % wald_id)
	pruefer.pruefe_wahr(not Datenlader.eintrag("gebaeude", "gebaeude", "runstein").is_empty(), "runstein bleibt als Eintrag in data/gebaeude.json (wird nicht mehr platziert)")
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
		"res://assets/art/deko/bruecke.png": Vector2i(260, 200),
		"res://assets/art/deko/lagerfeuer.png": Vector2i(140, 120),
		"res://assets/art/deko/schild_guide.png": Vector2i(150, 170),
		"res://assets/art/deko/schild_run.png": Vector2i(150, 170),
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
	# Runde 4: 53 Platzhalter-PNGs unter assets/art (ohne die Stil-Referenz referenz_stil.png).
	var anzahl: int = 0
	for p: String in _dateien_mit_endung("res://assets/art", ".png"):
		if not p.ends_with("/referenz_stil.png"):
			anzahl += 1
	pruefer.pruefe_gleich(anzahl, 53, "53 Platzhalter-PNGs unter assets/art (ohne Stil-Referenz)")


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


func test_runde4_kreuzung_waldlichtung_ressourcenlager() -> void:
	var index: Dictionary = _gebiete_index()
	# Kreuzung: Wald-Kreuzung mit Fluss, Brücke und vier echten Ausgängen (kein leerer Platzhalter mehr).
	var kreuzung: Dictionary = index.get("kreuzung", {})
	var k_ausgaenge: Array = _ausgaenge_von(kreuzung)
	pruefer.pruefe_gleich(k_ausgaenge.size(), 4, "Kreuzung hat vier Ausgänge (Hof, Waldlichtung, Ressourcenlager, Nordpfad)")
	var ziele: Array = []
	for a_v: Variant in k_ausgaenge:
		var a: Dictionary = a_v as Dictionary
		ziele.append(str(a.get("ziel", "")))
		pruefer.pruefe_gleich(str(a.get("sperre", "")), "", "Ausgang Kreuzung→'%s' ist offen" % str(a.get("ziel", "")))
	pruefer.pruefe_falsch(ziele.has(""), "Kreuzung hat keinen Ausgang mit leerem Ziel")
	for ziel: String in ["hof", "waldlichtung", "sackgasse", "nordpfad"]:
		pruefer.pruefe_wahr(ziele.has(ziel), "Kreuzung führt nach '%s'" % ziel)
	pruefer.pruefe_gleich(str(_finde_ausgang(kreuzung, "sackgasse").get("label", "")), "Ressourcenlager", "Kreuzung→Süden heißt 'Ressourcenlager'")
	pruefer.pruefe_gleich(str(_finde_ausgang(kreuzung, "nordpfad").get("label", "")), "Nordpfad", "Kreuzung→Norden heißt 'Nordpfad'")
	var k_bes: Variant = kreuzung.get("besonderheiten", [])
	if pruefer.pruefe_wahr(typeof(k_bes) == TYPE_ARRAY, "Kreuzung hat besonderheiten-Liste"):
		for b: String in ["fluss", "bruecke", "kreuzung"]:
			pruefer.pruefe_wahr((k_bes as Array).has(b), "Kreuzung-Besonderheit '%s' vorhanden" % b)
	pruefer.pruefe_gleich(str(kreuzung.get("beschreibung", "")).contains("Brücke"), true, "Kreuzung-Beschreibung nennt die begehbare Brücke")
	# Nordpfad: begehbarer Platzhalter, führt zurück zur Kreuzung.
	pruefer.pruefe_wahr(FileAccess.file_exists("res://scenes/world/nordpfad.tscn"), "nordpfad.tscn existiert")
	var nordpfad: Dictionary = index.get("nordpfad", {})
	pruefer.pruefe_gleich(_finde_ausgang(nordpfad, "kreuzung").size() > 0, true, "Nordpfad führt zurück zur Kreuzung")
	pruefer.pruefe_gleich(str(_finde_ausgang(nordpfad, "kreuzung").get("seite", "")), "unten", "Nordpfad-Ausgang liegt unten")
	pruefer.pruefe_gleich(str(_finde_ausgang(nordpfad, "kreuzung").get("sperre", "")), "", "Nordpfad-Ausgang ist offen")
	var n_bes: Variant = nordpfad.get("besonderheiten", [])
	if pruefer.pruefe_wahr(typeof(n_bes) == TYPE_ARRAY, "Nordpfad hat besonderheiten-Liste"):
		pruefer.pruefe_wahr((n_bes as Array).has("platzhalter"), "Nordpfad ist als Platzhalter markiert")
	# Ressourcenlager (sackgasse): Endgebiet ohne Weiterweg, 3 Sammel-Spots, Norden=oben dokumentiert.
	var lager: Dictionary = index.get("sackgasse", {})
	pruefer.pruefe_gleich(_ausgaenge_von(lager).size(), 1, "Ressourcenlager hat genau einen Ausgang (Rückweg zur Kreuzung)")
	pruefer.pruefe_gleich(_finde_ausgang(lager, "kreuzung").size() > 0, true, "Ressourcenlager führt zurück zur Kreuzung")
	pruefer.pruefe_gleich(str(_finde_ausgang(lager, "kreuzung").get("sperre", "")), "", "Rückweg aus dem Ressourcenlager ist offen")
	var l_bes: Variant = lager.get("besonderheiten", [])
	if pruefer.pruefe_wahr(typeof(l_bes) == TYPE_ARRAY, "Ressourcenlager hat besonderheiten-Liste"):
		for b2: String in ["holzfaellerlager", "erzmine", "steinbruch", "sammelplaetze", "endgebiet"]:
			pruefer.pruefe_wahr((l_bes as Array).has(b2), "Ressourcenlager-Besonderheit '%s' vorhanden" % b2)
	var l_text: String = str(lager.get("beschreibung", ""))
	pruefer.pruefe_wahr(l_text.contains("Norden = oben"), "Ressourcenlager-Beschreibung dokumentiert 'Norden = oben'")
	pruefer.pruefe_wahr(l_text.contains("Nordosten nach Südwesten"), "Ressourcenlager-Wegführung NO→SW ist dokumentiert")
	for spot_name: String in ["Holzfällerlager", "Erzmine", "Steinbruch"]:
		pruefer.pruefe_wahr(l_text.contains(spot_name), "Ressourcenlager-Beschreibung nennt '%s'" % spot_name)
	# Waldlichtung: Dämmerung, Lagerfeuer, zwei Schilder, kein Runstein mehr; 4:00-Run dokumentiert.
	var lichtung: Dictionary = index.get("waldlichtung", {})
	var w_bes: Variant = lichtung.get("besonderheiten", [])
	if pruefer.pruefe_wahr(typeof(w_bes) == TYPE_ARRAY, "Waldlichtung hat besonderheiten-Liste"):
		for b3: String in ["start_run", "daemmerung", "lagerfeuer", "schild_guide", "schild_run"]:
			pruefer.pruefe_wahr((w_bes as Array).has(b3), "Waldlichtung-Besonderheit '%s' vorhanden" % b3)
		pruefer.pruefe_falsch((w_bes as Array).has("runstein"), "Waldlichtung platziert keinen Runstein mehr")
	var w_text: String = str(lichtung.get("beschreibung", ""))
	pruefer.pruefe_wahr(w_text.contains("4:00"), "Waldlichtung-Beschreibung nennt den 4:00-Run")
	pruefer.pruefe_wahr(w_text.contains("5 Tiere"), "Waldlichtung-Beschreibung nennt bis zu 5 Tiere")
	pruefer.pruefe_wahr(w_text.contains("Dämmerung") and w_text.contains("Mond") and w_text.contains("Sterne"), "Waldlichtung-Beschreibung nennt Dämmerung, Mond und Sterne")
	pruefer.pruefe_falsch(FileAccess.get_file_as_string("res://data/gebiete.json").contains("\"runstein\""), "data/gebiete.json platziert runstein nicht mehr")
	# Genau ein Ausgang ohne Ziel bleibt: der Hof-Südweg.
	var leere: Array = []
	for gid_v: Variant in index.keys():
		for a2_v: Variant in _ausgaenge_von(index[str(gid_v)]):
			if str((a2_v as Dictionary).get("ziel", "")) == "":
				leere.append(str(gid_v))
	pruefer.pruefe_gleich(leere, ["hof"], "nur der Hof-Südweg ist noch Platzhalter ohne Ziel")
	# Namen in Main/HUD und Szenenpfad Nordpfad.
	var main_code: String = FileAccess.get_file_as_string("res://scenes/main/main.gd")
	pruefer.pruefe_wahr(main_code.contains("\"nordpfad\": \"res://scenes/world/nordpfad.tscn\""), "main.gd kennt die Nordpfad-Szene")
	pruefer.pruefe_wahr(main_code.contains("\"nordpfad\": \"Nordpfad\""), "main.gd nennt nordpfad 'Nordpfad'")
	pruefer.pruefe_wahr(main_code.contains("\"sackgasse\": \"Ressourcenlager\""), "main.gd nennt sackgasse 'Ressourcenlager'")
	var hud_code: String = FileAccess.get_file_as_string("res://scenes/ui/hud.gd")
	pruefer.pruefe_wahr(hud_code.contains("\"nordpfad\": \"Nordpfad\""), "HUD kennt 'Nordpfad'")
	pruefer.pruefe_wahr(hud_code.contains("\"sackgasse\": \"Ressourcenlager\""), "HUD kennt 'Ressourcenlager'")
	# Runde-4-Panels: Dateien vorhanden und Kernbeschriftungen/Aufrufe gesetzt.
	for datei: String in ["res://scenes/ui/guide_panel.gd", "res://scenes/ui/run_setup_panel.gd", "res://scenes/ui/run_panel.gd", "res://scenes/ui/sammel_panel.gd"]:
		pruefer.pruefe_wahr(FileAccess.file_exists(datei), "UI-Panel vorhanden: " + datei)
	var setup_code: String = FileAccess.get_file_as_string("res://scenes/ui/run_setup_panel.gd")
	pruefer.pruefe_wahr(setup_code.contains("Run starten (4:00)"), "Run-Setup nennt den Knopf 'Run starten (4:00)'")
	pruefer.pruefe_wahr(setup_code.contains("RunAutobattler.gebiete()"), "Run-Setup nutzt die Run-Gebiete aus RunAutobattler")
	var run_code: String = FileAccess.get_file_as_string("res://scenes/ui/run_panel.gd")
	pruefer.pruefe_wahr(run_code.contains("Aufgeben"), "Run-Panel bietet 'Aufgeben'")
	pruefer.pruefe_wahr(run_code.contains("werte_anwenden"), "Run-Panel schreibt Werte über RunAutobattler.werte_anwenden gut")
	var guide_code: String = FileAccess.get_file_as_string("res://scenes/ui/guide_panel.gd")
	pruefer.pruefe_wahr(guide_code.contains("Guide"), "Guide-Panel hat den Titel Guide")
	var sammel_code: String = FileAccess.get_file_as_string("res://scenes/ui/sammel_panel.gd")
	pruefer.pruefe_wahr(sammel_code.contains("sammelplatz_tiere_setzen"), "Sammel-Panel speichert über GameState.sammelplatz_tiere_setzen")
	pruefer.pruefe_wahr(sammel_code.contains("sammel_ertrag_pro_minute"), "Sammel-Panel nutzt die Sammel-Raten (sammel_ertrag_pro_minute)")
	var welt_panel_code: String = FileAccess.get_file_as_string("res://scenes/ui/welt_panel.gd")
	pruefer.pruefe_wahr(welt_panel_code.contains("res://scripts/runs/sammel_logik.gd"), "Welt-Panel lädt die SammelLogik (sammel_logik.gd) für die Raten")
	pruefer.pruefe_wahr(welt_panel_code.contains("ertrag_pro_minute"), "Welt-Panel ruft SammelLogik.ertrag_pro_minute auf")
	# Welt-Code nutzt die neuen Deko-IDs/Panels.
	var welt_code: String = _quelltext_ohne_kommentare("res://scenes/world/gebiet_layout.gd")
	for neu: String in ["bruecke.png", "lagerfeuer.png", "schild_guide.png", "schild_run.png", "nordpfad"]:
		pruefer.pruefe_wahr(welt_code.contains(neu), "Welt-Code kennt '%s'" % neu)
	# Standard-Aufstellung der Waldlichtung: Lagerfeuer + zwei Schilder, kein Runstein.
	var setzen_start: int = welt_code.find("const STANDARD_SETZEN")
	var setzen_ende: int = welt_code.find("\n}\n", setzen_start)
	var setzen_block: String = welt_code.substr(setzen_start, setzen_ende - setzen_start) if setzen_start >= 0 and setzen_ende > setzen_start else ""
	pruefer.pruefe_wahr(setzen_block.length() > 0, "STANDARD_SETZEN im Welt-Code gefunden")
	var w_start: int = setzen_block.find("\"waldlichtung\": [")
	var w_ende: int = setzen_block.find("\n\t],", w_start)
	var w_block: String = setzen_block.substr(w_start, w_ende - w_start) if w_start >= 0 and w_ende > w_start else ""
	pruefer.pruefe_wahr(w_block.length() > 0, "Standard-Aufstellung der Waldlichtung gefunden")
	pruefer.pruefe_wahr(w_block.contains("[\"lagerfeuer\", 800.0, 560.0]"), "Waldlichtung: Lagerfeuer bei [800, 560]")
	pruefer.pruefe_wahr(w_block.contains("[\"schild_guide\", 560.0, 640.0]"), "Waldlichtung: Guide-Schild bei [560, 640]")
	pruefer.pruefe_wahr(w_block.contains("[\"schild_run\", 1040.0, 640.0]"), "Waldlichtung: Run-Schild bei [1040, 640]")
	pruefer.pruefe_falsch(w_block.contains("runstein"), "Waldlichtung-Standard platziert keinen Runstein mehr")
	# Ressourcenlager-Standard: drei Sammel-Spots an den Topologie-Punkten.
	var l_start: int = setzen_block.find("\"sackgasse\": [")
	var l_ende: int = setzen_block.find("\n\t],", l_start)
	var l_block: String = setzen_block.substr(l_start, l_ende - l_start) if l_start >= 0 and l_ende > l_start else ""
	for eintrag: String in ["[\"holzfaellerlager\", 420.0, 560.0]", "[\"erzmine\", 1120.0, 270.0]", "[\"steinbruch\", 1560.0, 880.0]"]:
		pruefer.pruefe_wahr(l_block.contains(eintrag), "Ressourcenlager-Standard enthält %s" % eintrag)


func test_weg_kontinuitaet_kreuzung_ressourcenlager() -> void:
	# Pixelprobe auf den Hintergrund-PNGs (dauerhaft): Weg von der Kreuzung (Südweg) in das Ressourcenlager
	# (Nordkante) und weiter diagonal nach Südwesten. Gemessen wird die helle Wegfüllung (#e6d5b0) samt
	# Trittsteine (#d4bd92); der dunklere Rand (#bfa77b) zählt nicht mit. Toleranz: Summe |dR|+|dG|+|dB| <= 0,09.
	var k: Image = Image.load_from_file(ProjectSettings.globalize_path("res://assets/art/hintergrund/kreuzung.png"))
	var s: Image = Image.load_from_file(ProjectSettings.globalize_path("res://assets/art/hintergrund/sackgasse.png"))
	if not pruefer.pruefe_wahr(k != null and s != null, "Hintergrund-PNGs Kreuzung und Ressourcenlager ladbar"):
		return
	pruefer.pruefe_gleich(Vector2i(k.get_width(), k.get_height()), Vector2i(1920, 1080), "kreuzung.png ist 1920×1080")
	pruefer.pruefe_gleich(Vector2i(s.get_width(), s.get_height()), Vector2i(1920, 1080), "sackgasse.png ist 1920×1080")
	# 1) Gleiche Wegfarbe auf beiden Seiten (Toleranz 0,01).
	var ref_k: Color = k.get_pixel(900, 1079)
	var ref_s: Color = s.get_pixel(1820, 0)
	pruefer.pruefe_wahr(_farb_nah(ref_k, WEG_FUELLUNG, 0.03), "Südweg der Kreuzung hat die Wegfüllung #e6d5b0 (ist %s)" % ref_k.to_html(false))
	pruefer.pruefe_wahr(_farb_nah(ref_s, WEG_FUELLUNG, 0.03), "Weg an der Nordkante des Ressourcenlagers hat die Wegfüllung #e6d5b0 (ist %s)" % ref_s.to_html(false))
	pruefer.pruefe_nahe(_farb_abstand(ref_k, ref_s), 0.0, 0.01, "Wegfarbe Kreuzung und Ressourcenlager ist identisch")
	# 2) Kreuzung: Südweg x ≈ 820..980 (Füllung 827..972) an der Südkante y 1070..1079.
	for y: int in [1070, 1079]:
		var laeufe_k: Array = _weg_laeufe(k, y)
		if pruefer.pruefe_gleich(laeufe_k.size(), 1, "Kreuzung y=%d hat genau einen Weg (Südweg)" % y):
			var lk: Array = laeufe_k[0]
			pruefer.pruefe_wahr(int(lk[0]) >= 810 and int(lk[0]) <= 845, "Kreuzung y=%d: Südweg beginnt bei x=%d (Soll ≈ 820)" % [y, int(lk[0])])
			pruefer.pruefe_wahr(int(lk[1]) >= 955 and int(lk[1]) <= 990, "Kreuzung y=%d: Südweg endet bei x=%d (Soll ≈ 980)" % [y, int(lk[1])])
			pruefer.pruefe_wahr(int(lk[2]) >= 130 and int(lk[2]) <= 185, "Kreuzung y=%d: Südweg ist %d px breit (Soll ≈ 160 inkl. Rand)" % [y, int(lk[2])])
			pruefer.pruefe_wahr(int(lk[0]) < 900 and int(lk[1]) > 900, "Kreuzung y=%d: Südweg enthält die Kreuzungsmitte x=900" % y)
	# 3) Ressourcenlager: Nordkante y 0..8, nur EIN Weg, im Bereich x ≈ 1745..1905, ~160 px breit (Füllung 150..200).
	for y2: int in [0, 1, 3, 5, 8]:
		var laeufe_s: Array = _weg_laeufe(s, y2)
		if pruefer.pruefe_gleich(laeufe_s.size(), 1, "Ressourcenlager y=%d hat genau einen Weg an der Nordkante (kein zweiter Zugang)" % y2):
			var ls: Array = laeufe_s[0]
			pruefer.pruefe_wahr(int(ls[0]) >= 1700 and int(ls[0]) <= 1770, "Ressourcenlager y=%d: Weg beginnt bei x=%d (Doku ≈ 1745)" % [y2, int(ls[0])])
			pruefer.pruefe_wahr(int(ls[1]) >= 1880 and int(ls[1]) <= 1930, "Ressourcenlager y=%d: Weg endet bei x=%d (Doku ≈ 1905)" % [y2, int(ls[1])])
			pruefer.pruefe_wahr(int(ls[2]) >= 150 and int(ls[2]) <= 200, "Ressourcenlager y=%d: Weg ist %d px breit (Soll ≈ 160–170)" % [y2, int(ls[2])])
			pruefer.pruefe_wahr(int(ls[0]) < 1825 and int(ls[1]) > 1825, "Ressourcenlager y=%d: Weg enthält die Mutungsmitte x=1825" % y2)
	# 4) Diagonalweg NO→SW: Stichproben entlang der Topologie-Punkte (Weg wird nach vorn breiter, Mitte darf wandern).
	var proben: Array = [[70, 1790], [280, 1460], [540, 1120], [800, 800], [1040, 440]]
	for p_v: Variant in proben:
		var p: Array = p_v as Array
		var y3: int = int(p[0])
		var soll_x: int = int(p[1])
		var laeufe_d: Array = _weg_laeufe(s, y3)
		if pruefer.pruefe_gleich(laeufe_d.size(), 1, "Ressourcenlager y=%d: genau ein Diagonaldurchlauf" % y3):
			var ld: Array = laeufe_d[0]
			var mitte: float = (float(ld[0]) + float(ld[1])) / 2.0
			pruefer.pruefe_wahr(int(ld[0]) < soll_x and int(ld[1]) > soll_x, "Ressourcenlager y=%d: Topologiepunkt x=%d liegt im Weg (%d..%d)" % [y3, soll_x, int(ld[0]), int(ld[1])])
			pruefer.pruefe_wahr(absf(mitte - float(soll_x)) <= 50.0, "Ressourcenlager y=%d: Wegmitte %.1f nahe Topologiepunkt x=%d (±50)" % [y3, mitte, soll_x])
	# 5) Südwest-Ende und perspektivische Verbreiterung.
	var unten: Array = _weg_laeufe(s, 1079)
	if pruefer.pruefe_gleich(unten.size(), 1, "Ressourcenlager y=1079: genau ein Weg"):
		var lu: Array = unten[0]
		var mitte_u: float = (float(lu[0]) + float(lu[1])) / 2.0
		pruefer.pruefe_wahr(mitte_u >= 320.0 and mitte_u <= 440.0, "Ressourcenlager y=1079: Wegmitte %.1f liegt im Südwesten (Soll ≈ 376)" % mitte_u)
		pruefer.pruefe_wahr(int(lu[0]) >= 180 and int(lu[1]) <= 620, "Ressourcenlager y=1079: Weg bleibt in der Südwesthälfte (%d..%d)" % [int(lu[0]), int(lu[1])])
		var oben: Array = _weg_laeufe(s, 0)
		if pruefer.pruefe_gleich(oben.size(), 1, "Ressourcenlager y=0: ein Weg"):
			pruefer.pruefe_wahr(int(lu[2]) > int((oben[0] as Array)[2]) + 40, "Ressourcenlager-Weg wird nach Südwesten breiter (%d px oben → %d px unten)" % [int((oben[0] as Array)[2]), int(lu[2])])


# --- Helfer -----------------------------------------------------------------

const WEG_FUELLUNG: Color = Color8(0xe6, 0xd5, 0xb0)
const WEG_TRITTSTEIN: Color = Color8(0xd4, 0xbd, 0x92)


func _farb_abstand(a: Color, b: Color) -> float:
	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)


func _farb_nah(a: Color, b: Color, tol: float) -> bool:
	return _farb_abstand(a, b) <= tol


## Wegfläche einer Bildzeile: helle Füllung (#e6d5b0) oder Trittstein (#d4bd92), Toleranz 0,09 (Summe RGB-Abstand).
## Liefert zusammenhängende Läufe [start, ende, breite] mit mindestens 40 px (kleine Lücken <= 6 px werden überbrückt).
func _weg_laeufe(bild: Image, y: int) -> Array:
	var laeufe: Array = []
	var start: int = -1
	var luecke: int = 0
	for x: int in bild.get_width():
		var c: Color = bild.get_pixel(x, y)
		var weg: bool = _farb_nah(c, WEG_FUELLUNG, 0.09) or _farb_nah(c, WEG_TRITTSTEIN, 0.09)
		if weg:
			if start < 0:
				start = x
			luecke = 0
		elif start >= 0:
			luecke += 1
			if luecke > 6:
				var ende: int = x - luecke
				if ende - start + 1 >= 40:
					laeufe.append([start, ende, ende - start + 1])
				start = -1
				luecke = 0
	if start >= 0:
		var ende2: int = bild.get_width() - 1 - luecke
		if ende2 - start + 1 >= 40:
			laeufe.append([start, ende2, ende2 - start + 1])
	return laeufe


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
