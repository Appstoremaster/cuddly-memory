# Projektplan – Farming Fighters (Tier-Farm-Idle-Prototyp)

Stand: 25.12.2026 · Autor: Agent 1 (Lead) · **Status: freigegeben am 25.12.2026, AP0 fertig**

Grundlage: [PROMPT_REBUFF_FARM.md](../PROMPT_REBUFF_FARM.md), [AGENTS.md](../AGENTS.md),
Recherche in [docs/recherche/](recherche/README.md).

## 1. Was schon passiert ist (Schritt 1–4, ohne Spielcode)

- Repo geprüft: leerer Godot-Greenfield-Stand, nur `AGENTS.md`, Auftrag, `README.md`.
- Basis-Ordner, `.gitignore` (Godot 4 + Android + Schlüssel), `tools/` und `.agents/skills/` angelegt.
- Recherche zu allen 9 geforderten Themen erledigt und mit Quellen dokumentiert.
- Vorhandene Skills geprüft (`.agents/skills` und `.claude/skills` existierten nicht). Passende Skills aus dem
  Freebuff-Konto gelesen und unter `.agents/skills/` installiert, siehe [.agents/skills/README.md](../.agents/skills/README.md).
- Umwelt geprüft: Godot ist **nicht** installiert, kann aber geladen werden (Godot 4.8-stable Linux, 67 MB;
  Export-Templates 1,35 GB). JDK 17 und Android SDK fehlen und müssten geladen werden. Kein Android-Gerät
  und kein Emulator in der VM. 7,8 GB Speicher frei, 2 Kerne, 3 GB RAM.

## 2. Technische Festlegungen (Vorschlag)

| Thema | Festlegung |
| --- | --- |
| Engine | Godot **4.8-stable**, GDScript, statisch typisiert |
| Renderer | Compatibility (`gl_compatibility`, auch `.mobile`) |
| Darstellung | Querformat, Vollbild/Immersive, Basis 1280×720, `canvas_items` + `expand` |
| Sprache | Deutsch (Code-Kommentare, Doku, UI-Texte) |
| Architektur | Schichten: `core/` (Regeln, Speichern, Zeit, Daten, ohne Knoten) → `scenes/` (Darstellung) → `data/` (JSON-Dateien mit stabilem Schema) |
| Speichern | `user://`, versioniert (`save_version`), atomar (temp + rename), Autosave bei Pause und Gebietswechsel |
| Offline-Zeit | UTC-Zeitstempel + Cap + High-Water-Mark, Zeitquelle austauschbar (für spätere Server-Validierung) |
| Rigs | `Skeleton2D` + `Bone2D` + `Polygon2D`; Accessoires an Socket-Bones (`socket_kopf`, `socket_ruecken`, `socket_pfote`) mit Offset/Scale/Rotation |
| Tests | Godot-headless-Testläufe (`tests/`), Anti-Softlock-Test als reiner GDScript-Test über die Datendateien |
| Package-Name | `de.farmingfighters.prototype` (festgelegt) |

## 3. Ordnerstruktur

```
project.godot            Nur Agent 1
AGENTS.md                Nur Agent 1
core/                    Agent 1: GameState, SaveManager, Zeitquelle, EventBus, Datenlader, Schema
scenes/main/             Agent 1: Main.tscn, Verkabelung, Gebiets-Router
scenes/world/            Agent 3: Hof, Wildpfad, Lichtung, Bergwerk, Stadt, Tore, Gebäude, Deko
scenes/ui/               Agent 3: HUD, Ressourcenleiste, Gebiets-Buttons, Platzier-UI
scenes/animals/          Agent 4: Tier-Szenen, Info-Panel, Interaktions-UI, Platzhalter-Screens
scripts/animals/         Agent 4: Tier-Zustandsmaschine, Socket-Platzierung
data/                    Agent 5: tiere.json, items.json, gebiete.json, rezepte.json, quellen.json, kurven.json
data/schema/             Nur Agent 1: schema.md + Schema-Dateien
assets/art/, assets/rigs/ Agent 2: Grafik, Rigs, CREDITS.md, licenses/
tests/                   Agent 6: Test-Szenen/-Skripte, Abnahme-Review
docs/recherche/          fertig (Agent 1)
docs/design/             Agent 5: Tierliste, Progression, Meilensteine, Roadmap, Wirtschaft
docs/aufgaben/           Agent 1: agent-1.md … agent-6.md (nach dem OK)
docs/stil_leitfaden.md   Agent 2
.agents/skills/          installierte Skills
tools/                   Hilfsskripte: godot_holen.sh, worktree_anlegen.sh
```

## 4. Arbeitspakete

Reihenfolge nach Scope-Priorität des Auftrags. **Stiltest-Gate:** Nach AP1 pausieren Agent 2–5,
bis der Nutzer den Stil freigibt. Agent 1 und 6 bauen in der Zeit das Code-Gerüst ohne finale Grafik.

### AP0 – Projektgerüst (Agent 1, direkt nach OK, parallel zum Stiltest)
- Godot 4.8 headless in `.tools/` laden (`tools/godot_holen.sh`).
- `project.godot` (Querformat, Compatibility, 1280×720, canvas_items/expand, Autoloads EventBus/GameState/SaveManager).
- `core/`-Klassen: `GameState` (Ressourcen, Tiere, Gebäude, Gebiet), `SaveManager` (versioniert, atomar),
  `Zeitquelle` (UTC, Cap, Ratchet), `Datenlader` (JSON aus `res://data/`), `EventBus`.
- `data/schema/schema.md`: Felder für Tiere, Items, Accessoires, Gebiete, Gebäude, Quellen, Rezepte.
- `scenes/main/Main.tscn` mit Gebiets-Router und grauen Platzhaltern.
- `docs/aufgaben/agent-1.md` … `agent-6.md`.
- Test: `godot --headless --path . --quit` ohne Fehler; Speicher-Roundtrip-Test.

### AP1 – Stil-Leitfaden und Stiltest (Agent 2) → **Gate**
- `docs/stil_leitfaden.md` mit Referenzbild: Farben, Linien, Licht, Blickwinkel (3/4-Top-Down), Größen.
- Hof-Szene als Stiltest: Katze, Ziege, Ente, zwei Gebäude (z. B. Farmhaus, Stall), Deko.
- Comicartig, glatte Linien, warm, detailreich, **keine Pixel-Optik**.
- Ein Tier (Katze) als `Skeleton2D`-Rig mit getrennten Körperteilen, transparentem Hintergrund und Sockets.
- `assets/CREDITS.md` mit Quelle und Lizenz jedes Assets.
- Ergebnis: Screenshot/Bild + Rig-Demo, dann Stopp für Agent 2–5.

### AP2 – Welt und Gebäude (Agent 3, nach Gate)
- Hof mit Ausgängen links, rechts, unten; Tore antippen wechselt Gebiet.
- Gebiete: Wildpfad (Brunnen zum Angeln, Frösche), Wildfahrtlichtung (Start der Runs), Bergwerk, Stadt
  (Rathaus, Kolosseum, Eierladen, Ausstatter). Zuerst Platzhalter, Stadt-Details zuletzt.
- Gebäude und Deko frei platzieren und verschieben; Position wird gespeichert und beim Neustart geladen.
- Basis-HUD: Ressourcen, Gebietsname, Zurück-Navigation, Zurück-Taste auf Android.
- Tiefensortierung nach Fußpunkt, Verdeckung über Ebenen.

### AP3 – Tiere und Accessoires (Agent 4, nach Gate)
- Rigs für Katze, Ziege, Ente mit Animationen: Laufen, Fressen, Schlafen, Spielen, Arbeiten.
- Antippen öffnet Info-Panel (Name, Level, Zuneigung, Rolle); Interaktion Streicheln und Füttern mit Reaktion.
- Tier zur Arbeit schicken; am Arbeitsort mit Arbeitsanimation sichtbar.
- Accessoire über Socket platzieren (Kopf/Rücken/Pfote); es bewegt sich mit der Animation.
- Platzhalter-Screens: Brutkasten, Eierladen, Ausstatter, Kolosseum, Rathaus.

### AP4 – Design und Datendateien (Agent 5, nach Gate)
- Tierliste mit 16 Arten: Rolle, Arbeit, Ressource, Passive auf Stufe 3/6/10, Kampfstil, Ei-Quelle, Freischaltreihenfolge.
- `docs/design/progression.md` mit Meilensteinen Tag 1, Woche 1, Monat 1, Monat 3; Roadmap; Wirtschaft.
- Datendateien in `data/`: Tiere, Items, Accessoires (mit Vor-/Nachteilen), Gebiete, Gebäude, Quellen, Rezepte.
- Aktionsgestützter Test „Anti-Softlock“: Jede Tierart und jedes Pflichtmaterial ist ab der Startkatze erreichbar;
  jede Tierart hat genau eine Quelle; Ei liefert nie ein schon besessenes Tier; Zufallsfund mit Garantie nach N Versuchen.

### AP5 – Tests, Review und APK (Agent 6, läuft ab OK parallel mit)
- Testläufe headless für Kernlogik, Speichern, Offline-Zeit, Anti-Softlock, Socket-Daten.
- Unabhängiges Review gegen die Abnahme-Checkliste in Abschnitt 10 des Auftrags.
- Android-Werkzeuge einrichten: JDK 17, Android-SDK (cmdline-tools, Platform-Tools, Build-Tools),
  Export-Templates 4.8, `export_presets.cfg`, Debug-Keystore. Debug-APK bauen und mit `aapt`/`apksigner` prüfen.

### AP6 – Zusammenführen und Abschluss (Agent 1)
- Konflikte lösen (Szenen, Ressourcen), alles erneut testen, finale APK bauen.
- Liste „Was ist echt, was ist Platzhalter, was kommt als Nächstes“ in `docs/abschluss.md`.

## 5. Grafik-Pipeline

- **Bildwerkzeug vorhanden:** Freebuff `generate_image` (ca. 1 Megapixel, undurchsichtiges JPEG, ein Bild je Aufruf,
  kein Transparent, keine getrennten Körperteile).
- **Grenze:** Für Skelett-Rigs braucht man getrennte Körperteile mit Transparenz. Das liefert das Werkzeug nicht direkt.
- **Vorschlag (zur Entscheidung):**
  1. KI-Bild nur als **Stil-Referenz** für `docs/stil_leitfaden.md` (Hof-Szene mit Katze, Ziege, Ente, Gebäuden, Deko).
  2. Rigs und Welt-Grafiken als **Vektor-Comic in Godot** bauen (`Polygon2D` mit glatten Kurven, Verläufen, Konturen,
     warme Palette). Vorteile: beliebig skalierbar, saubere Kanten, direkt als Skeleton2D-Teile nutzbar, vollständig eigenes
     Material, kein Lizenzrisiko. Nachteil: aufwendiger als fertige Sprites.
  3. Alternative: KI-Teile mit Pillow freistellen (Pillow muss nachinstalliert werden) – liefert unruhige Kanten und
     ist für Animation schlechter geeignet.
- Platzhalter werden klar als `PLATZHALTER` gekennzeichnet und liegen in eigenen Dateien, damit sie leicht austauschbar sind.
- **Entscheidung des Nutzers:** KI nur als Stil-Referenz, keine Freisteller aus KI-Bildern. Tiere und Welt als Vektor-Comic in Godot.
  Das Bildwerkzeug war am 25.12.2026 belegt; der Prompt liegt in `docs/stil_referenz_prompt.md`.

## 6. Multi-Agenten-Betrieb

- **Umgebung:** Freebuff gibt jedem Chat genau einen Ordner und einen Branch. Echte Git-Worktrees je Agent liegen
  außerhalb dieses Ordners und sind hier nicht nutzbar.
- **Entscheidung des Nutzers:** Die 6 Agenten laufen als parallele Helfer im selben Ordner mit strikten Dateisperren
  (`AGENTS.md`; `project.godot`, `data/schema/` nur Agent 1) und häufigen Commits als Checkpoints.
  `tools/worktree_anlegen.sh` liegt für echte Worktrees außerhalb Freebuffs bereit.
- **Stiltest-Gate:** Agent 2 liefert den Stiltest, danach pausieren Agent 3, 4 und 5 bis zur Nutzer-Freigabe.

## 7. Risiken und ehrliche Grenzen

| Risiko | Umgang |
| --- | --- |
| Kein Android-Gerät/Emulator in der VM | APK kann gebaut, signiert und statisch geprüft werden. „Startet im Querformat“ und Laufzeitverhalten kann ich hier **nicht** selbst sehen; das muss auf einem Gerät geprüft werden. |
| Android-SDK + JDK + Templates fehlen noch | Werden in AP5 geladen (ca. 2–3 GB). Wenn Download oder Build scheitert, melde ich es offen und liefere das Preset plus Anleitung. |
| Stilqualität „wie Hay Day“ mit Vektor-Comic | Anspruchsvoll. Der Stiltest ist genau dafür da, ihn vor dem Ausbau zu prüfen. |
| Umfang (15 Abnahmepunkte) | Prototyp mit Platzhaltern für tiefe Mechanik, wie im Auftrag erlaubt. Priorität: Rig + Socket, dann Welt/Gebäude/Speichern, Stadt zuletzt. |
| Godot 4.8 ist neu | Falls 4.8 Probleme macht, Rückfall auf 4.5/4.7-stable. |

## 8. Entscheidungen des Nutzers (25.12.2026)

1. **Name:** Farming Fighters, Package `de.farmingfighters.prototype`.
2. **Grafik:** KI nur als Stil-Referenz (kein Freisteller aus KI-Bildern). Tiere und Welt als Vektor-Comic in Godot.
3. **Agenten:** Parallele Helfer im selben Ordner mit strikten Dateisperren laut `AGENTS.md`, dazu häufige Commits als Checkpoints.
4. **APK:** Debug-APK für den Prototyp; offene Build-Schritte mangels Java 17 / Android-SDK werden festgehalten.
5. **Engine:** Godot 4.8-stable.
6. **Tests/Review:** Eigene automatisierte Tests (inkl. Anti-Softlock-Test), kein externer Skill.

**Umgebung:** Auf dem Rechner des Nutzers liegen Godot 4.8 (`~/godot-tools/editor`) und die Export-Templates 4.8
(inkl. `android_debug.apk`). Java 17 (`~/AppData/Roaming/Godot/java-sdk-17`) und Android-SDK
(`~/AppData/Roaming/Godot/android-sdk`) sind in den Editor-Settings eingetragen, fehlen aber noch.

## 9. Aktueller Stand (26.12.2026)

- AP0 (Projektgerüst), Stiltest (vom Nutzer für den Prototyp freigegeben, Auflage „Grafik strikt austauschbar“),
  AP2 (Welt/UI), AP3 (Tiere/Accessoires), AP4 (Design/Daten/Anti-Softlock) und die Abschlussrunde von Agent 6
  sind abgeschlossen.
- Ergebnis und offene Punkte: [docs/abschluss.md](abschluss.md). Review: [tests/REVIEW.md](../tests/REVIEW.md).
- **Debug-APK:** nicht gebaut. JDK 17, Android-SDK und Debug-Keystore fehlen; kein Android-Gerät/Emulator.
- **Nächste Schritte:** APK-Werkzeuge einrichten und auf Gerät testen; Qualitäts-Pass Grafik; Idle-Produktion;
  Runs/Dungeons/Kolosseum/Quests; weitere Rigs, Accessoires, Audio.


## 10. Runde 4 – Östliche Route & Ressourcen-Endgebiet (26.12.2026)

- Kreuzung als Wald-Kreuzung: kleiner Fluss (180 px) mit begehbarer Holzbrücke; klare Wege nach Norden (neues Gebiet `nordpfad`), Süden (Ressourcenlager), Osten (Waldlichtung) und Westen (Hof).
- Waldlichtung: permanente Dämmerung (Sonne halb am Horizont, Mond dominant, Sterne sichtbar), Lagerfeuer, Schild 1 „Guide/Fortschritt“ (kompakt) und Schild 2 „Run-Setup“ (bis zu 5 Tiere + Gebietswahl).
- Runs: Test-Run als Auto-Battler. **Dauer 4 Minuten (240 s)** statt des früheren 3-Minuten-Scopes – Abweichung hier festgehalten und in Design-Doku sowie Tests aktualisiert; Rundentakt alle 3 s (80 Takte = 4:00), Runde = Gegner-Nummer (Miniboss jeder 5., Boss jeder 10. Gegner). Logik: `scripts/runs/run_autobattler.gd`, Konfiguration: `data/runs.json`.
- Ressourcenlager (Süden der Kreuzung, Endgebiet ohne Weiterweg): Holzfällerlager (links), Erzmine (Mitte oben), Steinbruch (unten rechts); Tierauswahl je Sammel-Spot (max. 2 Tiere), Idle-Erträge laut `data/runs.json`.
- Verbindliche Schnittstellen: `docs/schnittstellen_runs.md`; Topologie: `docs/welt_topologie.md` (Runde 4); Prüfung: `tests/REVIEW.md` Abschnitt „Runde 4“.


## 11. Runde 5 – Abschluss & Final-Audit (26.12.2026)

- **Sprite2D-/Rig-Pipeline:** Runde 2 hat Polygon2D/Line2D-Grafiken und Skelett-Rigs bereits entfernt; alle Gebäude, Wege, Deko, Tiere und Accessoires sind `Sprite2D` mit PNG-Platzhaltern in `assets/art/` (53 Platzhalter, 1:1 überschreibbar). Keine Default-Accessoires/Strohhüte. Rigs werden wegen der geltenden Grafik-Regel (keine Polygon2D) nicht wieder eingeführt; die Socket-Logik liegt in der PNG-Slot-Anordnung von `scripts/animals/tier.gd`.
- **Ausrüstung:** vier Slots `kopf`, `hals`, `ruecken`, `pfote` (vorher drei) inkl. Save/Load-Migration alter Spielstände (`hals: ""`) und Tests; 3 neue Hals-Accessoires in `data/accessoires.json` (19 gesamt).
- **Tutorials in den Einstellungen:** neues Panel „Einstellungen“ mit Bereich „Tutorials“ (Reiter Gebiete/Mechaniken, je ein Slot pro Gebiet/Mechanik, gebündelte Sammel-Übersicht Holzfällerlager/Erzmine/Steinbruch), Daten in `data/tutorials.json`; Welt-Dialoge nur noch kurze Sätze.
- **Final Gate:** Vektor-Prüfung, Übergänge/3/4-Perspektive/Licht über alle 9 Gebiete, alle automatisierten Tests inkl. Save-Migration & 4 Slots; Morgen-Bericht mit PNG-Dateiliste und offenen Build-Schritten in `tests/REVIEW.md`.
