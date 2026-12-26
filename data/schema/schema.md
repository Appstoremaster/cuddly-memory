# Daten-Schema (nur Agent 1 ändert diese Datei)

Stand: 26.12.2026 (Runde 4), Schema-Version 1 (Save-Version 1).
Datendateien liegen unter `res://data/<name>.json` (JSON, UTF-8, keine Kommentare).
Agent 5 füllt die Dateien. Andere Agenten melden Änderungswünsche an Agent 1.

Verbindlich für Welt, Anker und Grafik: [docs/welt_topologie.md](../../docs/welt_topologie.md),
[docs/stil_leitfaden.md](../../docs/stil_leitfaden.md) und `assets/art/PLATZHALTER.md`.

## Allgemeine Regeln

- IDs sind stabile `snake_case`-Strings (nur Kleinbuchstaben, Ziffern, `_`). IDs werden nie umbenannt.
- Zahlen sind ganzzahlig oder Dezimalzahlen. Fehlende optionale Felder fangen die Programme mit Standardwerten ab.
- Referenzen zwischen Dateien sind immer IDs (nie Namen, nie Indizes):

| Feld | verweist auf |
| --- | --- |
| `tiere[].quelle` | `quellen[].id` |
| `tiere[].id` | `quellen[].tier_id` (genau eine Quelle je Tierart) |
| `tiere[].arbeit.ressource` | `items[].id` (Kategorie `ressource` oder `tierprodukt`) |
| `tiere[].produkt.item` | `items[].id` (Kategorie `tierprodukt`) |
| `tiere[].kampf.special.id` | freie ID, eindeutig |
| `tiere[].passive[].id` | freie ID, eindeutig je Tier |
| `kurven.start_tier` | `tiere[].id` |
| `kurven.start_katze_pool[]` | `items[].id` |
| `gebiete[].id`, `gebiete[].ausgaenge[].ziel` | `gebiete[].id` |
| `gebiete[].ausgaenge[].quest` | `kurven.quests[].id` (optional) |
| `gebiete[].ausgaenge[].sperre` | Fortschritts-Schlüssel im Spielstand `fortschritt` (z. B. `waldsee_besucht`; `""` = offen) |
| `gebaeude[].kosten` | Schlüssel = `items[].id` |
| `gebaeude[].gebiet` | `gebiete[].id` oder `alle` |
| `accessoires[].out`/`werte` | freie Stat-Namen laut Liste unten |
| `rezepte[].inputs`/`outputs` | Schlüssel = `items[].id` |
| `rezepte[].gebaeude` | `gebaeude[].id` oder einer der Dienste `brutkasten`, `eierladen`, `ausstatter`, `rathaus` |
| `quellen[].item_id` | `items[].id` (Kategorie `ei`) |
| `quellen[].gebiet` | `gebiete[].id` |

- Kategorien (Enums) sind geschlossene Listen. Neue Werte nur über Agent 1.
- Jede Tierart hat **genau eine** Quelle in `quellen.json` mit `typ` in `start`, `ei`, `fund`.
- Daten müssen den Anti-Softlock-Test bestehen (`data/pruefungen/`).

## Grafik-Pipeline (PNG-Platzhalter, 1:1 überschreibbar)

- Es gibt **keine** selbst gezeichneten `Polygon2D`-Grafiken mehr für Gebäude, Tiere, Wege oder Deko.
- Jede Grafik ist ein PNG unter `res://assets/art/...` und wird als `Sprite2D` angezeigt. Der Nutzer ersetzt
  die Dateien später **unter gleichem Namen und gleicher Größe**; Pfade, Anker und Größen stehen in
  `docs/welt_topologie.md` (Abschnitt 4) und `assets/art/PLATZHALTER.md`.
- `grafik` in `gebaeude.json` ist immer ein PNG-Pfad (`res://assets/art/gebaeude/<id>.png` oder
  `res://assets/art/deko/<id>.png`). Ist ein Pfad leer oder fehlt die Datei, zeigt die Welt einen Box-Platzhalter.
- Tiergrafik: `res://assets/art/tiere/<tier_id>.png`, sonst `res://assets/art/tiere/tier_platzhalter.png`.
  Das alte Feld `rig` ist leer (Vektor-Rigs wurden entfernt).
- Accessoires: `grafik` ist leer oder ein PNG-Pfad; `res://assets/art/accessoires/platzhalter.png` ist der Standard.
- Stil-Referenz `assets/art/referenz_stil.png` (KI-Bild) gilt nur für Palette, Perspektive, Licht und
  Proportionen und ist **nicht** im Spiel.

## 1. `kurven.json`

```json
{
  "offline_cap_stunden": 12,
  "start_tier": "katze",
  "start_katze_pool": ["stein_klein", "holz_klein", "beere"],
  "start_katze_menge": {"min": 1, "max": 2},
  "level": {"xp_basis": 100, "xp_wachstum": 1.35, "max_level": 50},
  "zuneigung": {"max": 100, "xp_pro_streicheln": 2, "xp_pro_fuettern": 5},
  "run": {"zeitlimit_sekunden": 240, "zeitlimit_erweiterbar_sekunden": 0, "miniboss_alle": 5, "boss_alle": 10},
  "quests": [{"id": "q_kolosseum", "name": "Mutprobe", "schaltet_gebiet": "", "beschreibung": ""}]
}
```

| Feld | Typ | Bedeutung |
| --- | --- | --- |
| `offline_cap_stunden` | Zahl > 0 | Deckel für Offline-Zeit (GameState/SaveManager lesen das) |
| `start_tier` | ID | Starttier (Standard `katze`) |
| `prototyp_start_tiere` | Liste von Tier-IDs (optional) | **Nur Prototyp:** zusätzliche Starttiere, die `GameState.prototyp_start_anwenden()` beim Spielstart ergänzt (`quelle = "prototyp"`), damit Katze, Ziege und Ente sofort sichtbar sind. Im fertigen Spiel leer. Das Schema-Prinzip „eine Quelle je Tier“ bleibt unberührt (`quellen.json`). |
| `start_ressourcen` | Objekt Item-ID → Zahl (optional) | **Nur Prototyp:** Startvorrat bei neuem Spiel. Im fertigen Spiel leer. |
| `start_katze_pool` | Liste von Item-IDs | 3 Zufallsfunde der Startkatze (weniger Menge als Spezialisten) |
| `start_katze_menge` | `{min, max}` | Menge je Zufallsfund |
| `level` | Objekt | XP-Kurve |
| `zuneigung` | Objekt | Grenzen und XP je Interaktion |
| `run` | Objekt | Zeitlimit 4 Minuten (240 s, Runde 4; früherer 3-Minuten-Scope ist abgelöst), nicht verlängerbar (`zeitlimit_erweiterbar_sekunden = 0`), Miniboss/Boss-Takt |
| `quests` | Liste | Quest-IDs mit Freischaltungen (mindestens `q_kolosseum`); IDs bleiben stabil (`q_bergwerk`, `q_lichtung`) |

## 2. `tiere.json`

```json
{
  "tiere": [
    {
      "id": "katze",
      "name": "Katze",
      "rolle": "sammler",
      "beschreibung": "Kurzer Text für das Info-Panel.",
      "gebiet": "hof",
      "seltenheit": "starter",
      "quelle": "start_katze",
      "arbeit": {"ressource": "holz", "menge_pro_minute": 1.0, "arbeitsort": "hof"},
      "produkt": {"item": "wolle", "menge_pro_stunde": 2.0, "braucht_zuneigung": 0},
      "kampf": {
        "stil": "flink",
        "basis_angriff": 12,
        "basis_leben": 110,
        "geschwindigkeit": 11,
        "special": {"id": "kratzer", "name": "Kratzer", "beschreibung": "", "schaden_faktor": 1.5, "abklingzeit_runden": 3}
      },
      "passive": [
        {"stufe": 3, "id": "sammelglueck", "name": "...", "beschreibung": "...", "effekt": {"typ": "ertrag_prozent", "wert": 10}},
        {"stufe": 6, "id": "...", "name": "...", "beschreibung": "...", "effekt": {"typ": "tempo_prozent", "wert": 5}},
        {"stufe": 10, "id": "...", "name": "...", "beschreibung": "...", "effekt": {"typ": "fund_garantie", "wert": 1}}
      ],
      "rig": "",
      "groesse_px": [140, 120],
      "fussabdruck_px": [80, 30],
      "sockets": ["kopf", "ruecken", "pfote"]
    }
  ]
}
```

- `rolle`: `sammler` | `arbeiter` | `kaempfer` | `brut` | `mix`
- `seltenheit`: `starter` | `gewoehnlich` | `selten` | `episch`
- `gebiet`: `hof` | `stadt` | `kolosseum` | `waldsee` | `kreuzung` | `nordpfad` | `sackgasse` | `waldlichtung` | `ueberall`
- `arbeit`: Objekt oder `null`. `arbeitsort` = Gebiet oder Gebäudetyp, an dem gearbeitet wird.
- `produkt`: Objekt oder `null`. `braucht_zuneigung` = Mindestwert (0 = egal).
- `kampf.stil`: `flink` | `tank` | `staerke` | `zauber` | `unterstuetzung`
- `passive`: genau 3 Einträge mit `stufe` 3, 6, 10. `effekt.typ`: `ertrag_prozent` | `tempo_prozent` | `angriff_prozent` | `leben_prozent` | `fund_garantie` | `offline_prozent` | `zuneigung_pro_aktion` | `spezial_abklingzeit` | `gold_prozent` | `seltener_fund_prozent`
- `sockets`: Teilmenge von `kopf`, `hals`, `ruecken`, `pfote` (logische Accessoire-Slots, keine Skelett-Bones mehr).
- `rig`: leer. Die Tiergrafik kommt als `Sprite2D` aus `res://assets/art/tiere/<id>.png` (sonst `tier_platzhalter.png`).
- `groesse_px`: Größe des Tier-Sprites in Weltpixeln.

## 3. `items.json`

```json
{
  "items": [
    {"id": "holz", "name": "Holz", "kategorie": "ressource", "icon": "holz", "max_stack": 999, "wert": 1.0, "beschreibung": ""}
  ]
}
```

- `kategorie`: `ressource` | `tierprodukt` | `ei` | `material` | `waehrung` | `verbrauch` | `spezial`
- Basis-Ressourcen-IDs (von GameState erwartet): `stein`, `holz`, `erz`, `gold`, `futter`.

## 4. `accessoires.json`

```json
{
  "accessoires": [
    {
      "id": "strohhut",
      "name": "Strohhut",
      "slot": "kopf",
      "slot_ausweich": "ruecken",
      "seltenheit": "gewoehnlich",
      "werte": {"angriff": 0, "leben": 10, "tempo": -1, "verteidigung": 0, "spezial_abklingzeit": 0, "ertrag_prozent": 5, "gold_prozent": 0},
      "vorteil": "Text für die Anzeige.",
      "nachteil": "Text für die Anzeige.",
      "fundort": "eierladen",
      "preis": {"gold": 100},
      "grafik": "",
      "beschreibung": ""
    }
  ]
}
```

- `slot`: `kopf` | `hals` | `ruecken` | `pfote` (vier Accessoire-Slots im Spiel: Kopf, Hals, Rücken, Pfote; Runde 5, vorher drei Slots).
- `slot_ausweich`: gleicher Wertebereich oder `""`. Agent 4 nutzt ihn, wenn der Haupt-Slot am Tier fehlt.
- Stat-Namen in `werte`: `angriff`, `leben`, `tempo`, `verteidigung`, `spezial_abklingzeit`, `ertrag_prozent`, `gold_prozent`. Negative Werte = Nachteil.
- `vorteil` und `nachteil`: Pflicht, je ein Satz. Mindestens ein Wert im `werte`-Objekt muss positiv und mindestens einer negativ sein (Vor- und Nachteile).
- `fundort`: `dungeon` | `eierladen` | `ausstatter` | `quest`
- `seltenheit`: `gewoehnlich` | `selten` | `episch` | `legendaer`
- `grafik`: leer (Standard: `res://assets/art/accessoires/platzhalter.png`) oder PNG-Pfad. Keine Accessoire-Szenen mehr.
- Es gibt **keine Standard-Accessoires** an Tieren. Tiere bleiben reine Tiere.

## 5. `gebiete.json`

```json
{
  "start_gebiet": "hof",
  "gebiete": [
    {
      "id": "hof",
      "name": "Hof",
      "szene": "res://scenes/world/hof.tscn",
      "ab_start": true,
      "freischaltung": {"quest": ""},
      "groesse_px": [3200, 2000],
      "kamera_start": [900, 1100],
      "ausgaenge": [
        {"seite": "links", "ziel": "stadt", "label": "Stadt (Ford F150)", "quest": "", "anker": [150, 1200], "art": "f150", "sperre": "", "hinweis": "", "hinweis_gesperrt": ""},
        {"seite": "rechts", "ziel": "kreuzung", "label": "Kreuzung", "quest": "", "anker": [3030, 1080], "art": "tor", "sperre": "", "hinweis": "", "hinweis_gesperrt": ""},
        {"seite": "unten", "ziel": "", "label": "Südweg", "quest": "", "anker": [1600, 1960], "art": "tor", "sperre": "", "hinweis": "Südweg: freier Platzhalterweg (kommt später).", "hinweis_gesperrt": ""}
      ],
      "besonderheiten": ["start", "zaun", "wege_platzieren", "f150"],
      "beschreibung": ""
    },
    {
      "id": "stadt",
      "name": "Stadt",
      "szene": "res://scenes/world/stadt.tscn",
      "ab_start": false,
      "freischaltung": {"quest": ""},
      "groesse_px": [3200, 1800],
      "kamera_start": [1600, 1050],
      "ausgaenge": [
        {"seite": "links", "ziel": "westland", "label": "Unbenanntes Land", "quest": "", "anker": [70, 1080], "art": "tor", "sperre": "", "hinweis": "", "hinweis_gesperrt": ""},
        {"seite": "rechts", "ziel": "hof", "label": "Hof (Rückfahrt)", "quest": "", "anker": [3140, 1460], "art": "f150", "sperre": "", "hinweis": "", "hinweis_gesperrt": ""},
        {"seite": "unten", "ziel": "waldsee", "label": "Waldsee", "quest": "", "anker": [880, 1720], "art": "tor", "sperre": "", "hinweis": "", "hinweis_gesperrt": ""},
        {"seite": "oben", "ziel": "kolosseum", "label": "Kolosseum", "quest": "", "anker": [1460, 100], "art": "tor", "sperre": "waldsee_besucht", "hinweis": "", "hinweis_gesperrt": "Die Wachen kreuzen die Speere. Erst den Waldsee im Süden erkunden."}
      ],
      "besonderheiten": ["rathaus", "ausstatter", "eierladen", "kolosseum_fern", "nordweg_speerwachen", "westweg_offen"],
      "beschreibung": ""
    }
  ]
}
```

- `seite`: `links` | `rechts` | `oben` | `unten` | `tor` (Richtung der Verbindung in der Welt).
- `groesse_px`: Weltgröße in Pixeln (Kamera klemmt auf `0..groesse_px`). Werte je Gebiet laut `docs/welt_topologie.md`.
- `kamera_start`: Startfokus der Kamera in Weltpixeln (optional; sonst Gebietsmitte).
- `ausgaenge[]`:
  - `ziel`: Ziel-Gebiet oder `""` für einen freien Platzhalter-Ausgang.
  - `label`: Beschriftung am Tor.
  - `quest`: leer = frei, sonst Quest-ID (im Prototyp sperrt keine Quest; Tor-Sperren laufen über `sperre`).
  - `anker`: `[x, y]` Weltposition des Tores/Objekts (Fußpunkt) laut Topologie-Doku.
  - `art`: `tor` (Tor-Platzhalter `assets/art/deko/tor.png`) oder `f150` (Ford F150, Fahrt-Animation mit Motorensound).
  - `sperre`: `""` = offen; sonst Name eines Fortschritts-Schlüssels (aktuell nur `"waldsee_besucht"` am Stadt-Nordtor zum Kolosseum). Ist er im Spielstand `fortschritt` nicht `true`, bleibt das Tor gesperrt (Wachen mit gekreuzten Speeren, kurzer Hinweis, kein Gebietswechsel).
  - `hinweis_gesperrt`: kurzer Satz (ein Satz, keine Textwand) für den Hinweis bei gesperrtem Tor; Pflicht, wenn `sperre` nicht leer ist.
  - `hinweis`: Pflicht, wenn `ziel` leer ist (Text im Platzhalter-Dialog).
- Verbindungen sind beidseitig: Jeder Ausgang mit Ziel hat im Zielgebiet einen Rückweg.
- `besonderheiten`: freie Liste, z. B. `rathaus`, `ausstatter`, `eierladen`, `eierladen_eiform`, `kolosseum_fern`, `nordweg_speerwachen`, `speerwachen`, `grosser_see`, `teich`, `fluss`, `angelplatz`, `bruecke`, `kreuzung`, `holzfaellerlager`, `erzmine`, `steinbruch`, `sammelplaetze`, `lagerfeuer`, `schild_guide`, `schild_run`, `start_run`, `daemmerung`, `nordweg`, `platzhalter`, `endgebiet`, `zaun`, `wege_platzieren`, `f150`, `unbenannt`.
  Im Waldsee steht **kein Brunnen** (`brunnen` ist nur eine Hof-Deko; der Waldsee hat `angelplatz`).
- Gebiete (9): `hof`, `stadt`, `kolosseum`, `waldsee`, `westland` (Name „Unbenanntes Land“, begehbarer Platzhalter), `kreuzung` (Wald-Kreuzung mit kleinem Fluss und begehbarer Brücke; 4 echte Ausgänge: Hof, Waldlichtung, Ressourcenlager, Nordpfad), `nordpfad` (Name „Nordpfad“, begehbarer Nordweg als Platzhalter, nur zurück zur Kreuzung), `sackgasse` (Name **„Ressourcenlager“**, Endgebiet ohne Weiterweg, nur zurück zur Kreuzung, Sammel-Spots), `waldlichtung` (Dämmerung, Lagerfeuer, Schilder Guide/Run, Runs; nur zurück zur Kreuzung).
- Einziger Ausgang mit leerem Ziel (`""` + `hinweis`) ist der Hof-Südweg. Der ehemalige Kreuzung-Nord-Platzhalter ist der echte Ausgang `nordpfad`.

## 6. `gebaeude.json`

```json
{
  "gebaeude": [
    {
      "id": "farmhaus",
      "name": "Farmhaus",
      "kategorie": "haus",
      "platzierbar": true,
      "gebiet": "hof",
      "groesse_px": [360, 280],
      "fussabdruck_px": [300, 70],
      "kosten": {"holz": 50},
      "grafik": "res://assets/art/gebaeude/farmhaus.png",
      "beschreibung": ""
    }
  ]
}
```

- `kategorie`: `haus` | `stall` | `lager` | `stadt` | `betrieb` | `deko`
- `gebiet`: `hof` | `stadt` | `kolosseum` | `waldsee` | `westland` | `kreuzung` | `nordpfad` | `sackgasse` | `waldlichtung` | `alle`
- `platzierbar`: `true` = frei verschiebbar (Hof) und `kosten` nicht leer; `false` = fest stehendes Gebäude/Deko
  (Stadt-Dienste, Betriebe im Ressourcenlager, Speer-Wachen, Runstein, Brücke, Lagerfeuer, Schilder); `kosten` darf dann leer sein.
- `grafik`: PNG-Pfad (siehe Grafik-Pipeline). Fehlt die Datei, zeigt die Welt eine Platzhalter-Box.
- `groesse_px` entspricht der PNG-Größe; der Fußpunkt (Bodenkontakt, unten mittig) ist der Anker.
- IDs: `farmhaus`, `stall`, `lager`, `zaun`, `baum`, `busch`, `blumenbeet`, `stein`, `heuballen`, `brunnen`,
  `rathaus`, `ausstatter` (Name „Ausrüstungsladen“), `eierladen`, `kolosseum`, `holzfaellerlager`, `erzmine`,
  `steinbruch`, `speerwache`, `runstein`, `kolosseum_fern` (Stadt, ferner Blick), `wachen_gekreuzt` (Stadt, gesperrter Nordweg),
  `angelplatz` (Waldsee), `tanne` (Wald), **neu Runde 4:** `bruecke` (Kreuzung), `lagerfeuer` (Waldlichtung),
  `schild_guide` (Waldlichtung), `schild_run` (Waldlichtung). `runstein` bleibt als Eintrag bestehen, wird aber nicht
  mehr platziert. `brunnen` bleibt reine Hof-Deko.

## 7. `quellen.json`

```json
{
  "quellen": [
    {"id": "start_katze", "typ": "start", "tier_id": "katze", "item_id": "", "gebiet": "hof", "garantie_n": 0, "menge_min": 1, "menge_max": 1, "brutzeit_sekunden": 0, "beschreibung": ""},
    {"id": "ei_ziege", "typ": "ei", "tier_id": "ziege", "item_id": "ei_ziege", "gebiet": "waldsee", "garantie_n": 8, "menge_min": 1, "menge_max": 1, "brutzeit_sekunden": 300, "beschreibung": ""}
  ]
}
```

- `typ`: `start` (Starttier) | `ei` (Ei im Brutkasten) | `fund` (direkter Fund beim Angeln/Erkunden) | `quest` (nur Hinweis, nie zweite Tierquelle).
- Je Tierart genau ein Eintrag mit `typ` in `start`, `ei`, `fund` (die Pflichtquelle).
- `garantie_n`: Zufallsfunde mit Garantie nach N Versuchen (0 = kein Zufall). Erschöpfte Quellen liefern keine weiteren Tiere/Eier dieser Art.
- `item_id`: Pflicht bei `typ = ei` (Ei-Item in `items.json`).
- Fundgebiete: `waldsee` (Ente, Frosch, Eier Ziege/Huhn/Schaf), `waldlichtung` (Eichhörnchen, Hund, Biene, Fuchs),
  `sackgasse`/Ressourcenlager (Maulwurf, Esel, Fledermaus, Eule), `stadt` (Taube, Kuh), `hof` (Startkatze).

## 8. `rezepte.json`

```json
{
  "rezepte": [
    {"id": "zaun_rezept", "name": "Zaun", "gebaeude": "ausstatter", "materialbasiert": true, "inputs": {"holz": 5}, "outputs": {"zaun": 1}, "freischaltung": {"quest": ""}, "beschreibung": ""}
  ]
}
```

- `gebaeude`: `ausstatter` | `eierladen` | `brutkasten` | `rathaus` | eine Gebäude-ID aus `gebaeude.json`.
- Transaktionen sind atomar: erst prüfen, dann entnehmen, dann hinzufügen.

## 9. `runs.json` (neu Runde 4)

```json
{
  "dauer_sekunden": 240,
  "max_tiere": 5,
  "runden_sekunden": 3.0,
  "miniboss_alle": 5,
  "boss_alle": 10,
  "gebiete": [
    {"id": "waldlichtung", "name": "Waldlichtung", "beschreibung": "Ausgewogen.", "beute_faktor": {"holz": 1.0, "erz": 1.0, "stein": 1.0, "gold": 1.0}, "punkte_faktor": 1.0}
  ],
  "sammelplaetze": {
    "holzfaellerlager": {"name": "Holzfällerlager", "ressource": "holz", "ertrag_pro_tier_minute": 2.0}
  },
  "sammel_max_tiere_pro_spot": 2
}
```

| Feld | Typ | Bedeutung |
| --- | --- | --- |
| `dauer_sekunden` | Zahl | Run-Dauer: **240 s (4 Minuten)**; früherer 3-Minuten-Scope ist abgelöst (passt zu `kurven.run.zeitlimit_sekunden`) |
| `max_tiere` | Zahl | höchstens 5 Tiere im Run-Team |
| `runden_sekunden` | Zahl | Rundentakt in Sekunden (3.0 s → 80 Takte in 240 s = 4:00; `runde` = 1-basierte Gegner-Nummer) |
| `miniboss_alle` | Zahl | jeder 5. Gegner ist ein Miniboss |
| `boss_alle` | Zahl | jeder 10. Gegner ist ein Boss |
| `gebiete[]` | Liste | wählbare Run-Gebiete: `id` (muss in `gebiete.json` existieren), `name`, `beschreibung`, `beute_faktor` (`holz`, `erz`, `stein`, `gold` > 0), `punkte_faktor` (> 0). Aktuell `waldlichtung`, `kreuzung`, `sackgasse` |
| `sammelplaetze` | Objekt | drei Sammel-Spots im Ressourcenlager: `name`, `ressource` (Item-ID, Kategorie `ressource`), `ertrag_pro_tier_minute` (> 0). Werte: Holzfällerlager → `holz` 2.0, Erzmine → `erz` 1.5, Steinbruch → `stein` 2.0 |
| `sammel_max_tiere_pro_spot` | Zahl | höchstens 2 Tiere je Sammel-Spot (ein Tier sammelt nur an einem Ort) |

## 10. Spielstand (Save-Version 1, `res://core/game_state.gd`)

```json
{
  "save_version": 1,
  "gebiet": "hof",
  "ressourcen": {"stein": 0.0, "holz": 0.0, "erz": 0.0, "gold": 0.0, "futter": 0.0},
  "tiere": {
    "katze": {
      "id": "katze", "name": "", "level": 1, "zuneigung": 0,
      "zustand": "laufen", "beschaeftigung": "frei", "arbeitsort": "",
      "gebiet": "hof", "position": [900.0, 1420.0], "quelle": "start",
      "accessoires": {"kopf": "", "hals": "", "ruecken": "", "pfote": ""}
    }
  },
  "gebaeude": [{"instanz_id": "farmhaus_1", "typ": "farmhaus", "gebiet": "hof", "position": [700.0, 1100.0]}],
  "deko": [],
  "wege": [
    {"instanz_id": "gerade_1", "typ": "gerade", "gebiet": "hof", "position": [432.0, 856.0], "rotation": 0}
  ],
  "fortschritt": {"waldsee_besucht": false},
  "runs": {"gesamt": 0, "beste_runde": 0, "beste_punkte": 0},
  "sammelplaetze": {"holzfaellerlager": [], "erzmine": [], "steinbruch": []},
  "gebiete_besucht": ["hof"],
  "freigeschaltet": {"gebiete": ["hof", "stadt", "kolosseum", "waldsee", "kreuzung", "nordpfad", "sackgasse", "waldlichtung", "westland"], "quests": []},
  "zuletzt_gesehen_utc": 1799999999,
  "uhr_marke_utc": 1799999999,
  "statistik": {"spielzeit_sekunden": 0.0, "tiere_gesamt": 1}
}
```

- `zustand`: `laufen` | `fressen` | `schlafen` | `spielen` | `arbeiten`
- `beschaeftigung`: `frei` | `arbeit` (freie Erweiterung für weitere Tätigkeiten)
- Zusätzliche Felder sind erlaubt. GameState ergänzt fehlende Felder mit Standardwerten (`wege` wird als leere Liste ergänzt, `fortschritt` als `{"waldsee_besucht": false}`; alte Spielstände mit `gebiet == "waldsee"` bekommen `waldsee_besucht = true`, alte Gebiets-IDs werden auf `hof` bzw. die 9 Basis-Gebiete migriert).
- `runs` (Runde 4): `gesamt` (Anzahl beendeter Runs), `beste_runde` (höchste `besiegte`), `beste_punkte`. Methoden: `GameState.runs_daten()`, `GameState.run_eintragen(runde, punkte)`. EventBus: `runs_geaendert`.
- `sammelplaetze` (Runde 4): je Spot eine Liste von Tier-IDs (max. 2, nur eigene Tiere, jedes Tier nur an einem Ort). Methoden: `GameState.sammelplaetze()`, `sammelplatz_tiere(spot)`, `sammelplatz_tiere_setzen(spot, ids)`, `GameState.beute_gutschreiben(beute)`. EventBus: `sammelplaetze_geaendert`. Idle-Erträge schreibt `SammelLogik.anwenden(GameState, sekunden)` gut (Main, 1-s-Schritte).
- `gebiete_besucht` (Runde 4): Liste besuchter Gebiets-IDs (Standard `["hof"]`), wird in `gebiet_wechseln` ergänzt; für den Guide-Fortschritt (x/9). Methoden: `GameState.gebiete_besucht()`, `gebiet_besucht(id)`.
- `fortschritt`: Flags für Tor-Sperren (Runde 3). `waldsee_besucht` wird `true`, sobald `gebiet_wechseln("waldsee")` das erste Mal klappt; das Nordtor der Stadt zum Kolosseum (`sperre: "waldsee_besucht"`) ist dann frei. Methoden: `GameState.fortschritt_erfuellt(schluessel)`, `GameState.fortschritt_setzen(schluessel, wert)`; Konstante `GameState.FORTSCHRITT_STANDARD`.
- `wege`: frei platzierbare Deko-Wegkacheln im Hof (Hay-Day-Prinzip).
  - `instanz_id`: eindeutig, z. B. `gerade_1`.
  - `typ`: `gerade` | `kurve` | `kreuzung` | `ende` (Konstante `GameState.WEG_TYPEN`).
  - `gebiet`: Gebiets-ID (im Prototyp `hof`).
  - `position`: `[x, y]` = **Mittelpunkt** der 96×96-Kachel in Weltpixeln, auf dem Raster x 288..2784, y 808..1576.
  - `rotation`: `0..3` = 90-Grad-Schritte im Uhrzeigersinn. PNG-Orientierung bei 0: `gerade` = oben+unten,
    `kurve` = oben+rechts, `kreuzung` = alle vier, `ende` = oben (Abschluss unten).
- `accessoires`: nur Slot → Accessoire-ID (keine Grafik-Pfade), vier Slots `kopf`, `hals`, `ruecken`, `pfote`. Es gibt keine Standard-Accessoires. Alte Spielstände mit drei Slots bekommen `hals: ""` automatisch (Migration in `_standardwerte_nachtragen`).
- Methoden in `GameState`: `wege_liste(gebiet)`, `weg_holen(id)`, `weg_hinzufuegen(typ, gebiet, position, rotation)`,
  `weg_verschieben(id, position, rotation)`, `weg_entfernen(id)`, `weg_position(id)`, `weg_rotation(id)`.
  Werkzeug-Zustand (nicht gespeichert): `GameState.weg_werkzeug`, `GameState.weg_werkzeug_setzen(...)`.

## 11. Eigenes Testformat (Agent 5, Anti-Softlock)

- Testdateien: `res://data/pruefungen/test_*.gd`, `extends RefCounted`, Methoden `test_*() -> void`.
- Helfer: `Tests`-Objekt wird vom Runner unter dem Namen `pruefer` gesetzt, siehe `tests/test_basis.gd` (Agent 6).
- Der Runner (`tests/run_tests.gd`) führt `res://tests/test_*.gd` und `res://data/pruefungen/test_*.gd` aus.
- Geprüft werden zusätzlich: 9 Gebiete, beidseitige Ausgänge, Anker innerhalb `groesse_px`, gültige `art`,
  `hinweis` bei leerem Ziel (nur Hof-Südweg), `sperre`/`hinweis_gesperrt` (Stadt-Nordtor gesperrt bis `waldsee_besucht`, Waldsee ohne Sperre erreichbar, Kolosseum ab Start nicht erreichbar), Kreuzung mit 4 echten Ausgängen (Hof, Waldlichtung, Ressourcenlager, Nordpfad), Nordpfad/Ressourcenlager/Waldlichtung enden bei der Kreuzung, kein Brunnen im Waldsee, PNG-Grafikpfade, keine Vektor-Rigs, Arbeitsorte der Betriebe im Ressourcenlager, `runs.json` (Dauer 240 s = 4 Minuten, max. 5 Tiere, 3 Run-Gebiete, 3 Sammelplätze mit Raten); Runde 5 zusätzlich: `tutorials.json` (9 Gebiets-Einträge, Mechaniken inkl. Sammel-Übersicht mit Raten) und vier Accessoire-Slots (`kopf`, `hals`, `ruecken`, `pfote`).


## 12. `tutorials.json` (neu Runde 5)

```json
{
  "tutorials": [
    {"id": "gebiet_hof", "gruppe": "gebiet", "titel": "Hof", "text": "Kurzer Satz.", "schritte": ["Schritt 1", "Schritt 2"]},
    {"id": "mechanik_sammeln", "gruppe": "mechanik", "titel": "Ressourcen sammeln", "text": "Kurzer Satz.", "schritte": ["Holzfällerlager – Holz: 2,0 pro Tier/Minute", "Erzmine – Erz: 1,5 pro Tier/Minute", "Steinbruch – Stein: 2,0 pro Tier/Minute"], "spots": ["holzfaellerlager", "erzmine", "steinbruch"]}
  ]
}
```

- `id`: eindeutig; Gebiete `gebiet_<gebiets_id>` (alle 9), Mechaniken `mechanik_<name>`.
- `gruppe`: `gebiet` | `mechanik` (Reiter im Einstellungen-Panel „Tutorials“).
- `titel`: kurze Überschrift; `text`: 1–2 kurze Sätze (höchstens 160 Zeichen); `schritte`: 2–4 kurze Zeilen (je höchstens 100 Zeichen).
- Optional `spots`: nur beim gebündelten Eintrag `mechanik_sammeln` (Holzfällerlager, Erzmine, Steinbruch); die Raten in `schritte` müssen zu `runs.json` (`sammelplaetze`) passen.
- Angezeigt werden die Einträge im Einstellungen-Panel (`scenes/ui/einstellungen_panel.gd`), nicht in der Spielwelt; dort stehen nur kurze Namen und Hinweise.
- `core/datenlader.gd` kennt `tutorials` in `DATEIEN`.
