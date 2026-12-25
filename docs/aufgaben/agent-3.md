# Aufgabenblatt Agent 3 (Welt, Gebiete, Gebäude, UI)

**Eigentum:** `scenes/world/`, `scenes/ui/`.
**Nicht anfassen:** `project.godot`, `core/`, `data/`, `assets/`, `tests/`, `scenes/main/`, `scripts/animals/`.

**Start:** erst nach Freigabe des Stiltests (Gate).

## Schnittstellen (Agent 1)
- `Main` lädt `res://scenes/world/<gebiet>.tscn` für `hof`, `wildpfad`, `lichtung`, `bergwerk`, `stadt`.
  Fehlt die Szene, zeigt `Main` einen grauen Platzhalter.
- `Main` lädt `res://scenes/ui/hud.tscn` als HUD. Fehlt es, zeigt `Main` eine Platzhalter-Navigation.
- Gebietswechsel: `GameState.gebiet_wechseln(gebiet_id)`; löst `EventBus.gebiet_gewechselt` aus, `Main` speichert und lädt die Szene.
- Gebiete und Ausgänge: `res://data/gebiete.json` (Schema in `data/schema/schema.md`). Gebäude: `res://data/gebaeude.json`.
- Gebäude-Zustand: `GameState.gebaeude_verschieben(instanz_id, Vector2)`, `GameState.gebaeude_hinzufuegen(...)`,
  `GameState.gebaeude_liste(gebiet)`, `GameState.gebaeude_position(instanz_id)`.
- Signale: `EventBus.gebaeude_geaendert`, `EventBus.hinweis`, `EventBus.ressourcen_geaendert`.
- Grafiken von Agent 2 unter `res://assets/art/...`; fehlt eine Grafik, Platzhalter zeichnen (klar als `[PLATZHALTER]` markiert).

## Aufgaben
1. Hof-Szene (`hof.tscn`): Wiese, Weg, Ausgänge links, rechts, unten als antippbare Tore → `GameState.gebiet_wechseln`.
   Gebäude und Deko aus dem Spielstand an ihren Positionen anzeigen, Y-sortiert nach Fußpunkt.
2. Weitere Gebiete: `wildpfad.tscn` (Brunnen zum Angeln, Frösche), `lichtung.tscn` (Start der Runs),
   `bergwerk.tscn`, `stadt.tscn` (Rathaus, Kolosseum, Eierladen, Ausstatter; Details zuletzt). Rückweg zum Hof.
   Gesperrte Gebiete (Quest) zeigen einen Hinweis statt zu wechseln.
3. Gebäude verschieben per Ziehen (Touch + Maus): klare Vorschau, Ablage in der Szene, Position über
   `GameState.gebaeude_verschieben` speichern; `Main` speichert beim Gebietswechsel und alle 30 s.
   Nach Neustart muss die Position erhalten bleiben (Test: verschieben, speichern, laden).
4. HUD (`scenes/ui/hud.tscn`): Ressourcenleiste, Gebietsname, Hinweise (`EventBus.hinweis`), Touchziele ≥ 48 px,
   lesbare Schrift, warme Farben. Kein Menü ohne Ausweg.
5. Platzhalter-Bildschirme für tiefe Mechanik nicht hier bauen (Agent 4).

## Test
- `godot --headless --path . --quit` fehlerfrei.
- Szenen starten: `--gebiet=<id>`, Screenshot mit `--screenshot=<pfad> --frames=30` prüfen.
- Speicher-Test: Gebäude verschieben, speichern, Spielstart neu, Position prüfen.

## Übergabe
Geänderte Dateien, wirklich ausgeführte Tests mit Ergebnis, offene Punkte, Wünsche an `project.godot`/Schema.
