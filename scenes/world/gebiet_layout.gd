extends Node2D
## Gebiets-Szene für Farming Fighters (Agent 3: Welt, Hof, Kamera, Wege, F150).
##
## Vertrag: docs/welt_topologie.md (Gebiete, Größen, Anker, Platzhalter-PNGs).
## Grafik: ausschließlich Sprite2D mit PNG-Platzhaltern aus assets/art/ (1:1 überschreibbar).
## Keine Polygon2D-/Zeichnen-Grafik.
##
## Aufbau:
##   - Hintergrund: Sprite2D res://assets/art/hintergrund/<gebiet>.png
##   - Wege (nur Hof): Sprite2D-Kacheln aus GameState.wege_liste("hof"), Raster 96 px
##   - Welt (y-sortiert): Zaun, Deko, Gebäude, Tore, Ford F150, Tiere (tier_verwaltung)
##   - Kamera: Camera2D mit Clamping; Ziehen auf freier Fläche schwenkt die Kamera
##   - Eingabe: Maus + Touch (Ziehen von Gebäuden/Wegen, Tippen auf Tore/Aktionen/Truck)
##   - F150: Tipp startet die Fahrt (Tween + Motorsound-Synthese), danach Gebietswechsel
##
## Runde 4: Kreuzung mit Fluss/Brücke, Nordpfad, Waldlichtung (Dämmerung, Lagerfeuer, 2 Schilder, Run-Panels),
## Ressourcenlager (3 Sammel-Spots, Panel). Panels liegen in scenes/ui/ (Schnittstelle docs/schnittstellen_runs.md 4).
## Ressourcenlager (sackgasse): Norden = oben (kleineres y); Weg NO→SW von der Kreuzung.
##
## Startargumente von Main: --gebiet=<id>, --screenshot=<pfad> --frames=N.
## Zusatz für Vorschau: --kamera=x,y (setzt den Kamera-Fokus dieses Gebiets).

const PlatzhalterDialog = preload("res://scenes/world/platzhalter_dialog.gd")
const Motorsound = preload("res://scenes/world/motorsound.gd")
## Runde 4: Panel-Skripte (Schnittstelle docs/schnittstellen_runs.md 4).
const GuidePanelSkript = preload("res://scenes/ui/guide_panel.gd")
const RunSetupPanelSkript = preload("res://scenes/ui/run_setup_panel.gd")
const RunPanelSkript = preload("res://scenes/ui/run_panel.gd")
const SammelPanelSkript = preload("res://scenes/ui/sammel_panel.gd")

const TIER_VERWALTUNG_SZENE: String = "res://scenes/animals/tier_verwaltung.tscn"
const WELT_VERSION: int = 4

const SICHT_FALLBACK: Vector2 = Vector2(1280.0, 720.0)
## Ab dieser Bewegung (Bildschirmpixel) beginnt ein Ziehen; darunter gilt der Druck als Tipp.
const ZIEH_SCHWELLE: float = 9.0
## Schutz vor doppelter Verarbeitung: Touch erzeugt (Projekteinstellung) zusätzlich Mausereignisse.
const TOUCH_SCHUTZ_MS: int = 250

## Hof (docs/welt_topologie.md 2.1): Zaunlinie, Zaunsegment, Platzier- und Weidefläche.
const HOF_ZAUN: Rect2 = Rect2(240.0, 760.0, 2720.0, 880.0)
const HOF_ZAUN_SEGMENT: String = "res://assets/art/hof/zaun_segment.png"
const HOF_PLATZIER_BEREICH: Rect2 = Rect2(300.0, 800.0, 2560.0, 760.0)
const HOF_ZAUN_ANZAHL_OBEN: int = 14
const HOF_ZAUN_ANZAHL_SEITE: int = 9
## Zaun-Aussparungen an den Ausgängen (Weststraße, Ostweg, Südweg; docs/welt_topologie.md 2.1).
## Segmente, die diese Flächen berühren, werden weggelassen, damit die Wege offen wirken.
const HOF_ZAUN_AUSSPARUNGEN: Array = [
	Rect2(144.0, 1060.0, 192.0, 200.0),
	Rect2(2864.0, 1000.0, 192.0, 160.0),
	Rect2(1520.0, 1544.0, 160.0, 96.0),
]
## Wegeraster Hof: 26 × 8 Kacheln à 96 px, Ursprung oben links.
const WEG_KACHEL: float = 96.0
const WEG_RASTER_ORIGIN: Vector2 = Vector2(288.0, 808.0)
const WEG_RASTER_SPALTEN: int = 26
const WEG_RASTER_ZEILEN: int = 8
const WEG_TEXTUREN: Dictionary = {
	"gerade": "res://assets/art/wege/weg_gerade.png",
	"kurve": "res://assets/art/wege/weg_kurve.png",
	"kreuzung": "res://assets/art/wege/weg_kreuzung.png",
	"ende": "res://assets/art/wege/weg_ende.png",
}
const F150_TEXTUR: String = "res://assets/art/fahrzeuge/f150.png"
## Geparkte Fußpunkte des Ford F150 laut docs/welt_topologie.md 2.1/2.2 (der Ausgangs-Anker
## der Stadt liegt an der Oststraße [3140, 1460]; der Truck parkt bei [2960, 1540]).
const F150_GEPARKT: Dictionary = {"hof": Vector2(150.0, 1200.0), "stadt": Vector2(2960.0, 1540.0)}
const TOR_TEXTUR: String = "res://assets/art/deko/tor.png"
## Wachen am gesperrten Nordweg der Stadt (docs/welt_topologie.md 2.2).
const WACHEN_GESPERRT_TEXTUR: String = "res://assets/art/deko/wachen_gekreuzt.png"
const WACHEN_FREI_TEXTUR: String = "res://assets/art/deko/speerwache.png"
const WACHEN_TITEL: String = "Wachen am Nordweg"
const WACHEN_STADT_GESPERRT: Vector2 = Vector2(1435.0, 430.0)
const WACHEN_STADT_FREI: Array = [Vector2(1265.0, 430.0), Vector2(1555.0, 430.0)]
const WACHEN_FREI_GRUSS: String = "Die Wachen nicken dir zu. Der Weg zum Kolosseum ist frei."
const HINWEIS_WALDESEE_SPERRE: String = "Die Wachen kreuzen die Speere. Erst den Waldsee im Süden erkunden."
const HINTERGRUND_PFAD: String = "res://assets/art/hintergrund/%s.png"
## Runde 4: kurze Hinweise (Waldlichtung/Nordpfad/Run) laut docs/welt_topologie.md 2.6–2.9.
const LAGERFEUER_TEXT: String = "Lagerfeuer: Wärmt die Gruppe. Runs startest du am Schild ‚Run‘."
const NORDPFAD_SCHILD_TEXT: String = "[PLATZHALTER] Nordpfad: Hier geht der Weg später weiter."
const RUN_LAEUFT_TITEL: String = "Run läuft"
const RUN_LAEUFT_HINWEIS: String = "Ein Run läuft noch. Gib auf oder warte, bis er endet."
## Ressourcenlager: Norden = oben (kleineres y). Spots laut Topologie 2.7.
const SPOT_LABEL_FALLBACK: Dictionary = {"holzfaellerlager": "Holzfällerlager", "erzmine": "Erzmine", "steinbruch": "Steinbruch"}

## Gebietsdaten laut docs/welt_topologie.md. Data/gebiete.json hat Vorrang, wenn sie die neue
## Topologie enthält (alle Ausgänge mit "anker"); sonst gilt dieser Fallback.
const GEBIETS_FALLBACK: Dictionary = {
	"hof": {
		"name": "Hof",
		"groesse_px": [3200, 2000],
		"kamera_start": [900, 1100],
		"ausgaenge": [
			{"seite": "links", "ziel": "stadt", "label": "Stadt (Ford F150)", "quest": "", "anker": [150, 1200], "art": "f150", "hinweis": ""},
			{"seite": "rechts", "ziel": "kreuzung", "label": "Kreuzung", "quest": "", "anker": [3030, 1080], "art": "tor", "hinweis": ""},
			{"seite": "unten", "ziel": "", "label": "Südweg", "quest": "", "anker": [1600, 1960], "art": "tor", "hinweis": "Südweg: freier Platzhalterweg (kommt später)."},
		],
	},
	"stadt": {
		"name": "Stadt",
		"groesse_px": [3200, 1800],
		"kamera_start": [1600, 900],
		"ausgaenge": [
			{"seite": "links", "ziel": "westland", "label": "Unbenanntes Land", "quest": "", "anker": [70, 960], "art": "tor", "hinweis": ""},
			{"seite": "rechts", "ziel": "hof", "label": "Hof (Rückfahrt)", "quest": "", "anker": [3140, 1460], "art": "f150", "hinweis": ""},
			{"seite": "unten", "ziel": "waldsee", "label": "Waldsee", "quest": "", "anker": [880, 1720], "art": "tor", "hinweis": ""},
			{"seite": "oben", "ziel": "kolosseum", "label": "Kolosseum", "quest": "", "anker": [1460, 100], "art": "tor", "hinweis": "", "sperre": "waldsee_besucht", "hinweis_gesperrt": HINWEIS_WALDESEE_SPERRE},
		],
	},
	"kolosseum": {
		"name": "Kolosseum",
		"groesse_px": [1600, 1000],
		"kamera_start": [800, 560],
		"ausgaenge": [
			{"seite": "unten", "ziel": "stadt", "label": "Stadt", "quest": "", "anker": [800, 960], "art": "tor", "hinweis": ""},
		],
	},
	"waldsee": {
		"name": "Waldsee",
		"groesse_px": [2400, 1400],
		"kamera_start": [1150, 760],
		"ausgaenge": [
			{"seite": "rechts", "ziel": "stadt", "label": "Stadt", "quest": "", "anker": [2220, 80], "art": "tor", "hinweis": ""},
		],
	},
	"kreuzung": {
		"name": "Kreuzung",
		"groesse_px": [1920, 1080],
		"kamera_start": [900, 560],
		"ausgaenge": [
			{"seite": "links", "ziel": "hof", "label": "Hof", "quest": "", "anker": [90, 600], "art": "tor", "hinweis": ""},
			{"seite": "rechts", "ziel": "waldlichtung", "label": "Waldlichtung", "quest": "", "anker": [1830, 600], "art": "tor", "hinweis": ""},
			{"seite": "unten", "ziel": "sackgasse", "label": "Ressourcenlager", "quest": "", "anker": [900, 1010], "art": "tor", "hinweis": ""},
			{"seite": "oben", "ziel": "nordpfad", "label": "Nordpfad", "quest": "", "anker": [900, 70], "art": "tor", "hinweis": ""},
		],
	},
	"nordpfad": {
		"name": "Nordpfad",
		"groesse_px": [1920, 1080],
		"kamera_start": [900, 600],
		"ausgaenge": [
			{"seite": "unten", "ziel": "kreuzung", "label": "Kreuzung", "quest": "", "anker": [900, 1010], "art": "tor", "hinweis": ""},
		],
	},
	"sackgasse": {
		"name": "Ressourcenlager",
		"groesse_px": [1920, 1080],
		"kamera_start": [1000, 540],
		"ausgaenge": [
			{"seite": "rechts", "ziel": "kreuzung", "label": "Kreuzung", "quest": "", "anker": [1790, 70], "art": "tor", "hinweis": ""},
		],
	},
	"waldlichtung": {
		"name": "Waldlichtung",
		"groesse_px": [1600, 1000],
		"kamera_start": [800, 360],
		"ausgaenge": [
			{"seite": "links", "ziel": "kreuzung", "label": "Kreuzung", "quest": "", "anker": [90, 820], "art": "tor", "hinweis": ""},
		],
	},
	"westland": {
		"name": "Unbenanntes Land",
		"groesse_px": [1920, 1080],
		"kamera_start": [1200, 760],
		"ausgaenge": [
			{"seite": "rechts", "ziel": "stadt", "label": "Stadt", "quest": "", "anker": [1840, 960], "art": "tor", "hinweis": ""},
		],
	},
}

## Gebäude-/Deko-Steckbriefe (nur Platzhalter-Grafik; Pfade laut docs/welt_topologie.md 4).
const GEBAEUDE_FALLBACK: Dictionary = {
	"farmhaus": {"name": "Farmhaus", "grafik": "res://assets/art/gebaeude/farmhaus.png", "platzierbar": true, "groesse": [360, 280]},
	"stall": {"name": "Stall", "grafik": "res://assets/art/gebaeude/stall.png", "platzierbar": true, "groesse": [330, 290]},
	"lager": {"name": "Lager", "grafik": "res://assets/art/gebaeude/lager.png", "platzierbar": true, "groesse": [200, 160]},
	"brunnen": {"name": "Brunnen", "grafik": "res://assets/art/deko/brunnen.png", "platzierbar": true, "groesse": [140, 140]},
	"heuballen": {"name": "Heuballen", "grafik": "res://assets/art/deko/heuballen.png", "platzierbar": true, "groesse": [108, 66]},
	"blumenbeet": {"name": "Blumenbeet", "grafik": "res://assets/art/deko/blumenbeet.png", "platzierbar": true, "groesse": [120, 64]},
	"baum": {"name": "Baum", "grafik": "res://assets/art/deko/baum.png", "platzierbar": true, "groesse": [230, 240]},
	"busch": {"name": "Busch", "grafik": "res://assets/art/deko/busch.png", "platzierbar": true, "groesse": [110, 60]},
	"stein": {"name": "Stein", "grafik": "res://assets/art/deko/stein.png", "platzierbar": true, "groesse": [52, 40]},
	"zaun": {"name": "Zaun", "grafik": "res://assets/art/deko/zaun.png", "platzierbar": true, "groesse": [150, 70]},
	"rathaus": {"name": "Rathaus", "grafik": "res://assets/art/gebaeude/rathaus.png", "platzierbar": false, "groesse": [520, 420]},
	"ausstatter": {"name": "Ausrüstungsladen", "grafik": "res://assets/art/gebaeude/ausstatter.png", "platzierbar": false, "groesse": [340, 300]},
	"eierladen": {"name": "Eierladen", "grafik": "res://assets/art/gebaeude/eierladen.png", "platzierbar": false, "groesse": [300, 340]},
	"kolosseum": {"name": "Kolosseum", "grafik": "res://assets/art/gebaeude/kolosseum.png", "platzierbar": false, "groesse": [760, 480]},
	"holzfaellerlager": {"name": "Holzfällerlager", "grafik": "res://assets/art/gebaeude/holzfaellerlager.png", "platzierbar": false, "groesse": [380, 260]},
	"erzmine": {"name": "Erzmine", "grafik": "res://assets/art/gebaeude/erzmine.png", "platzierbar": false, "groesse": [360, 260]},
	"steinbruch": {"name": "Steinbruch", "grafik": "res://assets/art/gebaeude/steinbruch.png", "platzierbar": false, "groesse": [360, 240]},
	"speerwache": {"name": "Speer-Wache", "grafik": "res://assets/art/deko/speerwache.png", "platzierbar": false, "groesse": [110, 180]},
	"runstein": {"name": "Runstein", "grafik": "res://assets/art/deko/runstein.png", "platzierbar": false, "groesse": [160, 140]},
	"tanne": {"name": "Tanne", "grafik": "res://assets/art/deko/tanne.png", "platzierbar": true, "groesse": [200, 260]},
	"kolosseum_fern": {"name": "Kolosseum (Fernblick)", "grafik": "res://assets/art/deko/kolosseum_fern.png", "platzierbar": false, "groesse": [320, 190]},
	"wachen_gekreuzt": {"name": "Wachen", "grafik": "res://assets/art/deko/wachen_gekreuzt.png", "platzierbar": false, "groesse": [240, 190]},
	"angelplatz": {"name": "Angelplatz", "grafik": "res://assets/art/deko/angelplatz.png", "platzierbar": false, "groesse": [140, 80]},
	"bruecke": {"name": "Brücke", "grafik": "res://assets/art/deko/bruecke.png", "platzierbar": false, "groesse": [260, 200]},
	"lagerfeuer": {"name": "Lagerfeuer", "grafik": "res://assets/art/deko/lagerfeuer.png", "platzierbar": false, "groesse": [140, 120]},
	"schild_guide": {"name": "Guide", "grafik": "res://assets/art/deko/schild_guide.png", "platzierbar": false, "groesse": [150, 170]},
	"schild_run": {"name": "Run", "grafik": "res://assets/art/deko/schild_run.png", "platzierbar": false, "groesse": [150, 170]},
}

## Standard-Inhalte je Gebiet (Fußpunkte laut docs/welt_topologie.md 2.x), nur wenn die
## Gebäudeliste des Gebiets leer ist. Eintrag: [typ, x, y].
const STANDARD_SETZEN: Dictionary = {
	"hof": [
		["farmhaus", 700.0, 1100.0],
		["stall", 2420.0, 1100.0],
		["lager", 1520.0, 990.0],
		["brunnen", 1880.0, 1360.0],
		["heuballen", 1200.0, 1400.0],
		["blumenbeet", 980.0, 1260.0],
		["blumenbeet", 2680.0, 1420.0],
		["baum", 460.0, 900.0],
		["baum", 2760.0, 880.0],
		["baum", 1560.0, 860.0],
		["busch", 620.0, 1520.0],
		["stein", 2120.0, 1500.0],
	],
	"stadt": [
		["rathaus", 1600.0, 1020.0],
		["ausstatter", 880.0, 1180.0],
		["eierladen", 2330.0, 1180.0],
		["baum", 360.0, 620.0],
		["baum", 2820.0, 620.0],
		["busch", 520.0, 760.0],
		["busch", 2660.0, 820.0],
		["blumenbeet", 1280.0, 880.0],
		["blumenbeet", 1920.0, 880.0],
	],
	"kolosseum": [
		["kolosseum", 800.0, 560.0],
	],
	"sackgasse": [
		["holzfaellerlager", 420.0, 560.0],
		["erzmine", 1120.0, 270.0],
		["steinbruch", 1560.0, 880.0],
	],
	"waldlichtung": [
		["lagerfeuer", 800.0, 560.0],
		["schild_guide", 560.0, 640.0],
		["schild_run", 1040.0, 640.0],
	],
	"waldsee": [
		["tanne", 260.0, 360.0], ["tanne", 560.0, 250.0], ["tanne", 900.0, 180.0], ["tanne", 1240.0, 160.0],
		["tanne", 1560.0, 130.0], ["tanne", 2240.0, 260.0], ["tanne", 2120.0, 440.0], ["tanne", 2260.0, 760.0],
		["tanne", 1700.0, 1160.0], ["tanne", 2180.0, 1200.0], ["tanne", 1420.0, 1260.0], ["tanne", 470.0, 560.0],
		["tanne", 760.0, 400.0], ["baum", 240.0, 520.0], ["busch", 1360.0, 560.0], ["busch", 2250.0, 900.0],
	],
	"westland": [
		["baum", 420.0, 520.0], ["baum", 760.0, 380.0], ["baum", 1500.0, 520.0],
		["busch", 1240.0, 800.0], ["busch", 560.0, 920.0], ["stein", 860.0, 820.0], ["blumenbeet", 1180.0, 700.0],
	],
}

## Statische Deko (nicht im Spielstand): [typ, x, y].
const STATISCHE_DEKO: Dictionary = {
	"kolosseum": [
		["speerwache", 660.0, 760.0],
		["speerwache", 940.0, 760.0],
	],
	"stadt": [
		["kolosseum_fern", 1740.0, 330.0],
	],
	"kreuzung": [
		["bruecke", 1190.0, 700.0],
		["tanne", 220.0, 200.0], ["tanne", 520.0, 170.0], ["tanne", 700.0, 150.0], ["tanne", 1420.0, 180.0],
		["tanne", 1720.0, 200.0], ["tanne", 260.0, 900.0], ["tanne", 600.0, 930.0], ["tanne", 1420.0, 930.0],
		["tanne", 1740.0, 880.0], ["baum", 260.0, 470.0], ["baum", 1660.0, 470.0],
		["busch", 600.0, 780.0], ["busch", 1420.0, 780.0], ["busch", 1020.0, 880.0], ["busch", 1000.0, 300.0],
	],
	"nordpfad": [
		["tanne", 200.0, 260.0], ["tanne", 460.0, 180.0], ["tanne", 1300.0, 220.0], ["tanne", 1600.0, 260.0],
		["tanne", 1760.0, 520.0], ["tanne", 1400.0, 760.0], ["tanne", 160.0, 760.0], ["tanne", 420.0, 860.0],
		["tanne", 1380.0, 900.0], ["baum", 1080.0, 420.0], ["baum", 1540.0, 620.0], ["busch", 640.0, 700.0],
		["busch", 1120.0, 880.0],
	],
	"sackgasse": [
		["tanne", 140.0, 280.0], ["tanne", 720.0, 220.0], ["tanne", 1760.0, 360.0], ["tanne", 240.0, 820.0],
		["tanne", 1180.0, 720.0], ["baum", 1700.0, 640.0], ["busch", 700.0, 520.0], ["busch", 1300.0, 860.0],
		["stein", 1000.0, 920.0],
	],
	"waldlichtung": [
		["tanne", 260.0, 420.0], ["tanne", 1340.0, 420.0], ["tanne", 300.0, 760.0], ["tanne", 1280.0, 760.0],
		["baum", 180.0, 300.0], ["baum", 1420.0, 300.0], ["busch", 1160.0, 880.0], ["busch", 480.0, 880.0],
	],
}

## Platzhalter-Texte für Stadt-Dienste und Aktionsorte (Runde 5: minimal, ein kurzer Satz).
## Erklärungen stehen im Einstellungen-Panel unter Tutorials (data/tutorials.json).
const DIALOG_TEXTE: Dictionary = {
	"rathaus": "[PLATZHALTER] Rathaus: Statistiken folgen später.",
	"eierladen": "[PLATZHALTER] Eierladen: Eier und Zubehör folgen später.",
	"ausstatter": "[PLATZHALTER] Ausstatter: Ausrüstung folgt später.",
	"kolosseum": "[PLATZHALTER] Kolosseum: Kämpfe folgen später.",
	"holzfaellerlager": "[PLATZHALTER] Holzfällerlager: liefert Holz.",
	"erzmine": "[PLATZHALTER] Erzmine: liefert Erz.",
	"steinbruch": "[PLATZHALTER] Steinbruch: liefert Stein.",
	"runstein": "[PLATZHALTER] Runstein: Runs starten am Schild ‚Run‘.",
	"angelplatz": "[PLATZHALTER] Angelplatz am See: Angeln folgt später.",
	"lagerfeuer": LAGERFEUER_TEXT,
}

## Gebiet-ID dieses Layouts (hof, stadt, kolosseum, waldsee, kreuzung, sackgasse, waldlichtung, westland).
@export var gebiet_id: String = "hof"
## Nach dem Verschieben/Speichern sofort speichern (in Prüfskripten abschaltbar).
@export var automatisch_speichern: bool = true
## Dauer der F150-Fahrt in Sekunden (Prüfskripte verkürzen sie).
@export var fahrt_dauer_sekunden: float = 1.8

# --- Zustand ----------------------------------------------------------------

var _daten: Dictionary = {}
var _groesse: Vector2 = SICHT_FALLBACK
var _ausgaenge: Array[Dictionary] = []

var _hintergrund: Sprite2D = null
var _wege_ebene: Node2D = null
var _welt: Node2D = null
var _schilder_ebene: Node2D = null
var _kamera: Camera2D = null
var _tier_verwaltung: Node = null
var _motor: AudioStreamPlayer = null

var _gebaeude: Array[Dictionary] = []
var _tore: Array[Dictionary] = []
var _wachen: Array[Dictionary] = []
var _aktionen: Array[Dictionary] = []
var _statische_deko: Array[Sprite2D] = []
var _zaun_segmente: Array[Sprite2D] = []
var _wege_kacheln: Dictionary = {}

var _truck: Sprite2D = null
var _truck_ausgang: Dictionary = {}
var _truck_geparkt: Vector2 = Vector2.ZERO
var _fahrt_aktiv: bool = false

var _dialog_ebene: CanvasLayer = null
var _dialog: Control = null

# Runde 4: Panels (Guide, Run-Setup, Run, Sammeln) und Spot-Beschriftungen.
var _panel_ebene: CanvasLayer = null
var _guide_panel: Node = null
var _run_setup_panel: Node = null
var _run_panel: Node = null
var _sammel_panel: Node = null
var _spot_labels: Dictionary = {}

# Eingabe
var _gedrueckt: bool = false
var _bewegt: bool = false
var _druck_start: Vector2 = Vector2.ZERO
var _druck_letzte: Vector2 = Vector2.ZERO
var _aktion: String = ""
var _gezogen_gebaeude: Dictionary = {}
var _gezogene_kachel: Dictionary = {}
var _leer_weg_zelle: Vector2i = Vector2i(-1, -1)
var _tipp_tor: Dictionary = {}
var _tipp_wache: Dictionary = {}
var _tipp_gebaeude: Dictionary = {}
var _tipp_aktion: Dictionary = {}
var _letzter_touch_ms: int = -100000


# --- Aufbau -----------------------------------------------------------------

func _ready() -> void:
	add_to_group("gebiet_layout")
	_gebiet_daten_laden()
	_welt_migration()
	_standard_anlegen()
	_hintergrund_bauen()
	_wege_ebene = Node2D.new()
	_wege_ebene.name = "Wege"
	_wege_ebene.z_index = -10
	add_child(_wege_ebene)
	_welt = Node2D.new()
	_welt.name = "Welt"
	_welt.y_sort_enabled = true
	add_child(_welt)
	_schilder_ebene = Node2D.new()
	_schilder_ebene.name = "Schilder"
	_schilder_ebene.z_index = 10
	add_child(_schilder_ebene)
	_zaun_bauen()
	_statische_objekte_bauen()
	_gebaeude_bauen()
	_beschriftungen_anlegen()
	_tore_bauen()
	_wachen_bauen()
	_truck_bauen()
	_tier_verwaltung_anlegen()
	_panels_anlegen()
	_kamera_bauen()
	_motorsound_bauen()
	_wege_neu_laden()
	EventBus.weg_geaendert.connect(_bei_weg_geaendert)
	EventBus.sammelplaetze_geaendert.connect(_bei_sammelplaetze_geaendert)
	_ankunft_behandeln()


# --- Daten ------------------------------------------------------------------

func _gebiet_daten_laden() -> void:
	var fb: Dictionary = GEBIETS_FALLBACK.get(gebiet_id, {})
	_daten = fb.duplicate(true)
	var eintrag: Dictionary = Datenlader.eintrag("gebiete", "gebiete", gebiet_id)
	if not eintrag.is_empty() and _eintrag_ist_neue_topologie(eintrag, fb):
		_daten = eintrag.duplicate(true)
	_groesse = _groesse_aus_wert(_daten.get("groesse_px", [1280, 720]), SICHT_FALLBACK)
	_ausgaenge = []
	for wert: Variant in _daten.get("ausgaenge", []):
		if typeof(wert) != TYPE_DICTIONARY:
			continue
		var ausgang: Dictionary = wert as Dictionary
		if typeof(ausgang.get("anker")) != TYPE_ARRAY or (ausgang.get("anker") as Array).size() < 2:
			continue
		_ausgaenge.append(ausgang)


## True, wenn data/gebiete.json denselben Ausgangs-Rahmen (Seiten + Ziele) hat wie der Fallback.
## Ältere Daten (z. B. Kreuzung mit leerem Nordziel) werden ignoriert, damit das Layout zur Runde-4-Topologie passt.
func _eintrag_ist_neue_topologie(eintrag: Dictionary, fb: Dictionary) -> bool:
	var liste: Variant = eintrag.get("ausgaenge", null)
	if typeof(liste) != TYPE_ARRAY or (liste as Array).is_empty():
		return false
	if typeof(eintrag.get("groesse_px")) != TYPE_ARRAY:
		return false
	var paare: Array[String] = []
	for wert: Variant in liste as Array:
		if typeof(wert) != TYPE_DICTIONARY:
			return false
		var d: Dictionary = wert as Dictionary
		if not d.has("ziel"):
			return false
		if typeof(d.get("anker")) != TYPE_ARRAY or (d["anker"] as Array).size() < 2:
			return false
		paare.append("%s|%s" % [str(d.get("seite", "")), str(d.get("ziel", ""))])
	var soll: Array[String] = []
	for wert: Variant in fb.get("ausgaenge", []) as Array:
		if typeof(wert) == TYPE_DICTIONARY:
			soll.append("%s|%s" % [str((wert as Dictionary).get("seite", "")), str((wert as Dictionary).get("ziel", ""))])
	if paare.size() != soll.size():
		return false
	for paar: String in soll:
		if not paare.has(paar):
			return false
	return true


## Alte Spielstände (Hoffläche 1280×720 mit alten Gebäudepositionen) einmalig zurücksetzen.
func _welt_migration() -> void:
	if int(GameState.daten.get("welt_version", 0)) < WELT_VERSION:
		var gebaeude: Variant = GameState.daten.get("gebaeude", [])
		if typeof(gebaeude) == TYPE_ARRAY and not (gebaeude as Array).is_empty():
			GameState.daten["gebaeude"] = []
		GameState.daten["welt_version"] = WELT_VERSION


func _standard_anlegen() -> void:
	if not GameState.gebaeude_liste(gebiet_id).is_empty():
		return
	var liste: Array = STANDARD_SETZEN.get(gebiet_id, []) as Array
	if liste.is_empty():
		return
	for wert: Variant in liste:
		var eintrag: Array = wert as Array
		GameState.gebaeude_hinzufuegen(str(eintrag[0]), gebiet_id, Vector2(float(eintrag[1]), float(eintrag[2])))
	if automatisch_speichern:
		SaveManager.speichern()


func _gebaeude_info(typ: String) -> Dictionary:
	var fb: Dictionary = GEBAEUDE_FALLBACK.get(typ, {})
	var info: Dictionary = {
		"typ": typ,
		"name": str(fb.get("name", typ.capitalize())),
		"grafik": str(fb.get("grafik", "")),
		"platzierbar": bool(fb.get("platzierbar", false)),
		"groesse": fb.get("groesse", [120, 120]),
	}
	var eintrag: Dictionary = Datenlader.eintrag("gebaeude", "gebaeude", typ)
	if not eintrag.is_empty():
		var name_wert: String = str(eintrag.get("name", ""))
		if name_wert != "":
			info["name"] = name_wert
		var grafik_wert: String = str(eintrag.get("grafik", ""))
		if grafik_wert.ends_with(".png"):
			info["grafik"] = grafik_wert
		if eintrag.has("platzierbar"):
			info["platzierbar"] = bool(info["platzierbar"]) and bool(eintrag["platzierbar"])
		if typeof(eintrag.get("groesse_px")) == TYPE_ARRAY and (eintrag["groesse_px"] as Array).size() >= 2:
			info["groesse"] = eintrag["groesse_px"]
	return info


# --- Texturen und Hilfsknoten -----------------------------------------------

## Lädt eine PNG-Textur; nutzt den Godot-Import, wenn vorhanden, sonst die Datei direkt.
func _textur(pfad: String) -> Texture2D:
	if pfad == "":
		return null
	if ResourceLoader.exists(pfad):
		var ressource: Resource = load(pfad)
		if ressource is Texture2D:
			return ressource as Texture2D
	if FileAccess.file_exists(pfad):
		var bild: Image = Image.load_from_file(ProjectSettings.globalize_path(pfad))
		if bild != null:
			return ImageTexture.create_from_image(bild)
	return null


## Sprite2D mit Ursprung = Fußpunkt unten mittig (docs/welt_topologie.md 1).
func _bild_knoten(pfad: String, groesse_ersatz: Vector2, fuss: Vector2, knoten_name: String) -> Sprite2D:
	var s: Sprite2D = Sprite2D.new()
	s.name = knoten_name
	var tex: Texture2D = _textur(pfad)
	s.texture = tex
	var groesse: Vector2 = tex.get_size() if tex != null else groesse_ersatz
	s.centered = false
	s.offset = Vector2(-groesse.x * 0.5, -groesse.y)
	s.position = fuss
	s.set_meta("basis_groesse", groesse)
	s.set_meta("grafik_pfad", pfad)
	return s


func _knoten_groesse(s: Sprite2D) -> Vector2:
	if s.has_meta("basis_groesse"):
		var wert: Variant = s.get_meta("basis_groesse")
		if typeof(wert) == TYPE_VECTOR2:
			return wert as Vector2
	if s.texture != null:
		return s.texture.get_size()
	return Vector2(100.0, 100.0)


## Rechteck eines Fußpunkt-Sprites in Weltkoordinaten.
func _knoten_rechteck(s: Sprite2D, rand: float = 0.0) -> Rect2:
	var groesse: Vector2 = _knoten_groesse(s)
	var breite: float = groesse.x * absf(s.scale.x)
	var hoehe: float = groesse.y * absf(s.scale.y)
	return Rect2(s.position.x - breite * 0.5 - rand, s.position.y - hoehe - rand, breite + 2.0 * rand, hoehe + 2.0 * rand)


func _groesse_aus_wert(wert: Variant, standard: Vector2 = Vector2(1280.0, 720.0)) -> Vector2:
	if typeof(wert) == TYPE_VECTOR2:
		return wert as Vector2
	if typeof(wert) == TYPE_ARRAY and (wert as Array).size() >= 2:
		return Vector2(float((wert as Array)[0]), float((wert as Array)[1]))
	return standard


func _ausgang_anker(ausgang: Dictionary) -> Vector2:
	var wert: Variant = ausgang.get("anker", [0.0, 0.0])
	if typeof(wert) == TYPE_ARRAY and (wert as Array).size() >= 2:
		return Vector2(float((wert as Array)[0]), float((wert as Array)[1]))
	return Vector2.ZERO


func _ausgang_fahrzeug(ausgang: Dictionary) -> Vector2:
	var wert: Variant = ausgang.get("fahrzeug", null)
	if typeof(wert) == TYPE_ARRAY and (wert as Array).size() >= 2:
		return Vector2(float((wert as Array)[0]), float((wert as Array)[1]))
	if F150_GEPARKT.has(gebiet_id):
		return F150_GEPARKT[gebiet_id] as Vector2
	return _ausgang_anker(ausgang)


func _ausgang_text(ausgang: Dictionary) -> String:
	var text: String = str(ausgang.get("label", ""))
	if text == "":
		text = str(ausgang.get("ziel", ""))
	if text.begins_with("←") or text.begins_with("→") or text.begins_with("↑") or text.begins_with("↓"):
		return text
	match str(ausgang.get("seite", "")):
		"links":
			return "← " + text
		"rechts":
			return text + " →"
		"oben":
			return "↑ " + text
		"unten":
			return "↓ " + text
	return text


func _schild_anlegen(text: String, mitte_oben: Vector2, breite: float = 300.0) -> Label:
	var label: Label = Label.new()
	label.name = "Schild"
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size = Vector2(breite, 32.0)
	label.position = Vector2(mitte_oben.x - breite * 0.5, mitte_oben.y)
	label.position.x = clampf(label.position.x, 6.0, maxf(6.0, _groesse.x - breite - 6.0))
	label.position.y = clampf(label.position.y, 6.0, maxf(6.0, _groesse.y - 36.0))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", Color("4b372b"))
	label.add_theme_color_override("font_outline_color", Color(0.99, 0.95, 0.86, 0.95))
	label.add_theme_constant_override("outline_size", 8)
	_schilder_ebene.add_child(label)
	return label


# --- Welt bauen -------------------------------------------------------------

func _hintergrund_bauen() -> void:
	var tex: Texture2D = _textur(HINTERGRUND_PFAD % gebiet_id)
	_hintergrund = Sprite2D.new()
	_hintergrund.name = "Hintergrund"
	_hintergrund.centered = false
	_hintergrund.texture = tex
	if tex != null and tex.get_width() > 0 and tex.get_height() > 0:
		_hintergrund.scale = Vector2(_groesse.x / float(tex.get_width()), _groesse.y / float(tex.get_height()))
	_hintergrund.z_index = -100
	add_child(_hintergrund)


func _zaun_bauen() -> void:
	_zaun_segmente.clear()
	if gebiet_id != "hof":
		return
	var tex: Texture2D = _textur(HOF_ZAUN_SEGMENT)
	var groesse: Vector2 = tex.get_size() if tex != null else Vector2(192.0, 96.0)
	# Oben und unten: gleichmäßig über die Zaunbreite verteilt.
	var schritt_x: float = HOF_ZAUN.size.x / float(HOF_ZAUN_ANZAHL_OBEN)
	for i: int in HOF_ZAUN_ANZAHL_OBEN:
		var cx: float = HOF_ZAUN.position.x + (float(i) + 0.5) * schritt_x
		_zaun_segment(tex, groesse, Vector2(cx, HOF_ZAUN.position.y))
		_zaun_segment(tex, groesse, Vector2(cx, HOF_ZAUN.end.y))
	# Links und rechts: 9 Segmente je Seite von oben nach unten.
	for i: int in HOF_ZAUN_ANZAHL_SEITE:
		var cy: float = HOF_ZAUN.position.y + groesse.y + float(i) * 98.0
		_zaun_segment(tex, groesse, Vector2(HOF_ZAUN.position.x, cy))
		_zaun_segment(tex, groesse, Vector2(HOF_ZAUN.end.x, cy))


func _zaun_segment(tex: Texture2D, groesse: Vector2, fuss: Vector2) -> void:
	var rechteck: Rect2 = Rect2(fuss.x - groesse.x * 0.5, fuss.y - groesse.y, groesse.x, groesse.y)
	for aussparung: Variant in HOF_ZAUN_AUSSPARUNGEN:
		if rechteck.intersects(aussparung as Rect2):
			return
	var s: Sprite2D = Sprite2D.new()
	s.name = "Zaun"
	s.texture = tex
	s.centered = false
	s.offset = Vector2(-groesse.x * 0.5, -groesse.y)
	s.position = fuss
	s.set_meta("basis_groesse", groesse)
	_welt.add_child(s)
	_zaun_segmente.append(s)


func _statische_objekte_bauen() -> void:
	_aktionen.clear()
	_statische_deko.clear()
	for wert: Variant in STATISCHE_DEKO.get(gebiet_id, []):
		var eintrag: Array = wert as Array
		var typ: String = str(eintrag[0])
		var info: Dictionary = _gebaeude_info(typ)
		var s: Sprite2D = _bild_knoten(
			str(info["grafik"]),
			_groesse_aus_wert(info.get("groesse"), Vector2(110.0, 180.0)),
			Vector2(float(eintrag[1]), float(eintrag[2])),
			_eindeutiger_weltname("Deko_" + typ)
		)
		_welt.add_child(s)
		_statische_deko.append(s)
	if gebiet_id == "waldsee":
		# Kein Brunnen mehr: Angelplatz als eigener Steg-Platzhalter (docs/welt_topologie.md 2.4).
		var s2: Sprite2D = _bild_knoten("res://assets/art/deko/angelplatz.png", Vector2(140.0, 80.0), Vector2(1120.0, 520.0), "Angelplatz")
		_welt.add_child(s2)
		_aktionen.append({"knoten": s2, "titel": "Angelplatz", "text": str(DIALOG_TEXTE.get("angelplatz", ""))})
	if gebiet_id == "nordpfad":
		# Platzhalter-Schild am Ende des Nordwegs (docs/welt_topologie.md 2.9).
		var s3: Sprite2D = _bild_knoten(TOR_TEXTUR, Vector2(160.0, 120.0), Vector2(520.0, 430.0), "Schild_Nordpfad")
		_welt.add_child(s3)
		_aktionen.append({"knoten": s3, "titel": "Nordpfad", "text": NORDPFAD_SCHILD_TEXT})


## Sprite-Name innerhalb der Welt eindeutig halten (z. B. Deko_tanne, Deko_tanne_2).
func _eindeutiger_weltname(basis: String) -> String:
	if _welt == null or _welt.get_node_or_null(NodePath(basis)) == null:
		return basis
	var nummer: int = 2
	while _welt.get_node_or_null(NodePath("%s_%d" % [basis, nummer])) != null:
		nummer += 1
	return "%s_%d" % [basis, nummer]


func _gebaeude_bauen() -> void:
	_gebaeude.clear()
	for wert: Variant in GameState.gebaeude_liste(gebiet_id):
		if typeof(wert) != TYPE_DICTIONARY:
			continue
		var eintrag: Dictionary = wert as Dictionary
		var typ: String = str(eintrag.get("typ", ""))
		if typ == "":
			continue
		var instanz_id: String = str(eintrag.get("instanz_id", ""))
		var info: Dictionary = _gebaeude_info(typ)
		var fuss: Vector2 = GameState.gebaeude_position(instanz_id)
		var s: Sprite2D = _bild_knoten(
			str(info["grafik"]),
			_groesse_aus_wert(info.get("groesse"), Vector2(120.0, 120.0)),
			fuss,
			"Gebaeude_" + instanz_id
		)
		_welt.add_child(s)
		# Runde 4: Aktionen je Typ (Sammel-Spot, Guide-Schild, Run-Schild, Lagerfeuer-Hinweis).
		var aktion: String = ""
		if typ == "lagerfeuer":
			aktion = "hinweis"
		elif typ == "schild_guide":
			aktion = "guide"
		elif typ == "schild_run":
			aktion = "run"
		var sammel_spot: String = typ if GameState.SAMMELPLAETZE.has(typ) else ""
		var anzeige_name: String = str(info.get("name", typ))
		if sammel_spot != "":
			anzeige_name = str(SPOT_LABEL_FALLBACK.get(sammel_spot, anzeige_name))
		var dialog_text: String = str(DIALOG_TEXTE.get(typ, ""))
		if typ == "lagerfeuer":
			dialog_text = LAGERFEUER_TEXT
		_gebaeude.append({
			"instanz_id": instanz_id,
			"typ": typ,
			"knoten": s,
			"platzierbar": bool(info.get("platzierbar", false)) and gebiet_id == "hof",
			"name": anzeige_name,
			"dialog": dialog_text,
			"aktion": aktion,
			"sammel_spot": sammel_spot,
		})


## Runde 4: Beschriftungen der Gebäude mit Aktion (Sammel-Spots: Name + „x/2 Tiere“; Schilder: Guide/Run).
## In-World-Text bleibt minimal (docs/welt_topologie.md 2.7/2.8).
func _beschriftungen_anlegen() -> void:
	_spot_labels.clear()
	# Sichtbarer Kamerabereich beim Start: Spot-Beschriftungen nicht an den Bildrand schieben
	# (z. B. Holzfällerlager links, Steinbruch rechts im Ressourcenlager).
	var sicht: Vector2 = _sicht_groesse()
	var kamera_mitte: Vector2 = _klemme_kamera(_kamera_start())
	var sicht_links: float = kamera_mitte.x - sicht.x * 0.5
	var sicht_rechts: float = kamera_mitte.x + sicht.x * 0.5
	for geb: Dictionary in _gebaeude:
		var knoten: Sprite2D = geb["knoten"] as Sprite2D
		if knoten == null:
			continue
		var typ: String = str(geb.get("typ", ""))
		var hoehe: float = _knoten_groesse(knoten).y
		var name_text: String = str(geb.get("name", typ))
		var sammel_spot: String = str(geb.get("sammel_spot", ""))
		if sammel_spot != "":
			var oben: float = knoten.position.y - hoehe - 66.0
			var name_y: float = oben
			var zahl_y: float = oben + 32.0
			if oben < 8.0:
				# Zu weit oben (z. B. Erzmine): Beschriftung unter den Fußpunkt legen.
				name_y = knoten.position.y + 4.0
				zahl_y = knoten.position.y + 36.0
			var label_mitte_x: float = clampf(knoten.position.x, sicht_links + 170.0, sicht_rechts - 170.0)
			_schild_anlegen(name_text, Vector2(label_mitte_x, name_y), 320.0)
			var zahl_label: Label = _schild_anlegen("", Vector2(label_mitte_x, zahl_y), 320.0)
			zahl_label.name = "Tierzahl_" + sammel_spot
			zahl_label.add_theme_font_size_override("font_size", 18)
			zahl_label.add_theme_color_override("font_color", Color("6b4f3a"))
			zahl_label.add_theme_constant_override("outline_size", 6)
			_spot_labels[sammel_spot] = zahl_label
		elif typ == "schild_guide" or typ == "schild_run":
			_schild_anlegen(name_text, Vector2(knoten.position.x, knoten.position.y - hoehe - 40.0), 220.0)
	_spot_labels_aktualisieren()


func _spot_labels_aktualisieren() -> void:
	for spot: Variant in _spot_labels.keys():
		var label: Variant = _spot_labels[spot]
		if not (label is Label) or not is_instance_valid(label):
			continue
		var anzahl: int = GameState.sammelplatz_tiere(str(spot)).size()
		(label as Label).text = "%d/%d Tiere" % [anzahl, GameState.SAMMEL_MAX_TIERE]


func _bei_sammelplaetze_geaendert() -> void:
	_spot_labels_aktualisieren()


## Runde 4: Panels (über dem HUD) anlegen und untereinander verdrahten.
func _panels_anlegen() -> void:
	if _panel_ebene != null:
		return
	_panel_ebene = CanvasLayer.new()
	_panel_ebene.name = "PanelEbene"
	_panel_ebene.layer = 22
	add_child(_panel_ebene)
	_guide_panel = GuidePanelSkript.new()
	_guide_panel.name = "GuidePanel"
	_panel_ebene.add_child(_guide_panel)
	_sammel_panel = SammelPanelSkript.new()
	_sammel_panel.name = "SammelPanel"
	_panel_ebene.add_child(_sammel_panel)
	_run_panel = RunPanelSkript.new()
	_run_panel.name = "RunPanel"
	_panel_ebene.add_child(_run_panel)
	_run_setup_panel = RunSetupPanelSkript.new()
	_run_setup_panel.name = "RunSetupPanel"
	_run_setup_panel.set("run_panel", _run_panel)
	_panel_ebene.add_child(_run_setup_panel)
	for panel: Variant in [_guide_panel, _sammel_panel, _run_panel, _run_setup_panel]:
		if panel is Node:
			(panel as Node).set("automatisch_speichern", automatisch_speichern)


## True, wenn Guide-, Run-Setup-, Run-, Sammel- oder das Einstellungen-Panel (HUD) gerade offen ist.
func panel_ist_offen() -> bool:
	for panel: Variant in [_guide_panel, _run_setup_panel, _run_panel, _sammel_panel]:
		if panel is Node and is_instance_valid(panel) and (panel as Node).has_method("ist_offen"):
			if bool((panel as Node).call("ist_offen")):
				return true
	return _einstellungen_offen()


## True, wenn das Einstellungen-Panel (HUD, Gruppe "einstellungen_panel") offen ist.
func _einstellungen_offen() -> bool:
	if not is_inside_tree():
		return false
	for knoten: Node in get_tree().get_nodes_in_group("einstellungen_panel"):
		if knoten.has_method("ist_offen") and bool(knoten.call("ist_offen")):
			return true
	return false


## True, solange ein Run läuft (Run-Panel offen und noch nicht beendet).
func run_laeuft() -> bool:
	return _run_panel != null and is_instance_valid(_run_panel) and bool(_run_panel.call("ist_offen")) and not bool(_run_panel.call("ist_beendet"))


func _panel_offen() -> bool:
	return panel_ist_offen()


func _run_laeuft() -> bool:
	return run_laeuft()


func _tore_bauen() -> void:
	_tore.clear()
	for ausgang: Dictionary in _ausgaenge:
		var art: String = str(ausgang.get("art", "tor"))
		if art == "f150":
			_tore.append({"ausgang": ausgang, "knoten": null, "ziel": str(ausgang.get("ziel", "")), "gesperrt": false})
			continue
		var anker: Vector2 = _ausgang_anker(ausgang)
		var s: Sprite2D = _bild_knoten(TOR_TEXTUR, Vector2(160.0, 120.0), anker, "Tor_" + str(ausgang.get("ziel", "leer")))
		_welt.add_child(s)
		_tore.append({"ausgang": ausgang, "knoten": s, "ziel": str(ausgang.get("ziel", "")), "gesperrt": _ausgang_gesperrt(ausgang)})
		var hoehe: float = _knoten_groesse(s).y
		var label_x: float = anker.x
		var seite: String = str(ausgang.get("seite", ""))
		if seite == "links":
			label_x += 200.0
		elif seite == "rechts":
			label_x -= 200.0
		elif seite == "oben":
			# Tor am oberen Rand (z. B. Kolosseum): Schild rechts neben das Tor, damit es lesbar bleibt.
			label_x += 230.0
		var label_y: float = anker.y - hoehe - 42.0
		if label_y < 70.0:
			label_y = anker.y + 12.0
		_schild_anlegen(_ausgang_text(ausgang), Vector2(label_x, label_y), 300.0)


## True, wenn der Ausgang eine Sperre hat, die noch nicht erfüllt ist (docs/welt_topologie.md 3).
func _ausgang_gesperrt(ausgang: Dictionary) -> bool:
	var schluessel: String = str(ausgang.get("sperre", ""))
	if schluessel == "":
		return false
	return not GameState.fortschritt_erfuellt(schluessel)


## Wachen vor gesperrten Ausgängen (docs/welt_topologie.md 2.2): gekreuzte Speere, solange gesperrt;
## danach zwei Wachen seitlich des Weges.
func _wachen_bauen() -> void:
	_wachen.clear()
	for ausgang: Dictionary in _ausgaenge:
		if str(ausgang.get("sperre", "")) == "":
			continue
		if _ausgang_gesperrt(ausgang):
			var s: Sprite2D = _bild_knoten(WACHEN_GESPERRT_TEXTUR, Vector2(240.0, 190.0), _wachen_position_gesperrt(ausgang), "Wachen_gekreuzt")
			_welt.add_child(s)
			_wachen.append({"knoten": s, "art": "gesperrt", "ausgang": ausgang, "gesperrt": true})
		else:
			var stellen: Array = _wachen_positionen_frei(ausgang)
			for i: int in stellen.size():
				var s2: Sprite2D = _bild_knoten(WACHEN_FREI_TEXTUR, Vector2(110.0, 180.0), stellen[i] as Vector2, "Wache_frei_%d" % (i + 1))
				_welt.add_child(s2)
				_wachen.append({"knoten": s2, "art": "frei", "ausgang": ausgang, "gesperrt": false})


func _wachen_position_gesperrt(ausgang: Dictionary) -> Vector2:
	if gebiet_id == "stadt" and str(ausgang.get("ziel", "")) == "kolosseum":
		return WACHEN_STADT_GESPERRT
	return _ausgang_anker(ausgang)


func _wachen_positionen_frei(ausgang: Dictionary) -> Array:
	if gebiet_id == "stadt" and str(ausgang.get("ziel", "")) == "kolosseum":
		return WACHEN_STADT_FREI.duplicate()
	var anker: Vector2 = _ausgang_anker(ausgang)
	return [anker + Vector2(-120.0, 0.0), anker + Vector2(120.0, 0.0)]


func _wachen_bei(welt: Vector2) -> Dictionary:
	var treffer: Dictionary = {}
	var beste_y: float = -INF
	for wache: Dictionary in _wachen:
		var knoten: Variant = wache.get("knoten")
		if not (knoten is Sprite2D) or not is_instance_valid(knoten):
			continue
		var s: Sprite2D = knoten as Sprite2D
		if _knoten_rechteck(s, 8.0).has_point(welt) and s.position.y > beste_y:
			beste_y = s.position.y
			treffer = wache
	return treffer


func _wache_getippt(wache: Dictionary) -> void:
	if wache.is_empty():
		return
	if bool(wache.get("gesperrt", false)):
		var ausgang: Dictionary = wache.get("ausgang", {}) as Dictionary
		_dialog_oeffnen(WACHEN_TITEL, _gesperrt_hinweis(ausgang))
		return
	_dialog_oeffnen("Speer-Wachen", WACHEN_FREI_GRUSS)


func _gesperrt_hinweis(ausgang: Dictionary) -> String:
	var text: String = str(ausgang.get("hinweis_gesperrt", ""))
	if text == "":
		text = "Hier ist der Weg noch gesperrt."
	return text


func _truck_bauen() -> void:
	_truck = null
	_truck_ausgang = {}
	for tor: Dictionary in _tore:
		var ausgang: Dictionary = tor["ausgang"] as Dictionary
		if str(ausgang.get("art", "tor")) == "f150":
			_truck_ausgang = ausgang
			break
	if _truck_ausgang.is_empty():
		return
	_truck_geparkt = _ausgang_fahrzeug(_truck_ausgang)
	_truck = _bild_knoten(F150_TEXTUR, Vector2(260.0, 120.0), _truck_geparkt, "FordF150")
	if str(_truck_ausgang.get("seite", "")) == "links":
		_truck.scale.x = -1.0
	_welt.add_child(_truck)
	var hoehe: float = _knoten_groesse(_truck).y
	# Schild über dem Truck; im Hof etwas nach rechts, damit es in der Startansicht ganz lesbar ist.
	var label_x: float = _truck_geparkt.x
	if str(_truck_ausgang.get("seite", "")) == "links":
		label_x += 300.0
	_schild_anlegen(_ausgang_text(_truck_ausgang), Vector2(label_x, _truck_geparkt.y - hoehe - 44.0), 360.0)


func _tier_verwaltung_anlegen() -> void:
	_tier_verwaltung = null
	if not ResourceLoader.exists(TIER_VERWALTUNG_SZENE):
		return
	var ressource: Resource = load(TIER_VERWALTUNG_SZENE)
	if not (ressource is PackedScene):
		return
	_tier_verwaltung = (ressource as PackedScene).instantiate()
	if _tier_verwaltung == null:
		return
	_tier_verwaltung.name = "TierVerwaltung"
	_welt.add_child(_tier_verwaltung)


func _motorsound_bauen() -> void:
	_motor = AudioStreamPlayer.new()
	_motor.name = "Motor"
	_motor.volume_db = -6.0
	add_child(_motor)


# --- Kamera -----------------------------------------------------------------

func _kamera_bauen() -> void:
	_kamera = Camera2D.new()
	_kamera.name = "Kamera"
	_kamera.enabled = true
	_kamera.position_smoothing_enabled = false
	_kamera.limit_left = 0
	_kamera.limit_top = 0
	_kamera.limit_right = int(round(_groesse.x))
	_kamera.limit_bottom = int(round(_groesse.y))
	_kamera.position = _klemme_kamera(_kamera_start())
	add_child(_kamera)


func _kamera_start() -> Vector2:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--kamera="):
			var teile: PackedStringArray = argument.substr(9).split(",")
			if teile.size() >= 2 and teile[0].strip_edges().is_valid_float() and teile[1].strip_edges().is_valid_float():
				return Vector2(float(teile[0]), float(teile[1]))
	var fb: Dictionary = GEBIETS_FALLBACK.get(gebiet_id, {})
	var wert: Variant = _daten.get("kamera_start", fb.get("kamera_start", null))
	if typeof(wert) == TYPE_ARRAY and (wert as Array).size() >= 2:
		return Vector2(float((wert as Array)[0]), float((wert as Array)[1]))
	return _groesse * 0.5


func _sicht_groesse() -> Vector2:
	var vp: Viewport = get_viewport()
	if vp != null:
		var sicht: Vector2 = vp.get_visible_rect().size
		if sicht.x > 1.0 and sicht.y > 1.0:
			return sicht
	return SICHT_FALLBACK


func _klemme_kamera(ziel: Vector2) -> Vector2:
	var sicht: Vector2 = _sicht_groesse()
	var halb: Vector2 = sicht * 0.5
	var ergebnis: Vector2 = ziel
	if _groesse.x <= sicht.x:
		ergebnis.x = _groesse.x * 0.5
	else:
		ergebnis.x = clampf(ziel.x, halb.x, _groesse.x - halb.x)
	if _groesse.y <= sicht.y:
		ergebnis.y = _groesse.y * 0.5
	else:
		ergebnis.y = clampf(ziel.y, halb.y, _groesse.y - halb.y)
	return ergebnis


## Setzt den Kamera-Fokus (geklemmt auf die Weltgröße).
func kamera_setzen(ziel: Vector2) -> void:
	if _kamera != null:
		_kamera.position = _klemme_kamera(ziel)


func _kamera_verschieben(delta: Vector2) -> void:
	if _kamera != null:
		_kamera.position = _klemme_kamera(_kamera.position + delta)


## Bildschirmposition (Viewport, 1280×720-Logik) eines Weltpunkts.
func bildschirm_position(welt: Vector2) -> Vector2:
	var kamera_pos: Vector2 = _kamera.position if _kamera != null else _groesse * 0.5
	return welt - kamera_pos + _sicht_groesse() * 0.5


func _welt_pos(bildschirm: Vector2) -> Vector2:
	var kamera_pos: Vector2 = _kamera.position if _kamera != null else _groesse * 0.5
	return bildschirm + kamera_pos - _sicht_groesse() * 0.5


# --- F150-Fahrt -------------------------------------------------------------

func _ankunft_behandeln() -> void:
	var ankunft: String = GameState.letzte_ankunft
	if ankunft == "":
		return
	if gebiet_id == "hof" and ankunft == "hof_von_stadt" and _truck != null:
		GameState.letzte_ankunft = ""
		_fahrt_aktiv = true
		_truck.position.x = _truck_geparkt.x - 470.0
		_motor_abspielen()
		var tween: Tween = create_tween()
		tween.tween_property(_truck, "position:x", _truck_geparkt.x, maxf(0.02, fahrt_dauer_sekunden)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		await tween.finished
		if not is_inside_tree():
			return
		_motor_stoppen()
		_fahrt_aktiv = false
	else:
		# Merker passt nicht (mehr) zu diesem Gebiet: nur zurücksetzen.
		GameState.letzte_ankunft = ""


func _fahrt_starten(ziel: String) -> void:
	if _fahrt_aktiv or _truck == null or ziel == "":
		return
	var seite: String = str(_truck_ausgang.get("seite", "links"))
	var richtung: float = -1.0 if seite == "links" else 1.0
	_fahrt_aktiv = true
	_aktion = ""
	_gedrueckt = false
	_gezogen_gebaeude = {}
	_gezogene_kachel = {}
	_motor_abspielen()
	var dauer: float = maxf(0.02, fahrt_dauer_sekunden)
	var von_x: float = _truck.position.x
	var nach_x: float = von_x + richtung * 520.0
	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(_truck, "position:x", nach_x, dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	if _kamera != null:
		var sicht: Vector2 = _sicht_groesse()
		var wunsch: Vector2 = _kamera.position
		wunsch.x = (sicht.x * 0.5) if richtung < 0.0 else (_groesse.x - sicht.x * 0.5)
		var kamera_ziel: Vector2 = _klemme_kamera(wunsch)
		tween.tween_property(_kamera, "position:x", kamera_ziel.x, dauer).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	if not is_inside_tree():
		return
	_motor_stoppen()
	# Merker beschreibt die Ankunft im Zielgebiet: "<Ziel>_von_<Start>".
	if ziel == "stadt":
		GameState.letzte_ankunft = "stadt_von_hof"
	elif ziel == "hof":
		GameState.letzte_ankunft = "hof_von_stadt"
	else:
		GameState.letzte_ankunft = ""
	_fahrt_aktiv = false
	GameState.gebiet_wechseln(ziel)


func _motor_abspielen() -> void:
	if _motor == null:
		return
	_motor.stream = Motorsound.erzeuge_stream(maxf(0.2, fahrt_dauer_sekunden + 0.3))
	_motor.volume_db = -6.0
	_motor.play()


func _motor_stoppen() -> void:
	if _motor != null and _motor.playing:
		_motor.stop()


# --- Wege (platzierbare Dekorationswege) ------------------------------------

func _bei_weg_geaendert(_instanz_id: String) -> void:
	if not is_inside_tree():
		return
	_wege_neu_laden()


func _wege_neu_laden() -> void:
	if _wege_ebene == null:
		return
	for kind: Node in _wege_ebene.get_children():
		_wege_ebene.remove_child(kind)
		kind.queue_free()
	_wege_kacheln.clear()
	if gebiet_id != "hof":
		return
	for wert: Variant in GameState.wege_liste(gebiet_id):
		if typeof(wert) != TYPE_DICTIONARY:
			continue
		var eintrag: Dictionary = wert as Dictionary
		var instanz_id: String = str(eintrag.get("instanz_id", ""))
		if instanz_id == "":
			continue
		var typ: String = str(eintrag.get("typ", "gerade"))
		var s: Sprite2D = Sprite2D.new()
		s.name = "Weg_" + instanz_id
		s.texture = _textur(str(WEG_TEXTUREN.get(typ, WEG_TEXTUREN["gerade"])))
		s.position = GameState.weg_position(instanz_id)
		s.rotation_degrees = float(int(eintrag.get("rotation", 0)) * 90)
		s.set_meta("instanz_id", instanz_id)
		_wege_ebene.add_child(s)
		_wege_kacheln[instanz_id] = s


func _wege_modus_aktiv() -> bool:
	return gebiet_id == "hof" and bool(GameState.weg_werkzeug.get("aktiv", false))


func _zelle_aus_welt(welt: Vector2) -> Vector2i:
	var col: int = int(floor((welt.x - WEG_RASTER_ORIGIN.x) / WEG_KACHEL))
	var row: int = int(floor((welt.y - WEG_RASTER_ORIGIN.y) / WEG_KACHEL))
	return Vector2i(col, row)


func _zelle_gueltig(zelle: Vector2i) -> bool:
	return zelle.x >= 0 and zelle.x < WEG_RASTER_SPALTEN and zelle.y >= 0 and zelle.y < WEG_RASTER_ZEILEN


func _zelle_geklemmt(zelle: Vector2i) -> Vector2i:
	return Vector2i(clampi(zelle.x, 0, WEG_RASTER_SPALTEN - 1), clampi(zelle.y, 0, WEG_RASTER_ZEILEN - 1))


func _zellen_mitte(zelle: Vector2i) -> Vector2:
	return WEG_RASTER_ORIGIN + Vector2((float(zelle.x) + 0.5) * WEG_KACHEL, (float(zelle.y) + 0.5) * WEG_KACHEL)


func _kachel_id_bei(welt: Vector2) -> String:
	var zelle: Vector2i = _zelle_aus_welt(welt)
	if not _zelle_gueltig(zelle):
		return ""
	for wert: Variant in GameState.wege_liste(gebiet_id):
		if typeof(wert) != TYPE_DICTIONARY:
			continue
		var eintrag: Dictionary = wert as Dictionary
		var instanz_id: String = str(eintrag.get("instanz_id", ""))
		if instanz_id != "" and _zelle_aus_welt(GameState.weg_position(instanz_id)) == zelle:
			return instanz_id
	return ""


func _zelle_belegt(zelle: Vector2i, ausser_id: String) -> bool:
	for wert: Variant in GameState.wege_liste(gebiet_id):
		if typeof(wert) != TYPE_DICTIONARY:
			continue
		var eintrag: Dictionary = wert as Dictionary
		var instanz_id: String = str(eintrag.get("instanz_id", ""))
		if instanz_id == "" or instanz_id == ausser_id:
			continue
		if _zelle_aus_welt(GameState.weg_position(instanz_id)) == zelle:
			return true
	return false


func _zelle_durch_objekt(zelle: Vector2i) -> bool:
	var mitte: Vector2 = _zellen_mitte(zelle)
	var zell_rechteck: Rect2 = Rect2(mitte.x - WEG_KACHEL * 0.5, mitte.y - WEG_KACHEL * 0.5, WEG_KACHEL, WEG_KACHEL)
	for geb: Dictionary in _gebaeude:
		var knoten: Sprite2D = geb["knoten"] as Sprite2D
		if _knoten_rechteck(knoten).intersects(zell_rechteck):
			return true
	for akt: Dictionary in _aktionen:
		var akt_knoten: Sprite2D = akt["knoten"] as Sprite2D
		if _knoten_rechteck(akt_knoten).intersects(zell_rechteck):
			return true
	return false


func _weg_legen(zelle: Vector2i) -> void:
	if gebiet_id != "hof" or not _zelle_gueltig(zelle):
		return
	if _zelle_belegt(zelle, "") or _zelle_durch_objekt(zelle):
		return
	var werkzeug: Dictionary = GameState.weg_werkzeug
	var typ: String = str(werkzeug.get("typ", "gerade"))
	var rotation: int = int(werkzeug.get("rotation", 0))
	var instanz_id: String = GameState.weg_hinzufuegen(typ, gebiet_id, _zellen_mitte(zelle), rotation)
	if instanz_id != "":
		_speichern()


# --- Eingabe: Treffer -------------------------------------------------------

func _gebaeude_bei(welt: Vector2) -> Dictionary:
	var treffer: Dictionary = {}
	var beste_y: float = -INF
	for geb: Dictionary in _gebaeude:
		var knoten: Sprite2D = geb["knoten"] as Sprite2D
		if knoten == null or not is_instance_valid(knoten):
			continue
		if _knoten_rechteck(knoten).has_point(welt) and knoten.position.y > beste_y:
			beste_y = knoten.position.y
			treffer = geb
	return treffer


func _tor_bei(welt: Vector2) -> Dictionary:
	for tor: Dictionary in _tore:
		var knoten: Variant = tor["knoten"]
		if knoten == null or not (knoten is Sprite2D):
			continue
		if _knoten_rechteck(knoten as Sprite2D, 12.0).has_point(welt):
			return tor
	return {}


func _aktion_bei(welt: Vector2) -> Dictionary:
	var treffer: Dictionary = {}
	var beste_y: float = -INF
	for akt: Dictionary in _aktionen:
		var knoten: Sprite2D = akt["knoten"] as Sprite2D
		if knoten != null and _knoten_rechteck(knoten).has_point(welt) and knoten.position.y > beste_y:
			beste_y = knoten.position.y
			treffer = akt
	return treffer


func _truck_getroffen(welt: Vector2) -> bool:
	return _truck != null and _knoten_rechteck(_truck).has_point(welt)


# --- Eingabe: Ablauf --------------------------------------------------------

func _presse(screen_pos: Vector2) -> void:
	if _fahrt_aktiv or dialog_ist_offen() or _panel_offen():
		return
	_gedrueckt = true
	_bewegt = false
	_druck_start = screen_pos
	_druck_letzte = screen_pos
	_aktion = ""
	_gezogen_gebaeude = {}
	_gezogene_kachel = {}
	_tipp_tor = {}
	_tipp_wache = {}
	_tipp_gebaeude = {}
	_tipp_aktion = {}
	_leer_weg_zelle = Vector2i(-1, -1)
	var welt: Vector2 = _welt_pos(screen_pos)
	if _wege_modus_aktiv():
		var kachel_id: String = _kachel_id_bei(welt)
		if kachel_id != "":
			if bool(GameState.weg_werkzeug.get("entfernen", false)):
				_gedrueckt = false
				if GameState.weg_entfernen(kachel_id):
					_speichern()
				return
			_aktion = "kachel"
			var kachel_knoten: Variant = _wege_kacheln.get(kachel_id)
			_gezogene_kachel = {
				"instanz_id": kachel_id,
				"knoten": kachel_knoten if kachel_knoten is Sprite2D else null,
				"start": GameState.weg_position(kachel_id),
				"ziel": Vector2i(-1, -1),
			}
			return
		if not _gebaeude_bei(welt).is_empty() or not _tor_bei(welt).is_empty() or not _aktion_bei(welt).is_empty() or _truck_getroffen(welt):
			_aktion = "gesperrt"
			return
		_aktion = "leer_weg"
		_leer_weg_zelle = _zelle_aus_welt(welt)
		return
	if _truck_getroffen(welt):
		_aktion = "truck"
		return
	var wache: Dictionary = _wachen_bei(welt)
	if not wache.is_empty():
		_aktion = "wache"
		_tipp_wache = wache
		return
	var tor: Dictionary = _tor_bei(welt)
	if not tor.is_empty():
		_aktion = "tor"
		_tipp_tor = tor
		return
	var gebaeude: Dictionary = _gebaeude_bei(welt)
	if not gebaeude.is_empty():
		if bool(gebaeude["platzierbar"]):
			var knoten: Sprite2D = gebaeude["knoten"] as Sprite2D
			_aktion = "gebaeude"
			_gezogen_gebaeude = {"eintrag": gebaeude, "knoten": knoten, "versatz": knoten.position - welt}
		elif str(gebaeude.get("dialog", "")) != "" or str(gebaeude.get("aktion", "")) != "" or str(gebaeude.get("sammel_spot", "")) != "":
			_aktion = "aktion_tipp"
			_tipp_gebaeude = gebaeude
		else:
			_aktion = "gesperrt"
		return
	var aktion: Dictionary = _aktion_bei(welt)
	if not aktion.is_empty():
		_aktion = "aktion_tipp"
		_tipp_aktion = aktion
		return
	_aktion = "kamera"


func _bewege(screen_pos: Vector2) -> void:
	if not _gedrueckt or _fahrt_aktiv:
		return
	if not _bewegt and screen_pos.distance_to(_druck_start) < ZIEH_SCHWELLE:
		return
	_bewegt = true
	var delta: Vector2 = screen_pos - _druck_letzte
	_druck_letzte = screen_pos
	match _aktion:
		"kamera", "leer_weg":
			_kamera_verschieben(-delta)
		"gebaeude":
			var knoten: Variant = _gezogen_gebaeude.get("knoten")
			if knoten is Sprite2D:
				var welt: Vector2 = _welt_pos(screen_pos)
				var versatz: Vector2 = _gezogen_gebaeude.get("versatz", Vector2.ZERO)
				(knoten as Sprite2D).position = _platzierung_klemmen(welt + versatz)
		"kachel":
			var kachel_knoten: Variant = _gezogene_kachel.get("knoten")
			var zelle: Vector2i = _zelle_geklemmt(_zelle_aus_welt(_welt_pos(screen_pos)))
			_gezogene_kachel["ziel"] = zelle
			if kachel_knoten is Sprite2D:
				(kachel_knoten as Sprite2D).position = _zellen_mitte(zelle)
		_:
			pass


func _loslassen(_screen_pos: Vector2) -> void:
	if not _gedrueckt:
		return
	_gedrueckt = false
	if _fahrt_aktiv:
		_aktion = ""
		return
	match _aktion:
		"gebaeude":
			if _bewegt:
				var knoten: Variant = _gezogen_gebaeude.get("knoten")
				var eintrag: Dictionary = _gezogen_gebaeude.get("eintrag", {})
				if knoten is Sprite2D and not eintrag.is_empty():
					var instanz_id: String = str(eintrag.get("instanz_id", ""))
					if GameState.gebaeude_verschieben(instanz_id, (knoten as Sprite2D).position):
						_speichern()
		"kachel":
			if _bewegt:
				_kachel_zug_abschliessen()
		"leer_weg":
			if not _bewegt:
				_weg_legen(_leer_weg_zelle)
		"truck":
			if not _bewegt and not _truck_ausgang.is_empty():
				_fahrt_starten(str(_truck_ausgang.get("ziel", "")))
		"tor":
			if not _bewegt and not _tipp_tor.is_empty():
				_tor_getippt(_tipp_tor.get("ausgang", {}) as Dictionary)
		"wache":
			if not _bewegt and not _tipp_wache.is_empty():
				_wache_getippt(_tipp_wache)
		"aktion_tipp":
			if not _bewegt:
				if not _tipp_gebaeude.is_empty():
					_gebaeude_getippt(_tipp_gebaeude)
				elif not _tipp_aktion.is_empty():
					_aktion_getippt(_tipp_aktion)
		_:
			pass
	_aktion = ""
	_gezogen_gebaeude = {}
	_gezogene_kachel = {}
	_tipp_tor = {}
	_tipp_wache = {}
	_tipp_gebaeude = {}
	_tipp_aktion = {}


func _kachel_zug_abschliessen() -> void:
	var instanz_id: String = str(_gezogene_kachel.get("instanz_id", ""))
	var knoten: Variant = _gezogene_kachel.get("knoten")
	var zelle: Vector2i = _gezogene_kachel.get("ziel", Vector2i(-1, -1))
	var start: Vector2 = _gezogene_kachel.get("start", Vector2.ZERO)
	var gueltig: bool = _zelle_gueltig(zelle) and not _zelle_belegt(zelle, instanz_id)
	if gueltig:
		var mitte: Vector2 = _zellen_mitte(zelle)
		if knoten is Sprite2D:
			(knoten as Sprite2D).position = mitte
		if GameState.weg_verschieben(instanz_id, mitte):
			_speichern()
	else:
		if knoten is Sprite2D:
			(knoten as Sprite2D).position = start


func _platzierung_klemmen(ziel: Vector2) -> Vector2:
	if gebiet_id == "hof":
		return Vector2(
			clampf(ziel.x, HOF_PLATZIER_BEREICH.position.x, HOF_PLATZIER_BEREICH.end.x),
			clampf(ziel.y, HOF_PLATZIER_BEREICH.position.y, HOF_PLATZIER_BEREICH.end.y)
		)
	return Vector2(clampf(ziel.x, 40.0, _groesse.x - 40.0), clampf(ziel.y, 80.0, _groesse.y - 40.0))


## Tipp auf ein Gebäude mit Aktion: Sammel-Spot öffnet das Sammel-Panel, Guide-/Run-Schild das Jeweilige Panel,
## Lagerfeuer und übrige Orte einen kurzen Dialog. Während eines laufenden Runs nur ein Hinweis.
func _gebaeude_getippt(geb: Dictionary) -> void:
	if _run_laeuft():
		_dialog_oeffnen(RUN_LAEUFT_TITEL, RUN_LAEUFT_HINWEIS)
		return
	var sammel_spot: String = str(geb.get("sammel_spot", ""))
	if sammel_spot != "":
		if _sammel_panel != null and is_instance_valid(_sammel_panel):
			_sammel_panel.call("oeffnen", sammel_spot)
		return
	var aktion: String = str(geb.get("aktion", ""))
	if aktion == "guide":
		if _guide_panel != null and is_instance_valid(_guide_panel):
			_guide_panel.call("oeffnen")
		return
	if aktion == "run":
		if _run_setup_panel != null and is_instance_valid(_run_setup_panel):
			_run_setup_panel.call("oeffnen")
		return
	_dialog_oeffnen(str(geb.get("name", "")), str(geb.get("dialog", "")))


func _aktion_getippt(aktion: Dictionary) -> void:
	if _run_laeuft():
		_dialog_oeffnen(RUN_LAEUFT_TITEL, RUN_LAEUFT_HINWEIS)
		return
	_dialog_oeffnen(str(aktion.get("titel", "")), str(aktion.get("text", "")))


func _tor_getippt(ausgang: Dictionary) -> void:
	if ausgang.is_empty():
		return
	if _run_laeuft():
		# Kein Gebietswechsel mitten im Run (docs/schnittstellen_runs.md 4).
		_dialog_oeffnen(RUN_LAEUFT_TITEL, RUN_LAEUFT_HINWEIS)
		return
	if _ausgang_gesperrt(ausgang):
		# Gesperrtes Tor (z. B. Nordweg zum Kolosseum): nur kurzer Hinweis, kein Gebietswechsel.
		_dialog_oeffnen(WACHEN_TITEL, _gesperrt_hinweis(ausgang))
		return
	var ziel: String = str(ausgang.get("ziel", ""))
	if ziel == "":
		_dialog_oeffnen(str(ausgang.get("label", "Hinweis")), str(ausgang.get("hinweis", "Hier geht es später weiter.")))
		return
	GameState.letzte_ankunft = ""
	GameState.gebiet_wechseln(ziel)


func _ist_touch_nachlaeufer() -> bool:
	return Time.get_ticks_msec() - _letzter_touch_ms < TOUCH_SCHUTZ_MS


func _unhandled_input(ereignis: InputEvent) -> void:
	if ereignis is InputEventMouseButton:
		var mb: InputEventMouseButton = ereignis as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT or _ist_touch_nachlaeufer():
			return
		if mb.pressed:
			_presse(mb.position)
		else:
			_loslassen(mb.position)
	elif ereignis is InputEventMouseMotion:
		if _ist_touch_nachlaeufer():
			return
		var mm: InputEventMouseMotion = ereignis as InputEventMouseMotion
		if _gedrueckt:
			_bewege(mm.position)
	elif ereignis is InputEventScreenTouch:
		var st: InputEventScreenTouch = ereignis as InputEventScreenTouch
		_letzter_touch_ms = Time.get_ticks_msec()
		if st.index != 0:
			return
		if st.pressed:
			_presse(st.position)
		else:
			_loslassen(st.position)
	elif ereignis is InputEventScreenDrag:
		var sd: InputEventScreenDrag = ereignis as InputEventScreenDrag
		if sd.index == 0:
			_bewege(sd.position)


# --- Dialog -----------------------------------------------------------------

func _dialog_oeffnen(titel: String, text: String) -> void:
	if _dialog_ebene == null:
		_dialog_ebene = CanvasLayer.new()
		_dialog_ebene.name = "DialogEbene"
		_dialog_ebene.layer = 20
		add_child(_dialog_ebene)
		_dialog = PlatzhalterDialog.new()
		_dialog.name = "PlatzhalterDialog"
		_dialog_ebene.add_child(_dialog)
	if _dialog != null and _dialog.has_method("oeffnen"):
		_dialog.call("oeffnen", titel, text)


func dialog_ist_offen() -> bool:
	return _dialog != null and is_instance_valid(_dialog) and _dialog.visible


## Der offene Platzhalter-Dialog oder null.
func offener_dialog() -> Node:
	if dialog_ist_offen():
		return _dialog
	return null


func dialog_schliessen() -> void:
	if _dialog != null and _dialog.has_method("schliessen"):
		_dialog.call("schliessen")


## Titel des offenen Hinweis-Dialogs ("" wenn keiner offen ist).
func dialog_titel() -> String:
	if not dialog_ist_offen():
		return ""
	var label: Variant = _dialog.get("_titel_label")
	return (label as Label).text if label is Label else ""


## Text des offenen Hinweis-Dialogs ("" wenn keiner offen ist).
func dialog_text() -> String:
	if not dialog_ist_offen():
		return ""
	var label: Variant = _dialog.get("_text_label")
	return (label as Label).text if label is Label else ""


func _speichern() -> void:
	if automatisch_speichern:
		SaveManager.speichern()


# --- Öffentliche Abfragen (Prüfungen, Vorschau) -----------------------------

func hintergrund_knoten() -> Sprite2D:
	return _hintergrund


func kamera_knoten() -> Camera2D:
	return _kamera


func kamera_position() -> Vector2:
	return _kamera.position if _kamera != null else Vector2.ZERO


func gebiet_groesse() -> Vector2:
	return _groesse


func tier_verwaltung_knoten() -> Node:
	return _tier_verwaltung


func truck_knoten() -> Sprite2D:
	return _truck


func motor_spieler() -> AudioStreamPlayer:
	return _motor


func ist_fahrt_aktiv() -> bool:
	return _fahrt_aktiv


func gebaeude_anzahl() -> int:
	return _gebaeude.size()


func gebaeude_knoten(instanz_id: String) -> Sprite2D:
	for geb: Dictionary in _gebaeude:
		if str(geb.get("instanz_id", "")) == instanz_id:
			return geb["knoten"] as Sprite2D
	return null


func gebaeude_liste_anzeige() -> Array[Dictionary]:
	return _gebaeude


func ausgaenge() -> Array[Dictionary]:
	return _ausgaenge


## Alle Wachen-Sprites des Gebiets (gekreuzt oder frei) für Prüfungen/Vorschau.
func wachen_knoten() -> Array[Sprite2D]:
	var ergebnis: Array[Sprite2D] = []
	for wache: Dictionary in _wachen:
		var knoten: Variant = wache.get("knoten")
		if knoten is Sprite2D and is_instance_valid(knoten):
			ergebnis.append(knoten as Sprite2D)
	return ergebnis


## Das Sprite der Wachen mit gekreuzten Speeren (nur solange ein Tor gesperrt ist), sonst null.
func wachen_gekreuzt_knoten() -> Sprite2D:
	for wache: Dictionary in _wachen:
		if bool(wache.get("gesperrt", false)):
			var knoten: Variant = wache.get("knoten")
			if knoten is Sprite2D:
				return knoten as Sprite2D
	return null


## True, wenn der Ausgang zu ziel gerade gesperrt ist (z. B. kolosseum vor dem Waldsee-Besuch).
func tor_gesperrt(ziel: String) -> bool:
	for tor: Dictionary in _tore:
		if str(tor.get("ziel", "")) == ziel:
			return bool(tor.get("gesperrt", false))
	return false


func tor_knoten(ziel: String) -> Node2D:
	for tor: Dictionary in _tore:
		if str(tor.get("ziel", "")) == ziel:
			var knoten: Variant = tor.get("knoten")
			if knoten is Sprite2D:
				return knoten as Sprite2D
			if ziel == str(_truck_ausgang.get("ziel", "")) and _truck != null:
				return _truck
	return null


func zaun_anzahl() -> int:
	return _zaun_segmente.size()


func zaun_aussparungen() -> Array:
	return HOF_ZAUN_AUSSPARUNGEN


func zaun_segmente() -> Array[Sprite2D]:
	return _zaun_segmente


func statische_deko_knoten() -> Array[Sprite2D]:
	return _statische_deko


func panel_ebene() -> CanvasLayer:
	return _panel_ebene


func guide_panel() -> Node:
	return _guide_panel


func run_setup_panel() -> Node:
	return _run_setup_panel


func run_panel() -> Node:
	return _run_panel


func sammel_panel() -> Node:
	return _sammel_panel


## Beschriftungs-Labels der Sammel-Spots: {spot_id: Label} (Text „x/2 Tiere“).
func spot_labels() -> Dictionary:
	return _spot_labels


func aktionen() -> Array[Dictionary]:
	return _aktionen


func wege_kacheln() -> Dictionary:
	return _wege_kacheln


func rasterspalten() -> int:
	return WEG_RASTER_SPALTEN


func rasterzeilen() -> int:
	return WEG_RASTER_ZEILEN


func zellen_mitte(col: int, row: int) -> Vector2:
	return _zellen_mitte(Vector2i(col, row))
