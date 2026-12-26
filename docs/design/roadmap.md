# Roadmap – Prototyp und danach

Stand: 26.12.2026 · Agent 5 · Grundlage: Auftrag `PROMPT_REBUFF_FARM.md`, `docs/plan.md`, `tests/REVIEW.md`.

## 1. Prototyp – was echt ist

- **Kernlogik (Agent 1):** Godot 4.8, Projektdatei, `GameState`, `SaveManager` (versioniert, atomar, Uhr-Marke wird
  beim Laden zurückgeschrieben), `Zeitquelle` (UTC, Cap 12 h, High-Water-Mark, Toleranz 120 s), `Datenlader`,
  Gebiets-Router, Autosave, Speichern bei Pause/Beenden, Zurück-Taste → Hof.
- **Grafik-Pipeline (Agent 2):** Alle Grafiken sind `Sprite2D` mit PNG-Platzhaltern unter `assets/art/`, die der
  Nutzer 1:1 überschreiben kann (`docs/welt_topologie.md` Abschnitt 4, `assets/art/PLATZHALTER.md`).
  Stil-Referenz `assets/art/referenz_stil.png` (KI) nur für Palette, Perspektive, Licht und Proportionen.
  Keine selbst gezeichneten `Polygon2D`-Grafiken, keine Vektor-Rigs, keine Standard-Accessoires (kein Strohhut
  auf Tieren). Welt-Topologie mit 9 Gebieten in `docs/welt_topologie.md` (Runde 3: Stadt 3200×1800 scrollbar mit
  Rathaus mittig, Ausrüstungsladen und Eierladen in Eiform; gewundener Nordweg zum Kolosseum mit fernem Kolosseum
  am Horizont, anfangs von Wachen mit gekreuzten Speeren gesperrt bis zum Waldsee-Besuch; offener Westweg ins
  Unbenannte Land; Waldsee als Waldgebiet mit großem See, Teich und Fluss nach Südwesten, ohne Brunnen); Hof groß
  und scrollbar (Kamera-Clamping), durchsichtiger Zaun, platzierbare Deko-Wege (Hay-Day-Prinzip), oranger Ford F150
  mit synthetischem Motorensound als Platzhalter für die Fahrt Hof ↔ Stadt (Rückfahrt nach rechts). Runde 4:
  Wald-Kreuzung mit kleinem Fluss und begehbarer Brücke (Wege nach Norden, Süden, Osten, Westen), neuer Nordpfad
  (Platzhalter), Waldlichtung in permanenter Dämmerung (Sonne tief am Horizont, Mond dominant, Sterne; Lagerfeuer,
  Schilder Guide und Run), Ressourcenlager als Endgebiet mit Wegführung Nordost→Südwest (Holzfällerlager, Erzmine,
  Steinbruch).
- **Design und Daten (Agent 5):** 16 Tierarten, 30 Items, **19 Accessoires** (Runde 5: Hals-Slot mit Halstuch,
  Glockenhalsband, Kräuterbeutel), 9 Gebiete, 27 Gebäude/Deko-Einträge, 16 Quellen, 10 Rezepte, Kurven,
  `data/runs.json` (Run-Dauer 4 Minuten, Gebietsfaktoren, Sammel-Raten), **`data/tutorials.json`** (15 Tutorials:
  9 Gebiete, 6 Mechaniken inkl. gebündelter Sammel-Übersicht); drei Design-Dokumente; automatischer
  Anti-Softlock-Test (16 Tests im Runner).
- **Spielbare Grundfunktionen (Agent 3 und 4):** Gebiete wechseln, Hof per Touch/Maus scrollen, Gebäude und
  Wege platzieren und verschieben mit Speichern, HUD, Tiere antippen und informieren, füttern/streicheln, zur Arbeit
  schicken, Accessoire anlegen (nur auf Wunsch, kein Standard-Accessoire). Runde 4: Auto-Battler-Test-Run (4 Minuten,
  bis zu 5 Tiere, Gebietswahl), Guide-/Fortschritts-Schild, Run-Setup an der Waldlichtung, Sammel-Panels im
  Ressourcenlager (max. 2 Tiere je Spot) mit Idle-Erträgen, `GameState` mit `runs`, `sammelplaetze`, `gebiete_besucht`.
  Runde 5: Einstellungen-Panel mit Bereich „Tutorials“ (Reiter Gebiete/Mechaniken, je ein Slot pro Gebiet/Mechanik),
  vier Accessoire-Slots (Kopf, Hals, Rücken, Pfote) inklusive Save-Migration alter Drei-Slot-Stände, minimaler Text
  in der Spielwelt (Dialoge ein kurzer Satz, Erklärungen in den Tutorials).

## 2. Prototyp – was Platzhalter ist

| Bereich | Platzhalter | Wird ersetzt durch |
| --- | --- | --- |
| Tier-Grafiken | Nur Katze, Ziege und Ente haben eigene PNG-Silhouetten; 13 Arten nutzen `tier_platzhalter.png` | PNG-Dateien unter `res://assets/art/tiere/<tier_id>.png` 1:1 überschreiben (gleiche Größe laut Topologie) |
| Gebäude- und Deko-Grafiken | Alle Gebäude/Deko sind einfache PNG-Platzhalter (Silhouetten/Boxen) | PNG-Dateien unter `res://assets/art/gebaeude/` bzw. `assets/art/deko/` 1:1 überschreiben |
| Accessoire-Grafiken | Alle 19 Accessoires nutzen `assets/art/accessoires/platzhalter.png` | eigene PNG-Platzhalter unter `assets/art/accessoires/` |
| Gebiets-Hintergründe | 9 einfache PNG-Hintergründe unter `assets/art/hintergrund/<gebiet>.png` (Wiese, Wege, Fluss, Brücke, Zaunlinie, Stadtpflaster, Nordweg-S-Kurve, See/Teich/Fluss, Dämmerungshimmel, Nordpfad) | PNGs je Gebiet 1:1 überschreiben (Größe = `groesse_px`) |
| Kämpfe / Runs / Dungeons / Kolosseum | Runs: Auto-Battler-Test-Run (4 Minuten, max. 5 Tiere, Gebietswahl) läuft echt; Brücke, Lagerfeuer und Schilder sind PNG-Platzhalter. Kolosseum (Arena), Waldsee (Angelplatz) und Ressourcenlager (Holzfällerlager, Erzmine, Steinbruch als Sammel-Spots mit Idle-Ertrag) bleiben Platzhalter-Orte | endgültige Grafiken, manueller Run-Modus, Automatik, Dungeons, Kolosseum-Kampfbetrieb |
| Brutkasten, Eier-Brut, Crafting, Quests, Eierladen, Ausstatter | Daten vorhanden (`quellen.json`, `rezepte.json`, `accessoires.json`), aber nur Platzhalter-Screens | Shop-/Crafting-/Brut-Logik auf den vorhandenen Daten |
| Markt, Edelsteine, Skins, Deko-Shop | offen | siehe unten |
| Audio | keine Musik/SFX; nur synthetischer Motorensound des Ford F150 (Platzhalter) | ruhige Schleifen, kurze SFX, Busse Musik/SFX/UI |

## 3. Danach – geplante Reihenfolge

1. **Qualitäts-Pass Grafik (vom Nutzer):** Der Nutzer ersetzt die PNG-Platzhalter unter `assets/art/` 1:1
   (gleicher Name, gleiche Größe, gleicher Fußpunkt-Anker laut `docs/welt_topologie.md` und `assets/art/PLATZHALTER.md`).
   Die Pipeline bleibt austauschbar: `Sprite2D` mit PNG, Datenpfade in `tiere.json`/`gebaeude.json`/`accessoires.json`.
   Kein Code in `scenes/` oder `core/` muss dafür angefasst werden. Dazu Sprite-Zustandsanimationen:
   `fressen`, `schlafen`, `spielen`, `arbeiten`.
2. **Kampf und Spielmodi:** Run-Logik in `scripts/runs/run_autobattler.gd` (feste Ticks, Seed, Auto-Battler),
   Run mit **4 Minuten (240 s; Runde 4, früher 3 Minuten – nie länger)**, Miniboss alle 5, Boss alle 10, endlos
   skalierend; manueller Run-Modus und Automatik später (schlechter als manuell), 3×-Tempo im Spiel freischaltbar;
   Dungeons (nur manuell, seltene Accessoires); Kolosseum (1-gegen-mehrere, 9 Ränge à 3 Siege, nur manuell, Gold).
3. **Farm-Tiefe:** Brutkasten (Ei → Brutzeit → Tier, nie ein bereits besessenes Tier, erschöpfte Quellen),
   Angelplatz am Waldsee mit garantierten Zufallsfunden (`garantie_n`), Ausstatter- und Eierladen-Rezepte, Futter und
   Zuneigung, Lagerkapazität und Ausbau (Farmhaus, Basis, Lager, Stall; keine Bauzeiten), Offline-Ertrag aus
   `offline_cap_stunden` und Tierraten.
4. **Quests und Freischaltungen:** `q_kolosseum`, `q_bergwerk`, `q_eierladen`, `q_lichtung` als echte Aufgaben
   (Ziel, Belohnung, Anzeige). Erst dann können einzelne Aktivitäten auch per Quest gesperrt werden; Pflichtinhalte
   bleiben questfrei, damit der Anti-Softlock-Test weiter gilt.
5. **Online, Gilden, Tausch:** Zeitquelle ist bereits austauschbar (`core/zeitquelle.gd`), damit Server-Validierung
   von Offline-Zeit und Claims möglich bleibt. Online-Modus mit optionaler Konto-Anbindung, Gilden, Tausch von
   Figuren und Items – **niemals Tausch von Tieren** (jede Art bleibt genau einmal im Besitz).
6. **Monetarisierung:** Entscheidung offen (der Nutzer legt sie fest). Leitplanken: Edelsteine nur für Skins,
   Designs, Deko; kein Pay-to-Win; keine Energie; keine harten Zeitlimits.
7. **Release:** Android-Export (Debug-APK zuerst), dann AAB für Google Play (targetSdk 36), Release-Key außerhalb
   des Repos, Datenschutz und Credits (`assets/CREDITS.md`, Godot-MIT-Hinweis).

## 4. Offene Punkte und Abhängigkeiten

- **Build-Werkzeuge fehlen (Stand 25.12.2026):** JDK 17, Android-SDK (`platform-tools`, `platforms;android-36`,
  `build-tools;36.1.0`, `cmdline-tools`) und Debug-Keystore fehlen; die Export-Templates 4.8 sind vorhanden.
  Ohne diese Werkzeuge ist keine Debug-APK baubar. Details und Befehle: `tests/REVIEW.md`.
- **Kein Android-Gerät/Emulator:** Laufzeit im Querformat/Vollbild kann nur auf einem echten Gerät geprüft werden.
- **Schema-Wünsche an Agent 1 (optional):** Quest-Felder für Voraussetzungen (`voraussetzung_tier`,
  `voraussetzung_quest`), wenn das Questsystem kommt; aktuell bewusst weggelassen, weil es noch keine Quest-Logik gibt.
- **Prototyp-Entscheidung Quests und Sperren:** `GameState` startet mit allen neun Gebieten als freigeschaltet;
  Quests sperren keine Gebiete, sondern schalten Aktivitäten frei. Einzige Tor-Sperre (Runde 3) ist der Nordweg
  der Stadt zum Kolosseum: Wachen mit gekreuzten Speeren blockieren ihn, bis der Waldsee im Süden besucht wurde
  (`fortschritt.waldsee_besucht`, `sperre: "waldsee_besucht"` in `data/gebiete.json`). Der Waldsee ist offen
  erreichbar, also ist die Sperre aufhebbar (Anti-Softlock-Test prüft das).
