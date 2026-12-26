# Welt-Topologie und Nahtstellen (Farming Fighters)

Stand: 26.12.2026 (Runde 4) · Agent 1 (Lead) · Verbindlich für Welt, UI, Daten, Grafik und Tests.
Gilt zusammen mit [stil_leitfaden.md](stil_leitfaden.md) und [data/schema/schema.md](../data/schema/schema.md).

## 1. Darstellung (für alle Gebiete gleich)

- **Perspektive:** 3/4-Top-Down (klassische Handheld-Farm-Ansicht). Grundriss ist ein **rechtwinkliges Raster**
  (quadratische Kacheln, keine Rauten). Keine Kameradrehung, kein perspektivischer Zoom.
- **Fluchtlinien:** senkrechte Kanten bleiben senkrecht; Tiefe = Y (unten = vorn). Von oben sichtbare Flächen
  nehmen ca. **ein Drittel** der Objekthöhe ein, die Frontseite ca. zwei Drittel. Runde Dinge (Brunnen, Baumkronen,
  Seen) werden als flache Ellipsen gezeichnet. Dächer und Frontfassaden sind gleichzeitig sichtbar; keine Seitenwände.
- **Wege nach Norden:** nie flach gerade nach oben, sondern **geschwungen (S-Kurve)** und nach hinten schmaler
  wirkend (160 px unten, ca. 140–150 px am oberen Rand). Wege nach Süden/Südwesten werden nach vorn breiter.
- **Anker (Ursprung) jedes Objekts:** **Fußpunkt unten mittig** (`position` = Bodenkontakt). Alle Objekte stehen
  in einem Y-sortierten Container: kleineres Y = weiter hinten.
- **Licht:** warme Nachmittagssonne von **schräg oben links** (ca. 10–11 Uhr). Highlights oben links,
  weiche Schatten fallen nach **unten rechts** (Länge ca. 20–25 % der Objekthöhe).
  Sonderfall **Waldlichtung (permanente Dämmerung):** oberes Band y 0..260 zeigt Abendhimmel (Ausnahme zur
  Top-Down-Fläche): Sonne halb am Horizont links, **Mond dominant**, **Sterne sichtbar**; Wiese kühl blau-grün,
  warme Lichtpunkte (Feuer, Laternen).
- **Palette:** wie `assets/art/referenz_stil.png` (nur Referenz für Farben, Perspektive, Licht, Proportionen):
  Wiese `#b7d48a`/`#a3c978`, Wege `#e6d5b0`/`#d4bd92`, Holz `#c98d5f`/`#a86b3d`, Dachziegel `#c8553d`/`#a8432f`,
  Kontur `#4b372b`, Himmel `#dff0e3`/`#bfe0f2` (Waldlichtung gedämpfter).
- **Wegbreiten (Weltpixel):**
  - Straße für den Ford F150 (Hof ↔ Stadt): **200 px**
  - Verbindungswege zwischen Gebieten: **160 px** (Norden 160 → 140–150 px)
  - Hof-Dekorationswege (platzierbare Kacheln): Raster **96 × 96 px**, Kachel = 96 × 96 px
  - Fluss (Kreuzung): **260 px** breit; Brücke **200 px** breit × **260 px** lang
  - Fluss im Waldsee: 180 px an der Seemündung → **340 px** am Südwestrand (perspektivisch breiter)
  - Zaun im Hof: Rechteck x 240..2960, y 760..1640; Zaun-PNG 192 × 96 px, Ursprung unten mittig
- **Kamera:** `Camera2D` mit Clamping auf `0..groesse_px` (Weltgröße). Wischen/Ziehen auf freier Fläche bewegt die
  Kamera (Touch + Maus); Ziehen auf Gebäude/Weg verschiebt das Objekt (Kamera bleibt stehen). Das HUD liegt fest
  im `CanvasLayer` (1280×720) und scrollt nicht mit. Startfokus je Gebiet: `kamera_start` in `data/gebiete.json`
  (z. B. Hof `[900, 1100]`, Stadt `[1600, 900]`), sonst Gebietsmitte.
- **Zurück-Taste (Android) / Escape (Desktop):** schließt zuerst ein offenes Panel; sonst vom aktuellen Gebiet
  zurück in den **Hof** (nie beenden). Im Hof selbst passiert nichts.
- **Grafik:** ausschließlich `Sprite2D` mit PNG-Platzhaltern aus `assets/art/...` (siehe Abschnitt 4). Keine
  `Polygon2D`-Kunstwerke, keine `_draw()`-Grafiken für Gebäude, Tiere, Wege oder Deko.

## 2. Gebiete und Verbindungen

```
                         [ Kolosseum ]  (Norden der Stadt, gesperrt bis Waldsee besucht)
                              |
                         Nordweg (S-Kurve, Speer-Wachen)
                              |
[ Unbenanntes Land ] - [ STADT ] ----(F150, Osten)---- [ HOF ] ----(Osten)---- [ KREUZUNG ] ----(Osten)---- [ WALDLICHTUNG ]
        (Westen)            |                            |                         |  |  |                 (Dämmerung, Lagerfeuer,
                       (Südwesten)                  (Süden, freier             Nord  Süd  West-Ost            2 Schilder, Runs 4:00)
                            |                        Platzhalterweg)             |    |
                     [ Waldsee ]                                            [ NORDPFAD ] [ RESSOURCENLAGER ]
                  (Wald, See, Teich, Fluss)                (Platzhalter)   (Holzfällerlager, Erzmine, Steinbruch)
```

| ID | Name | Größe (px) | Rolle |
| --- | --- | --- | --- |
| `hof` | Hof | 3200 × 2000 | Startgebiet, groß, scrollbar, Zaun, Wege platzieren, F150 nach Westen |
| `stadt` | Stadt | **3200 × 1800** | deutlich größer als ein Screen, scrollbar; Rathaus mittig; Ausrüstungsladen, Eierladen (Eiform); Nordweg (gesperrt), Westweg, Südwestweg, Oststraße |
| `kolosseum` | Kolosseum | 1600 × 1000 | Arena, Weg mit zwei Speer-Wachen; von Stadt nur über freigegebenes Nordtor |
| `waldsee` | Waldsee | **2400 × 1400** | Waldgebiet: großer See, Teich, Fluss nach Südwesten; kein Brunnen |
| `westland` | Unbenanntes Land | 1920 × 1080 | begehbarer Platzhalter-Bereich westlich der Stadt |
| `kreuzung` | Kreuzung | 1920 × 1080 | Wald-Kreuzung: kleiner Fluss, begehbare Brücke; Wege nach Norden (Nordpfad), Süden (Ressourcenlager), Osten (Waldlichtung), Westen (Hof) |
| `nordpfad` | Nordpfad | 1920 × 1080 | begehbarer Nordweg (Wald, Platzhalter-Lichtung) |
| `sackgasse` | Ressourcenlager | 1920 × 1080 | Endgebiet ohne Weiterweg: Holzfällerlager (links), Erzmine (Mitte oben), Steinbruch (unten rechts) – drei Sammel-Spots |
| `waldlichtung` | Waldlichtung | 1600 × 1000 | permanente Dämmerung (Sonne tief, Mond dominant, Sterne); Lagerfeuer, Schild Guide, Schild Run; Auto-Battler-Runs (4 min) |

### 2.1 hof (Hof) – 3200 × 2000

- **Zaun:** Rechteck x 240..2960, y 760..1640 (durchsichtig, Alpha ≤ 0,55; verdeckt die Szene nicht).
- **Tiere laufen frei:** Rect2(300, 800, 2600, 780) – innerhalb des Zauns; sie brechen nicht aus.
- **Straße Westen (Hof ↔ Stadt):** Rechteck x 0..240, y 1060..1260 (200 px breit, waagerecht).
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
- **Kein eingebrannter Start-Schmuck** an Tieren; keine Standard-Accessoires. **Vier Accessoire-Slots** (Runde 5): Kopf, Hals, Rücken, Pfote; Accessoires nur als PNG-Platzhalter (`assets/art/accessoires/platzhalter.png`).
- **Platzierbare Wege:** 96-px-Raster im Bereich x 288..2912, y 808..1592 (innerhalb des Zauns). Genutzt wird
  das ganze Kachelraster x 288..2784, y 808..1576 (26 × 8 Kacheln à 96 px; Kachel-Mittelpunkt = 288+96k+48).
  Gespeichert wird der **Kachel-Mittelpunkt** in `position`. Typen: `gerade`, `kurve`, `kreuzung`, `ende`;
  `rotation` 0..3 = 90-Grad-Schritte im Uhrzeigersinn. PNG-Orientierung bei Rotation 0: `weg_gerade` = Anschluss
  oben und unten, `weg_kurve` = Anschluss oben und rechts, `weg_kreuzung` = alle vier, `weg_ende` = Anschluss oben
  (Abschluss unten).

### 2.2 stadt (Stadt) – 3200 × 1800 (deutlich größer als ein Screen, scrollbar)

- **Rathaus (Ankerpunkt, relativ mittig):** Fußpunkt **[1600, 1020]**, PNG 520 × 420, Dialog „Rathaus“.
- **Ausrüstungsladen:** `ausstatter`, Fußpunkt **[880, 1180]**, PNG 340 × 300 (links unterhalb des Rathauses).
- **Eierladen in Eiform:** `eierladen`, Fußpunkt **[2330, 1180]**, PNG 300 × 340 (rechts unterhalb des Rathauses).
- **Platz/Pflaster:** helle Pflasterfläche (Ellipse) um das Rathaus, Mitte [1600, 1080], ca. 2000 × 1120 px.
- **Oststraße zum Hof (F150-Rückfahrt nach rechts):** Straße x 2550..3200, y 1360..1560 (200 px breit, waagerecht,
  gleiche Breite und Richtung wie die Hof-Weststraße).
  - F150 geparkt bei **[2960, 1540]** (Blick nach Osten). `anker: [3140, 1460]`, `ziel: "hof"`,
    `label: "Hof (Rückfahrt)"`, `art: "f150"`, `seite: "rechts"`. Tipp: Truck fährt nach rechts aus dem Bild
    (x bis 3520), dann Wechsel zum Hof.
- **Westweg (offen) → Unbenanntes Land:** Straße x 0..700, y 880..1040 (160 px breit, waagerecht; gleiche Höhe
  wie der Westland-Ostweg). `anker: [70, 960]`, `ziel: "westland"`, `label: "Unbenanntes Land"`, `art: "tor"`,
  `seite: "links"`.
  Tor-Sprite (`deko/tor.png`) am Anker.
- **Südwestweg → Waldsee:** geschwungener Weg 160 px breit: [1220, 1280] → [1140, 1460] → [1000, 1620] → [860, 1800];
  wird nach vorn (Süden) leicht breiter (160 → 180 px). `anker: [880, 1720]`, `ziel: "waldsee"`,
  `label: "Waldsee"`, `art: "tor"`, `seite: "unten"`.
- **Nordweg → Kolosseum (gewunden, anfangs gesperrt):**
  - Verlauf (Mitte, 160 px breit, am oberen Rand ca. 145 px): [1540, 700] → [1530, 600] → [1420, 500] →
    [1410, 400] → [1480, 300] → [1490, 200] → [1460, 120]. **S-Kurve, nicht flach gerade.**
  - **Kolosseum im Hintergrund klein sichtbar:** Sprite `deko/kolosseum_fern.png` (320 × 190) bei Fußpunkt
    **[1740, 330]**, hinter dem Nordweg (y = 330).
  - **Tor oben:** `anker: [1460, 100]`, `ziel: "kolosseum"`, `label: "Kolosseum"`, `art: "tor"`, `seite: "oben"`,
    `sperre: "waldsee_besucht"`,
    `hinweis_gesperrt: "Die Wachen kreuzen die Speere. Erst den Waldsee im Süden erkunden."`
  - **Wachen mit gekreuzten Speeren (gesperrt):** Sprite `deko/wachen_gekreuzt.png` (240 × 190) auf dem Weg bei
    Fußpunkt **[1435, 430]**. Tipp auf die Wachen oder das Tor → **ein kurzer Hinweis** (ein Satz, keine Textwand):
    Dialog „Wachen am Nordweg“ mit `hinweis_gesperrt`. Kein Gebietswechsel.
  - **Freigegeben (nach `waldsee_besucht`):** `wachen_gekreuzt.png` ausgeblendet, stattdessen zwei
    `deko/speerwache.png` (110 × 180) seitlich des Weges bei **[1265, 430]** und **[1555, 430]**; Tor antippbar →
    `gebiet_wechseln("kolosseum")`.
- **Standard-Deko Stadt (wenn leer):** baum [360, 620] · baum [2820, 620] · busch [520, 760] · busch [2660, 820] ·
  blumenbeet [1280, 880] · blumenbeet [1920, 880].
- **Kamera-Start:** `[1600, 900]`.

### 2.3 kolosseum (Kolosseum) – 1600 × 1000

- Arena: Fußpunkt **[800, 560]**, PNG 760 × 480; Dialog `[PLATZHALTER]`.
- Zwei Speer-Wachen: Fußpunkte **[660, 760]** und **[940, 760]** (`res://assets/art/deko/speerwache.png`, 110 × 180).
- Weg vom Südtor: x 720..880, y 800..1000 (160 px); `anker: [800, 960]`, `ziel: "stadt"`, `label: "Stadt"`,
  `seite: "unten"`.
- Erreichbar nur über das Nordtor der Stadt (Sperre `waldsee_besucht`; siehe 2.2).

### 2.4 waldsee (Waldsee) – 2400 × 1400 (Waldgebiet: großer See, Teich, Fluss; **kein Brunnen**)

- **Großer See:** Zentrum [1020, 860], Wasser-Ellipse ca. 1180 × 620 (rx 590, ry 310) mit Sandufer.
- **Teich (klein, separat):** Zentrum [1970, 940], Ellipse ca. 380 × 210 (rx 190, ry 105), mit Schilf.
- **Fluss:** fließt vom Südwestrand des Sees nach **Südwesten** aus dem Bild: Band 180 px an der Seemündung,
  nach vorn breiter werdend auf **340 px** am Südwestrand; Mitte: [560, 1080] → [380, 1200] → [160, 1340] → [−60, 1440].
- **Weg vom Nordosten (von der Stadt):** geschwungen, 160 px breit: [2160, 40] → [1940, 180] → [1780, 340] →
  [1650, 500] → [1470, 640] (endet am Ostufer).
  `anker: [2220, 80]`, `ziel: "stadt"`, `label: "Stadt"`, `art: "tor"`, `seite: "rechts"`.
- **Angelplatz (statt Brunnen):** Sprite `deko/angelplatz.png` (140 × 80) am Nordufer, Fußpunkt **[1120, 520]**;
  Tipp öffnet den kurzen Dialog „Angelplatz“ (`[PLATZHALTER]`). **Kein Brunnen-Sprite und keine Brunnen-Aktion.**
- **Standard-Deko Wald (Tannen/Bäume, Fußpunkte):** tanne [260, 360] · tanne [560, 250] · tanne [900, 180] ·
  tanne [1240, 160] · tanne [1560, 130] · tanne [2240, 260] · tanne [2120, 440] · tanne [2260, 760] ·
  tanne [1700, 1160] · tanne [2180, 1200] · tanne [1420, 1260] · tanne [470, 560] · tanne [760, 400] ·
  baum [240, 520] · busch [1360, 560] · busch [2250, 900].
- **Kamera-Start:** `[1150, 760]`.

### 2.5 westland (Unbenanntes Land) – 1920 × 1080 (begehbarer Platzhalter)

- Offene Wiese mit sanften Hügeln am Horizont (gleiche 3/4-Perspektive und Lichtrichtung wie alle Gebiete).
- **Weg von Osten (von der Stadt):** waagerecht y 880..1040 (160 px breit, Mitte 960; gleiche Höhe wie der
  Stadt-Westweg), von x 1920 bis x 1080; endet bei [1072, 960] in einer runden Platzhalter-Endung (kein Tor,
  kein Brunnen). `anker: [1840, 960]`, `ziel: "stadt"`, `label: "Stadt"`, `art: "tor"`, `seite: "rechts"`.
- **Standard-Deko (Platzhalter):** baum [420, 520] · baum [760, 380] · baum [1500, 520] · busch [1240, 800] ·
  busch [560, 920] · stein [860, 820] · blumenbeet [1180, 700].
- **Kamera-Start:** `[1200, 760]`.
- Der Bereich ist absichtlich **unbenannt** („Unbenanntes Land“) und dient als begehbarer Platzhalter.

### 2.6 kreuzung (Wald-Kreuzung) – 1920 × 1080

- Kreuzung Mitte **[900, 600]**; **kleiner Fluss** vertikal x 1100..1280 (180 px) über die ganze Höhe.
- **Begehbare Brücke:** Holzbrücke `deko/bruecke.png` (260 × 200) bei Fußpunkt **[1190, 700]**, überspannt den Fluss
  (x 1060..1320, y 500..700). West- und Ostweg gehen nahtlos in die Brücke über; kein Tor, keine Sperre.
- **Wege (3/4, klar lesbar):** West (Hof) y 500..700, x 0..1100 · Ost (Waldlichtung) y 500..700, x 1280..1920 ·
  Nord (Nordpfad) x 820..980, y 0..500 · Süd (Ressourcenlager) x 820..980, y 700..1080.
- **Ausgänge:** `[90, 600]` → `hof` (label "Hof", seite "links") · `[1830, 600]` → `waldlichtung`
  (label "Waldlichtung", seite "rechts") · `[900, 1010]` → `sackgasse` (label "Ressourcenlager", seite "unten") ·
  `[900, 70]` → `nordpfad` (label "Nordpfad", seite "oben"). Alle `art: "tor"`, keine Sperre, kein leerer Ziel-Hinweis.
- **Standard-Deko (Wald, Fußpunkte):** tanne [220, 200] · tanne [520, 170] · tanne [700, 150] · tanne [1420, 180] ·
  tanne [1720, 200] · tanne [260, 900] · tanne [600, 930] · tanne [1420, 930] · tanne [1740, 880] ·
  baum [260, 470] · baum [1660, 470] · busch [600, 780] · busch [1420, 780] · busch [1020, 880] · busch [1000, 300].
- **Kamera-Start:** `[900, 560]`.

### 2.7 sackgasse (Ressourcenlager) – 1920 × 1080 (Endgebiet ohne Weiterweg)

- **Wegführung von Nordosten nach Südwesten (nahtlos von der Kreuzung):** Band 160 px breit über
  [1790, −20] → [1460, 280] → [1120, 540] → [800, 800] → [440, 1040]. Der Weg erreicht die Nordkante (y = 0)
  bei x ≈ 1745..1905 (160 px, gleiche Farbe/Rand wie der Kreuzung-Südweg). **Norden = oben (kleineres y)** – in
  Skript und Szene gleich dokumentiert.
- **Drei Sammel-Spots (Fußpunkte):**
  - **Holzfällerlager (links):** [420, 560] (PNG 380 × 260) → Ressource `holz`
  - **Erzmine (Mitte oben):** [1120, 270] (PNG 360 × 260) → Ressource `erz`
  - **Steinbruch (unten rechts):** [1560, 880] (PNG 360 × 240) → Ressource `stein`
- **Einziger Ausgang:** `anker: [1790, 70]`, `ziel: "kreuzung"`, `label: "Kreuzung"`, `seite: "rechts"`, `art: "tor"`.
- **Standard-Deko:** tanne [140, 280] · tanne [720, 220] · tanne [1760, 360] · tanne [240, 820] · tanne [1180, 720] ·
  baum [1700, 640] · busch [700, 520] · busch [1300, 860] · stein [1000, 920].
- **Interaktion:** Tipp auf einen Spot öffnet das kompakte **Sammel-Panel** (Tierauswahl, max. 2 Tiere je Spot;
  jedes Tier sammelt nur an einem Ort). In-World-Text nur Spot-Name + kleine Zeile „x/2 Tiere“. Erträge laut
  `data/runs.json` (Holz 2,0/min·Tier, Erz 1,5/min·Tier, Stein 2,0/min·Tier); automatische Gutschrift im Spiel
  (Main, 1-s-Schritte), Zuordnung im Spielstand `sammelplaetze`.
- **Kamera-Start:** `[1000, 540]` (so liegt das Label „Holzfällerlager“ frei unter der HUD-Leiste).

### 2.8 waldlichtung (Waldlichtung) – 1600 × 1000 (permanente Dämmerung)

- **Himmel:** oberes Band y 0..260 als Abendhimmel (Ausnahme zur Top-Down-Fläche): oben Indigo/Violett, Horizont
  links warm orange; **Sonne** halb am Horizont links [300, 250] (r ≈ 40, warmes Glühen); **Mond dominant**
  [1120, 100] (r ≈ 62, hell mit Glühen); **Sterne sichtbar** (viele kleine helle Punkte, einige größere); dunkle
  Wald-/Hügel-Silhouette am Horizont.
- Wiese gedämpft blau-grün; Weg vom Westen x 0..260, y 740..900; `anker: [90, 820]`, `ziel: "kreuzung"`,
  `label: "Kreuzung"`, `seite: "links"`, `art: "tor"`.
- **Lagerfeuer:** `deko/lagerfeuer.png` (140 × 120) Fußpunkt **[800, 560]**; Tipp → kurzer Hinweis
  „Lagerfeuer: Wärmt die Gruppe. Runs startest du am Schild ‚Run‘.“ (kein Run-Start).
- **Schild 1 (Guide/Leaderboard):** `deko/schild_guide.png` (150 × 170) Fußpunkt **[560, 640]**; Label „Guide“
  darüber. Tipp → kompaktes Guide-Panel: Mechanik-Übersicht in max. 4 kurzen Zeilen + Fortschrittsstand
  (Gebiete besucht x/9, Tiere, Runs, bester Run: Runde/Punkte).
- **Schild 2 (Run-Setup):** `deko/schild_run.png` (150 × 170) Fußpunkt **[1040, 640]**; Label „Run“ darüber.
  Tipp → kompaktes Run-Setup-Panel: Tierauswahl (max. 5 Tiere, Toggle), Gebietswahl (3 Optionen aus
  `data/runs.json`: Waldlichtung, Wald-Kreuzung, Ressourcenlager), Knopf „Run starten (4:00)“.
- **Test-Run (Auto-Battler):** **4 Minuten = 240 Sekunden** (Abweichung zum früheren 3-Minuten-Scope ist in
  Plan, Design-Doku und Tests aktualisiert), Rundentakt alle 3 s (80 Takte = 4:00), `runde` = Gegner-Nummer
  (Miniboss jeder 5., Boss jeder 10. Gegner);
  Team-HP/Schaden aus `data/tiere.json` (`kampf.basis_leben`, `kampf.basis_angriff`); Beute/Punkte je Gebiet
  (Faktoren in `data/runs.json`); Anzeige: Timer, Runde, Team-HP, Gegner, kurzes Log; Ende bei Zeit abgelaufen
  oder Team besiegt; Ergebnis-Panel mit Beute; Gutschrift über `GameState.beute_gutschreiben` und
  `GameState.run_eintragen`. Schnittstellen: `docs/schnittstellen_runs.md`.
- **Runstein** wird nicht mehr platziert (Platzhalter `deko/runstein.png` bleibt ungenutzt).
- **Standard-Deko:** tanne [260, 420] · tanne [1340, 420] · tanne [300, 760] · tanne [1280, 760] · baum [180, 300] ·
  baum [1420, 300] · busch [1160, 880] · busch [480, 880].
- **Kamera-Start:** `[800, 360]` (so ist das Himmelband y 0..260 mit Sonne, Mond und Sternen im Bild).

### 2.9 nordpfad (Nordpfad) – 1920 × 1080 (begehbarer Nordweg, Platzhalter)

- Waldweg von Süden (Kreuzung): x 820..980, y 1080..620, dann Bogen nach Westen [880, 520] → [760, 420] → [620, 360],
  endet auf einer kleinen Lichtung [560, 380]; 160 px breit.
- Platzhalter-Schild `deko/tor.png` bei **[520, 430]** mit Aktion (Dialog „[PLATZHALTER] Nordpfad: Hier geht der Weg
  später weiter.“).
- **Ausgang:** `seite: "unten"`, `anker: [900, 1010]`, `ziel: "kreuzung"`, `label: "Kreuzung"`, `art: "tor"`.
- **Standard-Deko:** tanne [200, 260] · tanne [460, 180] · tanne [1300, 220] · tanne [1600, 260] · tanne [1760, 520] ·
  tanne [1400, 760] · tanne [160, 760] · tanne [420, 860] · tanne [1380, 900] · baum [1080, 420] · baum [1540, 620] ·
  busch [640, 700] · busch [1120, 880].
- **Kamera-Start:** `[900, 600]`.

## 3. Datenfelder (siehe `data/schema/schema.md`)

- `data/gebiete.json`: ein Eintrag pro Gebiet (8) mit `groesse_px`, `kamera_start`, `ausgaenge[]` (`seite`, `ziel`,
  `label`, `quest`, `anker: [x, y]`, `art`: `tor` | `f150`, `hinweis` bei leerem Ziel) und `besonderheiten`.
- **Neu (Runde 3) in `ausgaenge[]`:** `sperre` (Name eines Fortschritts-Schlüssels, `""` = offen; aktuell
  `"waldsee_besucht"` am Stadt-Nordtor) und `hinweis_gesperrt` (kurzer Satz für den Hinweis bei gesperrtem Tor).
- **Neu im Spielstand:** `fortschritt` (Dictionary, Standard `{"waldsee_besucht": false}`). `gebiet_wechseln("waldsee")`
  setzt `waldsee_besucht = true`; `GameState.fortschritt_erfuellt(schluessel)` prüft es.
- `data/gebaeude.json`: `grafik` = `res://assets/art/gebaeude/<id>.png` bzw. `res://assets/art/deko/<id>.png`.
- Spielstand: Feld `wege` (Liste aus `instanz_id`, `typ`, `gebiet`, `position`, `rotation`).
- **Neu (Runde 4):** `data/runs.json` (Run- und Sammel-Konfiguration: `dauer_sekunden: 240`, `max_tiere: 5`,
  `runden_sekunden: 3.0`, `miniboss_alle: 5`, `boss_alle: 10`, `gebiete[]` mit `beute_faktor`/`punkte_faktor`,
  `sammelplaetze` {spot: {name, ressource, ertrag_pro_tier_minute}}).
- **Neu im Spielstand (Runde 4):** `runs` {gesamt, beste_runde, beste_punkte}, `sammelplaetze` {holzfaellerlager: [],
  erzmine: [], steinbruch: []} (max. 2 Tiere je Spot, jedes Tier nur an einem Ort), `gebiete_besucht` (Liste der
  besuchten Gebiets-IDs für den Guide-Fortschritt).
- **Neue Deko-IDs (Runde 4):** `bruecke` (kreuzung), `lagerfeuer`, `schild_guide`, `schild_run` (waldlichtung);
  `runstein` bleibt als Eintrag, wird aber nicht mehr platziert. Gebiet `nordpfad` neu (9 Gebiete insgesamt).
- Gebäude-IDs: `holzfaellerlager`, `erzmine`, `steinbruch`, `speerwache`, `runstein`, `brunnen` (nur Hof),
  `ausstatter` (Name „Ausrüstungsladen“). **Neu:** `kolosseum_fern` (Deko, stadt), `wachen_gekreuzt` (Deko, stadt),
  `angelplatz` (Deko, waldsee), `tanne` (Deko; Hof/Waldsee/Westland).

## 4. Platzhalter-Grafiken (1:1 überschreibbar)

Alle Grafiken sind PNG unter `assets/art/` (Ursprung = unten mittig, außer Hintergründe = oben links).
Der Nutzer kann jede Datei später unter **gleichem Namen und gleicher Größe** ersetzen.

| Pfad | Größe (px) | Inhalt (Platzhalter) |
| --- | --- | --- |
| `assets/art/hintergrund/hof.png` | 3200 × 2000 | Wiese, Straße Westen, Wege Osten/Süden, Zaunlinie, Teichandeutung |
| `assets/art/hintergrund/stadt.png` | **3200 × 1800** | Pflaster/Plaza um Rathaus, Oststraße, Westweg, geschwungener Nordweg (S-Kurve), Südwestweg |
| `assets/art/hintergrund/kolosseum.png` | 1600 × 1000 | Sandboden, Weg Süden |
| `assets/art/hintergrund/waldsee.png` | **2400 × 1400** | Waldboden, großer See, Teich, Fluss nach Südwesten, Weg Nordosten |
| `assets/art/hintergrund/westland.png` | **1920 × 1080** | Offene Wiese mit Hügeln, Weg von Osten (y 880..1040) mit runder Endung |
| `assets/art/hintergrund/kreuzung.png` | 1920 × 1080 | Wald-Kreuzung: kleiner Fluss (x 1100..1280), Brückendeck, vier Wege |
| `assets/art/hintergrund/sackgasse.png` | 1920 × 1080 | Waldboden, Diagonalweg NO→SW (Nordkante x ≈ 1745..1905) |
| `assets/art/hintergrund/waldlichtung.png` | 1600 × 1000 | Abendhimmel (Sonne links, Mond dominant, Sterne), gedämpfte Wiese, Weg Westen |
| `assets/art/hintergrund/nordpfad.png` | **1920 × 1080** | Waldweg von Süden nach Nordwesten zur kleinen Lichtung |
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
| `assets/art/deko/tanne.png` | **200 × 260** | Tanne (Wald) |
| `assets/art/deko/busch.png` | 110 × 60 | Busch |
| `assets/art/deko/blumenbeet.png` | 120 × 64 | Blumenbeet |
| `assets/art/deko/stein.png` | 52 × 40 | Stein |
| `assets/art/deko/heuballen.png` | 108 × 66 | Heuballen |
| `assets/art/deko/zaun.png` | 150 × 70 | Deko-Zaunstück |
| `assets/art/deko/brunnen.png` | 140 × 140 | Brunnen (nur Hof/Kreuzung-Deko, **nicht** im Waldsee) |
| `assets/art/deko/speerwache.png` | 110 × 180 | Speer-Wache (Kolosseum; Stadt offen) |
| `assets/art/deko/wachen_gekreuzt.png` | **240 × 190** | Zwei Wachen mit gekreuzten Speeren (Stadt-Nordweg, gesperrt) |
| `assets/art/deko/kolosseum_fern.png` | **320 × 190** | Kolosseum klein am Horizont (Stadt, Hintergrund) |
| `assets/art/deko/runstein.png` | 160 × 140 | Runstein (Lichtung) |
| `assets/art/deko/tor.png` | 160 × 120 | Tor / Wegweiser für Gebietsausgänge (ohne F150) |
| `assets/art/deko/angelplatz.png` | **140 × 80** | Angelplatz am See (Steg/Angelpose) – ersetzt den Brunnen im Waldsee |
| `assets/art/deko/bruecke.png` | **260 × 200** | Begehbare Holzbrücke (Planken, Geländer, Pfosten) über den Fluss |
| `assets/art/deko/lagerfeuer.png` | **140 × 120** | Lagerfeuer (Steinring, Scheite, Flamme, warmes Glühen) |
| `assets/art/deko/schild_guide.png` | **150 × 170** | Schild „Guide“ (Buch-/Stern-Symbol) |
| `assets/art/deko/schild_run.png` | **150 × 170** | Schild „Run“ (gekreuzte Klingen/Flagge) |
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

## 5. Nahtstellen-Check (Übergänge ohne Perspektiv-Bruch)

| Übergang | Stadt | Nachbargebiet | Regel |
| --- | --- | --- | --- |
| Stadt ↔ Hof | Oststraße x 2550..3200, y 1360..1560 (200 px, waagerecht), F150 bei [2960, 1540], Anker [3140, 1460] | Hof Weststraße x 0..240, y 1060..1260 (200 px, waagerecht), F150 bei [150, 1200] | gleiche Breite, waagerecht, F150 fährt rechts raus / links rein |
| Stadt ↔ Kolosseum (Nord) | Nordweg S-Kurve oben bei x ≈ 1460, y 120, 160 → 145 px, Anker [1460, 100]; Wachen [1435, 430]; Kolosseum fern [1740, 330] | Kolosseum Südweg x 720..880, y 800..1000 (160 px, senkrecht), Anker [800, 960] | Weg endet oben mittig, Ziel liegt nördlich; gesperrt bis `waldsee_besucht` |
| Stadt ↔ Westland | Westweg x 0..700, y 880..1040 (160 px, waagerecht), Anker [70, 960] | Westland Ostweg y 880..1040 (160 px, waagerecht), Anker [1840, 960] | gleiche Breite, gleiche Höhe (Mitte 960), waagerecht, offen |
| Stadt ↔ Waldsee (Südwest) | Südwestweg [1220, 1280] → [860, 1800], 160 → 180 px, Anker [880, 1720] | Waldsee Nordostweg [2160, 40] → [1470, 640], 160 px, Anker [2220, 80] | beide diagonal von NO nach SW, 160 px am Rand |
| Hof ↔ Kreuzung | Hof Ostweg y 1000..1160, Anker [3030, 1080] | Kreuzung Westweg y 500..700, Anker [90, 600] | waagerecht, 160 px |
| Kreuzung ↔ Ressourcenlager | Kreuzung Südweg x 820..980 (160 px, senkrecht), Anker [900, 1010] | Ressourcenlager Nordostweg 160 px, erreicht die Nordkante bei x ≈ 1745..1905, Anker [1790, 70] | gleiche Breite/Farbe; Richtung Süd → Südwest; nahtlos |
| Kreuzung ↔ Nordpfad | Kreuzung Nordweg x 820..980, Anker [900, 70] | Nordpfad Südweg x 820..980, Anker [900, 1010] | 160 px, senkrecht, oben/unten |
| Kreuzung ↔ Waldlichtung | Kreuzung Ostweg y 500..700, Anker [1830, 600] | Waldlichtung Westweg y 740..900, Anker [90, 820] | waagerecht, 160 px |
| Hof ↔ Stadt (F150) | siehe oben | siehe oben | nur per Truck, Hin- und Rückfahrt |

## 6. Offene Punkte für später

- Endgültige Grafiken (ersetzt der Nutzer 1:1 in `assets/art/`).
- Echte Sounds (Motor-Synthese ist Platzhalter), Musik, Quests, Idle-Produktion, Kämpfe.
- Kolosseum-Kampfbetrieb und Freischalt-Quest (aktuell reicht der Besuch des Waldsees).
- Namensfindung und Ausbau des „Unbenannten Landes“.


## 7. Runde 5 – Einstellungen/Tutorials, vier Slots, Final-Audit

- **Einstellungen-Panel** (HUD-Knopf „Einstellungen“ oben rechts, `scenes/ui/einstellungen_panel.gd`, modal): Bereich „Tutorials“ mit zwei Reitern (Gebiete, Mechaniken) und je einem Slot pro Gebiet/Mechanik; Inhalt aus `data/tutorials.json` (Abschnitt 12 in `data/schema/schema.md`). Gebündelter Eintrag „Ressourcen sammeln“ für Holzfällerlager, Erzmine, Steinbruch (Raten wie `data/runs.json`).
- **Minimaler Text in der Spielwelt:** Welt-Dialoge sind ein kurzer Satz; Erklärungen stehen im Einstellungen-Panel unter Tutorials.
- **Ausrüstung:** vier Slots `kopf`, `hals`, `ruecken`, `pfote`; alte Spielstände mit drei Slots werden beim Laden migriert (`hals: ""`). Keine Default-Accessoires, keine Rigs, keine Polygon-Grafik.
- **Final-Audit (Runde 5):** Grafik-Pipeline (nur Sprite2D + PNG), Übergänge (Pixelproben), Licht-/Weg-Kontinuität und 3/4-Perspektive über alle 9 Gebiete geprüft; Bericht `tests/REVIEW.md` oben („Morgen-Bericht“).
