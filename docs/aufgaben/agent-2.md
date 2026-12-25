# Aufgabenblatt Agent 2 (Grafik, Rig, Stiltest)

**Eigentum:** `assets/art/`, `assets/rigs/`, `docs/stil_leitfaden.md`.
**Nicht anfassen:** `project.godot`, `core/`, `scenes/`, `scripts/`, `data/`, `tests/`, `docs/` (außer `stil_leitfaden.md`).

## Stiltest-Gate (jetzt)
Liefere zuerst den Stiltest. Danach pausieren Agent 2, 3, 4 und 5 bis zur Freigabe durch den Nutzer.

1. `docs/stil_leitfaden.md`:
   - Palette (Hex-Werte), Linienregeln (Konturfarbe, -breite), Lichtrichtung, Schattierungsart.
   - 3/4-Top-Down-Regeln: sichtbare Oberseite (z. B. ein Drittel der Höhe), Dächer **und** Fronten sichtbar,
     Fußpunkt als Anker für Tiefensortierung, Verdeckung über Ebenen.
   - Größen in Pixeln bei 1280×720 (Tier, Gebäude, Deko).
   - Verbotene Stilelemente (keine Pixel-Optik, keine harten schwarzen Konturen, keine kalten Neonfarben).
   - Referenz: der Stiltest (`assets/art/stiltest/stiltest.tscn`) und sein Vorschaubild.
2. Vektor-Comic-Grafik direkt in Godot (keine KI-Bilder, keine fremden Assets):
   - Glatte Linien, warme Farben, detailreich, comicartig. Hilfsmittel: `Polygon2D`, `Line2D`, `_draw()`
     mit `draw_polygon`/`draw_polyline(..., antialiased=true)`, abgerundete Kurven aus vielen Stützpunkten.
   - Alle Grafiken unter `assets/art/` (Welt, Gebäude, Deko) und `assets/rigs/<tier>/` (Rigs).
3. Hof-Stiltest in `assets/art/stiltest/stiltest.tscn` (1280×720):
   - Hof mit Wiese, Weg, Zaun, Baum, Blumen, Steinen, Deko.
   - Zwei Gebäude mit Dach **und** Frontfassade (z. B. Farmhaus und Stall), 3/4-Ansicht.
   - Katze, Ziege, Ente als Vektor-Rigs (Körperteile getrennt, transparent, ohne Hintergrund-Rechteck).
   - Katze als `Skeleton2D` + `Bone2D` + `Polygon2D` mit Socket-Bones (`socket_kopf`, `socket_ruecken`, `socket_pfote`),
     eine kleine Animation (z. B. Schwanzwedeln/Atmen) und ein Beispiel-Accessoire, das am Kopf-Socket mitwandert.
   - Tiefensortierung nach Fußpunkt (y_sort_enabled oder Y-Sort-Container), damit sich Objekte korrekt verdecken.
4. Vorschaubild erzeugen und selbst ansehen:
   ```
   "$HOME/godot-tools/editor/Godot_v4.8-stable_win64_console.exe" --path . -- --szene=res://assets/art/stiltest/stiltest.tscn --screenshot=assets/art/stiltest/stiltest_vorschau.png --frames=30
   ```
   (Startet kurz ein Godot-Fenster auf dem Rechner und beendet sich nach dem Screenshot.)
   Prüfe das Bild mit `read_files` und verbessere es, bis es dem Stil-Leitfaden entspricht.
5. `assets/CREDITS.md`: eine Zeile je Datei/Quelle (alles eigenes Material, Lizenz: Projekt-Assets).
6. `godot --headless --path . --quit` muss fehlerfrei durchlaufen.

## Nach Freigabe
- Weitere Tiere, Gebäude, Deko, Accessoires im gleichen Stil; Zustands-Animationen (Laufen, Fressen, Schlafen,
  Spielen, Arbeiten) für Katze, Ziege, Ente; Gebiets-Hintergründe (Wildpfad, Lichtung, Bergwerk, Stadt).

## Übergabe
Geänderte Dateien, was wirklich ausgeführt/getestet wurde, offene Punkte und Wünsche an `project.godot`/Schema.
