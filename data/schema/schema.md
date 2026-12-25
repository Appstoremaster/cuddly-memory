# Daten-Schema (nur Agent 1 ändert diese Datei)

Stand: 25.12.2026, Schema-Version 1 (Save-Version 1).
Datendateien liegen unter `res://data/<name>.json` (JSON, UTF-8, keine Kommentare).
Agent 5 füllt die Dateien. Andere Agenten melden Änderungswünsche an Agent 1.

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
| `gebaeude[].kosten` | Schlüssel = `items[].id` |
| `accessoires[].out`/`werte` | freie Stat-Namen laut Liste unten |
| `rezepte[].inputs`/`outputs` | Schlüssel = `items[].id` |
| `rezepte[].gebaeude` | `gebaeude[].id` oder einer der Dienste `brutkasten`, `eierladen`, `ausstatter`, `rathaus` |
| `quellen[].item_id` | `items[].id` (Kategorie `ei`) |
| `quellen[].gebiet` | `gebiete[].id` |

- Kategorien (Enums) sind geschlossene Listen. Neue Werte nur über Agent 1.
- Jede Tierart hat **genau eine** Quelle in `quellen.json` mit `typ` in `start`, `ei`, `fund`.
- Daten müssen den Anti-Softlock-Test bestehen (`data/pruefungen/`).

## 1. `kurven.json`

```json
{
  "offline_cap_stunden": 12,
  "start_tier": "katze",
  "start_katze_pool": ["stein_klein", "holz_klein", "beere"],
  "start_katze_menge": {"min": 1, "max": 2},
  "level": {"xp_basis": 100, "xp_wachstum": 1.35, "max_level": 50},
  "zuneigung": {"max": 100, "xp_pro_streicheln": 2, "xp_pro_fuettern": 5},
  "run": {"zeitlimit_sekunden": 180, "zeitlimit_erweiterbar_sekunden": 60, "miniboss_alle": 5, "boss_alle": 10},
  "quests": [{"id": "q_kolosseum", "name": "Mutprobe", "schaltet_gebiet": "stadt", "beschreibung": ""}]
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
| `run` | Objekt | Zeitlimit (3 Min., optional 4 Min., nie verlängerbar), Miniboss/Boss-Takt |
| `quests` | Liste | Quest-IDs mit Freischaltungen (mindestens `q_kolosseum`) |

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
      "rig": "res://assets/rigs/katze/katze.tscn",
      "groesse_px": [120, 100],
      "fussabdruck_px": [70, 30],
      "sockets": ["kopf", "ruecken", "pfote"]
    }
  ]
}
```

- `rolle`: `sammler` | `arbeiter` | `kaempfer` | `brut` | `mix`
- `seltenheit`: `starter` | `gewoehnlich` | `selten` | `episch`
- `gebiet`: `hof` | `wildpfad` | `lichtung` | `bergwerk` | `stadt` | `ueberall`
- `arbeit`: Objekt oder `null`. `arbeitsort` = Gebiet oder Gebäudetyp, an dem gearbeitet wird.
- `produkt`: Objekt oder `null`. `braucht_zuneigung` = Mindestwert (0 = egal).
- `kampf.stil`: `flink` | `tank` | `staerke` | `zauber` | `unterstuetzung`
- `passive`: genau 3 Einträge mit `stufe` 3, 6, 10. `effekt.typ`: `ertrag_prozent` | `tempo_prozent` | `angriff_prozent` | `leben_prozent` | `fund_garantie` | `offline_prozent` | `zuneigung_pro_aktion` | `spezial_abklingzeit` | `gold_prozent` | `seltener_fund_prozent`
- `sockets`: Teilmenge von `kopf`, `ruecken`, `pfote`
- `rig`: Pfad zur Tier-Szene (Agent 2/4). Fehlt die Datei, zeichnet Agent 4 einen Platzhalter.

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
      "werte": {"angriff": 0, "leben": 10, "tempo": 0, "verteidigung": 0, "spezial_abklingzeit": 1, "ertrag_prozent": 0, "gold_prozent": 0},
      "vorteil": "Text für die Anzeige.",
      "nachteil": "Text für die Anzeige.",
      "fundort": "eierladen",
      "preis": {"gold": 100},
      "grafik": "res://assets/rigs/accessoires/strohhut.tscn",
      "beschreibung": ""
    }
  ]
}
```

- `slot`: `kopf` | `ruecken` | `pfote` (genau 4 Plätze im Spiel: Kopf, Rücken, Pfote links, Pfote rechts; in Daten genügt `pfote`).
- `slot_ausweich`: gleicher Wertebereich oder `""`. Agent 4 nutzt ihn, wenn der Haupt-Slot am Tier fehlt.
- Stat-Namen in `werte`: `angriff`, `leben`, `tempo`, `verteidigung`, `spezial_abklingzeit`, `ertrag_prozent`, `gold_prozent`. Negative Werte = Nachteil.
- `vorteil` und `nachteil`: Pflicht, je ein Satz. Mindestens ein Wert im `werte`-Objekt muss positiv und mindestens einer negativ sein (Vor- und Nachteile).
- `fundort`: `dungeon` | `eierladen` | `ausstatter` | `quest`
- `seltenheit`: `gewoehnlich` | `selten` | `episch` | `legendaer`
- `grafik`: Pfad zur Accessoire-Szene (Agent 4/2), sonst Platzhalter.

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
      "groesse_px": [1280, 720],
      "ausgaenge": [
        {"seite": "links", "ziel": "wildpfad", "label": "Wildpfad", "quest": ""},
        {"seite": "rechts", "ziel": "stadt", "label": "Stadt", "quest": ""},
        {"seite": "unten", "ziel": " lichtung", "label": "Lichtung", "quest": ""}
      ],
      "besonderheiten": ["brunnen", "froesche"],
      "beschreibung": ""
    }
  ]
}
```

- `seite`: `links` | `rechts` | `oben` | `unten` | `tor`. Der Hof hat Ausgänge links, rechts und unten.
- `besonderheiten`: freie Liste, z. B. `brunnen`, `froesche`, `angelplatz`, `start_run`, `eierladen`, `ausstatter`, `rathaus`, `kolosseum`, `bergwerk`.
- `freischaltung.quest` / `ausgaenge[].quest`: leer = frei, sonst Quest-ID (Gebiet nur sichtbar/offen, wenn `GameState.quest_abgeschlossen(quest)` wahr ist).
- Gebiete: `hof`, `wildpfad`, `lichtung` (Wildfahrtlichtung), `bergwerk`, `stadt`.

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
      "groesse_px": [220, 200],
      "fussabdruck_px": [180, 60],
      "kosten": {"holz": 50},
      "grafik": "res://assets/art/gebaeude/farmhaus.tscn",
      "beschreibung": ""
    }
  ]
}
```

- `kategorie`: `haus` | `stall` | `lager` | `stadt` | `deko`
- `gebiet`: `hof` | `stadt` | `alle`
- Platzierbare Gebäude und Deko nutzen dieselbe Datei. Der Mittelpunkt der Position ist der Fußpunkt (Bodenkontakt) für die Tiefensortierung.
- Mögliche IDs (Agent 5 legt sie an): `farmhaus`, `stall`, `lager`, `zaun`, `baum`, `blumenbeet`, `stein`, `brunnen`, `rathaus`, `kolosseum`, `eierladen`, `ausstatter`.

## 7. `quellen.json`

```json
{
  "quellen": [
    {"id": "start_katze", "typ": "start", "tier_id": "katze", "item_id": "", "gebiet": "hof", "garantie_n": 0, "menge_min": 1, "menge_max": 1, "brutzeit_sekunden": 0, "beschreibung": ""},
    {"id": "ei_ziege", "typ": "ei", "tier_id": "ziege", "item_id": "ei_ziege", "gebiet": "wildpfad", "garantie_n": 8, "menge_min": 1, "menge_max": 1, "brutzeit_sekunden": 300, "beschreibung": ""}
  ]
}
```

- `typ`: `start` (Starttier) | `ei` (Ei im Brutkasten) | `fund` (direkter Fund beim Angeln/Erkunden) | `quest` (nur Hinweis, nie zweite Tierquelle).
- Je Tierart genau ein Eintrag mit `typ` in `start`, `ei`, `fund` (die Pflichtquelle).
- `garantie_n`: Zufallsfunde mit Garantie nach N Versuchen (0 = kein Zufall). Erschöpfte Quellen liefern keine weiteren Tiere/Eier dieser Art.
- `item_id`: Pflicht bei `typ = ei` (Ei-Item in `items.json`).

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

## 9. Spielstand (Save-Version 1, `res://core/game_state.gd`)

```json
{
  "save_version": 1,
  "gebiet": "hof",
  "ressourcen": {"stein": 0.0, "holz": 0.0, "erz": 0.0, "gold": 0.0, "futter": 0.0},
  "tiere": {
    "katze": {
      "id": "katze", "name": "", "level": 1, "zuneigung": 0,
      "zustand": "laufen", "beschaeftigung": "frei", "arbeitsort": "",
      "gebiet": "hof", "position": [640.0, 420.0], "quelle": "start",
      "accessoires": {"kopf": "", "ruecken": "", "pfote": ""}
    }
  },
  "gebaeude": [{"instanz_id": "farmhaus_1", "typ": "farmhaus", "gebiet": "hof", "position": [400.0, 380.0]}],
  "deko": [],
  "freigeschaltet": {"gebiete": ["hof", "wildpfad", "lichtung", "bergwerk", "stadt"], "quests": []},
  "zuletzt_gesehen_utc": 1799999999,
  "uhr_marke_utc": 1799999999,
  "statistik": {"spielzeit_sekunden": 0.0, "tiere_gesamt": 1}
}
```

- `zustand`: `laufen` | `fressen` | `schlafen` | `spielen` | `arbeiten`
- `beschaeftigung`: `frei` | `arbeit` (freie Erweiterung für weitere Tätigkeiten)
- Zusätzliche Felder sind erlaubt. GameState ergänzt fehlende Felder mit Standardwerten.
- Speicherformat der Accessoire-Platzierung: `accessoires` enthält nur Slot → Accessoire-ID. Socket, Offset, Scale und Rotation kommen aus der Accessoire-Szene bzw. aus `data/accessoires.json` (Standard: Socket-Anker).

## 10. Eigenes Testformat (Agent 5, Anti-Softlock)

- Testdateien: `res://data/pruefungen/test_*.gd`, `extends RefCounted`, Methoden `test_*() -> void`.
- Helfer: `Tests`-Objekt wird vom Runner unter dem Namen `pruefer` gesetzt, siehe `tests/test_basis.gd` (Agent 6).
- Der Runner (`tests/run_tests.gd`) führt `res://tests/test_*.gd` und `res://data/pruefungen/test_*.gd` aus.
