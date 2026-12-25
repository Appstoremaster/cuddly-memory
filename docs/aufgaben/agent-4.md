# Aufgabenblatt Agent 4 (Tiere, Interaktion, Accessoires, Platzhalter-Screens)

**Eigentum:** `scenes/animals/`, `scripts/animals/`.
**Nicht anfassen:** `project.godot`, `core/`, `data/`, `assets/art/`, `assets/rigs/`, `scenes/world/`, `scenes/ui/`, `tests/`.

**Start:** erst nach Freigabe des Stiltests (Gate).

## Schnittstellen (Agent 1)
- Tierdaten: `res://data/tiere.json`, Accessoires: `res://data/accessoires.json` (Schema: `data/schema/schema.md`),
  laden über `Datenlader.liste("tiere", "tiere")` / `Datenlader.eintrag(...)`.
- Tierzustand: `GameState.tier_holen(id)`, `GameState.tier_besitzen(id)`, `GameState.tier_hinzufuegen(id, extra)`,
  `GameState.tier_status_setzen(id, feld, wert)`, `GameState.tier_arbeit_setzen(id, ort)`,
  `GameState.accessoire_anlegen(id, slot, accessoire_id)`. Slots: `kopf`, `ruecken`, `pfote`.
- Signale: `EventBus.tier_geaendert`, `EventBus.tier_hinzugefuegt`, `EventBus.gebiet_gewechselt`.
- Einbindung durch Agent 3: `res://scenes/animals/tier_verwaltung.tscn` (Node2D) wird in jede Gebietsszene innerhalb des
  Y-Sort-Bereichs eingehängt. Die Verwaltung zeigt alle Tiere des aktuellen Gebiets und aktualisiert sich bei Signalen.
- Rig-Schnittstelle von Agent 2 (alle drei Rigs gleich): `zustand_setzen(zustand: String)` (`stehen`/`laufen`),
  `socket(socket_name: String) -> Bone2D`, `accessoire_anlegen(slot: String, knoten: Node)`, `socket_namen`.
  Accessoire-Szene: `res://assets/rigs/accessoires/strohhut.tscn`. Grafik strikt austauschbar: Rig-Szene nur über
  `rig` aus `data/tiere.json`, Accessoires nur über IDs aus `data/accessoires.json`; fehlt Grafik, eigenen
  `[PLATZHALTER]` zeichnen.
- Platzhalter-Dialog: `res://scenes/animals/platzhalter_panel.tscn` mit `oeffnen(titel: String, text: String)` für
  Brutkasten, Eierladen, Ausstatter, Kolosseum, Rathaus. Agent 3 nutzt ihn für Stadt-Dienste.
- Rigs von Agent 2 unter `res://assets/rigs/<tier>/` mit `Skeleton2D`, `Bone2D`, `Polygon2D` und Socket-Bones
  `socket_kopf`, `socket_ruecken`, `socket_pfote`. Fehlt ein Rig, klaren Vektor-Platzhalter zeichnen.
- `Main` zeigt Szenen im Gebiet `welt` an; `Main.aktueller_gebiet_knoten()` liefert den Gebietsknoten.

## Aufgaben
1. Tier-Szenen (`scenes/animals/tier.tscn` + Skripte in `scripts/animals/`):
   - Zustandsmaschine (enum) mit `laufen`, `fressen`, `schlafen`, `spielen`, `arbeiten`; Zustand aus dem Spielstand.
   - Animationen am Rig (Bone-Rotationen z. B. über `AnimationPlayer` oder kleines Skript): Laufen, Fressen,
     Schlafen, Spielen, Arbeiten.
   - Tiere im Hof frei bewegen (kleine Laufwege, Tiefensortierung nach Fußpunkt), Zustandswechsel nach Zeit.
   - Antippen: Info-Panel (Name, Level, Zuneigung, Rolle, Beschäftigung) mit Knöpfen „Streicheln“, „Füttern“,
     „Zur Arbeit schicken“ / „Zurück holen“ und Accessoire-Auswahl.
2. Arbeit: Tier an einen Arbeitsort schicken (`GameState.tier_arbeit_setzen`), dort mit Arbeitsanimation sichtbar.
3. Accessoires: Platzierung über Socket-Anker (Bone `socket_*` + Offset/Scale/Rotation aus Daten,
   normale Größe/Skalierung), optionaler Ausweich-Slot (`slot_ausweich`), Zugriff auf freie Koordinaten nur als
   dokumentierte Ausnahme. Accessoire muss sich mit der Animation bewegen (Test: Kopf-Accessoire bei Kopfbewegung).
4. Platzhalter-Screens in `scenes/animals/` oder `scenes/ui/` (mit Agent 3 absprechen, wem die Datei gehört):
   Brutkasten, Eierladen, Ausstatter, Kolosseum, Rathaus – als `[PLATZHALTER]`-Panels mit Titel und kurzem Text.
5. Info-Panel-Text aus `tiere.json` (`beschreibung`, `rolle`, `arbeit`, `produkt`, `passive`).

## Test
- `godot --headless --path . --quit` fehlerfrei.
- Start mit `--gebiet=hof`, Screenshot prüfen (Tiere sichtbar, Animation läuft).
- Logik-Test: Tier zur Arbeit schicken, speichern, laden, Zustand erhalten.

## Übergabe
Geänderte Dateien, wirklich ausgeführte Tests mit Ergebnis, offene Punkte, Wünsche an `project.godot`/Schema.
