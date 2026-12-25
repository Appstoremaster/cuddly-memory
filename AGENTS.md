# AGENTS.md – Regeln für alle Agenten

Dieses Repository ist ein **neues Godot-4-Projekt (GDScript)** für Android (Querformat, Vollbild). Es gibt **keinen Altbestand** und keine Verweise auf frühere Projekte. Sprache für Code-Kommentare, Doku und Kommunikation: **Deutsch**.

## 1. Git Worktrees & Dateisperren
- Jeder Agent arbeitet in einem eigenen **Git Worktree** und eigenen Branch (`agent-N/...`).
- **`project.godot`, Autoload-Registrierungen und gemeinsame Daten-Schemata (`res://data/schema/`) darf ausschließlich Agent 1 ändern.** Andere Agenten schreiben Änderungswünsche in ihre Übergabe-Nachricht.
- Kein Agent bearbeitet Dateien eines anderen Agenten ohne Freigabe durch Agent 1.

## 2. Rollen & Datei-Eigentümer
- **Agent 1 (Lead):** `project.godot`, `AGENTS.md`, `res://core/`, `res://scenes/main/`, `docs/aufgaben/`, Merges, Konfliktlösung, finale APK.
- **Agent 2 (Grafik & Rig):** `res://assets/art/`, `res://assets/rigs/`, `docs/stil_leitfaden.md`. Stiltest (Katze, Ziege, Ente, 2 Gebäude, Deko) – **keine Pixel-Optik**.
- **Agent 3 (Welt & UI):** `res://scenes/world/`, `res://scenes/ui/`, Gebäude-Platzierung & Persistenz, Gebietswechsel.
- **Agent 4 (Tiere & Accessoires):** `res://scenes/animals/`, `res://scripts/animals/`, Socket-Placement (Kopf/Rücken/Pfote + Offset/Scale/Rotation), Platzhalter-Screens.
- **Agent 5 (Design & Daten):** `res://data/` (ohne `schema/`), `docs/design/` (Tierliste, Progression), automatischer Anti-Softlock-Test.
- **Agent 6 (QA & Build):** `res://tests/`, `export_presets.cfg`, unabhängiges Code-Review gegen Abnahme-Checkliste, Android-APK-Build.

## 3. Stiltest-Gate (Pflicht-Stopp)
- Sobald Agent 2 den Stiltest liefert, **pausieren Agent 2, 3, 4 und 5**, bis der Nutzer den Stil freigibt.
- Agent 1 und Agent 6 dürfen parallel Code-Grundgerüste, Tests und Export-Setup ohne finale Grafik aufbauen.

## 4. Kernregeln (nicht verhandelbar)
- **Optik:** Comicartig, glatte Linien, warm, 3/4-Top-Down (Dächer + Fronten). **Keine Pixel-Optik.**
- **Tiere:** Im Besitz/Roster jede Art **genau einmal**. Im Kampf/Kolosseum sind mehrfache Gegner derselben Art und Spiegel-Matches erlaubt.
- **Accessoires:** Standard über **Socket-Anker** am Skelett; freie Pixel-Koordinaten nur als dokumentierte Daten-Ausnahme.
- **Kein Softlock:** Jede Tierart und jedes Pflichtmaterial muss ab der Startkatze erreichbar sein.

## 5. Übergabe- & Prüfpflicht
- Jeder Agent testet seine Änderungen lokal und nennt in der Übergabe:
  1. Geänderte/neue Dateien
  2. Was **wirklich ausgeführt und getestet** wurde (nichts erfinden!)
  3. Offene Punkte / benötigte Änderungen an `project.godot` oder Schemata