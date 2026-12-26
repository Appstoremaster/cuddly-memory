# Stil-Leitfaden (Farming Fighters)

Stand: 26.12.2026 · Agent 2 · **Neue Pipeline: PNG-Platzhalter in `Sprite2D`, 1:1 überschreibbar.**
Die früheren Vektor-Comic-Grafiken (`Polygon2D`, `_draw()`, Skelett-Rigs) sind **gestoppt und gelöscht**.

Verbindliche Partnerdokumente: [welt_topologie.md](welt_topologie.md) (Gebiete, Maße, Anker) und
[../assets/art/PLATZHALTER.md](../assets/art/PLATZHALTER.md) (Dateiliste mit exakten Größen).

## 1. Stil-Referenz

`assets/art/referenz_stil.png` (1392 × 752, KI-generiert, **nicht im Spiel**) ist ausschließlich Vorbild für:

- **Palette** (warme, gedämpfte Comic-Farben),
- **Perspektive** (3/4-Top-Down, Dächer und Fronten gleichzeitig sichtbar),
- **Lichtrichtung** (weiches warmes Licht von schräg oben links),
- **Proportionen** (große, runde, freundliche Formen; Gebäude etwa 1,5–2 Tiere hoch).

Was die Referenz zeigt: ein Bauernhaus mit rotem Ziegeldach, Kamin, Holzplanken, Tür mit Kreuzstreben,
Fenstern mit Blumenkästen; rechts ein Holzstall mit roter Ziegeldachfläche und großer Doppeltür mit weißem Kreuz;
dazwischen eine Katze (in der Referenz mit Strohhut – **nur Motivbeispiel**), eine weiße Ziege, eine weiße Ente
und ein gelbes Entenküken; ein ovaler Teich, ein Holzzaun mit Pfosten und zwei Latten, ein geschwungener
Steinweg zum Stall, Büsche, Blumen, runde Baumkronen, sanfte Hügel und ein heller Himmel.

**Nicht übernommen:** Der Strohhut der Katze und jede andere aufgemalte Deko sind **keine Standard-Accessoires**.
Tiere bleiben reine Tiere. Accessoires erscheinen nur, wenn der Spieler sie ausrüstet (Platzhalter-Rosette).
Das Referenzbild selbst wird **nie** als Spielgrafik oder Textur verwendet.

## 2. Perspektive, Licht, Anker

- **3/4-Top-Down**: rechtwinkliges Raster, keine Rauten, keine Kameradrehung, kein Zoom.
  Senkrechte Kanten bleiben senkrecht; Tiefe = Y. Sichtbare Oberseite ca. **ein Drittel** der Objekthöhe,
  Frontseite ca. zwei Drittel. Runde Dinge (Baumkronen, Brunnen, Räder) als flache Ellipsen.
- **Anker (Ursprung)**: Fußpunkt **unten mittig**. Objekte stehen in Y-sortierten Containern
  (kleineres Y = weiter hinten). Hintergründe: Ursprung oben links, volle Weltgröße.
- **Licht**: warme Nachmittagssonne von **schräg oben links** (ca. 10–11 Uhr). Highlights oben links,
  weiche Schatten fallen nach **unten rechts** (ca. 20–25 % der Objekthöhe). Konturfarbe dunkelbraun
  `#4b372b`, mittlere Stärke (2–4 px bei 1280×720), nie reines Schwarz.
- **Wege mit Perspektive (Runde 3):** Wege nach **Norden** laufen nie flach gerade nach oben, sondern als
  **geschwungene S-Kurve** und werden nach hinten schmaler (160 → 145 px, z. B. Stadt-Nordweg). Wege nach
  **Süden/Südwesten** werden nach vorn (unten) breiter (Stadt-Südwestweg 160 → 180 px; Fluss im Waldsee
  180 → 340 px). **Ferne Objekte** (z. B. `deko/kolosseum_fern.png` am Horizont der Stadt) sind kleiner,
  blasser und leicht bläulich entsättigt (Luftperspektive) – dasselbe Licht von oben links gilt weiter.
- **Sonderfall Waldlichtung**: ewige Dämmerung – kühles Blauviolett, warme Laternen-Lichtpunkte.
- **Verdeckung**: transparente PNGs, keine Rechteck-Hintergründe an Objekten; weiche Bodenschatten
  (eigene halbtransparente Ellipse bzw. im Objekt-PNG enthalten).

## 3. Palette (Hex, aus der Referenz abgeleitet)

| Zweck | Farben |
| --- | --- |
| Wiese | `#b7d48a` (hell), `#a9c97e` (mittel), `#93b66d` (dunkel), `#7f9a78` (Wald/Dämmerung) |
| Wege / Sand | `#e6d5b0`, `#d4bd92`, `#bfa77b` (Rand) |
| Holz | `#c98d5f`, `#a86b3d`, `#8a5630` (tief) |
| Dächer | `#c8553d`, `#a8432f` (Schatten), `#d96a50` (Licht) |
| Creme / Weiß | `#fff1d6`, `#efdcb8`, `#fbf6ec` |
| Wasser | `#8fc7d8`, `#b5e0ea` (Licht), `#6fa9bd` (tief) |
| Stein | `#b8bcc0`, `#9aa0a6`, `#d6dade` |
| Himmel / Glas | `#bfe0f2`, `#dff0e3` |
| Akzente | Orange `#e8772e` / `#c75f1f` (F150, Katze), Gelb `#f2c14e`, Rosa `#e6688a`, Blau `#4f7fb3` |
| Kontur | `#4b372b` |
| Dämmerung (Waldlichtung) | `#6f8a86`, `#5f7a7e`, `#7f9a8c`, Licht `#ffd76a` |

## 4. Grafik-Pipeline (verbindlich)

1. **Nur `Sprite2D` mit PNG-Dateien** aus `assets/art/`. **Keine** `Polygon2D`-Kunstwerke und **keine**
   `_draw()`-Grafiken für Gebäude, Tiere, Wege oder Deko (auch nicht als „nur kurz“-Übergang).
2. **Platzhalter 1:1 überschreiben:** Jede PNG in `assets/art/` hat festen Namen, feste Pixelgröße und festen
   Anker (siehe `assets/art/PLATZHALTER.md`). Eine Datei mit gleichem Namen und gleicher Größe ersetzen –
   fertig. Kein Code muss angefasst werden. Danach `godot --headless --path . --import`.
3. **Pfade:** Gebäude/Deko-Grafikpfade stehen in `data/gebaeude.json` (`grafik`), Hintergründe unter
   `assets/art/hintergrund/<gebiet>.png`, Wege unter `assets/art/wege/weg_<typ>.png`. Die Szenen fallen auf
   dieselben Pfade zurück (siehe `docs/welt_topologie.md` Abschnitt 4).
4. **Tiere:** `Sprite2D` mit `assets/art/tiere/<tier_id>.png`, sonst `tier_platzhalter.png`; Anker unten mittig.
   Bewegung/Zustände macht das Spiel procedurally am Sprite (Hüpfen, Neigen, Plattdrücken) plus Zustands-Symbol
   (`hinweis_*.png`). Kein Skelett-Rig nötig.
5. **Accessoires:** standardmäßig **keine**. Nur auf Spielerwunsch als PNG (`accessoires/platzhalter.png`) an
   einem von drei Ankern (Kopf, Rücken, Pfote) – nie fest in Tier oder Hof eingebrannt.
6. **Zaun Hof:** `hof/zaun_segment.png` ist halbtransparent (Alpha ≤ 0,55, aktuell 0,502) und kachelbar; er verdeckt die Szene nicht.
7. **Wege:** 96 × 96-Kacheln, Anschlussrichtung siehe Manifest; das Spiel dreht sie in 90°-Schritten.
8. **Neue Platzhalter** nur über `tools/platzhalter_erzeugen.gd` erzeugen (reproduzierbar) und im Manifest
   eintragen.

**Platzhalter-Stil:** schlichte, saubere Silhouetten/Formen in der obigen Palette, damit die Szenen lesbar sind;
sie sollen ausdrücklich **nicht** wie Endgrafik wirken. Endgültige Grafiken ersetzt der Nutzer selbst.

## 5. Verboten

- Pixel-Optik, harte schwarze Konturen, kalte Neonfarben.
- KI-Bilder oder Fremdgrafiken als Spiel-Assets (die Referenz ist nur Vorbild).
- Eingebrannte Deko oder Standard-Accessoires an Tieren; Strohhüte als Start-Ausrüstung.
- Grafik-Pfade fest im Code verdrahten, wo Daten (`grafik`, `res://assets/art/...`) vorgesehen sind.

## 6. Maße (Auszug, vollständig im Manifest)

- Tier: ca. 110–150 px breit, 100–130 px hoch · Gebäude: 200–520 px breit, 160–420 px hoch (Kolosseum 760 × 480)
- Hof: 3200 × 2000 px, Zaunrechteck x 240..2960, y 760..1640, Wegkacheln 96 × 96 px
- Stadt: 3200 × 1800 px (größer als ein Screen, scrollbar) · Waldsee: 2400 × 1400 px (Wald, großer See, Teich,
  Fluss nach Südwesten, **kein Brunnen**) · Westland („Unbenanntes Land“): 1920 × 1080 px (begehbarer Platzhalter)
- Straße F150: 200 px · Verbindungswege: 160 px (Norden 160 → 145 px) · Fluss Kreuzung: 260 px ·
  Fluss Waldsee: 180 → 340 px · Brücke: 200 × 260 px
- Bildschirm: 1280 × 720, Querformat; Kamera zoomt nicht.

## 7. Offene Punkte

- Endgültige Grafiken (Qualitäts-Pass durch den Nutzer, 1:1 überschreiben).
- Echte Sounds/Musik (Motor-Synthese ist Platzhalter), weitere Zustands-Animationen.
