# Credits und Quellen – Assets

Stand: 25.12.2026 (überarbeitete Fassung) · Agent 2. **Alle Spielgrafiken sind eigenes Material** (Vektor-Comic,
direkt in GDScript gezeichnet). Keine KI-Bilder, keine Fremdgrafiken, keine Sounds, keine Texturen.

| Datei / Pfad | Inhalt | Quelle | Lizenz | KI |
| --- | --- | --- | --- | --- |
| `assets/art/vektor/comic_zeichner.gd` | Vektor-Helfer (Ellipsen, organische Formen, Bögen, Rahmen, Schatten, Verläufe) | Eigenes Werk (Projekt) | Projekt-Asset | nein |
| `assets/art/hof/hof_hintergrund.gd`, `hof_hintergrund.tscn` | Hof-Hintergrund als eigene Szene (Ferne mit Hügeln und Baumhainen, Wiese, Wege, Teich, Grasdetails) | Eigenes Werk (Projekt) | Projekt-Asset | nein |
| `assets/art/stiltest/hof_stiltest.gd`, `stiltest.tscn` | Hof-Stiltest-Szene (Y-sortiert, nur Vorschau) | Eigenes Werk (Projekt) | Projekt-Asset | nein |
| `assets/art/stiltest/stiltest_vorschau.png` | Vorschaubild des Stiltests (Screenshot der Szene) | Eigener Screenshot | Projekt-Asset | nein |
| `assets/art/gebaeude/gebaeude_comic.gd`, `farmhaus.tscn`, `stall.tscn` | Farmhaus und Stall in 3/4-Ansicht | Eigenes Werk (Projekt) | Projekt-Asset | nein |
| `assets/art/deko/baum_comic.gd` | Laubbaum (4 Varianten: rund, hoch, breit, jung) | Eigenes Werk (Projekt) | Projekt-Asset | nein |
| `assets/art/deko/busch_comic.gd` | Busch (2 Varianten) | Eigenes Werk (Projekt) | Projekt-Asset | nein |
| `assets/art/deko/zaun_comic.gd` | Holzzaun | Eigenes Werk (Projekt) | Projekt-Asset | nein |
| `assets/art/deko/blumen_comic.gd` | Blumen (5 Varianten) | Eigenes Werk (Projekt) | Projekt-Asset | nein |
| `assets/art/deko/stein_comic.gd` | Deko-Stein | Eigenes Werk (Projekt) | Projekt-Asset | nein |
| `assets/art/deko/heuballen_comic.gd` | Strohballen | Eigenes Werk (Projekt) | Projekt-Asset | nein |
| `assets/art/deko/schild_comic.gd` | Wegweiser (links/rechts) | Eigenes Werk (Projekt) | Projekt-Asset | nein |
| `assets/rigs/rig_helfer.gd` | Helfer: Bones, Polygon2D-Teile mit Kontur, Animationsspuren | Eigenes Werk (Projekt) | Projekt-Asset | nein |
| `assets/rigs/katze/katze_rig.gd`, `katze.tscn` | Katzen-Skelett-Rig (Skeleton2D, Bone2D, Polygon2D, Sockets, `stehen`/`laufen`) | Eigenes Werk (Projekt) | Projekt-Asset | nein |
| `assets/rigs/ziege/ziege_rig.gd`, `ziege.tscn` | Ziegen-Skelett-Rig (gleicher Standard, Sockets, `stehen`/`laufen`) | Eigenes Werk (Projekt) | Projekt-Asset | nein |
| `assets/rigs/ente/ente_rig.gd`, `ente.tscn` | Enten-Skelett-Rig (gleicher Standard, Sockets, `stehen`/`laufen`) | Eigenes Werk (Projekt) | Projekt-Asset | nein |
| `assets/rigs/accessoires/strohhut.gd`, `strohhut.tscn` | Strohhut-Accessoire für Socket `kopf` | Eigenes Werk (Projekt) | Projekt-Asset | nein |
| `docs/stil_leitfaden.md` | Stil-Leitfaden (Palette, Regeln, Größen, Rig-Schnittstelle, Austauschbarkeit) | Eigenes Werk (Projekt) | Projektdokument | nein |

## KI-Referenzbild

- Status: **nicht erzeugt** (Bildwerkzeug am 25.12.2026 erneut belegt). Prompt siehe `docs/stil_referenz_prompt.md`.
- Ein Referenzbild wäre nur Stil-Vorbild und wird nicht im Spiel verwendet. Wenn erzeugt: hier mit Tool, Prompt und
  Datum eintragen und unter `assets/art/referenz/stil_referenz.jpg` ablegen.

## Engine

- Godot Engine 4.8-stable (MIT-Lizenz). Lizenztext: `Engine.get_license_text()`; zusätzlich `GODOT_COPYRIGHT.txt`
  der Engine. Wird im Spiel unter Credits angezeigt, sobald es einen Credits-Bildschirm gibt.
