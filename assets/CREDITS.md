# Credits und Quellen – Assets

Stand: 26.12.2026 · Agent 2. **Alle Spielgrafiken sind eigene Platzhalter** (einfache PNG-Formen, erzeugt mit
`tools/platzhalter_erzeugen.gd`). Keine KI-Bilder und keine Fremdgrafiken im Spiel. Die früheren Vektor-Comic-Grafiken
(`Polygon2D`-Gebäude, -Deko, Skelett-Rigs, Strohhut) wurden auf Nutzeranweisung **gestoppt und gelöscht**.

| Datei / Pfad | Inhalt | Quelle | Lizenz | KI |
| --- | --- | --- | --- | --- |
| `tools/platzhalter_erzeugen.gd` | Generator für alle PNG-Platzhalter (reproduzierbar, headless) | Eigenes Werk (Projekt) | Projekt-Asset | nein |
| `assets/art/hintergrund/*.png` (7) | Gebiets-Hintergründe in Weltgröße (Wiese, Wege, Flüsse, Brücke, Zaunlinie) | Generator (eigenes Werk) | Projekt-Asset | nein |
| `assets/art/gebaeude/*.png` (10) | Farmhaus, Stall, Lager, Rathaus, Ausrüstungsladen, Eierladen, Kolosseum, Holzfällerlager, Erzmine, Steinbruch | Generator (eigenes Werk) | Projekt-Asset | nein |
| `assets/art/deko/*.png` (10) | Baum, Busch, Blumenbeet, Stein, Heuballen, Zaun, Brunnen, Speer-Wache, Runstein, Tor | Generator (eigenes Werk) | Projekt-Asset | nein |
| `assets/art/hof/zaun_segment.png` | Hofzaun, halbtransparent (Alpha ≤ 0,50), kachelbar | Generator (eigenes Werk) | Projekt-Asset | nein |
| `assets/art/wege/weg_*.png` (4) | Platzierbare Wegkacheln (gerade, kurve, kreuzung, ende) | Generator (eigenes Werk) | Projekt-Asset | nein |
| `assets/art/fahrzeuge/f150.png` | Oranger Pickup („Ford F150“), Platzhalter | Generator (eigenes Werk) | Projekt-Asset | nein |
| `assets/art/tiere/*.png` (9) | Katze, Ziege, Ente, Tier-Platzhalter, Schatten, 4 Zustands-Symbole | Generator (eigenes Werk) | Projekt-Asset | nein |
| `assets/art/accessoires/platzhalter.png` | Accessoire-Platzhalter (Rosette) | Generator (eigenes Werk) | Projekt-Asset | nein |
| `assets/art/PLATZHALTER.md` | Manifest aller Platzhalter (Name, Größe, Anker, Orientierung) | Eigenes Werk (Projekt) | Projektdokument | nein |
| `docs/stil_leitfaden.md` | Stil-Leitfaden (Referenz, Palette, Perspektive, PNG-Pipeline) | Eigenes Werk (Projekt) | Projektdokument | nein |

## KI-Referenzbilder (nicht im Spiel)

| Datei | Inhalt | Quelle | Verwendung | KI |
| --- | --- | --- | --- | --- |
| `assets/art/referenz_stil.png` (Kopie `docs/stil_referenz_ki.jpg`) | Comic-Hof: Bauernhaus, Stall, Katze (mit Strohhut), Ziege, Enten, Teich, Zaun, Bäume, Hügel | Freebuff `generate_image`, 26.12.2026, Prompt in `docs/stil_referenz_prompt.md` | **Nur Stil-Referenz** für Palette, Perspektive, Licht, Proportionen – nicht als Spielgrafik verwendet | ja |

## Engine

- Godot Engine 4.8-stable (MIT-Lizenz). Lizenztext: `Engine.get_license_text()`; zusätzlich `GODOT_COPYRIGHT.txt`
  der Engine. Wird im Spiel unter Credits angezeigt, sobald es einen Credits-Bildschirm gibt.

## Sounds

- Noch keine Sounddateien. Der Motorensound des F150 ist eine Code-Synthese (Platzhalter, Agent 3).
