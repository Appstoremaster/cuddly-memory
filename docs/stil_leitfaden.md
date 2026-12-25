# Stil-Leitfaden – Farming Fighters (Vektor-Comic)

Stand: 25.12.2026, überarbeitete Fassung · Agent 2 · Referenz: der Hof-Stiltest
(`assets/art/stiltest/stiltest.tscn`, Vorschaubild `assets/art/stiltest/stiltest_vorschau.png`).

**Leitbild:** Comicartig, glatte Linien, warme, weiche Farben, freundlich und luftig. **Keine Pixel-Optik.**
Keine KI-Bilder und keine fremden Assets im Spiel: Tiere und Welt sind Vektor-Comic, direkt in Godot
gezeichnet (`Polygon2D`, `Line2D`, `_draw()` mit `draw_colored_polygon`/`draw_polyline(..., true)`).

**Grundsatz:** Die Grafiken sind Bausteine. Der Feinschliff der finalen Artworks kommt **nach** den Grundfunktionen.
Jede Grafik ist über Pfad, Ursprung (Fußpunkt) und Schnittstelle austauschbar (Abschnitt 7).

## 1. Perspektive, Aufbau und Tiefenstaffelung (3/4-Top-Down)

- Feste erhöhte Schrägansicht ohne Kameradrehung, wie alte Handheld-Farmspiele.
- **Aufbau von hinten nach vorn:**
  1. **Ferne** am oberen Bildrand (nur im Hintergrund): schmaler, lichter Himmelstreifen, zwei weiche Hügelschichten,
     darauf **locker getrennte Baumhaine** (4–5 überlappende Kronen verschiedener Formen und Tonwerte, niedriger
     Strauchsaum) mit viel freier Sicht dazwischen. Keine gleichförmige Reihe, keine Endlos-Wiederholung.
     Ferne ist heller und entsättigter als der Vordergrund (Luftperspektive).
  2. **Wiese** mit weichem Verlauf und großen, sehr weichen Licht-/Schattenflecken.
  3. **Wege, Teich, Grasdetails** (ruhig, sparsam).
  4. **Welt im Y-Sort** (Fußpunkt-Regel): Gebäude, Bäume, Deko, Tiere. Jedes Objekt hat eine weiche Schattenellipse.
- **Luft lassen:** Große offene Wiesenflächen sind gewollt. Richtwerte: mindestens 80–120 px Abstand zwischen
  großen Objekten (Gebäude, Bäume), mindestens 60 px zum Bildrand, Zentrum des Hofs frei halten,
  höchstens 6–8 Deko-Elemente je Bildschirm. Lieber eine große klare Form als viele kleine.
- **Gebäude zeigen immer Dachfläche UND Frontfassade.** Die Dachfläche ist ca. 40–50 % der Gebäudehöhe,
  die Front steht 1:1 senkrecht darunter. Keine Seitenwände, keine reine Flachfront.
- **Runde Dinge sind flache Ellipsen:** Höhe ≈ 0,35–0,5 × Breite (z. B. Teich, Schatten, Köpfe).
- **Fußpunkt-Prinzip:** Der Ursprung jedes Objekts ist der Bodenkontakt in der Mitte (Node-Position).
  Alle Objekte stehen in einem Y-sortierten Container (`y_sort_enabled = true`).
- **Hof-Ausgänge:** links, rechts und unten. Die Wege enden an den Bildrändern
  (`HofHintergrund.AUSGAENGE`: links (0, 505), rechts (1280, 520), unten (640, 720)).

## 2. Linien & Konturen

| Einsatz | Farbe | Breite |
| --- | --- | --- |
| Standard-Kontur (Gebäude, Tiere, Deko) | `#4B372B` (weiches Dunkelbraun) | 2,6–3,1 px (Standard 3,1) |
| Kleine Details (Fenstersprossen, Risse, Mund, Schnurrhaare) | `#4B372B` | 1,4–2,2 px |
| Pflanzenkontur (Bäume, Büsche, Wiese) | `#47663F` | 2,4–2,9 px |
| Innenlinien (Planken, Ziegel, Fellstriche) | dunklere Variante der Flächenfarbe | 1,8–2,6 px |

- Immer glatte, runde Linien (Antialiasing an, runde Enden und Ecken). Keine harten schwarzen Konturen.
- Kontur immer dunkler und wärmer als die Füllfarbe, nie reines Schwarz (Ausnahme: Augenpupille `#33221A`).
- Innenlinien und Schattierungen sind weich und zurückhaltend (Deckkraft meist 0,3–0,55).

## 3. Licht & Schatten

- **Sonne von links oben.** Highlights sitzen oben links, Schatten unten rechts.
- Highlights: weiße Ellipsen mit 20–30 % Deckkraft. Eigenschatten: warmbraune Flächen mit 6–12 % Deckkraft.
- Schlagschatten: `zeichne_schatten()` – 5 weich gestufte Ellipsen in Warmbraun (je 6,2 % Deckkraft), unten rechts versetzt.
- Keine harten dunklen Bänder oder Kanten; Übergänge zwischen Flächen weich halten.
- Rauch, Dampf, Wolken: weiße Ellipsen mit abnehmender Deckkraft (60 → 20 %).

## 4. Palette (Hex, weich und warm)

### Welt und Ferne
| Element | Farben |
| --- | --- |
| Himmel (fern) | `#D3E6EE` (oben) → `#EEF2DF` (Horizont) |
| Ferne Hügel | `#C8DCC0` (fern), `#B3CFA6` (nah) |
| Ferne Baumhaine | `#9DBC96`, `#AAC8A2`, `#B9D3AE`, Lichtseite weiß 22 % |
| Wiese | `#C8DA97` (oben) → `#A3C67B` (unten) |
| Licht-/Schattenflecken | `#FFF4B8` 12–15 %, `#385C33` 5–6 % |
| Grasbüschel | `#476F38` ca. 42 % (sparsam, 60–80 Stück) |
| Weg | `#E5D5B3`, Rand `#C3A980`, helle Mitte 26 %, Schatten darunter 7 % |
| Wege-Akzente | weiche Steine `#F7EED6` 60 %, kein Muster |
| Teich | Ufer `#E0CFA6`, Wasser `#7FC0DA`, hell `#B8DFF0`, Kontur `#5F9CB8` |
| Seerose | `#7AB274`, Blüte `#F6B4C6`, Mitte `#F4D472` |

### Gebäude
| Element | Farben |
| --- | --- |
| Farmhaus | Wand `#F6E8CA`, Gebälk `#7A4A2C`, Tür `#9C5A32`, Rahmen `#FFF2D8`, Glas `#9ED2E4` |
| Farmhaus-Dach | Dach `#D67C5E`, Ziegel `#B15C45`, Traufe/First `#E9B197`/`#E9A084`, Schornstein `#AD6650` |
| Stall | Wand `#B57B56`, Planken `#8F5E40`, Pfosten `#7A4A2C`, Tor `#96603E`, Rahmen `#F6EAD0` |
| Stall-Dach | Dach `#C96E56`, Ziegel `#A65742`, Traufe/First `#E6A68E`/`#E09377`, Fahne `#F1C96A` |

### Tiere
| Tier | Farben |
| --- | --- |
| Katze | Fell `#F0AA62`, dunkel `#DF9954`, hell `#F2B46E`, Streifen `#D98F49`/`#C9803F`, Bauch/Pfoten `#FDF2DF`, Fernpfoten `#F0E2C6`, Ohr `#F4BDB0`, Nase `#D9776C`, Auge `#33221A` |
| Ziege | Fell `#F7F2E8`, dunkel `#E9E0D0`, Schatten `#DDD2BE`, Fleck `#DCC0A1`, Huf `#755744`/`#63493A`, Horn `#CDB083`/`#B09163`, Ohr `#F2C6B6`, Nase `#DB938D`, Halsband `#CF6A52`, Glocke `#F1C96A` |
| Ente | Gelb `#F6D866`, dunkel `#ECC14B`, hell `#FCE89B`, Schnabel/Füße `#EF9A4A`, Unterschnabel `#DC8538` |

### Deko
| Element | Farben |
| --- | --- |
| Baum (4 Varianten) | Stamm `#96684A`, Rinde `#7F5640`; Kronen: Variante 0 `#6A9F5E`/`#87B76F`/`#A9CC86`, 1 `#5E9257`/`#7CAD68`/`#A0C582`, 2 `#74A95F`/`#92BE76`/`#B4D58E`, 3 (jung) `#6DA05F`/`#8AB774`/`#AACD8A` |
| Busch | `#629457`/`#7DAD66`/`#A0C47E` |
| Zaun | Latte `#C58B52`, Pfosten `#B97A45`, Kappe `#D09A5E` |
| Stein | Fels `#AAA49B`, Licht `#D0CAC0`, Moos `#6FAE52` |
| Strohballen | `#EBC55E`, oben `#F6DA84`, Band `#9C6B3A` |
| Wegweiser | Pfosten `#A86B3D`, Schild `#F1DCAE`, Pfeil `#6B4426` |
| Blumen | Blüten `#FFFDF5`, `#F7D24A`, `#F49AB5`, `#F08A6A`, `#B9A0E8`; Mitte `#F2B33D`; Blatt `#63A84A` |
| Strohhut (Accessoire) | Stroh `#E8C56A`, hell `#F4DC94`, Band `#C8553D` |

Regel: höchstens eine kräftige Akzentfarbe (Rot/Terracotta) pro Objekt. Grün nie kalt oder neon, Gelb warm
(Honig/Mais), Blau nur bei Wasser. Gesättigte Farben sparsam; große Flächen bleiben weich.

## 5. Größen bei 1280×720 (logische Basis, Querformat)

| Objekt | Größe (px) | Anmerkung |
| --- | --- | --- |
| Farmhaus | ca. 360 breit × 280 hoch | Fußpunkt Mitte der Front |
| Stall | ca. 330 breit × 290 hoch | inkl. Wetterfahne |
| Baum | ca. 230–255 breit × 230–255 hoch | `groesse` 0,72–1,0; Variante 2 am breitesten |
| Busch | ca. 110 breit × 55 hoch | `groesse` 0,8–1,0 |
| Zaun | Pfosten 16×68, Abstand 56 | Länge als Export-Wert |
| Katze | ca. 140×140 (skaliert 1,15) | Fußpunkt zwischen den Pfoten |
| Ziege | ca. 160×170 | inkl. Hörner |
| Ente | ca. 95×65 | am Teichufer |
| Blumen | ca. 54×50 | 2 Blüten, 3 Blätter |
| Stein | ca. 52×38 | |
| Strohballen | ca. 108×66 | |
| Weg | 80 breit | weiche Ränder, wenige Akzente |
| Teich | 208×104 (Wasser 172×80) | Ufer + Wasser |
| Ferne Haine | Kronenhöhe 22–56 | nur im Hintergrund |
| Konturbreite | 3,1 (Haupt), 1,4–2,4 (Details) | nie dünner als 1,4 |

## 6. Rig- & Socket-Regeln (alle drei Tiere gleich)

Alle Tier-Rigs sind `Skeleton2D` + `Bone2D` + `Polygon2D`-Körperteile (transparent, eigener Hintergrund) mit
**derselben Skript-Schnittstelle**:

```gdscript
zustand_setzen(zustand: String)             # "stehen" (Idle) oder "laufen"
socket(socket_name: String) -> Bone2D       # "socket_kopf", "socket_ruecken", "socket_pfote"
accessoire_anlegen(slot, knoten, offset := Vector2.ZERO, rotation_grad := 0.0, skala := Vector2.ONE) -> bool
animationsspieler() -> AnimationPlayer
socket_namen() -> Array[String]
```

- **Ursprung (0,0) = Fußpunkt**, Tiere schauen nach **rechts** (Spiegeln über `scale.x = -1`).
- **Sockets** sind End-Bones als Kind des passenden Bones. Accessoires hängen als Kind am Socket-Bone
  (Position = Offset, Rotation, Scale) und wandern mit der Animation mit. Beispiel: Strohhut an `socket_kopf`.
- **Gelenke sauber:** Bein-, Hals- und Schwanzteile überlappen tief im Nachbarteil (12–20 px), Enden sind rund
  (Rechtecke mit Radius, Ellipsen). Kopfgelenke sind durch eine Halskrause (Katze) bzw. tief überlappenden Hals
  (Ziege, Ente) verdeckt. Keine sichtbaren Lücken bei Bewegung.
- **Zeichenreihenfolge = Baumreihenfolge** im Rumpf: ferne/nahe Beine und Schwanz zuerst, dann Rumpfteile,
  dann Kopf (und seine Teile), zuletzt Socket-Bones.

| Rig | Knochen (unter `Skelett/rumpf`) | Animationen |
| --- | --- | --- |
| Katze (`assets/rigs/katze/katze.tscn`) | `bein_hi_f`, `bein_vo_f`, `schwanz1`→`schwanz2`, `bein_hi_n`, `bein_vo_n`→`socket_pfote`, `kopf`→(`ohr_hinten`, `ohr_vorne`, `socket_kopf`), `socket_ruecken` | `stehen` (2,4 s), `laufen` (0,52 s) |
| Ziege (`assets/rigs/ziege/ziege.tscn`) | `bein_hi_f`, `bein_vo_f`, `schwanz`, `bein_hi_n`, `bein_vo_n`→`socket_pfote`, `kopf`→`socket_kopf`, `socket_ruecken` | `stehen` (2,6 s), `laufen` (0,56 s) |
| Ente (`assets/rigs/ente/ente.tscn`) | `fuss_a`, `fuss_v`→`socket_pfote`, `schwanz`, `fluegel`, `kopf`→`socket_kopf`, `socket_ruecken` | `stehen` (2,2 s), `laufen` (0,5 s) |

- Animationen bewegen nur Bones, nie einzelne Polygone.
- Neues Tier-Rig = neue Szene unter `assets/rigs/<tier>/<tier>.tscn` mit dieser Schnittstelle.

## 7. Asset-Liste und Austauschbarkeit

| Pfad | Was | Ursprung / Schnittstelle |
| --- | --- | --- |
| `assets/art/vektor/comic_zeichner.gd` | Vektor-Helfer (Ellipsen, organische Formen, Bögen, Rahmen, Schatten, Verläufe) | statische Funktionen, `preload` als `CZ` |
| `assets/art/hof/hof_hintergrund.tscn` (+ `.gd`) | Hof-Hintergrund: Ferne, Wiese, Wege, Teich, Grasdetails | eigene Szene; `GROESSE` (1280×720), `AUSGAENGE` (links/rechts/unten), `ausgang_position(seite)`, `groesse()` |
| `assets/art/gebaeude/farmhaus.tscn`, `stall.tscn` (+ `gebaeude_comic.gd`) | Gebäude in 3/4-Ansicht | Fußpunkt Mitte Front; `@export art`; neue Gebäude als eigene Szene mit Fußpunkt-Ursprung |
| `assets/art/deko/baum_comic.gd` | Baum, 4 Varianten (`variante` 0–3, `groesse`) | eigenständiges Skript, Fußpunkt; in der Szene als `Node2D` mit Skript setzbar |
| `assets/art/deko/busch_comic.gd` | Busch, 2 Varianten (`variante`, `groesse`) | Fußpunkt |
| `assets/art/deko/zaun_comic.gd` | Holzzaun (`laenge`, `pfosten_abstand`) | Ursprung = linkes Ende am Boden |
| `assets/art/deko/blumen_comic.gd` | Blumen, 5 Varianten (`variante`, `groesse`) | Fußpunkt |
| `assets/art/deko/stein_comic.gd` | Stein (`groesse`, `variante`) | Fußpunkt |
| `assets/art/deko/heuballen_comic.gd` | Strohballen (`groesse`) | Fußpunkt |
| `assets/art/deko/schild_comic.gd` | Wegweiser (`richtung` = `links`/`rechts`) | Fußpunkt am Pfosten |
| `assets/rigs/katze/katze.tscn`, `ziege/ziege.tscn`, `ente/ente.tscn` | Tier-Rigs (Skelett, Sockets, Animationen) | Fußpunkt, schaut nach rechts, Rig-Schnittstelle aus Abschnitt 6 |
| `assets/rigs/accessoires/strohhut.tscn` (+ `.gd`) | Accessoire für Socket `kopf` | Ursprung = Auflagepunkt am Socket; Skript mit `_draw()` |
| `assets/rigs/rig_helfer.gd` | Helfer: `bone()`, `teil()`, `fleck()`, `linie()`, `spur()`, `animationsspieler_anlegen()` | statische Funktionen |
| `assets/art/stiltest/stiltest.tscn` (+ `hof_stiltest.gd`) | Stiltest-Komposition (nur Vorschau, keine Spiellogik) | setzt sich nur aus den Bausteinen oben zusammen |

**So tauschst du eine Grafik aus:**
1. Gleichen Dateipfad bzw. gleichen Szenennamen behalten (z. B. `res://assets/art/gebaeude/farmhaus.tscn`) –
   dann ändert sich in `data/` und in den Spielszenen nichts.
2. Gleichen Ursprung und gleiche Ausrichtung behalten: **Fußpunkt = (0,0)**, bei Tieren Blick nach rechts,
   bei Accessoires Ursprung am Socket-Auflagepunkt.
3. Gleiche Schnittstelle behalten (Skript-Exports bzw. Rig-Methoden aus Abschnitt 6).
4. Größe nahe an Abschnitt 5 halten (oder in der Platzierung skalieren).
5. Keine Spiellogik in Kunst-Skripte schreiben: Kunst zeichnet und animiert nur; Zustände kommen von außen
   (`zustand_setzen`).
6. Platzhalter in Spielszenen bleiben sichtbar als `[PLATZHALTER]` markiert, bis die echte Grafik da ist.

## 8. Do / Don't

**Do**
- Große, klare Silhouetten, wenige große Formen, dann kleine Details (Ziegel, Blumen, Punkte).
- Luft lassen, weiche Farben, Terracotta/Gold als sparsame Akzente, weiche Schatten, Highlights oben links.
- Jede Fläche mit dunkler, warmer Kontur; Details mit dünnerer Linie.
- Fußpunkt als Ursprung, Schattenellipse, Y-Sort.
- Tiefe über Ebenen: Ferne heller/entsättigter, Vordergrund kräftiger.

**Don't**
- Keine Pixel-Optik, keine harten Kanten ohne Kontur, kein reines Schwarz/Weiß.
- Keine gleichförmige Baumreihe, keine Stempel-Muster, keine repetitiven Trittsteine, keine zu gedrängte Komposition.
- Keine reine Frontalansicht ohne Dach, keine isometrischen Rauten, keine Perspektivfluchtpunkte.
- Keine kalten Neonfarben, keine grellen Sättigungen, keine Fototexturen, keine KI-Bilder im Spiel.
- Keine fremden Figuren, Namen, Logos oder Sounds.
- Keine Schrift in der Weltgrafik (Texte kommen aus HUD/Labels in lesbarer Größe ≥ 20 px).

## 9. Vorschaubild erzeugen und prüfen

```
"/c/Users/peter/godot-tools/editor/Godot_v4.8-stable_win64_console.exe" --headless --path . --import
"/c/Users/peter/godot-tools/editor/Godot_v4.8-stable_win64_console.exe" --path . --resolution 1280x720 -- --szene=res://assets/art/stiltest/stiltest.tscn --screenshot=assets/art/stiltest/stiltest_vorschau.png --frames=45
```

Ergebnis: 1280×720-PNG, Ausgabe `SCREENSHOT_OK ...`, keine Fehler oder Warnungen.
Zweiter Lauf mit `--frames=130` zeigt die Animation (Kopf, Schwanz, Accessoire am Socket wandert mit).
Ein KI-Referenzbild gibt es weiterhin nicht (Bildwerkzeug belegt); der Prompt liegt in `docs/stil_referenz_prompt.md`.
Der Stiltest ist die Stil-Referenz.
