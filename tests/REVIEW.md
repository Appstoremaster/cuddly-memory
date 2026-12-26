# Review gegen die Abnahme-Checkliste (Abschlussrunde AP2–AP4)

Stand: 26.12.2026 · Agent 6 (QA & Build) · Grundlage: Auftrag Abschnitt 10 (`PROMPT_REBUFF_FARM.md`).
Nichts ist als erledigt markiert, was nicht selbst ausgeführt oder angesehen wurde. Es lief alles auf Windows
mit Godot 4.8-stable; **kein** Android-Gerät und **kein** Emulator.

Legende: **offen** = nicht vorhanden/nicht prüfbar · **teilweise** = nur ein Teil selbst geprüft ·
**erledigt** = geprüft und in Ordnung (Einschränkungen stehen dabei).

> **Hinweis (Runde 5, 26.12.2026):** Aktueller Stand ist der **Morgen-Bericht „Runde 5 – Abschluss der Nacht-Queue & Final Gate“** direkt unten.
> Die Abschnitte zu Runde 4, Runde 3, Runde 2 und zur Vektor-Runde (Runde 1) sind historisch.

## Runde 5 – Abschluss der Nacht-Queue & Final Gate (26.12.2026) – Morgen-Bericht

Kurzbericht von Agent 1 (Lead) nach Umsetzung durch die Agenten Daten (Agent 5), Tiere (Agent 4), Welt/UI (Agent 3),
QA (Agent 6) und unabhängigem Read-only-Audit. Godot 4.8-stable, Windows, headless bzw. Screenshot-Läufe 1280×720;
**kein** Android-Gerät, **kein** Emulator. Nichts ist als geprüft bezeichnet, was nicht ausgeführt oder angesehen wurde.

### 1. Was steht

| Bereich | Stand | Nachweis |
| --- | --- | --- |
| Grafik-Pipeline | **erledigt** | Kein Spielcode instanziiert `Polygon2D`/`Line2D`/`Skeleton2D`/`Bone2D` oder `_draw()`; Treffer nur in Kommentaren und Prüflisten. `assets/` enthält nur `art/` (kein `rigs/`, kein `vektor/`), keine `.tscn`/`.gd` unter `assets/`. Gebäude, Wege, Deko, Tiere, Accessoires laufen als `Sprite2D` mit PNG in `assets/art/` (0 fehlende Grafikpfade). |
| Tier-Rigs & Start-Deko | **erledigt, mit Abweichung** | Keine `Skeleton2D`/`Bone2D` mehr (in Runde 2 auf Nutzerstopp entfernt); wegen der geltenden Grafik-Regel „keine Polygon2D“ nicht wieder eingebaut. Die Socket-Funktion lebt als PNG-Slot-Offset in `scripts/animals/tier.gd` (`kopf`, `hals`, `ruecken`, `pfote`). **Keine Default-Accessoires/Strohhüte:** neue Tiere starten mit vier leeren Slots (`core/game_state.gd`), `strohhut` ist nur optionaler Daten-Eintrag; Test `test_keine_default_accessoires_an_tieren` grün. |
| Ausrüstung 4 Slots | **erledigt** | `GameState.ACCESSOIRE_SLOTS = ["kopf", "hals", "ruecken", "pfote"]`; 3 neue Hals-Teile (`halstuch`, `halsband`, `kraeuterbeutel`) → **19 Teile** (6 Kopf, 3 Hals, 6 Rücken, 4 Pfote). Info-Panel mit 4 Spalten (mind. 1100 px, 4 × 240 px). Migration: alter Spielstand mit 3 Slots bekommt `hals: ""`, alte Werte bleiben; Tiere ohne/kaputtes `accessoires` → 4 leere Slots. Save/Load-Roundtrip mit Hals-Teil geprüft. Schema, Topologie-Doku, Design-Doku und Anti-Softlock-Test nachgezogen. |
| Tutorials in Einstellungen | **erledigt** | `data/tutorials.json`: **15 Einträge** – 9 Gebiete (`gebiet_<id>`, alle 9 Gebiete) und 6 Mechaniken (`mechanik_*`), inkl. gebündelter Sammel-Übersicht `mechanik_sammeln`: Holzfällerlager 2,0 / Erzmine 1,5 / Steinbruch 2,0 pro Tier und Minute, höchstens 2 Tiere je Spot, ein Ort je Tier (Werte stimmen mit `data/runs.json`). Anzeige nur im Einstellungen-Panel: HUD-Knopf „Einstellungen“ in allen 9 Gebieten, Reiter „Gebiete“ (9) und „Mechaniken“ (6), je ein Slot pro Eintrag, Inhalt scrollfrei lesbar, Schließen per Knopf/X/Escape/Zurück; die Welt blockiert Taps, solange das Panel offen ist. Aufruf für Tests: `--einstellungen=<slot_id>\|1`. |
| Minimaler Welt-Text | **erledigt** | Alle Welt-Dialoge auf kurze Ein-Sätze gekürzt (max. 66 Zeichen, Ziel ≤ 80); lange Erklärungen stehen nur noch in den Einstellungen-Tutorials. Welt-Prüfung Block 9/9b prüft alle Dialoglängen und Knopfpositionen. |
| Tests | **erledigt** | **11 Dateien · 100 Tests · 4768 Prüfungen · 0 Fehler · `TESTS_OK 100`** (vorher 10/94/4217). Neu `tests/test_abschluss.gd` (6 Tests / 538 Prüfungen: 4 Slots, Daten 19 Teile, 3→4-Slot-Migration, Datei-Migration + Save/Load-Roundtrip, Tutorial-Daten, Einstellungen-Panel ohne Szene); `test_game_state.gd` 4-Slot-Erwartung (+13 Prüfungen); `test_datenlader.gd` `tutorials` (+3); `test_anti_softlock.gd` `test_16_tutorials` (178 Prüfungen). |
| Gegenprüfung | **erledigt – kein Blocker** | Unabhängiger Read-only-Audit-Agent (Vektor-/Rig-Prüfung, Pixelproben aller 8 Übergangspaare, Sichtprüfung aller 9 Gebiets-Screenshots + Einstellungen-Panel, 4 Slots/Migration/Tutorials/Welt-Text) und QA-Agent (Tests). Ein Sollte-Befund des Audits vom Lead behoben: `scripts/animals/tier_daten.gd` führte `"sackgasse": "Waldlager"` (im Info-Panel-Arbeitsort sichtbar) → jetzt `"Ressourcenlager"`, zusätzlich `"nordpfad": "Nordpfad"`. Danach alle Läufe erneut grün. |

### 2. Final Gate – Gegenprüfung im Detail

**Vektor-Kunstwerke:** Suche über `scenes/`, `scripts/`, `core/`, `tools/` nach `Polygon2D|Line2D|Skeleton2D|Bone2D|func _draw(|assets/rigs|assets/art/vektor`:
nur Kommentare (z. B. `gebiet_layout.gd`, `tier.gd`, `tier_verwaltung.gd`, `welt_panel.gd`, `einstellungen_panel.gd`) und Prüflisten in
`pruefung_platzierung.gd`/`pruefung_tiere.gd`. Keine Vektor-Ordner/-Dateien mehr unter `assets/`; alle 19 Accessoires nutzen den PNG-Slot.

**Übergänge (Pixelproben aller 8 Paare, Wegfüllung `#e6d5b0`/Trittstein `#d4bd92`, F150-Weg `#d4bd92`):**

| Paar | Seite A | Seite B | Befund |
| --- | --- | --- | --- |
| hof↔stadt (F150) | links 184 px, Mitte y 1159,5, `#d4bd92`; Anker y 1200 im Band | rechts 2×88 px + 8-px-Streifen = 184 px, Mitte 1459,5; Anker 1460 | Farbe/Breite gleich, ok |
| hof↔kreuzung | rechts 148 px, Mitte 1079,5; Anker 1080 | links 186 px, Mitte 599,5; Anker 600 | Farbe/Anker gleich; Breiten 148 vs. 186 px (Hinweis) |
| stadt↔kolosseum | oben Kappe y ≈ 42 (140 px), Anker [1460, 100] mittig | unten Sandfläche ab y ≈ 960, Anker [800, 960] | Tor verdeckt den Stoß; kosmetisch, seit R3 so akzeptiert |
| stadt↔waldsee | unten 203 px, Mitte 871; Anker 880 | oben 157 px, Mitte 2151; Anker [2220, 80] im Band | Farbe gleich; Breite 203 vs. 157 px ≈ 22 % (Hinweis) |
| stadt↔westland | links 148 px, Mitte 959,5; Anker 960 | rechts 148 px, Mitte 959,5; Anker 960 | exakt passend |
| kreuzung↔nordpfad | oben 146 px, Mitte 899,5; Anker 900 | unten 160 px, Mitte 899,5; Anker 900 | Farbe/Anker gleich; 146 vs. 160 px ≈ 9 % |
| kreuzung↔sackgasse | unten 146 px, Mitte 899,5; Anker 900 | Nordkante 172 px, Mitte 1818,5; Anker [1790, 70] im Band | Farbe gleich, genau ein Zugang; 146 vs. 172 px (Hinweis) |
| kreuzung↔waldlichtung | rechts 186 px, Mitte 599,5; Anker 600 | links 148 px, Mitte 819,5; Anker 820 | Anker gleich; Weg dämmerungsgetönt `#b7a98a` (gewollt); 186 vs. 148 px ≈ 20 % (Hinweis) |

Hof-Südweg: `ziel: ""`, Label „Südweg“, freier Platzhalterweg (einziger Ausgang ohne Ziel). Alle Anker/Seiten stimmen mit `data/gebiete.json` überein (9 Gebiete, 17 Ausgänge).

**3/4-Perspektive & Licht (Sichtprüfung aller 9 Gebiets-Screenshots + 2 Einstellungen-Screenshots durch Lead und Audit):**
Alle Texturen geladen, keine fehlenden Sprites, 3/4-Stil durchgängig (Dächer + Fronten, Fußpunkte, Schatten), HUD-Leiste und
Knopf „Einstellungen“ in allen 9 Gebieten sichtbar; 8 Taggebiete warm, Waldlichtung in Dämmerung (halbe Sonne links am Horizont,
großer Mond rechts oben, Sterne, Waldsilhouette, Lagerfeuer, Schilder „Guide“/„Run“). Einstellungen-Panel: Überschrift „Einstellungen“,
Bereich „Tutorials“, beide Reiter, 15 Slots, Inhalt (Sammel-Übersicht mit 3 Spots + Raten) und „Schließen“ sauber lesbar.

**Kosmetische Hinweise (nicht geändert):** Breitenabweichungen der Wege an 5 Übergängen (9–22 %, Anker deckungsgleich, Farbe gleich);
HUD-Knopf „Einstellungen“ überdeckt in der Waldlichtung leicht das Mond-Glühen; feste Kameras schneiden in Kreuzung, Nordpfad und
Ressourcenlager Randobjekte/Tor-Labels an (Labels bleiben lesbar, Kameras wie R4); `tier.gd`/`info_panel.gd` führen `nordpfad`
nicht in `GEBIET_IDS`/`ARBEITSORTE` (dort gibt es keine Arbeitsspots; die 8er-Liste wird von Prüfungen erwartet);
`deko/runstein.png` ist ungenutzt (bleibt reserviert); Info-Panel mit 4 Spalten ist headless (288/0) und rechnerisch geprüft,
**nicht per Screenshot angesehen**.

### 3. PNG-Dateien, die noch ersetzt werden müssen (alle 53 Platzhalter)

Regel: gleicher Dateiname, gleiche Maße, danach `--headless --path . --import`. Manifest: `assets/art/PLATZHALTER.md`.
Alle 19 Accessoires teilen sich derzeit `accessoires/platzhalter.png`. `assets/art/referenz_stil.png` ist nur Stil-Referenz und wird **nicht** ersetzt.

| Ordner | Anzahl | Dateien (Maße in px) |
| --- | --- | --- |
| `accessoires/` | 1 | `platzhalter.png` 72×72 (für alle 19 Accessoires) |
| `deko/` | 18 | `angelplatz.png` 140×80 · `baum.png` 230×240 · `blumenbeet.png` 120×64 · `bruecke.png` 260×200 · `brunnen.png` 140×140 · `busch.png` 110×60 · `heuballen.png` 108×66 · `kolosseum_fern.png` 320×190 · `lagerfeuer.png` 140×120 · `runstein.png` 160×140 · `schild_guide.png` 150×170 · `schild_run.png` 150×170 · `speerwache.png` 110×180 · `stein.png` 52×40 · `tanne.png` 200×260 · `tor.png` 160×120 · `wachen_gekreuzt.png` 240×190 · `zaun.png` 150×70 |
| `fahrzeuge/` | 1 | `f150.png` 260×120 |
| `gebaeude/` | 10 | `ausstatter.png` 340×300 · `eierladen.png` 300×340 · `erzmine.png` 360×260 · `farmhaus.png` 360×280 · `holzfaellerlager.png` 380×260 · `kolosseum.png` 760×480 · `lager.png` 200×160 · `rathaus.png` 520×420 · `stall.png` 330×290 · `steinbruch.png` 360×240 |
| `hintergrund/` | 9 | `hof.png` 3200×2000 · `kolosseum.png` 1600×1000 · `kreuzung.png` 1920×1080 · `nordpfad.png` 1920×1080 · `sackgasse.png` 1920×1080 · `stadt.png` 3200×1800 · `waldlichtung.png` 1600×1000 · `waldsee.png` 2400×1400 · `westland.png` 1920×1080 |
| `hof/` | 1 | `zaun_segment.png` 192×96 |
| `tiere/` | 9 | `ente.png` 110×100 · `hinweis_arbeiten.png` 48×48 · `hinweis_fressen.png` 48×48 · `hinweis_schlafen.png` 48×48 · `hinweis_spielen.png` 48×48 · `katze.png` 140×120 · `schatten.png` 110×36 · `tier_platzhalter.png` 120×120 · `ziege.png` 150×130 |
| `wege/` | 4 | `weg_ende.png` 96×96 · `weg_gerade.png` 96×96 · `weg_kreuzung.png` 96×96 · `weg_kurve.png` 96×96 |

**Summe: 53 PNGs** (1 + 18 + 1 + 10 + 9 + 1 + 9 + 4), deckungsgleich mit `assets/art/PLATZHALTER.md` und dem Generator `tools/platzhalter_erzeugen.gd`.

### 4. Offene Build-Schritte (Debug-APK)

In Runde 5 nicht erneut gebaut; die Pfade wurden geprüft und fehlen alle drei weiterhin. Kein Gerät/Emulator vorhanden.

| Baustein | Stand | Nötiger Schritt |
| --- | --- | --- |
| JDK 17 | **fehlt** (`C:/Users/peter/AppData/Roaming/Godot/java-sdk-17` nicht vorhanden) | Eclipse Temurin 17 (ZIP) dorthin entpacken, sodass `.../java-sdk-17/bin/java.exe` und `.../bin/keytool.exe` existieren |
| Android-SDK | **fehlt** (`C:/Users/peter/AppData/Roaming/Godot/android-sdk` nicht vorhanden) | Commandline-Tools von Google installieren, dann `platform-tools` und Build-Tools (NDK nur für Gradle-Builds nötig, nicht für die einfache APK) |
| Debug-Keystore | **fehlt** (`C:/Users/peter/AppData/Roaming/Godot/keystores/debug.keystore` nicht vorhanden) | Sobald `keytool` da ist: `keytool -keyalg RSA -genkeypair -alias androiddebugkey -keypass android -keystore "C:/Users/peter/AppData/Roaming/Godot/keystores/debug.keystore" -storepass android -dname "CN=Android Debug,O=Android,C=US" -validity 9999 -deststoretype pkcs12` |
| Export & Gerätetest | **offen** | Preset „Android Debug“ (`de.farmingfighters.prototype`, Landscape, `arm64-v8a`, APK): `--headless --path . --export-debug "Android Debug" build/farming-fighters.apk`; danach Start im Querformat/Vollbild, Touch und Zurück-Taste auf Gerät/Emulator prüfen. Details im Abschnitt „Build-Status Android“ unten. |

### 5. Automatische Läufe (26.12.2026, Runde 5)

| Lauf | Befehl | Ergebnis |
| --- | --- | --- |
| Import | `--headless --path . --import` | Exit 0 · 0 Fehler (erzeugte `.uid`/`.import` für neue Dateien inkl. Vorschau 17/18 mitgenommen) |
| Start/Parse | `--headless --path . --quit` | Exit 0 · 0 Zeilen mit `ERROR`/`SCRIPT ERROR` |
| Test-Runner | `--headless --path . --script res://tests/run_tests.gd` | Exit 0 · **11 Dateien · 100 Tests · 4768 Prüfungen · 0 Fehler · `TESTS_OK 100`** · 0 `SCRIPT ERROR`; einzige `ERROR`-Zeile ist die erwartete „Parse JSON failed“ aus `test_save_manager.gd` |
| Welt/Gebiete | `--headless --path . --script res://scenes/world/pruefung_platzierung.gd` | Exit 0 · **`PRUEFUNG_PLATZIERUNG_OK 553`** (vorher 473) |
| Tiere | `--headless --path . --script res://scripts/animals/pruefung_tiere.gd` | Exit 0 · **`PRUEFUNG_TIERE_OK 288`**, 0 Fehler (vorher 261) |
| Runs/Sammeln | `--headless --path . --script res://scripts/runs/pruefung_runs.gd` | Exit 0 · **`PRUEFUNG_RUNS_OK 254`** |
| Screenshots | `--resolution 1280x720 -- --gebiet=<id> --screenshot=build/r5_<id>.png --frames=70` für alle 9 Gebiete sowie `--gebiet=hof --einstellungen=mechanik_sammeln` und `--einstellungen=1` | 11 × `SCREENSHOT_OK`; alle angesehen; echter Spielstand vorher gesichert, danach per `cmp` identisch zurückkopiert |
| Android-Export | – | nicht ausgeführt (Runde 5) · weiter offen (siehe Abschnitt 4) |

Vorschau ergänzt: `docs/vorschau/17_einstellungen_sammeln.png` und `docs/vorschau/18_einstellungen_gebiete.png`.

### 6. Nicht geprüft / Restrisiken

- **Debug-APK und Gerät:** JDK 17, Android-SDK, Debug-Keystore fehlen; kein Android-Gerät/Emulator. Start im Querformat, Touch-Bedienung, Zurück-Taste auf Gerät und Klang sind nicht geprüft.
- **Info-Panel (4 Spalten):** nur headless (288/0) und rechnerisch geprüft, nicht per Screenshot angesehen.
- **Rigs:** `Skeleton2D`/`Bone2D` sind seit Runde 2 entfernt und wurden nicht wieder eingebaut (Grafik-Regel); „technisch erhalten“ ist über die PNG-Slot-Anordnung in `tier.gd` umgesetzt (Abweichung zum Wunschtext, siehe Abschnitt 1).
- **Endgrafiken:** alle 53 PNGs in `assets/art/` sind Platzhalter und warten auf 1:1-Ersatz (Liste Abschnitt 3).
- **Historische Doku:** `docs/abschluss.md`, `docs/plan.md` (ältere Zeilen), `docs/recherche/04_skelett_sockets.md`, `assets/CREDITS.md` nennen teils noch alte Rigs/Polygon2D – Historie, kein Spielcode.

## Runde 4 – Östliche Route & Ressourcen-Endgebiet (26.12.2026)

Grundlage: Auftrag des Nutzers (Kreuzung mit kleinem Fluss und begehbarer Brücke, klare 3/4-Wege nach Norden,
Süden, Osten; Waldlichtung in permanenter Dämmerung mit Lagerfeuer und zwei Schildern – Guide/Leaderboard kompakt,
Run-Setup mit bis zu 5 Tieren + Gebietswahl – sowie startbarem Auto-Battler-Test-Run über **4 Minuten**;
Ressourcenlager im Süden der Kreuzung als Endgebiet mit Wegführung Nordosten→Südwesten, drei Sammel-Spots
[Holzfällerlager links, Erzmine, Steinbruch unten rechts], Tierauswahl je Spot und minimalem In-World-Text),
`docs/welt_topologie.md` (Runde 4), `docs/schnittstellen_runs.md` und `docs/plan.md` Abschnitt 10.
Dieser Abschnitt ist die **Gegenprüfung QA + Test-Suite** (Agent 6). Die **Gegenprüfung Combat/Idle**
(4-Minuten-Timer, Tier-Auswahl 5 Stück, Ressourcen-Sammel-Logik) macht ein separater Prüf-Agent; ihr Ergebnis
trägt der Lead in Punkt 7 nach. Alles lief auf Windows mit Godot 4.8-stable, headless; **kein** Android-Gerät,
**kein** Emulator, keine Screenshots in diesem QA-Lauf.

### Abnahmetabelle Runde 4

| # | Kriterium | Stand | Nachweis / Befund |
| --- | --- | --- | --- |
| 1 | Kreuzung: kleiner Fluss, begehbare Brücke, klare 3/4-Wege nach N/S/O/W | **erledigt** (Daten, Tests, PNG-Sichtprüfung; Spieloptik nicht per Screenshot) | `data/gebiete.json`: `kreuzung` „Kreuzung“, Kamera [900, 560], **4 echte Ausgänge** (hof [90,600]/links, waldlichtung [1830,600]/rechts, sackgasse [900,1010]/unten „Ressourcenlager“, nordpfad [900,70]/oben „Nordpfad“), alle `art: tor`, keine Sperre, kein leerer Hinweis; Fallback in `gebiet_layout.gd`; `hintergrund/kreuzung.png` 1920×1080 (angesehen: Fluss x 1100..1280, Brückendeck x 1060..1320/y 500..700, West-/Ostweg y 500..700, Nord-/Südweg x 820..980); Brücke `deko/bruecke.png` 260×200 bei [1190, 700] (reine Deko, kein Dialog, keine Sperre); Welt-Prüfung 473/0. Pixelprobe Südweg s. u. |
| 2 | Waldlichtung: permanente Dämmerung (Sonne noch am Horizont, Mond dominant, Sterne sichtbar) | **erledigt** (PNG-Sichtprüfung + Daten) | `hintergrund/waldlichtung.png` 1600×1000 (angesehen): Himmelband y 0..260 mit Indigo/Violett, **halbe Sonne links am Horizont** (~[300,250] mit Glühen), **Mond dominant** rechts oben (~[1120,100] mit Glühen/Kratern), **viele Sterne**, dunkle Waldsilhouette, gedämpfte blau-grüne Wiese, Weg Westen x 0..260/y 740..900; `data/gebiete.json` `besonderheiten: [start_run, daemmerung, lagerfeuer, schild_guide, schild_run]`, Beschreibung nennt Dämmerung, Mond, Sterne, 4:00 und 5 Tiere; Kamera **[800, 360]** (so ist das Himmelband y 0..260 im Spiel sichtbar; Screenshot des Leads 1280×720 angesehen: halbe Sonne links am Horizont, großer Mond rechts oben, Sterne, Waldsilhouette, Feuer, beide Schilder). |
| 3 | Waldlichtung: Lagerfeuer + Schild 1 (Guide/Leaderboard, kompakt) + Schild 2 (Run-Setup bis 5 Tiere + Gebietswahl) | **erledigt** (Daten/Interaktion/Logik; Optik nicht per Screenshot geprüft) | Standard-Aufstellung `STANDARD_SETZEN`: `lagerfeuer` [800, 560] (Tipp = kurzer Hinweis), `schild_guide` [560, 640] „Guide“ → `GuidePanel` (Titel Guide & Fortschritt, max. 4 Mechanik-Zeilen + Fortschritt Gebiete x/9 · Tiere · Runs · bester Run), `schild_run` [1040, 640] „Run“ → `RunSetupPanel` (eigene Tiere, max. 5 – 6. Klick abgelehnt; 3 Gebiete aus `RunAutobattler.gebiete()`; Knopf „Run starten (4:00)“); **Runstein nicht mehr platziert** (Eintrag bleibt in `data/gebaeude.json`); Welt-Prüfung 473/0 (u. a. Guide-Panel, Lagerfeuer, 5er-Grenze, Label „x/2 Tiere“). |
| 4 | Test-Run als Auto-Battler, 4 Minuten, bis zu 5 Tiere, Abweichung 3→4 Minuten in Plan & Tests | **erledigt** | `data/runs.json`: `dauer_sekunden 240`, `max_tiere 5`, `runden_sekunden 3.0`, `miniboss_alle 5`, `boss_alle 10`, 3 Run-Gebiete mit Faktoren; `data/kurven.json` `run.zeitlimit_sekunden 240`, `zeitlimit_erweiterbar_sekunden 0`; `RunAutobattler` Konstanten 240,0/5/3,0/5/10; `tests/test_runde4.gd`: 240 Takte à 1 s → nach 239 s läuft der Run, nach 240 s beendet mit Sieg (5er-Team), Runde 5 = Miniboss, Runde 10 = Boss, gleicher Seed → identisches Ergebnis (auch `tick(240)`), anderer Seed → anders, Beute/Punkte nur einmal und erst nach Ende, Aufgeben bucht einmal; 6 Tiere/Doppel/unbekannt/unbekanntes Gebiet abgelehnt; `format_zeit(240)="4:00"`; Abweichung 3→4 Minuten in `docs/plan.md` §10, `docs/design/progression.md`, `roadmap.md`, `docs/schnittstellen_runs.md` und `docs/welt_topologie.md` festgehalten. |
| 5 | Ressourcenlager (Süden): Weg NO→SW nahtlos, 3 Sammel-Spots, Tierauswahl, minimaler In-World-Text | **erledigt** (Daten/Logik/Pixelprobe; Optik nicht per Screenshot) | id `sackgasse`, Name **„Ressourcenlager“** (Daten, `main.gd`, `hud.gd`), Kamera **[1000, 540]** (Screenshot 1280×720 angesehen: Label Holzfällerlager frei unter der HUD-Leiste, alle drei Spots mit „0/2 Tiere“ lesbar; Label-Position an den Kamerarand geklemmt), einziger Ausgang [1790, 70]→kreuzung (offen); Spots `holzfaellerlager` [420, 560] (links), `erzmine` [1120, 270] (Mitte oben), `steinbruch` [1560, 880] (unten rechts); Norden=oben in Datenbeschreibung, Welt-Code-Kommentar und `sackgasse.tscn` (`editor_description`) dokumentiert; In-World nur Name + „x/2 Tiere“; Tipp → `SammelPanel` (max. 2 Tiere, Umzug zwischen Spots, Ertragstext); `GameState`: `sammelplatz_tiere_setzen` max. 2, nur eigene Tiere, Doppel/unbekannt abgelehnt; `SammelLogik`: Raten 2,0/1,5/2,0 pro Tier und Minute, 60 s mit 2 Tieren = 4,0 Holz; `Main._process` bucht jede Sekunde (nur im normalen Spiel, nicht `--szene`); Save/Load + Migration getestet. |
| 6 | Anti-Softlock | **erledigt** | `data/pruefungen/test_anti_softlock.gd`: **15 Tests / 2096 Prüfungen grün** (vom Daten-Agenten auf Runde 4 erweitert, von QA geprüft und unverändert übernommen): 9 Gebiete, 17 Ausgänge, nur Hof-Südweg ohne Ziel, Kreuzung mit 4 echten Ausgängen, Nordpfad/Ressourcenlager/Waldlichtung mit Rückweg zur Kreuzung, alle Gebiete ab Hof erreichbar, nur eine Tor-Sperre `stadt→kolosseum` (aufhebbar), `runs.json` (240 s, max. 5, 3 Gebiete, 3 Sammelplätze, max. 2 Tiere/Spot) gegen `kurven.json` abgeglichen. |
| 7 | Gegenprüfung Combat/Idle (4-Minuten-Timer, Tier-Auswahl 5 Stück, Sammel-Logik) | **erledigt – bestanden, keine Blocker** (unabhängiger Read-only-Prüf-Agent, 26.12.2026; Soll-Fixes vom Lead umgesetzt) | Verdikte: **(1) 4-Minuten-Timer bestanden mit Doku-Auflage:** 240 s, 80 Takte à 3 s, Ende bei 0 s mit `sieg=true`, bei Team-HP 0 mit `sieg=false`; identisches Ergebnis für 80×3 s, 240×1 s, 60×4 s, 14400×1/60 s und `tick(240)`; `format_zeit(240)="4:00"`. Rundenbegriff (`runde` = Gegner-Nummer) und Rückschlagformel `(2,0 + Runde × 0,3)` weichen vom Entwurf ab – fachlich nötig/vertretbar, Doku vom Lead nachgezogen. **(2) Tier-Auswahl 5 bestanden:** Logik akzeptiert 1–5 eindeutige bekannte IDs, lehnt 0/6/Doppel/unbekannt ab; UI lehnt den 6. Klick mit Meldung ab, Start nur mit ≥ 1 Tier, Starttrio vorausgewählt, 3 Gebiete aus `runs.json`. **(3) Sammel-Logik bestanden:** Raten 2,0/1,5/2,0 pro Tier und Minute, max. 2 je Spot, ein Ort je Tier, nur eigene Tiere, Idle nur im normalen Spiel, Migration bereinigt, 0/negativ/NAN/INF/unbekannt sicher. **(4) Exploits/Risiken bestanden:** keine Doppelbuchung (`werte_anwenden`/`aufgeben`/`tick` nach Ende), Tore/Gebäude/Schilder/Spots während des Runs gesperrt, Escape/Zurück schließt den Run nicht. **Soll-Fixes vom Lead:** abgelehnter `starte()`-Aufruf friert einen laufenden Run nicht mehr ein (Validierung vor dem Zurücksetzen, +7 Prüfungen in `pruefung_runs.gd` → `PRUEFUNG_RUNS_OK 254`); Statuszeile zeigt nach Run-Ende „Besiegt: n“ statt „Runde n+1“; Guide-Text „Bester Run: r Gegner / p Punkte“. **Hinweise (offen, nicht kritisch):** Vorauswahl im Setup ist Starttrio + alphabetische Nachbarn (schwächere 5er-Teams gewinnen nicht immer; 3186 von 4368 Kombinationen gewinnen bei Seed 0), kein Caching von `runs.json`, langer Frame/Pause lässt den Run weiterlaufen, Doppelstart-Schutz im `RunPanel` nur über die UI gegeben. Unabhängige Prüfungen des Prüf-Agenten: Balance-Simulationen (Starttrio verliert ~Runde 18, starkes 5er-Team gewinnt sicher), Timer-Zerlegung, Buchungs-Checks; `pruefung_runs.gd` 254/0. |
| 8 | Grafik-Regel: keine Polygon2D, nur Sprite2D-PNG-Platzhalter | **erledigt** | `code_search` in `scenes/`, `core/`, `scripts/` nach `Polygon2D\|Line2D\|func _draw(`: `core/` 0 Treffer; in `scenes/` nur Kommentarzeilen (`gebiet_layout.gd` Z. 6, `welt_panel.gd` Z. 4) und die Prüfskripte (`pruefung_platzierung.gd` Z. 171/180/181/922/938, `pruefung_tiere.gd` Z. 26); in `scripts/` nur Kommentare (`tier.gd`, `tier_verwaltung.gd`, `vorschau_tiere.gd`). Kein Spielcode zeichnet selbst; neue Objekte sind `Sprite2D` mit PNG (`bruecke`, `lagerfeuer`, `schild_guide`, `schild_run`, neue Hintergründe), UI-Panels nur `Control`/`StyleBoxFlat` ohne `_draw()`. Tests: 53 Platzhalter-PNGs, Sollgrößen geprüft; Welt-Prüfung: 0 Polygon-/Line2D-Knoten, kein `func _draw(` in `scenes/world`/`scenes/ui`. |
| 9 | Test-Suite | **erledigt** | **10 Dateien · 93 Tests · 3968 Prüfungen · 0 Fehler** · `TESTS_OK 93` · 0 `SCRIPT ERROR`; Headless `--quit` Exit 0 · 0 Fehlerzeilen; Welt **473/0**; Runs **254/0** (Details unten). |
| 10 | Debug-APK | **offen** | In Runde 4 nicht erneut gebaut. JDK 17, Android-SDK (`platform-tools`), Debug-Keystore fehlen weiterhin; kein Gerät/Emulator. |

### Automatische Läufe (26.12.2026, Runde 4)

| Lauf | Befehl | Ergebnis |
| --- | --- | --- |
| Test-Runner | `--headless --path . --script res://tests/run_tests.gd` | Exit 0 · **10 Dateien · 93 Tests · 3968 Prüfungen · 0 Fehler** · `TESTS_OK 93` · 0 `SCRIPT ERROR` |
| Start/Parse | `--headless --path . --quit` | Exit 0 · 0 Zeilen mit `ERROR` / `WARNING` / `SCRIPT ERROR` |
| Welt/Gebiete (Agent 3) | `--headless --path . --script res://scenes/world/pruefung_platzierung.gd` | Exit 0 · **PRUEFUNG Agent 3: 473 Prüfungen, 0 Fehler** · `PRUEFUNG_PLATZIERUNG_OK 473` (nur ausgeführt, nicht geändert) |
| Run-/Sammel-Logik | `--headless --path . --script res://scripts/runs/pruefung_runs.gd` | Exit 0 · **`PRUEFUNG_RUNS_OK 254`** |
| Android-Export | – | nicht ausgeführt (Runde 4) · weiter offen |

Hinweis: Im Runner-Log erscheint genau eine `ERROR`-Zeile `Parse JSON failed. Error at line 0: Expected key` – das ist die
erwartete Meldung aus `tests/test_save_manager.gd` (absichtlich kaputte Spielstanddatei), kein Testfehler.

Tests je Datei im Runner (Summe 93):

| Datei | Tests | Prüfungen | Inhalt (Runde 4) |
| --- | --- | --- | --- |
| `tests/test_fortschritt.gd` | 9 | 98 | auf 9 Gebiete angepasst; Waldsee-Signal: `waldsee_besucht` genau einmal **und** neues `gebiet:waldsee` genau einmal (zweiter Besuch: kein Signal) |
| `tests/test_wege.gd` | 8 | 109 | 9 Basis-Gebiete, Wechsel inkl. Nordpfad/Ressourcenlager |
| `tests/test_datenlader.gd` | 5 | 32 | `DATEIEN` kennt `runs`; `data/runs.json` lädt mit 240 s / max. 5 |
| `tests/test_welt_topologie.gd` | 14 | 1249 | 9 Gebiete/Größen, 17 Ausgänge, 27 Gebäude, 53 PNGs, neue Kamera-Starts; **neu:** `test_runde4_kreuzung_waldlichtung_ressourcenlager` (Kreuzung 4 Ausgänge, Nordpfad, Ressourcenlager-Spots, Waldlichtung ohne Runstein, Panels/Namen, Standard-Aufstellungen) und `test_weg_kontinuitaet_kreuzung_ressourcenlager` (Pixelprobe) |
| `tests/test_runde4.gd` | 8 | 183 | **neu:** `run_eintragen`/`runs_geaendert`/`runs_daten`-Kopie, `beute_gutschreiben` (unbekannt/negativ ignoriert), `sammelplatz_tiere_setzen` (max. 2, nur eigene, Doppel/unbekannt/leerer Spot, Umzug, Kopien, Signal), `gebiete_besucht`/`gebiet_besucht`, `SammelLogik` (Raten, `ertrag`, `anwenden` mit Stub und GameState), `RunAutobattler` (Validierung, 5er-Grenze, 240 s/80 Takte, 4:00, Miniboss Runde 5, Boss Runde 10, Determinismus, Gutschrift einmal, Aufgeben), Migration/Save-Load der R4-Felder |
| `tests/test_game_state.gd` | 9 | 83 | unverändert grün |
| `tests/test_save_manager.gd` | 10 | 45 | unverändert grün |
| `tests/test_prototyp_start.gd` | 6 | 46 | unverändert grün |
| `tests/test_zeitquelle.gd` | 9 | 27 | unverändert grün |
| `data/pruefungen/test_anti_softlock.gd` | 15 | 2096 | 9 Gebiete, 17 Ausgänge, Topologie/PNG, `test_15_runs_und_sammelplaetze` |

### Weg-Kontinuität Kreuzung ↔ Ressourcenlager (Pixelprobe)

Methode: `hintergrund/kreuzung.png` und `hintergrund/sackgasse.png` (beide 1920×1080) zeilenweise ausgelesen; als „Weg“
zählt die helle Füllung `#e6d5b0` oder Trittstein `#d4bd92` (Farbabstand Summe RGB ≤ 0,09); der dunklere Rand `#bfa77b`
zählt nicht mit. Dauerhaft geprüft in `tests/test_welt_topologie.gd :: test_weg_kontinuitaet_kreuzung_ressourcenlager`.

| Messung | Soll laut Topologie | Gemessen |
| --- | --- | --- |
| Wegfarbe Kreuzung (900, 1079) vs. Ressourcenlager (1820, 0) | gleich | beide `#e6d5b0`, Abstand 0,0 |
| Kreuzung Südweg y = 1070 und y = 1079 | x 820..980 (160 px), Mitte 900 | **genau ein** Weg: Füllung x 827..972 (**146 px**), Mitte 899,5 |
| Ressourcenlager Nordkante y = 0, 1, 3, 5, 8 | x ≈ 1745..1905 (160 px) | **genau ein** Weg je Zeile (kein zweiter Zugang): y = 0 Füllung x 1734..1904 (**171 px**), Mitte 1819; y = 5: 1728..1903 (176 px) |
| Diagonalweg Stichproben (Füllung + Trittsteine) | [1790, 70] → [1460, 280] → [1120, 540] → [800, 800] → [440, 1040] | y = 70: Punkt 1790 im Band; y = 280: 1363..1647 (285 px), Mitte 1505, Punkt 1460 im Band; y = 540: 993..1262 (270 px), Mitte 1127,5; y = 800: 657..925 (269 px), Mitte 791; y = 1040: 290..579 (290 px), Mitte 434,5 |
| Südwest-Ende y = 1079 | Südwesten, breiter | 229..522 (294 px), Mitte 375,5; Verbreiterung 171 → 294 px nach Süden |

Befund: Farbe identisch, an der Nordkante genau ein zusammenhängender Weg, durchgehender Diagonalweg von
Nordosten nach Südwesten, kein Weg an anderer Stelle der Nordkante. **Kosmetische Hinweise (kein Bruch):** Die
Füllung an der Nordkante ist 171 px breit statt ≈ 160 px (linke Kante 1734 statt ≈ 1745, +11 px; der dunkle Rand
kommt beidseitig dazu); die Kreuzung-Füllung misst 146 px ohne Rand. Die Wegmitte liegt bei y = 280 mit 1505 um
45 px rechts des Topologiepunkts 1460 (der Punkt liegt im 285-px-Band); y = 540/800/1040 weichen ≤ 10 px ab.
Hintergrundkurve und Topologie-Punkte sind also nicht exakt deckungsgleich, aber die Verbindung ist durchgehend.

### Befunde und Hinweise (Runde 4)

1. **Test-Runner übersprang eine kaputte Testdatei still (behoben, `tests/run_tests.gd`):** `tests/test_datenlader.gd`
   hatte durch einen QA-Tippfehler einen Parse-Fehler; `load()` liefert dann ein GDScript-Objekt, dessen `new()` zur
   Laufzeit abbricht. Der Runner zählte die Datei mit, übersprang aber ihre 5 Tests und meldete fälschlich „Fehler: 0“
   (88 statt 93 Tests). Fix: `if skript == null or not skript.can_instantiate()` mit Fehlermeldung. Nach Fix wieder
   93 Tests. **Restrisiko:** Bricht eine Testmethode erst nach der ersten Prüfung mit einem Laufzeitfehler ab, zählt
   der Runner sie weiter als OK (nur 0 Prüfungen werden erkannt); deshalb prüft QA die Logs zusätzlich auf `SCRIPT ERROR`
   (Endstand: 0).
2. **Tippfehler in eigenen neuen Tests (behoben):** `pruefer.prufe_wahr`/`prufe_gleich` in `test_welt_topologie.gd`
   brachen zwei neue Prüfungen zur Laufzeit ab; korrigiert, Endlog 0 `SCRIPT ERROR`.
3. **Schnittstellen-Abweichung der Run-Logik (nicht von QA geändert, Doku beim Lead):** Der Logik-Agent hat den
   Gegner-Rückschlag auf `(2,0 + Runde × 0,3) × 1,5/2,2` gesenkt (Entwurf: `(6,0 + Runde × 0,8)`), weil sonst jedes
   5-Tier-Team verliert. Außerdem ist `runde` die 1-basierte **Gegner-Nummer** (Miniboss jeder 5. Gegner, Boss jeder
   10.); nach 80 Rundentakten (4:00) endet der Run z. B. mit `besiegte = 30, runde = 31`, nicht 80/81. Die Tests
   prüfen die tatsächliche Semantik (240 s Timer, Miniboss bei Gegner 5, Boss bei 10, 80 Takte à 3 s).
   Vom Lead nachgezogen: `docs/schnittstellen_runs.md`, `docs/welt_topologie.md`, `docs/plan.md`, `docs/design/progression.md`, `data/schema/schema.md`, Kopf von `run_autobattler.gd` und Hinweistext `runstein` nennen jetzt „Rundentakt alle 3 s (80 Takte = 4:00), Runde = Gegner-Nummer, Miniboss jeder 5., Boss jeder 10. Gegner“ und die Formel `(2,0 + Runde × 0,3)`.
4. **Echter Spielstand:** Von den QA-Läufen nicht verändert (alle Tests nutzen `user://test_*.json`; mtime vor/nach
   gleich `2026-12-26T01:41:13Z`). Er enthielt beim QA-Start bereits Runde-4-Felder im Standardzustand (`runs` 0/0/0,
   `sammelplaetze` leer, `gebiete_besucht` ["hof", "waldsee"], `waldsee_besucht: true`, Gebiet `waldsee`) – offenbar
   durch einen früheren Spielstart/Migration in dieser Runde, nicht durch QA. Kopie: `build/qa/spielstand_nachher.json`.
5. **UI-Optik:** QA prüfte rechnerisch/über die Welt-Prüfung. Der Lead hat die Gebiete Kreuzung, Nordpfad, Waldlichtung
   und Ressourcenlager bei 1280×720 als Screenshots angesehen und dabei zwei Kamera-Start-Korrekturen umgesetzt:
   Waldlichtung `[800, 560]` → `[800, 360]` (Dämmerungshimmel mit Sonne/Mond/Sternen lag sonst außerhalb des Bildes)
   und Ressourcenlager `[1000, 560]` → `[1000, 540]`, dazu Spot-Labels an den Kamerarand geklemmt (Holzfällerlager-Label
   lag unter der HUD-Leiste bzw. am linken Bildrand). Daten, Fallback, Welt-Prüfung, Anti-Softlock-Test und
   Test-Erwartungen nachgezogen; alle Läufe danach erneut grün. **Die Panels selbst (Guide, Run-Setup, Run, Sammel)
   wurden nicht per Screenshot geprüft** – nur rechnerisch/Welt-Prüfung.
6. **Restrisiken aus Runde 3 unverändert:** Tor-Sperre `waldsee_besucht` nur in der Welt-Szene durchgesetzt
   (`GameState.gebiet_wechseln` und `--gebiet=` umgehen sie); kein Spieler-Avatar; kein Gerät/Emulator.

### Offene Punkte (Runde 4)

- **Gegenprüfung Combat/Idle:** erledigt – bestanden, keine Blocker (Punkt 7); Hinweise (Vorauswahl, Caching, Pause) offen, nicht kritisch.
- **Debug-APK:** weiterhin offen (JDK 17, Android-SDK, Debug-Keystore fehlen; kein Gerät).
- **Nicht geprüft:** Panels per Screenshot, Touch-Bedienung auf Gerät, Klang.
- **Erledigt (Lead):** `docs/schnittstellen_runs.md` an Run-Formel und `runde`-Bedeutung angepasst (Befund 3); `starte()`-Robustheit, Statuszeile nach Run-Ende und Guide-Text korrigiert.

## Runde 3 – Stadt & angrenzende Gebiete (26.12.2026)

Grundlage: Auftrag des Nutzers (Stadt deutlich größer und scrollbar; Rathaus mittig; Ausrüstungsladen und Eierladen
in Eiform; F150-Rückfahrt nach rechts; geschwungener Nordweg mit fernem Kolosseum, anfangs gesperrt durch Wachen mit
gekreuzten Speeren und kurzem Hinweis; offener Westweg in einen unbenannten begehbaren Bereich; Waldsee als
Waldgebiet mit großem See, Teich und Fluss nach Südwesten, **ohne Brunnen**) und `docs/welt_topologie.md` (Runde 3).
Dieser Abschnitt ist die **Gegenprüfung Navigation/UX + Test-Suite** (Agent 6). Die **Gegenprüfung Welt
(Übergangs-Anchors auf Perspektiv-Bruch)** hat ein separater Prüf-Agent gemacht; ihr Ergebnis hat der Lead in
Punkt 10 nachgetragen. Alles lief auf Windows mit Godot 4.8-stable, headless; **kein** Android-Gerät, **kein** Emulator.

### Abnahmetabelle Runde 3

| # | Kriterium | Stand | Nachweis / Befund |
| --- | --- | --- | --- |
| 1 | Stadt deutlich größer als ein Screen, Touch-/Drag-Scrolling | **erledigt** (ohne Gerät) | Stadt 3200×1800 = 2,5 × 2,5 Screens bei 1280×720; `data/gebiete.json` + Fallback `gebiet_layout.gd`; Kamera-Start [1600, 900] (`test_gebiete_vollstaendig_und_groessen`, `KAMERA_START_SOLL`); Kamera-Limits/-Klemmung und Pan auf freier Fläche prüft die Welt-Prüfung (352/0) mit derselben `Camera2D`-Logik wie im Hof; Touch-Ziehen ist nur über die gemeinsame Eingabe-Kette belegt, nicht auf Gerät. |
| 2 | Rathaus relativ mittig als Ankerpunkt | **erledigt** | Rathaus bei [1600, 1020] in 3200×1800 (Daten + Standard-Stadt in `gebiet_layout.gd`); Kamera-Start [1600, 900] zeigt es mittig; Welt-Prüfung: Position, nicht verschiebbar, Dialog „Rathaus“. |
| 3 | Ausrüstungsladen + Eierladen (klare Eiform als Sprite2D-Platzhalter-Slot) | **erledigt** | `ausstatter` (Name „Ausrüstungsladen“) [880, 1180], `eierladen` [2330, 1180]; `assets/art/gebaeude/eierladen.png` 300×340 in Eiform (PNG-Platzhalter, 1:1 überschreibbar); `test_gebaeude_grafik_ist_png_mit_passender_groesse` (223 Prüfungen); Welt-Prüfung. |
| 4 | Verbindung zurück zum Hof über die Straße mit F150-Rückfahrt nach rechts | **erledigt** (ohne Gerät; Sound nicht gehört) | Stadt: Oststraße y 1360..1560 (200 px), F150 [2960, 1540], Ausgang `rechts` → hof, Anker [3140, 1460], `art: "f150"`; Tipp → Tween nach rechts + Motorsound → Wechsel; Hof-Einfahrt von links. Welt-Prüfung: Fahrt `stadt→hof` und Einfahrt in den Hof; `test_ausgaenge_und_anker_stimmen_mit_topologie` (242). |
| 5 | Nordweg perspektivisch nach oben (geschwungen, nicht flach gerade) | **erledigt** (Details Punkt 10) | S-Kurve [1540,700] → [1530,600] → [1420,500] → [1410,400] → [1480,300] → [1490,200] → [1460,120], 160 → 145 px, im Hintergrund-PNG `stadt.png`; Tor-Anker [1460, 100]; Welt-Prüfung. |
| 6 | Kolosseum klein im Hintergrund sichtbar | **erledigt** | Sprite `deko/kolosseum_fern.png` 320×190 bei [1740, 330] (blassere Farben, hinter Nordweg/Wachen, nicht antippbar); `test_runde3_stadt_waldsee_westland`; Welt-Prüfung (Fernblick vorhanden). |
| 7 | Nordweg begehbar, anfangs gesperrt: Wachen mit gekreuzten Speeren blockieren, sauberes Feedback ohne Textwand | **erledigt** (ohne Gerät) | Daten: `sperre: "waldsee_besucht"` + `hinweis_gesperrt` = ein Satz (69 Zeichen, Test verlangt 10–140); Welt: `wachen_gekreuzt.png` (240×190) auf dem Weg bei [1435, 430]; Tipp auf Wachen **oder** Tor öffnet nur den kurzen Dialog „Wachen am Nordweg“ mit exakt dem Satz, **kein** Gebietswechsel (Welt-Prüfung Z. 422–437); `gebiet_wechseln("waldsee")` setzt `waldsee_besucht` (`tests/test_fortschritt.gd`); danach `wachen_gekreuzt` weg, zwei `speerwache.png` seitlich [1265, 430]/[1555, 430] (linke Wache nach der Perspektiv-Prüfung von 1315 auf 1265 verschoben, damit sie nicht in den Wegrad ragt), Tor → Kolosseum (Welt-Prüfung). |
| 8 | Westen: offener Ausgang in einen unbenannten begehbaren Platzhalter-Bereich | **erledigt** | Neu `westland` „Unbenanntes Land“ 1920×1080 (`scenes/world/westland.tscn`), Westtor [70, 960] ↔ [1840, 960] (Wegband y 880..1040 auf beiden Seiten nach der Perspektiv-Prüfung, vorher 1000..1160 bzw. außerhalb des PNGs), offen; 7 Standard-Deko-Objekte; Namen in `main.gd`, `hud.gd`, Tieren; Tests + Welt-Prüfung (Westland lädt, Tor → Stadt, 7 Deko-Objekte). |
| 9 | Süden: Waldgebiet mit großem See (kein Brunnen), Teich, Fluss nach Südwesten | **erledigt** | `waldsee` 2400×1400, `hintergrund/waldsee.png` 2400×1400: großer See [1020, 860], Teich [1970, 940], Fluss nach Südwesten (180 → 340 px), Weg Nordosten, 13 Tannen, Angelplatz [1120, 520]; **kein Brunnen-Sprite, keine Brunnen-Aktion** (Welt-Prüfung); Besonderheiten ohne `brunnen` (Test); Brunnen bleibt nur Hof-Deko. |
| 10 | Gegenprüfung Welt: Anker Stadt↔Hof, Stadt↔Nord, Stadt↔West, Stadt↔Süd auf Perspektiv-Bruch | **erledigt** (ein Blocker behoben und nachgeprüft) | Unabhängiger Prüf-Agent (26.12.2026), Urteil zunächst 1 Blocker: **Stadt↔Hof bestanden** (Pixelprobe: `stadt.png` x=3199 Weg y 1360..1559 = 200 px, `hof.png` x=0 Weg y 1060..1259 = 200 px, waagerecht, gleiche Farbe; Anker/Doku/Code deckungsgleich; Fahrtrichtungen stimmen). **Stadt↔Nord bestanden** (echte S-Kurve: Wegmitte y=700 x1539 → y=450 x1415 → y=250 x1484 → y=100 x1459; 160 → 145 px; Wachen [1435, 430] auf dem Weg; `kolosseum_fern` [1740, 330] dahinter; beidseitig Tor-Abschluss; Stadt 145 px vs. Kolosseum 160 px ≈ 10 %, durch Tor verdeckt = akzeptabel). **Stadt↔Süd bestanden** (Stadt y=1799 Weg x 762..982 Mitte 872; Waldsee y=0 Weg x 2062..2237 Mitte 2149; beide Richtung SW, Farbe gleich; 180 vs. 160 px = 10–12 % = kleiner Hinweis; Waldsee: großer See, separater Teich, Fluss nach SW 180→340 px, kein Brunnen, Angelplatz da). **Stadt↔West zunächst durchgefallen:** der Westland-Weg lag mit Mitte y=1080 genau auf der unteren PNG-Kante (an x=1919 nur 88 px statt 160 px Weg) → **vom Lead behoben:** Stadt-Westweg und Westland-Ostweg liegen jetzt beide auf y 880..1040 (Mitte 960), Anker [70, 960] bzw. [1840, 960], runde Wegendung bei [1072, 960]; Doku, `data/gebiete.json`, Fallback, Welt-Prüfung und Tests nachgezogen. **Nachprüfung (Lead, Pixelprobe):** `stadt.png` x=0 und `westland.png` x=1919: Weg exakt y 880..1039 (160 px), Rand `#bfa77b` bei y 880, Füllung `#e6d5b0` von 890..1030, Wiese ab y 1040 → Kanten deckungsgleich. Zusätzlich linke freie Wache [1315, 430] → [1265, 430] (ragte ~40 px in den Wegrad). Kosmetische Hinweise: Oststraßen-Mittelstreifen nur in der Stadt; Waldsee-Wegbeginn 160 px statt 180 px. |
| 11 | Zurück-Taste → Hof | **erledigt (statisch + GameState-Ebene; nicht auf Gerät)** | `scenes/main/main.gd`: `NOTIFICATION_WM_GO_BACK_REQUEST` (Z. 125–132) → offenes Panel: nichts (Panel schließt selbst), sonst `GameState.gebiet_wechseln("hof")`; `_unhandled_input` (Z. 108–115): `KEY_ESCAPE` (Desktop) gleich und respektiert `_ist_modal_offen()` (Z. 258–269); HUD-Knopf „Zum Hof“ (`hud.gd` Z. 186, 374–376, sichtbar nur `gebiet != "hof"`, Z. 388); `test_zurueck_in_den_hof_aus_allen_gebieten` (22 Prüfungen, alle 7 Nicht-Hof-Gebiete) + `test_navigation_und_sperren_im_code_belegt`. **Nicht ausgeführt:** echte Main-Instanz mit Tastendruck (würde den echten Spielstand laden) und Android-Gerät. |
| 12 | Kollisionen/Sperren an den Speer-Wachen | **erledigt** (ohne Gerät) | Siehe 7: blockierendes Wachen-Sprite auf dem Weg + Tor-Sperre + kurzer Hinweis; kein Avatar, der physisch kollidiert. **Restrisiko:** `GameState.gebiet_wechseln("kolosseum")` und Start `--gebiet=kolosseum` umgehen die Sperre, weil sie nur in der Welt-Szene geprüft wird (kein Softlock). |
| 13 | Test-Suite | **erledigt** | **9 Dateien · 82 Tests · 3314 Prüfungen · 0 Fehler** · `TESTS_OK 82`; Welt **352/0**; Tiere **261/0**; Import/Headless 0 Fehler; Anti-Softlock 14 Tests grün. |
| 14 | Debug-APK | **offen** | Export erneut versucht: Exit 1, keine APK. Debug-Keystore, Java-SDK 17 und Android-SDK (`platform-tools`) fehlen weiterhin; kein Gerät/Emulator. |

### Automatische Läufe (26.12.2026, Runde 3)

| Lauf | Befehl | Ergebnis |
| --- | --- | --- |
| Import | `--headless --path . --import` | Exit 0 · 0 Fehler-/Warnzeilen |
| Start/Parse | `--headless --path . --quit` | Exit 0 · **0** Zeilen mit `SCRIPT ERROR` / `ERROR` / `WARNING` |
| Test-Runner | `--headless --path . --script res://tests/run_tests.gd` | Exit 0 · **9 Dateien · 82 Tests · 3314 Prüfungen · 0 Fehler** · `TESTS_OK 82` |
| Welt/Gebiete (Agent 3) | `--headless --path . --script res://scenes/world/pruefung_platzierung.gd` | Exit 0 · **PRUEFUNG Agent 3: 352 Prüfungen, 0 Fehler** · `PRUEFUNG_PLATZIERUNG_OK 352` |
| Tiere (Agent 4) | `--headless --path . --script res://scripts/animals/pruefung_tiere.gd` | Exit 0 · **PRUEFUNG_TIERE_OK 261 Pruefungen, 0 Fehler** |
| Android-Export | `--headless --path . --export-debug "Android Debug" build/agent6/farming-fighters.apk` | Exit 1 · keine APK · Keystore, Java-SDK, Android-SDK „platform-tools“ fehlen |

Hinweis: Im Runner-Log erscheint `ERROR: Parse JSON failed. Error at line 0: Expected key` – das ist die erwartete
Meldung aus `tests/test_save_manager.gd` (absichtlich kaputte Spielstanddatei), kein Testfehler.

Tests je Datei im Runner (Summe 82):

| Datei | Tests | Inhalt |
| --- | --- | --- |
| `tests/test_fortschritt.gd` | 9 | **neu:** `fortschritt`-Standard, `fortschritt_erfuellt`/`fortschritt_setzen`, Waldsee-Besuch setzt Flag + Signal, Save/Load-Roundtrip, alte Spielstände ohne `fortschritt`/im Waldsee/mit 7 Gebieten (→ `westland`), Rückkehr in den Hof aus allen 7 Gebieten, Code-Belege für Zurück-Taste/Escape/HUD/Wachen-Sperre |
| `tests/test_welt_topologie.gd` | 12 | auf Runde 3 umgestellt: 8 Gebiete + Größen, Kamera-Starts, 16 Ausgänge + Anker, Tor-Sperre `stadt→kolosseum` = `waldsee_besucht` + kurzer Hinweis, Gegenrichtungen/F150/Erreichbarkeit (ohne Sperre kein Kolosseum, Waldsee erreichbar), 23 Gebäude/Deko-Einträge inkl. 4 neuer PNGs, 48 Platzhalter-PNGs, Waldsee ohne Brunnen, Westland, Runde-3-Datentest (18 Prüfungen) |
| `tests/test_wege.gd` | 8 | Gebietszahl auf 8 angepasst (`westland` nach Migration freigeschaltet) |
| `tests/test_game_state.gd` | 9 | unverändert grün |
| `tests/test_save_manager.gd` | 10 | unverändert grün |
| `tests/test_prototyp_start.gd` | 6 | unverändert grün |
| `tests/test_datenlader.gd` | 5 | unverändert grün |
| `tests/test_zeitquelle.gd` | 9 | unverändert grün |
| `data/pruefungen/test_anti_softlock.gd` | 14 | von Agent 5 auf 8 Gebiete, Sperre und neue Deko erweitert |

### Navigation/UX-Gegenprüfung (Ergebnis)

- **Zurück-Taste → Hof:** bestanden auf Code- und GameState-Ebene. Android meldet `NOTIFICATION_WM_GO_BACK_REQUEST`:
  Ist ein Panel offen (`ist_offen()`), macht Main nichts (das Panel schließt sich selbst); sonst wechselt Main vom
  aktuellen Gebiet in den Hof und beendet die App nicht. Desktop-Escape (`_unhandled_input`, `KEY_ESCAPE`) nutzt
  dieselbe Logik und respektiert `_ist_modal_offen()`. Der HUD-Knopf „Zum Hof“ ist in allen 7 Nicht-Hof-Gebieten
  sichtbar und ruft `GameState.gebiet_wechseln("hof")`. Aus allen 7 Gebieten klappt der Wechsel in den Hof (Test).
  Im Hof selbst tut die Zurück-Taste nichts (kein Beenden). **Nicht geprüft:** echte Tastendruck-/Geräteausführung.
- **Kollisionen/Sperren an den Speer-Wachen:** bestanden. Gesperrt: `wachen_gekreuzt.png` steht auf dem Nordweg
  [1435, 430], Tor [1460, 100] ist nicht durchlässig; Tipp auf Wachen oder Tor öffnet den kurzen Dialog „Wachen am
  Nordweg“ mit genau `hinweis_gesperrt` und wechselt das Gebiet nicht. Nach Waldsee-Besuch: gekreuzte Wachen weg,
  zwei `speerwache.png` seitlich [1315, 430]/[1555, 430], Tor führt ins Kolosseum, Südtor dort zurück in die Stadt.
  Ein Spieler-Avatar existiert nicht; „Kollision“ heißt hier blockierendes Sprite + gesperrter Ausgang.
- **HUD/Namen:** „Unbenanntes Land“ in HUD, Main und Tieren; HUD-Wege-Panel weiter nur im Hof.
- **Restrisiken:** Tor-Sperre nur in der Welt-Szene durchgesetzt (siehe Befund 1); `--gebiet=`-Startargumente
  umgehen Sperren (Testhilfe); kein Touch-Gerät.

### Befunde aus der Navigation/UX-Gegenprüfung (nicht von Agent 6 geändert)

1. **klein/mittel – Tor-Sperre nicht zentral:** `GameState.gebiet_wechseln("kolosseum")` prüft nur
   `ist_gebiet_freigeschaltet`; die Sperre `waldsee_besucht` steht in `data/gebiete.json` und wird nur in
   `scenes/world/gebiet_layout.gd` ausgewertet (Z. 658–680 `_ausgang_gesperrt`/`_wachen_bauen`, Z. 1246–1256 `_tor_getippt`). Ein direkter Aufruf
   oder `--gebiet=kolosseum` (Main Z. 72–75) führt ins Kolosseum. Kein Softlock, aber die Sperre ist nicht zentral
   erzwungen. Vorschlag: Sperre in `GameState.gebiet_wechseln` (Schlüssel am Zielgebiet oder Ausgang) prüfen.
2. **Hinweis – Zurück-Taste nur statisch geprüft:** Main wurde nicht instanziiert (lädt den echten Spielstand);
   belegt sind Code, GameState-Wechsel aus allen Gebieten und HUD-Knopf. Kein Gerät/Emulator.
3. **Hinweis – kein Avatar:** Wachen blockieren über Sprite + Tor-Sperre; es gibt keine physische Kollision.
4. **Hinweis – Startargumente:** `--gebiet=<id>` und die Sandbox-Leiste in Main umgehen Tor-Sperren (gewollt für Tests).

### Offene Punkte (Runde 3)

- **Gegenprüfung Welt/Perspektiv-Anchors (Punkt 10):** erledigt – drei Übergänge bestanden, ein Blocker (Westland-Weg außerhalb des PNGs) wurde vom Lead behoben und per Pixelprobe nachgeprüft.
- **Debug-APK:** weiterhin offen – JDK 17, Android-SDK, Debug-Keystore fehlen; kein Android-Gerät/Emulator.
- **Nicht geprüft:** Zurück-Taste auf Gerät, Touch-Scroll in der Stadt auf Gerät, Motorsound anhören, Endgrafiken.
- **Empfehlung:** Tor-Sperre zusätzlich zentral in `GameState.gebiet_wechseln` absichern (Befund 1).

## Runde 2 – Welt-Topologie & PNG-Platzhalter (26.12.2026) – historisch

Grundlage: Auftrag des Nutzers (Harter Stopp für Polygon2D-Grafik; Sprite2D + PNG-Platzhalter; neue Welt mit
Stadt, großem Hof, Kreuzung, Waldlager, Waldlichtung; transparenter Zaun; platzierbare Wege; Ford F150 mit
Motorsound) und `docs/welt_topologie.md`. Dieser Abschnitt ist die **Gegenprüfung Code/Tests** (Agent 6); die
Gegenprüfung Grafik/Welt hat ein separater Prüf-Agent gemacht (Ergebnis unten, Punkt 9 – vom Lead nachgetragen). Alles lief auf
Windows mit Godot 4.8-stable, headless; **kein** Android-Gerät, **kein** Emulator, Bildschirmfotos aus `build/` selbst angesehen.

### Abnahmetabelle Runde 2

| # | Kriterium | Stand | Nachweis / Befund |
| --- | --- | --- | --- |
| 1 | Keine selbst gezeichneten Polygon2D-Grafiken mehr; nur `Sprite2D` + PNG-Platzhalter, 1:1 überschreibbar | **erledigt** | `tests/test_welt_topologie.gd :: test_spielcode_ohne_polygon_rigs_und_hut` (124 Prüfungen): Kern-, Szenen- und Skriptcode (ohne Kommentare, ohne Prüf-/Vorschauskripte) enthält kein `Polygon2D`, `Line2D`, `Skeleton2D`, `Bone2D`, `assets/rigs`, `assets/art/vektor`, `comic_zeichner`; `scenes/**/*.tscn` enthalten keine solchen Knoten; `assets/art` enthält keine `.tscn`/`.gd` mehr. `test_alte_vektor_pipeline_entfernt` (73): `assets/art/vektor`, `assets/art/stiltest`, `assets/rigs` und alte Vektor-Dateien sind gelöscht. Welt-Prüfung prüft zur Laufzeit 0 Polygon-/Line2D-Knoten in allen 7 Gebieten; jedes Gebäude ist `Sprite2D` mit Textur. Manifest `assets/art/PLATZHALTER.md`, 43 PNGs; `test_png_platzhalter_groessen` (26) und `test_gebaeude_grafik_ist_png_mit_passender_groesse` (151) prüfen PNG-Signatur, Existenz und exakte Maße gegen `data/gebaeude.json`. **Einschränkung:** Platzhalter, keine Endgrafiken. |
| 2 | Stil-Referenz `assets/art/referenz_stil.png` nur für Palette, Perspektive, Licht, Proportionen | **erledigt** | Dateien vorhanden und statisch geprüft: `docs/welt_topologie.md` (3/4-Perspektive, Fluchtlinien, Licht oben links, Wegbreiten, Anker), `docs/stil_leitfaden.md`, `assets/art/PLATZHALTER.md`; Referenz-PNG 1392×752 (dasselbe KI-Bild wie `docs/stil_referenz_ki.jpg`, nicht im Spiel verwendet). |
| 3 | Keine Strohhüte / eingebrannte Start-Deko; Tiere ohne Default-Accessoires | **erledigt** | `test_keine_default_accessoires_an_tieren` (6): Katze, Ziege, Ente haben nach `neues_spiel()` + `prototyp_start_anwenden(true)` in allen Slots `""`; `tier.gd` enthält im Code kein `strohhut`, keine Rigs; `test_accessoires_ohne_rig_grafik` (19): kein Accessoire hat Rig-/Vektor-Grafik. Screenshots `build/agent3/hof_final.png`, `build/agent4/zustaende.png` selbst angesehen: Katze, Ziege, Ente als reine Tier-Platzhalter ohne Hut; Zustands-Symbole (Napf, „Zz“, Ball) über den Tieren. |
| 4 | Welt-Topologie & Nahtstellen (alle Gebiete, Übergänge, Anker) | **erledigt** (Daten/Struktur) | `test_gebiete_vollstaendig_und_groessen` (71): 7 Gebiete, Größen = Sollwerte (Hof 3200×2000, Stadt 2560×1440, Kolosseum 1600×1000, Waldsee/Kreuzung/Waldlager 1920×1080, Waldlichtung 1600×1000), Szenen vorhanden, `kamera_start` in der Welt; `test_ausgaenge_und_anker_stimmen_mit_topologie` (167): alle 15 Ausgänge mit Anker, Seite, Art, Label gegen die Doku, Hinweis bei leerem Ziel; `test_verbindungen_beidseitig_und_f150` (45): jede Verbindung hat eine Gegenrichtung, F150 nur Hof↔Stadt, alle Gebiete ab Hof erreichbar; `test_keine_alten_gebiets_ids_in_daten` (68): keine alten IDs, Quellen/Tiere/Arbeitsorte gültig. Welt-Prüfung (250/0): Tore/Dialoge getippt für alle Gebiete (Stadt: Rathaus, Ausrüstungsladen, Eierladen, Nordweg Kolosseum, Westtor-Hinweis, Südweg Waldsee, F150-Rückfahrt; Kolosseum: Arena + 2 Speer-Wachen; Waldsee: Angelplatz; Kreuzung: 4 Ausgänge inkl. Nordpfad-Hinweis; Waldlager: Holzfällerlager, Erzmine, Steinbruch; Waldlichtung: Runstein). |
| 5 | Hof deutlich größer, scroll-/wischbar mit `Camera2D`-Clamping | **erledigt** (ohne Gerät; Touch-Pan nicht separat) | Hof 3200×2000 bei 1280×720 Sicht. `gebiet_layout.gd:652-662`: `Camera2D` mit Limits 0..Weltgröße; `_klemme_kamera` (687) klemmt zusätzlich; Welt-Prüfung: Start (900,1100), Klemmen bei (−5000,−5000) und (99999,99999), Maus-Pan auf freier Fläche (1300,850)→(1360,890) ergibt Kamera (840,1060), großer Zug klemmt, Gebäude-Ziehen schwenkt nicht, Kachel-Ziehen schwenkt nicht. Touch: `_unhandled_input` (1129) verarbeitet `InputEventScreenTouch`/`ScreenDrag` (Index 0) mit 250-ms-Schutz gegen emulierte Maus; Welt-Prüfung testet Touch-Ziehen auf dem Stall. **Nicht ausgeführt:** Touch-Pan auf freier Fläche als eigener Test, echtes Gerät. |
| 6 | Zaun durchsichtig; Tiere laufen frei, brechen nicht aus; Zaun verdeckt nicht | **erledigt** (ohne Gerät) | 38 Zaun-Segmente auf Rechteck 240..2960 / 760..1640 mit Aussparungen an Weststraße, Ostweg, Südweg (Welt-Prüfung); mein `test_zaun_durchsichtig` (5): PNG 192×96, max. Alpha **0,502 ≤ 0,55**, sichtbare und transparente Pixel vorhanden. Screenshot `hof_final.png`: Zaun links sichtbar, Wiese scheint durch. Tiere: Hof-Laufbereich Rect2(300,800,2600,780) innerhalb des Zauns; Tier-Prüfung **232/0** (Bereichsgrenzen in allen 7 Gebieten über viele Schritte). |
| 7 | Wege als verschieb-/platzierbare Deko (Hay-Day-Prinzip); Gebäude-Bewegungslogik erhalten | **erledigt** (ohne Gerät) | HUD-Panel „Wege“ nur im Hof (Gerade/Kurve/Kreuzung/Ende, Drehen, Entfernen, Fertig; Typ-Knopf ≥ 48 px); Raster 26×8 à 96 px, Kachel-Mittelpunkt gespeichert, Rotation 0..3; Anlegen/Verschieben/Entfernen rufen `GameState.weg_*` und `_speichern()` (896-909, 1088-1103) und laden über `EventBus.weg_geaendert` neu (800-830). Welt-Prüfung: Kachel legen, belegte Zelle/unter Gebäude/außerhalb Raster abgelehnt, Kachel ziehen, belegte Zielzelle bleibt, Entfernen-Modus, **Speichern → neues Spiel → Laden → Hof-Szene neu laden** (Position/Rotation 90° wieder da), HUD-Panel. Meine neuen Tests `tests/test_wege.gd` (8 Tests): API für alle 4 Typen, Normalisierung (5→1, −1→3), Verschieben/Drehen, Filter/Entfernen, Werkzeug-Zustand, **Roundtrip über `SaveManager`**, alter Spielstand ohne `wege`, alter Spielstand mit alten Gebieten. Gebäude-Ziehen (Maus + Touch, Klemmen, Speichern) weiter grün in der Welt-Prüfung. |
| 8 | Oranger Ford F150 am Westausgang: Tipp → Fahrt in die Stadt (links, Motorsound), Rückfahrt aus der Stadt nach rechts | **erledigt** (ohne Gerät; Sound nicht angehört) | `gebiet_layout.gd`: Truck-Sprite `assets/art/fahrzeuge/f150.png` (260×120), Hof [150,1200] gespiegelt, Stadt [2330,1260]; `_fahrt_starten` (747): Tween 520 px nach links/rechts (1,8 s, in Prüfungen 0,02 s), Kamera schwenkt mit, `_motor_abspielen` (785) mit `motorsound.gd` (synthetisierter `AudioStreamWAV`, 16 Bit, 22,05 kHz, 56→108 Hz), danach `gebiet_wechseln`; `_ankunft_behandeln` (726): Merker `letzte_ankunft` („stadt_von_hof“/„hof_von_stadt“) wird im Zielgebiet verarbeitet und zurückgesetzt, im Hof automatische Einfahrt von links mit Motorsound. Welt-Prüfung: Fahrt startet per Tipp, Stream/PCM vorhanden, Gebiet wechselt erst nach der Fahrt, Truck links/rechts aus dem Bild, Merker gesetzt/verarbeitet, Einfahrt endet bei (150,1200). **Einschränkung:** Motorsound nur als Stream/PCM geprüft, nicht gehört; Platzhalter-Synthese. |
| 9 | Gegenprüfung Grafik/Welt (keine Polygon-Kunst, 3/4-Perspektive, Zaun, Anker) | **erledigt** | Unabhängiger Prüf-Agent (26.12.2026), Urteil **BESTANDEN, kein Blocker**: eigener Headless-Check 44/44 PNGs mit Sollgröße; `grep` über `scenes scripts core assets data tools`: kein `Polygon2D`/`Line2D`/`Skeleton2D`/`Bone2D`/`_draw()` als Spielgrafik, alte Vektordateien weg, `strohhut` nur als optionaler Accessoire-Name; `data/gebiete.json` ↔ Topologie-Doku (7 Gebiete, Größen, 15 Ausgänge, Anker, `art`, Hinweise) mit 0 Abweichungen; Zaun-PNG max. Alpha **0,502**, 51,3 % voll transparent, Rechteck mit Aussparungen an den drei Ausgängen im Code; eigene Screenshots aller 7 Gebiete + 3 Hof-Kamerapositionen ohne fehlende Texturen, 3/4-Perspektive/Licht passend; Hof 3200×2000, Kamera-Limits, Wege-Werkzeug, F150-Fahrt/Rückfahrt + Motorsound-Synthese im Code belegt; Welt-Prüfung 250/0, Tier-Prüfung 232/0. Kleine Mängel (2 Fallback-Werte in `gebiet_layout.gd`, Tippfehler in der Topologie-Doku, Alpha-Angabe 0,50 statt 0,502 in Manifest/Leitfaden) hat der Lead behoben. |
| 10 | Bestehende Tests, Save/Load der Wege, Touch-Scroll-Limits | **erledigt** (Einschränkungen bei Punkt 5) | Test-Runner: **8 Dateien · 72 Tests · 2896 Prüfungen · 0 Fehler** · `TESTS_OK 72` (Exit 0). Zwei alte Tests auf neue Gebiets-IDs umgestellt (`test_game_state.gd`: `wildpfad`→`waldsee`, `bergwerk`→`sackgasse`; `test_save_manager.gd`: `wildpfad`→`waldsee`); zwei neue Testdateien (Wege, Welt-Topologie/Pipeline). Siehe Läufe unten. |
| 11 | Debug-APK | **offen** | Export erneut versucht: Exit 1, keine APK. Gleiche Ursachen wie in Runde 1: JDK 17, Android-SDK (`platform-tools`), Debug-Keystore fehlen; kein Gerät/Emulator. Schritte unverändert im Abschnitt „Build-Status Android“. |

### Automatische Läufe (26.12.2026, Runde 2)

| Lauf | Befehl | Ergebnis |
| --- | --- | --- |
| Import | `--headless --path . --import` | Exit 0 · 0 Fehler-/Warnzeilen |
| Start/Parse | `--headless --path . --quit` | Exit 0 · **0** Zeilen mit `SCRIPT ERROR` / `ERROR` / `WARNING` |
| Test-Runner | `--headless --path . --script res://tests/run_tests.gd` | Exit 0 · **8 Dateien · 72 Tests · 2896 Prüfungen · 0 Fehler** · `TESTS_OK 72` · 0 `SCRIPT ERROR` |
| Welt/Gebiete (Agent 3) | `--headless --path . --script res://scenes/world/pruefung_platzierung.gd` | Exit 0 · **PRUEFUNG Agent 3: 250 Prüfungen, 0 Fehler** · `PRUEFUNG_PLATZIERUNG_OK 250` |
| Tiere (Agent 4) | `--headless --path . --script res://scripts/animals/pruefung_tiere.gd` | Exit 0 · **PRUEFUNG_TIERE_OK 232 Pruefungen, 0 Fehler** |
| Android-Export | `--headless --path . --export-debug "Android Debug" build/agent6/farming-fighters.apk` | Exit 1 · keine APK · Keystore, Java-SDK, Android-SDK „platform-tools“ fehlen |

Tests je Datei im Runner (Summe 72):

| Datei | Tests | Inhalt |
| --- | --- | --- |
| `tests/test_wege.gd` | 8 | **neu:** Wege-API, Rotation, Verschieben/Entfernen, Werkzeug-Zustand, Save/Load-Roundtrip, alter Spielstand ohne `wege`, alter Spielstand mit alten Gebieten |
| `tests/test_welt_topologie.gd` | 11 | **neu:** Gebiete/Größen/Szenen, Ausgänge + Anker gegen Doku, Gegenrichtungen + F150, alte IDs, Gebäude-PNGs + Maße, Accessoires ohne Rig, Vektor-Bestand entfernt, Spielcode ohne Polygon/Rigs/Hut, PNG-Maße, Zaun-Alpha, keine Default-Accessoires |
| `tests/test_game_state.gd` | 9 | wie Runde 1; Gebiets-IDs aktualisiert |
| `tests/test_save_manager.gd` | 10 | wie Runde 1; Gebiets-ID aktualisiert |
| `tests/test_prototyp_start.gd` | 6 | unverändert grün |
| `tests/test_datenlader.gd` | 5 | unverändert grün |
| `tests/test_zeitquelle.gd` | 9 | unverändert grün |
| `data/pruefungen/test_anti_softlock.gd` | 14 | von Agent 5 auf die neue Topologie erweitert (`test_14_topologie_und_png_platzhalter`) |

### Befunde aus der Code-/Test-Gegenprüfung (nicht von Agent 6 geändert)

> **Vom Lead behoben (26.12.2026):** Befund 1 ist in `core/game_state.gd::_standardwerte_nachtragen` behoben
> (unbekanntes/altes `gebiet` wird auf `"hof"` gesetzt), Befund 2 (Kommentar „bergwerk“ → „sackgasse“) ebenfalls.
> Die Punkte 3–6 bleiben Hinweise.

1. **klein/mittel – alter Spielstand mit altem aktuellem Gebiet wird nicht auf den Hof umgestellt:**
   `core/game_state.gd::_standardwerte_nachtragen` (440-478) migriert `freigeschaltet.gebiete` (alte IDs raus,
   fehlende Basis-Gebiete rein), prüft aber `daten["gebiet"]` nicht. Probe (temporäres Skript, wieder gelöscht):
   Spielstand mit `"gebiet": "wildpfad"` laden → `PROBE laden=true aktuelles_gebiet=wildpfad
   freigeschaltet=["hof","stadt","kolosseum","waldsee","kreuzung","sackgasse","waldlichtung"]`.
   `scenes/main/main.gd:159-166` zeigt dann `_platzhalter_gebiet()` (Zeile 184, „[PLATZHALTER] Gebiet: Wildpfad“).
   Kein Absturz und kein Softlock: Der HUD-Knopf „Zum Hof“ ist außerhalb des Hofs sichtbar (`scenes/ui/hud.gd:387`)
   und führt zurück. Vorschlag: in `_standardwerte_nachtragen` nach dem Gebiets-Block
   `if not GEBIETE_BASIS.has(str(ziel.get("gebiet", ""))): ziel["gebiet"] = "hof"`.
   Hinweis: Der alte Spielstand auf diesem Rechner wurde von Agent 3 bereits entfernt; neue Spielstände sind nicht
   betroffen.
2. **Hinweis – Kommentar nennt noch „bergwerk“:** `core/game_state.gd:162` („z. B. \"bergwerk\"“) ist nur ein
   Kommentar; der Test `test_tier_arbeit_setzen` nutzt jetzt „sackgasse“.
3. **Hinweis – Wegkachel-IDs werden nach dem Entfernen wiederverwendet:** `_naechste_weg_nummer`
   (`core/game_state.gd:485`) zählt nur vorhandene `weg_<typ>_N`. Wird `gerade_1` entfernt und gibt es keine weitere
   `gerade_*`-Kachel, heißt die nächste wieder `gerade_1`. Innerhalb des Spielstands bleibt die ID eindeutig
   (Test prüft genau einmaliges Vorkommen). Kein Fehler, nur zu wissen.
4. **Hinweis – Motorsound nicht angehört:** `scenes/world/motorsound.gd:10` erzeugt den Stream; die Welt-Prüfung prüft
   `AudioStreamWAV` und PCM-Daten. Klang und Lautstärke sind nicht geprüft (kein Hörtest, kein Gerät).
5. **Hinweis – Touch-Pan auf freier Fläche nicht separat ausgeführt:** Maus-Pan und Klemmung sind getestet, Touch-Ziehen
   auf einem Gebäude auch; der Touch-Pan auf leerer Fläche läuft über dieselbe `_bewege`-Kette (`gebiet_layout.gd:1017-1042`,
   Ereignisse 1129-1158), wurde aber nicht als eigener Testfall gefahren. Kein echtes Touch-Gerät, kein Emulator.
6. **Hinweis – Laufzeitfelder außerhalb des Spielstands:** `weg_werkzeug` und `letzte_ankunft` sind Member von
   `GameState` und werden nicht gespeichert (gewollt). `neues_spiel()` setzt `weg_werkzeug` nicht zurück; HUD und Welt
   räumen es bei „Fertig“ bzw. Gebietswechsel auf (Welt-Prüfung: Gebietswechsel beendet den Wege-Modus).

### Offene Punkte (Runde 2)

- **Grafik/Welt-Gegenprüfung:** erledigt (Punkt 9, BESTANDEN, kein Blocker).
- **Debug-APK:** weiterhin offen – JDK 17, Android-SDK, Debug-Keystore fehlen; kein Android-Gerät/Emulator.
- **Platzhalter:** 43 PNGs unter `assets/art/` (Liste `assets/art/PLATZHALTER.md`); der Nutzer überschreibt sie 1:1
  (gleicher Name, gleiche Größe) und lässt danach `--headless --path . --import` laufen.
- **Nicht geprüft:** Touch-Pan auf freier Fläche als eigener Test, echtes Gerät, Motorsound-Anhören, Endgrafik.

## Abnahme-Checkliste (11 Punkte)

| # | Abnahmekriterium | Stand | Nachweis / Befund |
| --- | --- | --- | --- |
| 1 | APK startet im Querformat im Vollbild | **offen** | Projekt und Preset sind richtig gesetzt: `project.godot` (`window/handheld/orientation=0`, 1280×720, `canvas_items`/`expand`), `export_presets.cfg` „Android Debug“ (`screen/immersive_mode=true`, `arm64-v8a`, APK). Der Export scheitert aber an fehlendem JDK 17, Android-SDK und Debug-Keystore (siehe Build-Status). Kein Gerät/Emulator → Start nicht prüfbar. |
| 2 | Hof in 3/4-Perspektive und Stil aus Abschnitt 2 (keine Pixel-Optik) | **erledigt** (Prototyp) | `hof.png` selbst angesehen: Vektor-Comic mit weichen Konturen und warmen Farben, Hintergrund-Szene (`assets/art/hof/hof_hintergrund.tscn`), Farmhaus und Stall mit Dach **und** Front, Deko, drei Tiere, Tore, HUD. Keine Pixel-Optik. Vom Nutzer am 25.12.2026 für den Prototyp freigegeben (Auflage: Grafik strikt austauschbar, Feinschliff später). Grafik wird nur über `grafik` (Gebäude/Deko) und `rig` (Tiere) bzw. die dokumentierten Szenen-Schnittstellen geladen; interne Art-Knoten werden nicht angesprochen. Einschränkung: Deko-Pfade stehen im Code-Fallback, nicht in den Daten (Befund 5). |
| 3 | Wechsel zu Wildpfad, Lichtung und Stadt und zurück | **erledigt** (ohne Gerät) | Tore werden aus `data/gebiete.json` gebaut (Hof: links → Wildpfad, rechts → Stadt, unten → Lichtung; Wildpfad: rechts → Hof, unten → Bergwerk; Lichtung/Bergwerk/Stadt mit Rückweg). `scenes/world/pruefung_platzierung.gd`: **35 Prüfungen, 0 Fehler** (u. a. Tor Hof→Wildpfad, Wildpfad→Hof, Stadt mit 4 Diensten und Rückweg, alle 5 Szenen vorhanden). Screenshots `stadt.png`, `wildpfad.png`, `lichtung.png`, `bergwerk.png` selbst angesehen. Zurück-Taste → Hof: `scenes/main/main.gd:108-115` (Code gelesen, nicht am Gerät geprüft). |
| 4 | Mindestens Katze, Ziege und Ente mit Laufen, Fressen, Schlafen, Spielen | **teilweise** | Nach Agent-6-Befund 1–3 von Agent 1 behoben: Tiere starten verteilt (`START_POSITIONEN` in `core/game_state.gd`), Laufweite ±150 px bei 72 px/s, Zustandsdauern 1,2–6,5 s (`scripts/animals/tier.gd`). In neuen Screenshots von Agent 1 (`docs/vorschau/01_hof.png`, `08_hof_spielen.png`): drei Tiere frei verteilt sichtbar, bei der Katze der hüpfende Ball (Spielen). Futterschale (`_fressen_zeichnen`) und „Z“ (`_schlafen_zeichnen`) sind im Code und in der Zustandsmaschine, wurden aber in keinem Screenshot erwischt. Rigs mit `stehen`/`laufen` und Socket-Bones. Nicht auf Gerät geprüft. |
| 5 | Tier antippen, Infos sehen, interagieren | **erledigt** (ohne Gerät) | `panel.png` selbst angesehen: Info-Panel mit Name, Level, Rolle, Zuneigung + Balken, Beschäftigung, Beschreibung, Arbeit, Passiven, Arbeitsort-Auswahl, „Zur Arbeit schicken“, „Streicheln“, „Füttern (1 Futter)“, Accessoire-Auswahl je Slot. `scripts/animals/pruefung_tiere.gd`: **50 Prüfungen, 0 Fehler** (Trefferfläche findet die Katze, leere Stelle trifft nicht, Panel öffnet, Streicheln erhöht Zuneigung und zeigt Reaktion, Füttern ohne Futter ändert nichts / mit Futter wird 1 Futter verbraucht). Längere Texte sind nur per Scrollen sichtbar (Scrollbalken vorhanden) – kein Fehler. |
| 6 | Ein Tier zur Arbeit schicken und dort mit Animation sehen | **erledigt** (Logik/Prüfung; Optik im Screenshot schwach) | `pruefung_tiere.gd`: Katze im Hof als arbeitend markiert (`arbeit_aktiv`, Zustand `ARBEITEN`, Position am Arbeitsplatz), im Bergwerk bei der Arbeit sichtbar, „Zurück holen“ beendet den Zustand, Arbeitszustand bleibt nach Speichern/Laden erhalten. Code: `tier.gd` (`setze_aufstellung`, `arbeiten`-Zeichnung mit Spitzhacke und Staub), `tier_verwaltung.gd` (`_standort`). In `arbeit.png` ist das Werkzeug nur schwach zu erkennen (Befund 3). |
| 7 | Ein Accessoire über Socket auf einem Tier platzieren, es bewegt sich mit | **erledigt** (Prototyp, ohne Gerät) | `accessoires.png`: Katze mit Strohhut (`socket_kopf`), Ziege mit markiertem Platzhalter-Rucksack. `pruefung_tiere.gd:216-251`: Accessoire hängt als Kind des Bone `socket_kopf`, Abnehmen entfernt es, Ausweich-Slot wird genutzt, unbekannter Slot wird abgelehnt, bleibt nach Speichern/Laden erhalten. Rigs Katze/Ziege/Ente bieten dieselbe Schnittstelle (`zustand_setzen`, `socket`, `accessoire_anlegen`, `socket_namen`). Hut wandert im Stiltest mit der Animation mit (Agent-2-Nachweis). Pfote-Platzhalter an der Ente im Screenshot kaum zu sehen (Befund 7); alle Teile außer dem Strohhut sind markierte Platzhalter. |
| 8 | Ein Gebäude verschieben, die Position bleibt gespeichert | **erledigt** (ohne echte Maus im Fenster) | `scenes/world/pruefung_platzierung.gd`: Maus- und Touch-Ziehen verschieben Farmhaus/Stall, Tippen verschiebt nichts, Ziehen über den Rand wird begrenzt, Position ist nach Speichern → neues Spiel → Laden auf 0,01 px erhalten; Tippen auf das Rathaus öffnet den Dialog und verschiebt es nicht. `gebiet_layout.gd:629-656`: nach dem Verschieben wird sofort `SaveManager.speichern()` aufgerufen (Hinweis „Verschoben – Position gespeichert.“), zusätzlich Autosave alle 30 s, bei Pause und beim Schließen (`main.gd`). |
| 9 | Design-Dokumente: Tierliste, Progression, Roadmap | **erledigt** | `docs/design/tierliste.md` (16 Arten mit Rolle, Gebiet, Quelle inkl. N/Zeit, Arbeit, Produkt, Kampfstil, Seltenheit; Passiven 3/6/10; Kampfwerte; Freischaltreihenfolge), `docs/design/progression.md` (Meilensteine Tag 1, Woche 1, Monat 1, Monat 3; Wirtschaft; Runs/Dungeons/Kolosseum; Ausbau ohne Bauzeiten; Edelsteine nur für Skins/Designs/Deko; Anti-Softlock-Regeln), `docs/design/roadmap.md` (Prototyp echt/Platzhalter, Danach, offene Punkte). Stichproben gegen die Daten stimmen: Katze 0,8 Holz/min im Hof, Ziege 2,5 Holz/min + Milch 1,2/h + `ei_ziege` (Wildpfad, N=8, 300 s), Ente 1,2 Stein/min + Daunenfeder 1,0/h + `fund_ente` (Wildpfad, N=6), Kuh Butter 0,8/h ab Zuneigung 30 + `ei_kuh` (Stadt, N=12, 420 s); Runs 180 s / erweiterbar 60 s / Miniboss alle 5 / Boss alle 10. |
| 10 | Datendateien + automatischer Anti-Softlock-Test bestanden | **erledigt** | Alle 8 JSON-Dateien gültig und geladen: 16 Tierarten, 30 Items, 16 Accessoires (alle Slots, je Vorteil + Nachteil, positiver und negativer Wert), 5 Gebiete, 13 Gebäude, 10 Rezepte, 16 Quellen (genau eine Pflichtquelle je Tierart, `garantie_n >= 1` bei allen Ei-/Fundquellen, 9 Ei-Items mit je genau einem Quellen-Eintrag). Anti-Softlock-Test inhaltlich gelesen (`data/pruefungen/test_anti_softlock.gd`, 13 Tests): Fixpunkt-Erreichbarkeit ab Startkatze über Ausgänge, Quellen, Arbeit/Produkte, Gold (Stadt + Lichtung) und Rezepte; genau eine Pflichtquelle je Tier; Passive 3/6/10; Accessoire-Regeln; Gegenproben mit absichtlich kaputten Daten (Ente ohne Quelle → unerreichbar; unerreichbare Zutat → Rezept nicht herstellbar; Hof ohne Ausgang zur Stadt → Stadt und Kuh unerreichbar). Hinweis: Der Fixpunkt behandelt Quests als erreichbar, sobald `quests` definiert sind; die aktuellen Daten sperren kein Gebiet per Quest (Befund 9). |
| 11 | Liste: Was ist echt, was ist Platzhalter, was kommt als Nächstes | **erledigt** | `docs/abschluss.md` (Agent 1) mit echt / Platzhalter / nächste Schritte / offenen APK-Schritten; `docs/plan.md` Abschnitt 9 und `README.md` auf den Endstand gebracht; Vorschaubilder in `docs/vorschau/`. |

## Automatische Prüfläufe (26.12.2026)

Godot: `C:/Users/peter/godot-tools/editor/Godot_v4.8-stable_win64_console.exe` (4.8.stable).

| Lauf | Befehl | Ergebnis |
| --- | --- | --- |
| Start/Parse | `--headless --path . --quit` | Exit 0, **0** Zeilen mit `SCRIPT ERROR` / `ERROR` / `WARNING` |
| Test-Runner | `--headless --path . --script res://tests/run_tests.gd` | Exit 0 · **6 Dateien · 52 Tests · 1797 Prüfungen · 0 Fehler** · `TESTS_OK 52` · 0 `SCRIPT ERROR` |
| Welt/Gebäude (Agent 3) | `--headless --path . --script res://scenes/world/pruefung_platzierung.gd` | Exit 0 · **35 Prüfungen, 0 Fehler** |
| Tiere/Accessoires (Agent 4) | `--headless --path . --script res://scripts/animals/pruefung_tiere.gd` | Exit 0 · **PRUEFUNG_OK 50 Prüfungen** |

Tests je Datei im Runner:

| Datei | Tests | Inhalt |
| --- | --- | --- |
| `tests/test_zeitquelle.gd` | 9 | Offline-Zeit: 0, normal, Cap, Uhr zurück, Toleranz, Marke nie gesenkt |
| `tests/test_save_manager.gd` | 10 | Roundtrip, Überschreiben, kein `.tmp`-Rest, kaputte/fehlende Datei, Offline-Zeit beim Laden inkl. Cap, Uhr zurück, neuer Spielstand |
| `tests/test_game_state.gd` | 9 | Startkatze, jede Art nur einmal, Ressourcen nie negativ, Gebäude verschieben + speichern + laden, Accessoire-Slots, Gebietswechsel, `aus_dict`-Defaults |
| `tests/test_datenlader.gd` | 5 | Fehlende Datei = {}, fehlende Datendateien stürzen nicht ab, Standard-Cap |
| `tests/test_prototyp_start.gd` | 6 | **neu (Agent 6):** `prototyp_start_anwenden` – `neues_spiel()` bleibt bei Startkatze und 0 Ressourcen; Starttrio kommt mit `quelle = "prototyp"`, Katze bleibt `"start"`; Folgeaufruf (`false`) ändert nichts und füllt nichts auf; `frisches_spiel = true` schreibt `start_ressourcen` einmal gut; bestehende Tiere/Werte bleiben; jede Art nur einmal |
| `data/pruefungen/test_anti_softlock.gd` | 13 | Anti-Softlock (Agent 5), siehe Punkt 10 |

Grenzen der Tests: GDScript hat kein `try/catch`; ein Laufzeitfehler nach der ersten Prüfung einer Testmethode
würde nur durch fehlende Test-/Prüfungszahlen oder `SCRIPT ERROR` auffallen (Ausgabe darauf geprüft, 0 Treffer).
Der Fall „`data/kurven.json` fehlt“ konnte nicht ausgeführt werden, weil die Datendateien nicht verändert werden
dürfen; laut Code (`Datenlader.laden` liefert `{}`, Standardwerte `[]` und `{}`) ist `prototyp_start_anwenden`
dann wirkungslos.

Screenshots (in `build/pruefung/`, nach der Prüfung gelöscht; Spielfenster kurz geöffnet, nichts am System geändert):
`hof.png` (70 Bilder), `hof_spaet.png` (1000 Bilder), `stadt.png`, `wildpfad.png`, `lichtung.png`, `bergwerk.png`,
`panel.png`, `arbeit.png`, `accessoires.png` (+ Ausschnitt `duck_crop.png`), `dienst.png`. Alle selbst angesehen.

## Build-Status Android (Debug-APK)

**Kurz:** JDK 17, Android-SDK und Debug-Keystore fehlen weiterhin. Ein echter APK-Bau ist hier nicht möglich;
zusätzlich gibt es kein Android-Gerät und keinen Emulator zum Testen.

| Prüfpunkt | Ergebnis |
| --- | --- |
| Godot 4.8 Editor | vorhanden: `C:/Users/peter/godot-tools/editor/Godot_v4.8-stable_win64_console.exe` (4.8.stable) |
| Export-Templates 4.8 | vorhanden in `C:/Users/peter/AppData/Roaming/Godot/export_templates/4.8.stable/`: `android_debug.apk`, `android_release.apk`, `web_nothreads_debug.zip`, `web_nothreads_release.zip`. **Keine** Windows-/Linux-Templates. |
| Java-SDK 17 | **fehlt**: `C:/Users/peter/AppData/Roaming/Godot/java-sdk-17` existiert nicht. Auf dem Rechner gibt es nur JRE 8 (`C:/Program Files/Java/jre1.8.0_431`, kein `javac`/`keytool`). |
| Android-SDK | **fehlt**: `C:/Users/peter/AppData/Roaming/Godot/android-sdk` existiert nicht. |
| Debug-Keystore | **fehlt**: `C:/Users/peter/AppData/Roaming/Godot/keystores/debug.keystore` existiert nicht (in den Editor-Settings eingetragen, Passwort `android`). |
| Export-Preset | `export_presets.cfg` (unverändert): „Android Debug“ (Package `de.farmingfighters.prototype`, Landscape über Projekt, `arm64-v8a`, APK = `gradle_build/export_format=0`, kein Gradle-Build, Immersive Mode an, keine Berechtigungen) und „Desktop-Test“ (Windows, runnable=false). `exclude_filter="tests/*"`. |

Export-Versuch (26.12.2026):

```
"$HOME/godot-tools/editor/Godot_v4.8-stable_win64_console.exe" --headless --path . --export-debug "Android Debug" build/farmingfighters-debug.apk
```

Exit-Code: **1** · keine APK in `build/`. Kernmeldung:

```
ERROR: Cannot export project with preset "Android Debug" due to configuration errors:
Debug-Keystore wurde weder in den Editoreinstellungen noch im Profil konfiguriert.
Fehlerhafte Java-SDK-Einrichtung.
Das Android-SDK-Paket ‚platform-tools‘ konnte nicht gefunden werden.
ERROR: Project export for preset "Android Debug" failed.
```

Desktop-Versuch (frühere Runde): Exit-Code 1, weil die Windows-Templates fehlen (nicht installiert).

### Offene Schritte für die Debug-APK

1. **JDK 17** (z. B. Eclipse Temurin 17, ZIP) nach `C:/Users/peter/AppData/Roaming/Godot/java-sdk-17` entpacken.
   Danach muss es `.../java-sdk-17/bin/java.exe` und `.../bin/keytool.exe` geben (diese Pfade stehen bereits in den
   Editor-Settings).
2. **Android-SDK** nach `C:/Users/peter/AppData/Roaming/Godot/android-sdk` installieren (Commandline-Tools von
   Google, dann per `sdkmanager`): `platform-tools`, `platforms;android-36`, `build-tools;36.1.0`,
   `cmdline-tools;latest`. (Godot 4.8 nutzt laut `config.gradle` compileSdk/targetSdk 36, minSdk 24, buildTools 36.1.0.
   NDK 29.0.14206865 nur für Gradle-Builds nötig, nicht für die einfache APK.)
3. **Debug-Keystore** anlegen (Pfad wie in den Editor-Settings), sobald `keytool` da ist:
   `keytool -keyalg RSA -genkeypair -alias androiddebugkey -keypass android -keystore "C:/Users/peter/AppData/Roaming/Godot/keystores/debug.keystore" -storepass android -dname "CN=Android Debug,O=Android,C=US" -validity 9999 -deststoretype pkcs12`
   (Ordner `keystores` vorher anlegen.)
4. Danach erneut exportieren:
   `"$HOME/godot-tools/editor/Godot_v4.8-stable_win64_console.exe" --headless --path . --export-debug "Android Debug" build/farmingfighters-debug.apk`
5. APK prüfen (Paketname, Querformat, Signatur) und auf einem Android-Gerät installieren/testen. Beides ist in
   dieser Umgebung nicht möglich (kein `adb`, kein Gerät/Emulator).

## Befunde für Agent 1 (priorisiert, nicht von Agent 6 geändert)

**Nachtrag Agent 1 (26.12.2026):** Befund 1 (Startpositionen), 2 (`prototyp_start_vergeben` als Merker, Aufruf
idempotent) und 3 (Laufweite 150 px, Tempo 72 px/s, längere Zustandsdauern) sind behoben; Befund 8 (Doku) ist mit
`docs/abschluss.md` und dem aktualisierten `docs/plan.md` erledigt. Nach den Korrekturen liefen: Test-Runner
**52 Tests / 1797 Prüfungen / 0 Fehler**, Welt-Prüfung **35/0**, Tier-Prüfung **50/0**, headless **0 Fehler**.
Die Punkte 4–7 und 9–10 bleiben als Hinweise für den Qualitäts-Pass offen.

1. **mittel – Starttiere überlappen dauerhaft (behoben):** Alle Tiere starten auf derselben Position `[640, 420]`
   (`core/game_state.gd`, Default in `tier_hinzufuegen`), und `scripts/animals/tier.gd:41-42` begrenzt freie
   Bewegung auf ±46 px um den Heimatpunkt (`LAUF_WEITE`). Dadurch stehen Katze, Ziege und Ente aufeinander
   (`hof.png`, `hof_spaet.png` nach 1000 Bildern) und verdecken sich gegenseitig – auch die Zustands-Hinweise
   (Futterschale, „Z“, Ball). Vorschlag: unterschiedliche Startpositionen je Tier (z. B. in
   `prototyp_start_anwenden` oder `tier_verwaltung.gd` für Tiere ohne gespeicherte Position).
2. **klein – `prototyp_start_anwenden(true)` ist nicht idempotent:** `core/game_state.gd:51-67` schreibt
   `start_ressourcen` bei jedem Aufruf mit `true` erneut gut (im Test: 12 statt 6 Holz). `scenes/main/main.gd:67`
   ruft die Funktion nur einmal je neuem Spiel auf → im normalen Ablauf kein Fehler. Vorschlag: Merker im Spielstand
   (z. B. `prototyp_start_vergeben`) oder Aufruf absichern.
3. **klein – Hof wirkt wenig lebendig:** Laufweite ±46 px bei 44 px/s sieht eher wie Stehen mit leichtem Wackeln
   aus; Fressen/Schlafen/Spielen waren in meinen zwei Screenshots nicht zu sehen. Vorschlag: Laufweite auf
   ±90–140 px erhöhen, Zustandsdauern etwas länger, Hinweise größer (für den Prototyp-Eindruck „die Tiere leben“).
4. **klein – Kopplung an `assets/art/` im Fallback:** `scripts/animals/tier.gd:14` und
   `scripts/animals/platzhalter_accessoire.gd:8` preloaden `res://assets/art/vektor/comic_zeichner.gd` für Schatten,
   Platzhalter und Zustands-Hinweise. Grafik-Szenen werden nur über Daten/Schnittstellen genutzt; die Auflage
   „Grafik strikt austauschbar“ ist nicht verletzt, aber ein Zeichenhelfer in `assets/art/` bleibt eine Kopplung.
   Vorschlag: Helfer nach `scripts/` verschieben.
5. **klein – Deko-Grafikpfade nur im Code-Fallback:** `data/gebaeude.json` hat für Deko `grafik: ""`;
   die Pfade stehen in `scenes/world/gebiet_layout.gd:72-79`. Austausch klappt über diese eine Stelle, ein reiner
   Datenaustausch braucht zuerst `grafik`-Einträge. Beim Qualitäts-Pass Daten füllen und Fallback bereinigen.
6. **klein – Stadt-Platzhalter überlappen leicht:** `stadt.png` zeigt Rathaus/Eierladen und Ausstatter/Kolosseum
   dicht an dicht (`GEBAEUDE_FALLBACK`-Größen in `gebiet_layout.gd:80-83`, Positionen `:111-114`). Nur Platzhalter,
   Stadt-Details sind laut Scope zuletzt.
7. **klein – Pfote-Platzhalter an der Ente schwer erkennbar:** in `accessoires.png` (Ausschnitt geprüft) ist der
   Platzhalter-Ring am Fuß kaum zu sehen. Funktion ist geprüft; reine Optik des Platzhalters.
8. **Doku – Endstand fehlt:** `docs/abschluss.md` (Abnahmepunkt 11) fehlt; `docs/plan.md` Abschnitt 9 sagt noch
   „Jetzt laufen AP2/AP3/AP4“, Abschnitt 2/7 beschreiben die frühere VM-Umgebung. `project.godot` hat
   `config/icon` noch nicht gesetzt.
9. **Hinweis – Quests im Anti-Softlock-Test:** Der Fixpunkt behandelt Quests als erreichbar, sobald sie in
   `kurven.quests` stehen (`test_anti_softlock.gd:102-112`). Aktuelle Daten sperren kein Gebiet per Quest → kein
   Softlock-Risiko. Vor echten Quest-Sperren muss der Test Quest-Voraussetzungen mitprüfen.
10. **Hinweis – kein Audio:** Es gibt keine Musik/Sounds. Nicht Teil der Abnahme-Checkliste, aber in der Roadmap
    als offen führen.

## Frühere Befunde (erledigt)

- `core/save_manager.gd::laden()` schrieb die neue Uhr-Marke nicht zurück → von Agent 1 behoben (`_datei_schreiben`),
  Test `test_offline_zeit_beim_laden` grün.
- `scenes/world/gebiet_layout.gd:303`: `zusammen[schluessel] == ""` mit booleschem Wert (`platzierbar`) löste
  `SCRIPT ERROR: Invalid operands 'bool' and 'String'` aus → von Agent 1 behoben (Typ-Prüfung), headless 0 Fehler.
- Zurück-Taste wechselte das Gebiet trotz offenem Panel → `main.gd:241-251` (`_ist_modal_offen()`) prüft Panels mit
  `ist_offen()`; im Code gelesen, nicht auf Gerät geprüft.

## Offene Punkte / Wünsche

- `project.godot`: keine Änderung nötig; `config/icon` setzen, sobald es ein Icon gibt.
- `data/`: keine Schema-Änderung nötig; optional `grafik` für Deko/Gebäude füllen (Befund 5).
- `tests/`: `build/pruefung/` wurde aufgeräumt; `build/vorschau/` gehört Agent 1.
