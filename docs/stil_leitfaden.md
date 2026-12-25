# Stil-Leitfaden – Farming Fighters (Vektor-Comic)

Stand: 25.12.2026 · Agent 2 · Referenz: der Hof-Stiltest
(`assets/art/stiltest/stiltest.tscn`, Vorschaubild `assets/art/stiltest/stiltest_vorschau.png`).

**Leitbild:** Comicartig, glatte Linien, warme Farben, detailreich, freundlich. **Keine Pixel-Optik.**
Keine KI-Bilder und keine fremden Assets im Spiel: Tiere und Welt sind Vektor-Comic, direkt in Godot
gezeichnet (`Polygon2D`, `Line2D`, `_draw()` mit `draw_colored_polygon`/`draw_polyline(..., true)`).

## 1. Perspektive (3/4-Top-Down)

- Feste erhöhte Schrägansicht ohne Kameradrehung, wie alte Handheld-Farmspiele.
- **Gebäude zeigen immer Dachfläche UND Frontfassade.** Die Dachfläche ist ca. 40–50 % der Gebäudehöhe,
  die Front steht 1:1 senkrecht darunter. Keine Seitenwände, keine reine Flachfront.
- **Runde Dinge sind flache Ellipsen:** Höhe ≈ 0,35–0,5 × Breite (z. B. Teich 236×120, Schatten, Köpfe).
- **Fußpunkt-Prinzip:** Der Ursprung jedes Objekts ist der Bodenkontakt in der Mitte (Node-Position).
  Alle Objekte stehen in einem Y-sortierten Container (`y_sort_enabled = true`), damit sich Tiere, Gebäude,
  Zäune und Bäume nach Tiefe (y) verdecken.
- Boden, Wege, Teich und die Hecke am oberen Rand liegen in einer eigenen Hintergrund-Ebene darunter.
- Jedes Objekt hat eine weiche Schattenellipse am Fußpunkt (unten rechts versetzt).

## 2. Linien & Konturen

| Einsatz | Farbe | Breite |
| --- | --- | --- |
| Standard-Kontur (Gebäude, Tiere, Deko) | `#4A2E22` | 3,0–3,8 px (Standard 3,4) |
| Kleine Details (Fenstersprossen, Risse, Mund, Schnurrhaare) | `#4A2E22` | 1,6–2,4 px |
| Pflanzenkontur (Bäume, Hecke, Blätter) | `#2E4B24` / `#35512A` | 2,8–3,4 px |
| Innenlinien (Planken, Ziegel, Fellstriche) | dunklere Variante der Flächenfarbe | 1,8–2,8 px |

- Immer glatte, runde Linien (Antialiasing an, runde Enden und Ecken). Keine harten schwarzen Konturen.
- Kontur immer dunkler und wärmer als die Füllfarbe, nie reines Schwarz (Ausnahme: Augenpupille `#2F1B12`).
- Flächen sind einfarbig mit maximal 1–2 weichen Licht-/Schattenflächen (kein Farbrauschen, keine Verläufe auf Objekten).

## 3. Licht & Schatten

- **Sonne von links oben.** Highlights sitzen oben links, Schatten unten rechts.
- Highlights: weiße Ellipsen mit 20–30 % Deckkraft (Bsp. Dachfirst, Krone, Fenster, Glocke).
- Eigenschatten: dunkle Ellipsen/Bänder mit 8–16 % Deckkraft in Warmbraun.
- Schlagschatten: `zeichne_schatten()` – 4 ineinanderliegende Ellipsen in `#2B1C12` (je 7,5 % Deckkraft),
  unten rechts versetzt (Deko ca. +6 px, Tiere/Gebäude ca. +10–16 px).
- Rauch, Dampf, Wolken: weiße Ellipsen mit abnehmender Deckkraft (60 → 20 %).

## 4. Palette (Hex)

### Welt
| Element | Farben |
| --- | --- |
| Wiese | `#ADCF71` (oben) → `#7CB055` (unten) |
| Licht-/Schattenflecken | `#FFF280` 9–11 %, `#29401F` 6–8 % |
| Grasbüschel | `#385F2E` ca. 55 % |
| Hecke | `#3D7437`, `#569647`, `#7FBD60`, Kontur `#2E4B24` |
| Weg | `#E7CF9B`, Rand `#A8845A`, Mitte hell 22 % |
| Kopfstein | `#F3E2B7` / `#E9D4A4`, Rand `#9C7A52` |
| Teich | Ufer `#E3CA96`, Wasser `#63B4D8`, hell `#A6DBEE`, Kontur `#2F6F8F` |
| Seerose | `#5CA552`, Blüte `#F7A8BF`, Mitte `#F2C14E` |

### Gebäude
| Element | Farben |
| --- | --- |
| Farmhaus | Wand `#F7E6C0`, Gebälk `#7A4A2C`, Tür `#9C5A32`, Rahmen `#FFF2D8`, Glas `#9ED2E4`, Kasten `#8A5432` |
| Farmhaus-Dach | Dach `#D96A40`, Ziegel `#A9442A`, Traufe/First `#EE8C65`/`#F0A27D`, Schornstein `#A9553C` |
| Stall | Wand `#B06A3E`, Planken `#8A4E2B`, Pfosten `#7A4A2C`, Tor `#8F4D28`, Kreuz `#6B3719`, Rahmen `#F6EAD0` |
| Stall-Dach | Dach `#C9583A`, Ziegel `#9A3F26`, First `#E17A55`, Luke `#3F2A1C`, Stroh `#EDC65E`, Fahne `#F2C14E` |

### Tiere
| Tier | Farben |
| --- | --- |
| Katze | Fell `#F2A34E`, dunkel `#E18F3D`, hell `#EE9C46`, Streifen `#D9822B`/`#C96F26`, Bauch/Pfoten `#FFF1D6`, Fernpfoten `#EEDDB8`, Ohr `#F6B7A8`, Nase `#D9645A`, Auge `#2F1B12` |
| Ziege | Fell `#F7F1E3`, dunkel `#E6DCC9`, Fleck `#D9B48F`, Huf `#6B4A36`, Horn `#C9A26B`/`#A8834F`, Ohr `#F2C2B0`, Nase `#E08A85`, Halsband `#C8553D`, Glocke `#F2C14E` |
| Ente | Gelb `#F7D24A`, dunkel `#E9B93A`, hell `#FDE27E`, Schnabel/Füße `#EF8A2E`, Unterschnabel `#D9721E` |

### Deko
| Element | Farben |
| --- | --- |
| Baum | Stamm `#8A5A36`; Krone Variante 0 `#4F8F3F`/`#6AAD4B`/`#95CF66`, Variante 1 `#467C39`/`#5F9C46`/`#8AC05E`, Variante 2 `#5C9640`/`#7AB54E`/`#A6D36C` |
| Zaun | Latte `#C58B52`, Pfosten `#B97A45`, Kappe `#D09A5E` |
| Stein | Fels `#AAA49B`, Licht `#D0CAC0`, Moos `#6FAE52` |
| Strohballen | `#EBC55E`, oben `#F6DA84`, Band `#9C6B3A`, Halme `#B98F3A` |
| Wegweiser | Pfosten `#A86B3D`, Schild `#F1DCAE`, Pfeil `#6B4426` |
| Blumen | Blüten `#FFFDF5`, `#F7D24A`, `#F49AB5`, `#F08A6A`, `#B9A0E8`; Mitte `#F2B33D`; Blatt `#63A84A` |
| Strohhut (Accessoire) | Stroh `#E8C56A`, hell `#F4DC94`, Band `#C8553D` |

Regel: höchstens eine kräftige Akzentfarbe (Rot/Terracotta für Dächer, Bänder, Halsband) pro Objekt.
Grün ist nie kalt oder neon; Gelb ist immer warm (Honig/Mais), Blau nur bei Wasser/Himmel-Reflexen.

## 5. Größen bei 1280×720 (logische Basis, Querformat)

| Objekt | Größe (px) | Anmerkung |
| --- | --- | --- |
| Farmhaus | ca. 360 breit × 280 hoch | Fußpunkt Mitte; Dach 75 % dieser Breite oben |
| Stall | ca. 330 breit × 290 hoch | inkl. Wetterfahne |
| Baum | ca. 230–255 breit × 230–255 hoch | `groesse` 0.86–1.12 |
| Zaun | Pfosten 16×68, Abstand 56 | Länge als Export-Wert |
| Katze | ca. 140×140 (skaliert 1.12) | Körper 46×30 Radius |
| Ziege | ca. 160×170 | inkl. Hörner |
| Ente | ca. 95×65 | am Teichufer |
| Blumen | ca. 54×50 | 2 Blüten, 3 Blätter |
| Stein | ca. 52×38 | |
| Strohballen | ca. 108×66 | |
| Weg | 92 breit | Kopfstein 29×18 |
| Teich | 236×120 | Wasser 200×96 |
| Hecke | Krone ca. 110 hoch | oberer Rand |
| Konturbreite | 3,4 (Haupt), 1,6–2,8 (Details) | nie dünner als 1,6 |

## 6. Rig- & Socket-Regeln

- **Katzen-Rig** (`assets/rigs/katze/katze.tscn`): Wurzel `Node2D` → `Skeleton2D` „Skelett“ → `Bone2D`-Hierarchie
  `rumpf` → (`bein_hi_f`, `bein_vo_f`, `schwanz1` → `schwanz2`, `bein_hi_n`, `bein_vo_n` → `socket_pfote`, `kopf` → (`ohr_hinten`, `ohr_vorne`, `socket_kopf`)), `socket_ruecken`.
- **Körperteile** sind `Polygon2D` mit `Line2D`-Kontur als Kind des passenden Bones (Cutout-Rig, transparenter
  Hintergrund). Zeichenreihenfolge = Baumreihenfolge: ferne Beine und Schwanz vor dem Körper, Kopf zuletzt.
- **Sockets:** `socket_kopf` (Kopf oben), `socket_ruecken` (Rücken), `socket_pfote` (Vorderpfote). Accessoires
  werden als Kind an den Socket-Bone gehängt (`position` = Offset, `rotation`, `scale`). Sie wandern automatisch
  mit der Animation mit. Beispiel: Strohhut an `socket_kopf` (Offset (0, −7), Rotation −7°, Scale 0.95).
- **Animationen:** `stehen` (2,4 s: Atmen, Schwanzwedeln, Kopfnicken, Ohrenzucken) und `laufen` (0,5 s:
  Beinzyklus, Körperwippen). Animationen bewegen nur Bones, nie einzelne Polygone.
- **Ziege und Ente** sind getrennte Vektor-Comic-Figuren mit Fußpunkt-Ursprung, Schattenellipse und leichtem
  Idle-Wippen; sie können später auf dasselbe Socket-Schema gehoben werden.

## 7. Do / Don't

**Do**
- Große, klare Silhouetten, wenige große Formen, dann kleine Details (Ziegel, Blumen, Punkte).
- Warme Palette, Terracotta/Gold als Akzente, weiche Schatten, Highlights oben links.
- Jede Fläche mit dunkler, warmer Kontur; Details mit dünnerer Linie.
- Fußpunkt als Ursprung, Schattenellipse, y-Sort.
- Platzhalter klar als `[PLATZHALTER]` kennzeichnen, damit sie leicht austauschbar sind.

**Don't**
- Keine Pixel-Optik, keine harten Kanten ohne Kontur, kein reines Schwarz/Weiß.
- Keine reine Frontalansicht ohne Dach, keine isometrischen Rauten, keine Perspektivfluchtpunkte.
- Keine kalten Neonfarben, keine grellen Sättigungen, keine Fototexturen, keine KI-Bilder im Spiel.
- Keine fremden Figuren, Namen, Logos oder Sounds.
- Keine Schrift in der Weltgrafik (Texte kommen aus HUD/Labels in lesbarer Größe ≥ 20 px).

## 8. Vorschaubild erzeugen

```
"/c/Users/peter/godot-tools/editor/Godot_v4.8-stable_win64_console.exe" --path . -- --szene=res://assets/art/stiltest/stiltest.tscn --screenshot=assets/art/stiltest/stiltest_vorschau.png --frames=45
```

Ergebnis: 1280×720-PNG, Ausgabe `SCREENSHOT_OK ...`, keine Fehler oder Warnungen.
Ein KI-Referenzbild gibt es derzeit nicht (Bildwerkzeug belegt); der Prompt liegt in `docs/stil_referenz_prompt.md`.
Der Stiltest ist die Stil-Referenz.
