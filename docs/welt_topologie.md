# Welt-Topologie und Nahtstellen (Farming Fighters)

Stand: 26.12.2026 · Agent 1 (Lead) · Verbindlich für Welt, UI, Daten, Grafik und Tests.
Gilt zusammen mit [stil_leitfaden.md](stil_leitfaden.md) und [data/schema/schema.md](../data/schema/schema.md).

## 1. Darstellung (für alle Gebiete gleich)

- **Perspektive:** 3/4-Top-Down (klassische Handheld-Farm-Ansicht). Grundriss ist ein **rechtwinkliges Raster**
  (quadratische Kacheln, keine Rauten). Keine Kameradrehung, kein perspektivischer Zoom.
- **Fluchtlinien:** senkrechte Kanten bleiben senkrecht; Tiefe = Y (unten = vorn). Von oben sichtbare Flächen
  nehmen ca. **ein Drittel** der Objekthöhe ein, die Frontseite ca. zwei Drittel. Runde Dinge (Brunnen, Baumkronen)
  werden als flache Ellipsen gezeichnet. Dächer und Frontfassaden sind gleichzeitig sichtbar; keine Seitenwände.
- **Anker (Ursprung) jedes Objekts:** **Fußpunkt unten mittig** (`position` = Bodenkontakt). Alle Objekte stehen
  in einem Y-sortierten Container: kleineres Y = weiter hinten.
- **Licht:** warme Nachmittagssonne von **schräg oben links** (ca. 10–11 Uhr). Highlights oben links,
  weiche Schatten fallen nach **unten rechts** (Länge ca. 20–25 % der Objekthöhe).
  Sonderfall **Waldlichtung:** ewige Dämmerung – kühles blauviolettes Umgebungslicht, warme Lichtpunkte (Laternen).
- **Palette:** wie `assets/art/referenz_stil.png` (nur Referenz für Farben, Perspektive, Licht, Proportionen):
  Wiese `#b7d48a`/`#a3c978`, Wege `#e6d5b0`/`#d4bd92`, Holz `#c98d5f`/`#a86b3d`, Dachziegel `#c8553d`/`#a8432f`,
  Kontur `#4b372b`, Himmel `#dff0e3`/`#bfe0f2` (Waldlichtung gedämpfter).
- **Wegbreiten (Weltpixel):**
  - Straße für den Ford F150 (Hof ↔ Stadt): **200 px**
  - Verbindungswege zwischen Gebieten: **160 px**
  - Hof-Dekorationswege (platzierbare Kacheln): Raster **96 × 96 px**, Kachel = 96 × 96 px
  - Fluss (Kreuzung): **260 px** breit; Brücke **200 px** breit × **260 px** lang
  - Zaun im Hof: Rechteck x 240..2960, y 760..1640; Zaun-PNG 192 × 96 px, Ursprung unten mittig
- **Kamera:** `Camera2D` mit Clamping auf `0..groesse_px` (Weltgröße). Wischen/Ziehen auf freier Fläche bewegt die
  Kamera (Touch + Maus); Ziehen auf Gebäude/Weg verschiebt das Objekt (Kamera bleibt stehen). Das HUD liegt fest
  im `CanvasLayer` (1280×720) und scrollt nicht mit. Startfokus je Gebiet: `kamera_start` in `data/gebiete.json`
  (z. B. Hof `[900, 1100]`, Stadt `[1280, 560]`), sonst Gebietsmitte.
- **Grafik:** ausschließlich `Sprite2D` mit PNG-Platzhaltern aus `assets/art/...` (siehe Abschnitt 4). Keine
  `Polygon2D`-Kunstwerke, keine `_draw()`-Grafiken für Gebäude, Tiere, Wege oder Deko.

## 2. Gebiete und Verbindungen

```
                    [ Kolosseum ] (Norden der Stadt)
                         |
   [ Westtor offen ] - [ STADT ] ----(F150, Osten)---- [ HOF ] ----(Osten)---- [ KREUZUNG ]
                         |                              |                         |  |  |
                  (Südwesten)                      (Süden, freier             Nord  Süd Ost
                         |                        Platzhalterweg)             |    |   |
                    [ Waldsee ]                                          (gesperrt) | [ Waldlichtung ]
                                                                                   |
                                                                            [ Sackgasse / Waldlager ]
```

| ID | Name | Größe (px) | Rolle |
| --- | --- | --- | --- |
| `hof` | Hof | 3200 × 2000 | Startgebiet, groß, scrollbar, Zaun, Wege platzieren, F150 nach Westen |
| `stadt` | Stadt | 2560 × 1440 | Rathaus mittig, Ausrüstungsladen, Eierladen (Eiform), Nordweg Kolosseum, Westtor, Südweg Waldsee |
| `kolosseum` | Kolosseum | 1600 × 1000 | Arena, Weg mit zwei Speer-Wachen |
| `waldsee` | Waldsee | 1920 × 1080 | See mit Fluss nach Südwesten, Angelplatz |
| `kreuzung` | Kreuzung | 1920 × 1080 | Fluss mit Brücke; Wege nach Norden, Süden, Osten, Westen (Hof) |
| `sackgasse` | Waldlager | 1920 × 1080 | Endgebiet: Holzfällerlager, Erzmine, Steinbruch (Weg von NO nach SW) |
| `waldlichtung` | Waldlichtung | 1600 × 1000 | Lichtung in ewiger Dämmerung, Runstein |

### 2.1 hof (Hof) – 3200 × 2000

- **Zaun:** Rechteck x 240..2960, y 760..1640 (durchsichtig, Alpha ≤ 0,55; verdeckt die Szene nicht).
- **Tiere laufen frei:** Rect2(300, 800, 2600, 780) – innerhalb des Zauns; sie brechen nicht aus.
- **Straße Westen (Hof ↔ Stadt):** Rechteck x 0..240, y 1060..1260 (200 px breit).
  - Ford F150 (orange, `res://assets/art/fahrzeuge/f150.png`, zeigt im PNG nach rechts): in Hof geparkt bei
    Fußpunkt **[150, 1200]**, gespiegelt (Blick nach Westen). Antippen startet die Fahrt: Truck fährt nach links
    aus dem Bild (x bis −300, Motorensound), danach `GameState.gebiet_wechseln("stadt")`.
  - Rückfahrt aus der Stadt: Truck fährt in Hof von x = −300 nach rechts bis **[150, 1200]**.
  - Ausgang: `seite: "links"`, `ziel: "stadt"`, `label: "Stadt (Ford F150)"`, `art: "f150"`, `anker: [150, 1200]`.
- **Ausgang Osten (Hof → Kreuzung):** Wegöffnung x 2960..3200, y 1000..1160 (160 px);
  `seite: "rechts"`, `ziel: "kreuzung"`, `label: "Kreuzung"`, `anker: [3030, 1080]`, `art: "tor"`.
- **Ausgang Süden (freier Platzhalterweg):** Wegstummel x 1520..1680, y 1640..2000;
  `seite: "unten"`, `ziel: ""`, `label: "Südweg"`, `hinweis: "Südweg: freier Platzhalterweg (kommt später)."`,
  `anker: [1600, 1960]`.
- **Standard-Hof (nur wenn `GameState.gebaeude_liste("hof")` leer ist; Fußpunkte):**
  farmhaus [700, 1100] · stall [2420, 1100] · lager [1520, 990] · brunnen [1880, 1360] · heuballen [1200, 1400] ·
  blumenbeet [980, 1260] · blumenbeet [2680, 1420] · baum [460, 900] · baum [2760, 880] · baum [1560, 860] ·
  busch [620, 1520] · stein [2120, 1500].
- **Kein eingebrannter Start-Schmuck** an Tieren; keine Standard-Accessoires.
- **Platzierbare Wege:** 96-px-Raster im Bereich x 288..2912, y 808..1592 (innerhalb des Zauns). Genutzt wird
  das ganze Kachelraster x 288..2784, y 808..1576 (26 × 8 Kacheln à 96 px; Kachel-Mittelpunkt = 288+96k+48).
  Gespeichert wird der **Kachel-Mittelpunkt** in `position`. Typen: `gerade`, `kurve`, `kreuzung`, `ende`;
  `rotation` 0..3 = 90-Grad-Schritte im Uhrzeigersinn. PNG-Orientierung bei Rotation 0: `weg_gerade` = Anschluss
  oben und unten, `weg_kurve` = Anschluss oben und rechts, `weg_kreuzung` = alle vier, `weg_ende` = Anschluss oben
  (Abschluss unten).

### 2.2 stadt (Stadt) – 2560 × 1440

- Rathaus **mittig**: Fußpunkt **[1280, 620]**, PNG 520 × 420, `seite: "tor"`-Aktion (Dialog).
- Ausrüstungsladen: `ausstatter`, Fußpunkt **[640, 760]**, PNG 340 × 300.
- Eierladen in **Eiform**: `eierladen`, Fußpunkt **[1900, 760]**, PNG 300 × 340.
- **Nordweg zum Kolosseum:** Weg x 1180..1340, y 0..420; `anker: [1260, 80]`, `ziel: "kolosseum"`,
  `label: "Kolosseum"`, `seite: "oben"`. Auf dem Weg stehen am Kolosseum zwei Speer-Wachen.
- **West-Ausgang offen:** `anker: [60, 900]`, `ziel: ""`,
  `hinweis: "Westtor: offen für spätere Gebiete (Platzhalter)."`, `label: "Westtor"`, `seite: "links"`.
- **Südweg zum Waldsee (Südwesten):** Weg von [560, 980] nach [440, 1440];
  `anker: [480, 1360]`, `ziel: "waldsee"`, `label: "Waldsee"`, `seite: "unten"`.
- **Ost-Ausgang zum Hof (Rückfahrt):** Straße x 2160..2560, y 1080..1280; F150 geparkt bei **[2330, 1260]**
  (Blick nach Osten). `anker: [2500, 1180]`, `ziel: "hof"`, `label: "Hof (Rückfahrt)"`, `art: "f150"`,
  `seite: "rechts"`. Antippen: Truck fährt nach rechts aus dem Bild, dann Wechsel zum Hof.

### 2.3 kolosseum (Kolosseum) – 1600 × 1000

- Arena: Fußpunkt **[800, 560]**, PNG 760 × 480; Dialog `[PLATZHALTER]`.
- Zwei Speer-Wachen: Fußpunkte **[660, 760]** und **[940, 760]** (`res://assets/art/deko/speerwache.png`, 110 × 180).
- Weg vom Südtor: x 720..880, y 800..1000; `anker: [800, 960]`, `ziel: "stadt"`, `label: "Stadt"`,
  `seite: "unten"`.

### 2.4 waldsee (Waldsee) – 1920 × 1080

- See: Mitte [1200, 620] (Wasserfläche ca. 900 × 460); Fluss fließt nach **Südwesten** (Band von [820, 760] nach [180, 1080]).
- Angelplatz (Platzhalter-Aktion): Fußpunkt **[820, 480]**.
- Weg vom Nordosten: x 1620..1780, y 0..180; `anker: [1780, 120]`, `ziel: "stadt"`, `label: "Stadt"`,
  `seite: "rechts"`.

### 2.5 kreuzung (Kreuzung) – 1920 × 1080

- Kreuzung Mitte **[900, 600]**; Fluss vertikal x 1040..1300 über die ganze Höhe (260 px).
- **Brücke:** x 1040..1300, y 500..700 (200 px breit, 260 px lang) – verbindet West/Ost über den Fluss.
- Wege: West (Hof) y 500..700, x 0..1040 · Ost (Waldlichtung) y 500..700, x 1300..1920 ·
  Nord x 820..980, y 0..500 · Süd x 820..980, y 700..1080.
- Ausgänge: `[90, 600]` → `hof` (label "Hof", seite "links") · `[1830, 600]` → `waldlichtung`
  (label "Waldlichtung", seite "rechts") · `[900, 1010]` → `sackgasse` (label "Waldlager", seite "unten") ·
  `[900, 70]` → `ziel: ""`, label "Nordpfad", seite "oben", hinweis "Nordpfad: noch gesperrt (Platzhalter).".

### 2.6 sackgasse (Waldlager) – 1920 × 1080

- **Wegführung von Nordosten nach Südwesten:** Band 160 px breit über [1720, 60] → [1300, 380] → [900, 640] → [320, 980].
- Holzfällerlager: Fußpunkt **[1400, 330]** (PNG 380 × 260).
- Erzmine: Fußpunkt **[980, 600]** (PNG 360 × 260).
- Steinbruch: Fußpunkt **[560, 860]** (PNG 360 × 240).
- Einziger Ausgang: `anker: [1760, 90]`, `ziel: "kreuzung"`, `label: "Kreuzung"`, `seite: "rechts"`.

### 2.7 waldlichtung (Waldlichtung) – 1600 × 1000 (ewige Dämmerung)

- Lichtung Mitte [800, 520]; Runstein: Fußpunkt **[800, 620]** (PNG 160 × 140, Platzhalter-Aktion „Start der Runs“).
- Weg vom Westen: x 0..260, y 740..900; `anker: [90, 820]`, `ziel: "kreuzung"`, `label: "Kreuzung"`,
  `seite: "links"`.
- Farbstimmung: gedämpftes Blau/Violett, warme Laternen-Lichtpunkte (Palette in `stil_leitfaden.md`).

## 3. Datenfelder (siehe `data/schema/schema.md`)

- `data/gebiete.json`: ein Eintrag pro Gebiet mit `groesse_px`, `ausgaenge[]` (`seite`, `ziel`, `label`, `quest`,
  `anker: [x, y]`, `art`: `tor` | `f150`, `hinweis` bei leerem Ziel) und `besonderheiten`.
- `data/gebaeude.json`: `grafik` = `res://assets/art/gebaeude/<id>.png` bzw. `res://assets/art/deko/<id>.png`.
- Spielstand: neues Feld `wege` (Liste aus `instanz_id`, `typ`, `gebiet`, `position`, `rotation`).
- Neue Gebäude-IDs: `holzfaellerlager` (Name „Holzfällerlager“), `erzmine`, `steinbruch`; `ausstatter` heißt
  im Spiel „Ausrüstungsladen“; `speerwache` ist Deko im Gebiet `kolosseum`.

## 4. Platzhalter-Grafiken (1:1 überschreibbar)

Alle Grafiken sind PNG unter `assets/art/` (Ursprung = unten mittig, außer Hintergründe = oben links).
Der Nutzer kann jede Datei später unter **gleichem Namen und gleicher Größe** ersetzen.

| Pfad | Größe (px) | Inhalt (Platzhalter) |
| --- | --- | --- |
| `assets/art/hintergrund/hof.png` | 3200 × 2000 | Wiese, Straße Westen, Wege Osten/Süden, Zaunlinie, Teichandeutung |
| `assets/art/hintergrund/stadt.png` | 2560 × 1440 | Pflaster, Straßen, Wege Nord/West/Süd/Ost |
| `assets/art/hintergrund/kolosseum.png` | 1600 × 1000 | Sandboden, Weg Süden |
| `assets/art/hintergrund/waldsee.png` | 1920 × 1080 | Wiese, See, Fluss, Weg Nordosten |
| `assets/art/hintergrund/kreuzung.png` | 1920 × 1080 | Wiese, Fluss, Brücke, vier Wege |
| `assets/art/hintergrund/sackgasse.png` | 1920 × 1080 | Waldboden, Diagonalweg NO→SW |
| `assets/art/hintergrund/waldlichtung.png` | 1600 × 1000 | Dämmerungswiese, Weg Westen |
| `assets/art/gebaeude/farmhaus.png` | 360 × 280 | Bauernhaus |
| `assets/art/gebaeude/stall.png` | 330 × 290 | Stall |
| `assets/art/gebaeude/lager.png` | 200 × 160 | Lager |
| `assets/art/gebaeude/rathaus.png` | 520 × 420 | Rathaus |
| `assets/art/gebaeude/ausstatter.png` | 340 × 300 | Ausrüstungsladen |
| `assets/art/gebaeude/eierladen.png` | 300 × 340 | Eierladen (Eiform) |
| `assets/art/gebaeude/kolosseum.png` | 760 × 480 | Kolosseum-Arena |
| `assets/art/gebaeude/holzfaellerlager.png` | 380 × 260 | Holzfällerlager |
| `assets/art/gebaeude/erzmine.png` | 360 × 260 | Erzmine |
| `assets/art/gebaeude/steinbruch.png` | 360 × 240 | Steinbruch |
| `assets/art/deko/baum.png` | 230 × 240 | Baum |
| `assets/art/deko/busch.png` | 110 × 60 | Busch |
| `assets/art/deko/blumenbeet.png` | 120 × 64 | Blumenbeet |
| `assets/art/deko/stein.png` | 52 × 40 | Stein |
| `assets/art/deko/heuballen.png` | 108 × 66 | Heuballen |
| `assets/art/deko/zaun.png` | 150 × 70 | Deko-Zaunstück |
| `assets/art/deko/brunnen.png` | 140 × 140 | Brunnen |
| `assets/art/deko/speerwache.png` | 110 × 180 | Speer-Wache |
| `assets/art/deko/runstein.png` | 160 × 140 | Runstein (Lichtung) |
| `assets/art/deko/tor.png` | 160 × 120 | Tor / Wegweiser für Gebietsausgänge (ohne F150) |
| `assets/art/hof/zaun_segment.png` | 192 × 96 | Zaunsegment, **durchsichtig** (Alpha ≤ 0,55) |
| `assets/art/wege/weg_gerade.png` | 96 × 96 | Wegkachel gerade |
| `assets/art/wege/weg_kurve.png` | 96 × 96 | Wegkachel Kurve |
| `assets/art/wege/weg_kreuzung.png` | 96 × 96 | Wegkachel Kreuzung |
| `assets/art/wege/weg_ende.png` | 96 × 96 | Wegkachel Ende |
| `assets/art/fahrzeuge/f150.png` | 260 × 120 | Oranger Pickup („Ford F150“), zeigt nach rechts |
| `assets/art/tiere/katze.png` | 140 × 120 | Katze (Silhouette) |
| `assets/art/tiere/ziege.png` | 150 × 130 | Ziege (Silhouette) |
| `assets/art/tiere/ente.png` | 110 × 100 | Ente (Silhouette) |
| `assets/art/tiere/tier_platzhalter.png` | 120 × 120 | Tier-Platzhalter für alle anderen Arten |
| `assets/art/tiere/schatten.png` | 110 × 36 | Weicher Bodenschatten unter Tieren (halbtransparent) |
| `assets/art/tiere/hinweis_fressen.png` | 48 × 48 | Zustands-Hinweis Fressen |
| `assets/art/tiere/hinweis_schlafen.png` | 48 × 48 | Zustands-Hinweis Schlafen |
| `assets/art/tiere/hinweis_spielen.png` | 48 × 48 | Zustands-Hinweis Spielen |
| `assets/art/tiere/hinweis_arbeiten.png` | 48 × 48 | Zustands-Hinweis Arbeiten |
| `assets/art/accessoires/platzhalter.png` | 72 × 72 | Accessoire-Platzhalter |
| `assets/art/referenz_stil.png` | 1392 × 752 | Stil-Referenz (KI), **nicht im Spiel** |

## 5. Offene Punkte für später

- Endgültige Grafiken (ersetzt der Nutzer 1:1 in `assets/art/`).
- Echte Sounds (Motor-Synthese ist Platzhalter), Musik, Quests, Idle-Produktion, Kämpfe.
