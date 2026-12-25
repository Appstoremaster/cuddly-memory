# Aufgabenblatt Agent 5 (Game Design, Daten, Anti-Softlock-Test)

**Eigentum:** `data/` (ohne `data/schema/`), `docs/design/`.
**Nicht anfassen:** `project.godot`, `data/schema/`, `core/`, `scenes/`, `assets/`, `tests/`.

**Start:** erst nach Freigabe des Stiltests (Gate).

## Schema
Verbindlich: `data/schema/schema.md` (nur Agent 1 ändert es). Änderungswünsche an Agent 1 melden.

## Aufgaben
1. `docs/design/tierliste.md`: **16 Tierarten** (Vorgabe 12–20) mit Rolle, Arbeit, Ressource, Passiven (Stufe 3, 6, 10),
   Kampfstil, Ei-Quelle und Freischaltreihenfolge. Startkatze als erste Art.
2. `docs/design/progression.md`: Meilensteine für **Tag 1, Woche 1, Monat 1, Monat 3**; Wirtschaft (Einnahmen, Senken);
   Runs/Dungeons/Kolosseum-Belohnungen; Ausbau (Farmhaus, Basis, Lager, Stall; keine Bauzeiten);
   Edelsteine nur für Skins/Designs/Deko; Monetarisierung offen.
3. `docs/design/roadmap.md`: Was ist Prototyp, was kommt danach (Online, Gilden, Tausch von Figuren/Items ohne Tiere).
4. Datendateien (alle 8 aus dem Schema, gültiges JSON):
   - `data/kurven.json` (inkl. `offline_cap_stunden`, `start_katze_pool` mit 3 Items, `run`, `quests`),
   - `data/tiere.json` (16 Arten). `rig` nur für die drei vorhandenen Rigs setzen: `res://assets/rigs/katze/katze.tscn`,
     `res://assets/rigs/ziege/ziege.tscn`, `res://assets/rigs/ente/ente.tscn`; für alle anderen Arten `"rig": ""`
     (Platzhalter, offener Punkt). `grafik` in `gebaeude.json`: `res://assets/art/gebaeude/farmhaus.tscn` und
     `res://assets/art/gebaeude/stall.tscn` eintragen, sonst `""` (Platzhalter).
   - Daten früh schreiben, damit Agent 3 und 4 parallel damit arbeiten können; danach Dokumente und Test.
   - `data/items.json` (mind. `stein`, `holz`, `erz`, `gold`, `futter` + Tierprodukte, Eier, Materialien),
   - `data/accessoires.json` (mind. 12 Teile, jedes mit Vor- **und** Nachteil, alle 3 Slots),
   - `data/gebiete.json` (Hof mit Ausgängen links/rechts/unten; Wildpfad mit Brunnen/Fröschen; Lichtung; Bergwerk; Stadt),
   - `data/gebaeude.json` (inkl. Farmhaus, Stall, Lager, Deko, Stadt-Gebäude),
   - `data/quellen.json` (genau eine Pflichtquelle je Tierart; Ei liefert nie ein schon besessenes Tier),
   - `data/rezepte.json` (Ausstatter materialbasiert, Eierladen, Brutkasten-Service).
5. Automatischer Anti-Softlock-Test: `data/pruefungen/test_anti_softlock.gd` (`extends RefCounted`, Methoden `test_*() -> void`,
   Helfer `pruefer` mit `pruefer.pruefe_wahr(bedingung, meldung)` / `pruefer.pruefe_gleich(ist, soll, meldung)`).
   Der Runner `tests/run_tests.gd` (Agent 6) sammelt Fehler und setzt Fortschritt:
   - Der Test baut aus den Daten einen Abhängigkeitsgraphen (Start: Startkatze + ihre Zufallsfunde + freie Gebiete)
     und prüft per Fixpunkt-Iteration: jede Tierart, jedes Pflichtmaterial, jedes Gebiet und jedes Rezept ist erreichbar.
   - Jede Tierart hat genau eine Pflichtquelle (`typ` in `start`, `ei`, `fund`).
   - Jedes Ei-Item hat einen Eintrag in `quellen.json`; jede Quelle verweist auf existierende IDs.
   - Jedes Accessoire hat Vorteil und Nachteil und mindestens einen positiven und einen negativen Wert.
   - Passiven genau auf Stufe 3, 6, 10; IDs eindeutig; Referenzen gültig.
   - Zufallsfunde haben `garantie_n >= 1`.
6. Test selbst ausführen: `"$HOME/godot-tools/editor/Godot_v4.8-stable_win64_console.exe" --headless --path . --script res://tests/run_tests.gd`
   (Agent 6 legt den Runner an; bis dahin eigener Mini-Aufruf erlaubt).

## Übergabe
Geänderte Dateien, wirklich ausgeführte Tests mit Ergebnis, offene Punkte, Wünsche an `project.godot`/Schema.
