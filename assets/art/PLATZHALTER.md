# Platzhalter-Grafiken (1:1 überschreibbar)

Stand: 26.12.2026 (Runde 4: Kreuzung neu, Waldlichtung in Dämmerung, Nordpfad, Ressourcenlager-Weg) · Agent 2 · erzeugt mit
`tools/platzhalter_erzeugen.gd` (Godot headless, ~9 s, 53 PNGs + Referenzbild).

**Neu in Runde 4:** `hintergrund/nordpfad.png` (1920 × 1080, Waldweg von Süden im Bogen zur Lichtung); überarbeitete
Hintergründe `hintergrund/kreuzung.png` (kleiner Fluss x 1100..1280, Brückendeck x 1060..1320 / y 500..700, vier Wege),
`hintergrund/waldlichtung.png` (Abendhimmel-Band y 0..260 mit Sonne, Mond, Sternen) und `hintergrund/sackgasse.png`
(Diagonalweg von der Nordkante x ≈ 1745..1905 nach Südwesten); neue Deko-Dateien `deko/bruecke.png`,
`deko/lagerfeuer.png`, `deko/schild_guide.png`, `deko/schild_run.png`. `deko/runstein.png` bleibt erhalten, wird aber
nicht mehr in der Waldlichtung platziert.
**Himmelband-Ausnahme:** Nur die Waldlichtung hat oben ein Himmelband (y 0..260) statt reiner Top-Down-Fläche.
**Waldsee (Runde 3):** Dort gibt es **keinen Brunnen** – der Angelplatz (`deko/angelplatz.png`) ersetzt ihn.
`deko/brunnen.png` bleibt nur als Hof-Deko erhalten.
Alle Dateien liegen unter `assets/art/`. Der Nutzer kann **jede Datei einzeln ersetzen**:
**gleicher Name, gleiche Pixelgröße, gleicher Anker.** Danach `godot --headless --path . --import` laufen lassen.

**Grundregeln**

- **Objekte** (Gebäude, Deko, Fahrzeug, Tiere, Wegkacheln, Zaun): transparenter Hintergrund, **Anker = Fußpunkt
  unten mittig**. Das Objekt steht auf der unteren Bildkante und ist in X zentriert.
- **Hintergründe**: volle Weltgröße, deckend, Ursprung oben links (`position = (0, 0)`). Die Wege, Straßen, Flüsse und
  Brücken müssen auf den Koordinaten aus `docs/welt_topologie.md` liegen, weil Tore und Kamera-Anker daran hängen.
- **Licht:** warm von schräg oben links, Schatten nach unten rechts. Palette siehe `docs/stil_leitfaden.md`.
- **Kein Text im Bild nötig.** Keine KI-Bilder und keine Fremdgrafiken im Spiel (die Referenz ist nur Vorbild).
- **Zaunsegment Hof:** Deckkraft höchstens **0,55** (aktuell maximal 0,502) – die Szene muss durchscheinen.
- **Wegkacheln** (96 × 96, Rotation 0): `weg_gerade` = Anschluss oben + unten · `weg_kurve` = Anschluss oben + rechts ·
  `weg_kreuzung` = alle vier Seiten · `weg_ende` = Anschluss oben, runder Abschluss unten. Andere Drehungen macht das
  Spiel per `rotation` (90°-Schritte im Uhrzeigersinn).
- **F150:** zeigt im PNG nach **rechts** (Osten). Das Spiel spiegelt ihn für die Fahrt nach Westen.

## Übersicht

### Hintergründe (deckend, Ursprung oben links)

| Datei | Größe | Inhalt |
| --- | --- | --- |
| `hintergrund/hof.png` | 3200 × 2000 | Wiese, Straße Westen (x 0..240, y 1060..1260), Zaunlinie, Wege Osten (y 1000..1160) und Süden (x 1520..1680), Teich-Andeutung |
| `hintergrund/stadt.png` | 3200 × 1800 | Pflaster-Ellipse um das Rathaus (Mitte 1600, 1080), **geschwungener Nordweg** (S-Kurve, 160 → 145 px), Westweg (x 0..700, y 1000..1160), Oststraße (x 2550..3200, y 1360..1560, 200 px), Südwestweg (160 → 180 px), Hügel + Häuserzeile am Horizont |
| `hintergrund/kolosseum.png` | 1600 × 1000 | Sandboden, Südtor-Weg (x 720..880), Fahnen |
| `hintergrund/waldsee.png` | 2400 × 1400 | Waldboden; großer See (Mitte 1020, 860, rx 590, ry 310), Teich (Mitte 1970, 940), Fluss nach Südwesten (180 → 340 px), Nordost-Weg (geschwungen, 160 px, [2160,40] → [1470,640]); **kein Brunnen** |
| `hintergrund/westland.png` | 1920 × 1080 | Offene Wiese, sanfte Hügel am Horizont, Weg von Osten (y 1000..1160) mit runder Endung bei [980, 1080] |
| `hintergrund/kreuzung.png` | 1920 × 1080 | Wald-Kreuzung: kleiner Fluss (x 1100..1280, 180 px), Brückendeck (x 1060..1320, y 500..700), Wege West/Ost (y 500..700), Nord/Süd (x 820..980) |
| `hintergrund/sackgasse.png` | 1920 × 1080 | Waldboden, Diagonalweg 160 px, erreicht die Nordkante bei x ≈ 1745..1905, dann nach Südwesten |
| `hintergrund/waldlichtung.png` | 1600 × 1000 | **Abendhimmel-Band y 0..260** (Sonne halb am Horizont links, Mond dominant [1120,100], Sterne), dunkle Waldsilhouette, gedämpfte Wiese, Westweg (y 740..900), warme Lichtpunkte |
| `hintergrund/nordpfad.png` | 1920 × 1080 | Waldboden, Weg 160 px von Süden (x 820..980) im Bogen nach Nordwesten zur kleinen Lichtung [560, 380] |

### Gebäude (Anker unten mittig, transparent)

| Datei | Größe | Inhalt |
| --- | --- | --- |
| `gebaeude/farmhaus.png` | 360 × 280 | Bauernhaus (rotes Ziegeldach, Holzwand, Tür mit Kreuz, Fenster + Blumenkästen) |
| `gebaeude/stall.png` | 330 × 290 | Stall (große Doppeltür mit weißem Kreuz, Heuluke) |
| `gebaeude/lager.png` | 200 × 160 | Lager (Holzkiste mit Dachbrett) |
| `gebaeude/rathaus.png` | 520 × 420 | Rathaus (Turm mit Uhr, Säulen, Stufen) |
| `gebaeude/ausstatter.png` | 340 × 300 | Ausrüstungsladen (Markise, Schild, Schaufenster) |
| `gebaeude/eierladen.png` | 300 × 340 | Eierladen in **Eiform** (Ei-Silhouette, rundes Dachhütchen, Bogenfenster) |
| `gebaeude/kolosseum.png` | 760 × 480 | Kolosseum-Arena (Ellipse, Bogen, Banner) |
| `gebaeude/holzfaellerlager.png` | 380 × 260 | Holzfällerlager (Holzstapel, Unterstand, Säge, Axt) |
| `gebaeude/erzmine.png` | 360 × 260 | Erzmine (Stollen mit Holzrahmen, Lore, Erzadern) |
| `gebaeude/steinbruch.png` | 360 × 240 | Steinbruch (Felsstufen, behauener Block, Spitzhacke) |

### Deko / Umgebung (Anker unten mittig, transparent)

| Datei | Größe | Inhalt |
| --- | --- | --- |
| `deko/baum.png` | 230 × 240 | Laubbaum |
| `deko/busch.png` | 110 × 60 | Busch |
| `deko/blumenbeet.png` | 120 × 64 | Blumenbeet |
| `deko/stein.png` | 52 × 40 | Stein |
| `deko/heuballen.png` | 108 × 66 | Heuballen |
| `deko/zaun.png` | 150 × 70 | Deko-Zaunstück (deckend) |
| `deko/brunnen.png` | 140 × 140 | Brunnen mit Dach (nur Hof-Deko – **nicht im Waldsee**) |
| `deko/tanne.png` | 200 × 260 | Tanne (Wald, drei Nadel-Ebenen, Licht oben links) |
| `deko/kolosseum_fern.png` | 320 × 190 | Kolosseum am Horizont: kleiner, blassere/leicht bläuliche Farben (Luftperspektive) |
| `deko/wachen_gekreuzt.png` | 240 × 190 | Zwei Speer-Wachen mit **deutlich gekreuzten Speeren** (X) und Schilden – Blockade des Stadt-Nordwegs |
| `deko/angelplatz.png` | 140 × 80 | Angelplatz am Seeufer (kleiner Holzsteg mit Angelrute, keine Brunnenform) |
| `deko/speerwache.png` | 110 × 180 | Speer-Wache (Wache mit Speer und Schild) |
| `deko/runstein.png` | 160 × 140 | Runstein mit leuchtenden Runen (Runde 4: nicht mehr platziert) |
| `deko/bruecke.png` | **260 × 200** | Begehbare Holzbrücke: Planken, Geländer oben/unten, Pfosten; Fußpunkt unten mittig ([1190, 700]) |
| `deko/lagerfeuer.png` | **140 × 120** | Lagerfeuer: Steinring, gekreuzte Scheite, Flamme, Funken, warmes Glühen |
| `deko/schild_guide.png` | **150 × 170** | Schild „Guide“: Holzschild mit Stern und offenem Buch |
| `deko/schild_run.png` | **150 × 170** | Schild „Run“: Holzschild mit zwei gekreuzten Klingen |
| `deko/tor.png` | 160 × 120 | Tor / Wegweiser für Gebietsausgänge |
| `hof/zaun_segment.png` | 192 × 96 | Zaunsegment, **halbtransparent (Alpha ≤ 0,55, aktuell 0,502)**, kachelbar alle 192 px |

### Platzierbare Wege (96 × 96, transparente Ecken)

| Datei | Größe | Anschlüsse bei Rotation 0 |
| --- | --- | --- |
| `wege/weg_gerade.png` | 96 × 96 | oben + unten |
| `wege/weg_kurve.png` | 96 × 96 | oben + rechts |
| `wege/weg_kreuzung.png` | 96 × 96 | alle vier Seiten |
| `wege/weg_ende.png` | 96 × 96 | oben (runder Abschluss unten) |

### Fahrzeug, Tiere, Hinweise, Accessoire

| Datei | Größe | Inhalt |
| --- | --- | --- |
| `fahrzeuge/f150.png` | 260 × 120 | Oranger Pickup („Ford F150“), Seitenansicht, zeigt nach rechts |
| `tiere/katze.png` | 140 × 120 | Katze (orange, sitzend) |
| `tiere/ziege.png` | 150 × 130 | Ziege (hell, mit Hörnern und Glöckchen) |
| `tiere/ente.png` | 110 × 100 | Ente (weiß, oranger Schnabel) |
| `tiere/tier_platzhalter.png` | 120 × 120 | Platzhalter für alle anderen Tierarten |
| `tiere/schatten.png` | 110 × 36 | Weicher Bodenschatten unter Tieren (halbtransparent) |
| `tiere/hinweis_fressen.png` | 48 × 48 | Zustands-Symbol Fressen (Napf) |
| `tiere/hinweis_schlafen.png` | 48 × 48 | Zustands-Symbol Schlafen (Zzz) |
| `tiere/hinweis_spielen.png` | 48 × 48 | Zustands-Symbol Spielen (Ball) |
| `tiere/hinweis_arbeiten.png` | 48 × 48 | Zustands-Symbol Arbeiten (Werkzeug) |
| `accessoires/platzhalter.png` | 72 × 72 | Accessoire-Platzhalter (Rosette) |

### Stil-Referenz (nicht im Spiel)

| Datei | Größe | Inhalt |
| --- | --- | --- |
| `referenz_stil.png` | 1392 × 752 | KI-generiertes Referenzbild (Comic-Hof). **Nur Vorbild** für Palette, Perspektive, Licht und Proportionen. |
