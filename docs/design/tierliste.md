# Tierliste (16 Arten)

Stand: 25.12.2026 · Agent 5 · Verbindliche Daten: `data/tiere.json`, `data/quellen.json`, `data/items.json`.
Jede Tierart gibt es im Besitz **genau einmal** (Roster). Nur Gegner in Kampf/Kolosseum dürfen mehrfach vorkommen.

## Grundsätze

- **Eine Quelle pro Tierart:** Jede Art hat in `data/quellen.json` genau einen Pflichteintrag mit
  `typ` = `start`, `ei` oder `fund` (geprüft vom Anti-Softlock-Test).
  - `start`: Startkatze.
  - `ei`: Ei-Item wird im genannten Gebiet gefunden (Angeln am Brunnen, Run, Eierladen) und im Brutkasten ausgebrütet.
  - `fund`: Direkter Fund im genannten Gebiet mit Garantie nach N Versuchen (`garantie_n`).
- **Kein Doppel aus Eiern:** Ein Ei liefert nie eine Art, die schon im Besitz ist. Erschöpfte Quellen liefern
  keine weiteren Tiere oder Eier dieser Art.
- **Kein Softlock:** Jede Art, jedes Rezept und jedes Pflichtmaterial ist ab der Startkatze erreichbar
  (Fixpunkt-Prüfung im automatischen Test). Alle fünf Gebiete sind ab Start über den Hof erreichbar.
- **Quests:** Im Prototyp sperren Quests keine Gebiete. `kurven.quests` (`q_kolosseum`, `q_bergwerk`, `q_eierladen`,
  `q_lichtung`) sind Ziele, die Aktivitäten und Belohnungen freischalten (Platzhalter, siehe `docs/design/roadmap.md`).

## Übersicht (Reihenfolge = Freischaltung)

| # | Tier | Rolle | Gebiet | Quelle (Typ) | Arbeit (Ressource/min, Ort) | Produkt (Menge/h, Zuneigung) | Kampfstil | Seltenheit |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Katze | sammler | hof | `start_katze` (start) | Holz 0,8 / hof | – | flink | starter |
| 2 | Ente | sammler | wildpfad | `fund_ente` (fund, Wildpfad, N=6) | Stein 1,2 / wildpfad | Daunenfeder 1,0 (0) | flink | gewöhnlich |
| 3 | Ziege | arbeiter | hof | `ei_ziege` (ei, Wildpfad, N=8, 300 s) | Holz 2,5 / hof | Ziegenmilch 1,2 (0) | tank | gewöhnlich |
| 4 | Huhn | brut | hof | `ei_huhn` (ei, Wildpfad, N=8, 240 s) | – | Frühstücksei 1,5 (0) | unterstützung | gewöhnlich |
| 5 | Frosch | kaempfer | wildpfad | `fund_frosch` (fund, Wildpfad, N=5) | – | – | zauber | gewöhnlich |
| 6 | Schaf | brut | hof | `ei_schaf` (ei, Wildpfad, N=10, 360 s) | – | Wolle 1,0 (20) | tank | gewöhnlich |
| 7 | Eichhörnchen | sammler | lichtung | `fund_eichhoernchen` (fund, Lichtung, N=6) | Holz 2,0 / lichtung | – | flink | gewöhnlich |
| 8 | Hund | kaempfer | hof | `fund_hund` (fund, Lichtung, N=6) | – | – | stärke | selten |
| 9 | Biene | sammler | lichtung | `ei_biene` (ei, Lichtung, N=10, 300 s) | – | Honig 0,8 (10) | unterstützung | selten |
| 10 | Maulwurf | arbeiter | bergwerk | `fund_maulwurf` (fund, Bergwerk, N=6) | Stein 2,0 / bergwerk | – | tank | gewöhnlich |
| 11 | Esel | arbeiter | bergwerk | `ei_esel` (ei, Bergwerk, N=10, 360 s) | Erz 1,5 / bergwerk | – | stärke | selten |
| 12 | Fledermaus | kaempfer | bergwerk | `fund_fledermaus` (fund, Bergwerk, N=8) | – | – | zauber | selten |
| 13 | Taube | kaempfer | stadt | `ei_taube` (ei, Stadt, N=8, 240 s) | – | – | unterstützung | selten |
| 14 | Kuh | brut | hof | `ei_kuh` (ei, Stadt, N=12, 420 s) | – | Butter 0,8 (30) | tank | selten |
| 15 | Fuchs | kaempfer | lichtung | `ei_fuchs` (ei, Lichtung, N=14, 480 s) | – | – | flink | episch |
| 16 | Eule | kaempfer | bergwerk | `ei_eule` (ei, Bergwerk, N=14, 480 s) | – | – | zauber | episch |

`N` = `garantie_n` (Zufallsfund mit Garantie nach N Versuchen). Brutzeit in Sekunden.
Startkatze: Zufallsfunde aus dem Pool `holz`, `stein`, `beere` (je 1–2 Stück, weniger Menge als Spezialisten).

### Startkatze

- Arbeit: Holz 0,8/min im Hof (weniger als Ziege 2,5/min oder Eichhörnchen 2,0/min).
- Kampf: flink, Kratzer 1,5× (Abklingzeit 3 Runden).
- Passive: Stufe 3 Sammelglück (+10 % Ertrag), Stufe 6 Flinke Pfoten (+5 % Tempo), Stufe 10 Fundnase (Zufallsfunde eine Stufe früher).

## Kampfwerte und Spezialangriffe

| Tier | Angriff | Leben | Tempo | Spezial (Faktor, Abklingzeit) |
| --- | --- | --- | --- | --- |
| Katze | 12 | 110 | 11 | Kratzer 1,5× / 3 |
| Ente | 9 | 85 | 12 | Schnabelhieb 1,3× / 2 |
| Ziege | 10 | 150 | 8 | Sturmlauf 1,4× / 4 |
| Huhn | 7 | 80 | 9 | Mutmacher 1,1× / 3 |
| Frosch | 16 | 95 | 10 | Zungenhieb 1,6× / 3 |
| Schaf | 8 | 140 | 7 | Wollwall 1,1× / 4 |
| Eichhörnchen | 10 | 75 | 14 | Nussknacker 1,4× / 3 |
| Hund | 18 | 130 | 12 | Biss 1,7× / 3 |
| Biene | 8 | 65 | 13 | Stachelstich 1,5× / 3 |
| Maulwurf | 11 | 145 | 6 | Buddeln 1,2× / 4 |
| Esel | 13 | 160 | 7 | Tritt 1,6× / 4 |
| Fledermaus | 17 | 80 | 16 | Schallwelle 1,5× / 3 |
| Taube | 8 | 75 | 14 | Aufwind 1,1× / 2 |
| Kuh | 9 | 170 | 6 | Stampfer 1,3× / 4 |
| Fuchs | 20 | 115 | 15 | Flinke List 1,8× / 4 |
| Eule | 21 | 120 | 11 | Nachtflug 1,9× / 4 |

## Passive (Stufe 3 / 6 / 10)

Alle Effekt-Typen stammen aus der Liste in `data/schema/schema.md`: `ertrag_prozent`, `tempo_prozent`,
`angriff_prozent`, `leben_prozent`, `fund_garantie`, `offline_prozent`, `zuneigung_pro_aktion`,
`spezial_abklingzeit`, `gold_prozent`, `seltener_fund_prozent`.

| Tier | Stufe 3 | Stufe 6 | Stufe 10 |
| --- | --- | --- | --- |
| Katze | Sammelglück: Ertrag +10 % | Flinke Pfoten: Tempo +5 % | Fundnase: Zufallsfunde eine Stufe früher |
| Ente | Watschelglück: seltene Funde +10 % | Dichtes Gefieder: Leben +8 % | Wasserfreund: Tempo +8 % |
| Ziege | Ziegenkraft: Ertrag +15 % | Dickes Fell: Leben +12 % | Ausdauer: Offline-Ertrag +10 % |
| Huhn | Früher Wurm: Zuneigung +2 pro Aktion | Federkleid: Leben +8 % | Glückshenne: seltene Funde +10 % |
| Frosch | Sprungfeder: Tempo +10 % | Schleimhaut: Leben +10 % | Giftblase: Angriff +15 % |
| Schaf | Weiche Wolle: Ertrag +12 % | Dichtes Vlies: Leben +14 % | Wolltraum: Offline-Ertrag +15 % |
| Eichhörnchen | Fleißige Pfoten: Ertrag +12 % | Kletterkünstler: Tempo +10 % | Versteck: seltene Funde +12 % |
| Hund | Wachhund: Angriff +12 % | Flinker Lauf: Tempo +8 % | Spürnase: Gold +10 % |
| Biene | Honigsammlerin: Ertrag +15 % | Summflug: seltene Funde +15 % | Schwarmgeist: Tempo +6 % |
| Maulwurf | Grabepfoten: Ertrag +18 % | Fellmantel: Leben +12 % | Tiefschlaf: Offline-Ertrag +12 % |
| Esel | Lastenträger: Ertrag +20 % | Zäher Wille: Offline-Ertrag +15 % | Starker Rücken: Leben +10 % |
| Fledermaus | Echoortung: Tempo +14 % | Nachtschwinge: Angriff +12 % | Feines Gehör: seltene Funde +10 % |
| Taube | Stadtbote: Tempo +10 % | Federpolster: Leben +8 % | Glitzerschnabel: Gold +10 % |
| Kuh | Fette Weide: Ertrag +15 % | Warmes Fell: Leben +15 % | Ruhepol: Offline-Ertrag +20 % |
| Fuchs | Schleicher: Angriff +15 % | Wendig: Tempo +12 % | Goldnase: Gold +15 % |
| Eule | Scharfer Blick: Angriff +18 % | Weise Eule: Spezial 1 Runde schneller | Nächtlicher Fund: seltene Funde +20 % |

## Grafiken (Rigs)

- Vorhanden und eingetragen: Katze (`res://assets/rigs/katze/katze.tscn`), Ziege (`ziege/ziege.tscn`),
  Ente (`ente/ente.tscn`). Alle drei sind Skelett-Rigs mit Sockets `kopf`, `ruecken`, `pfote`.
- **Offen (Platzhalter):** Die übrigen 13 Arten haben `"rig": ""`. Agent 4 zeichnet für sie einen markierten
  Platzhalter. Neue Rigs werden nur über den Pfad in `tiere.json` eingetragen (gleiche Schnittstelle, siehe
  `docs/stil_leitfaden.md` Abschnitt 6), ohne Codeänderung.

## Accessoires (Kurzüberblick)

16 Teile in `data/accessoires.json`: 6 für den Kopf (u. a. Strohhut, Lederhelm, Krone), 6 für den Rücken
(u. a. Reisebündel, Flügelumhang, Werkzeuggürtel) und 4 für die Pfote (u. a. Kletterstiefel, Glöckchen, Stahlkappe).
Jedes Teil hat Vorteil **und** Nachteil (mindestens ein positiver und ein negativer Wert, je ein Satz Text).
Drei Teile sind mit `slot_ausweich` auch am Zweitplatz nutzbar (Strohhut: Kopf → Rücken, Wollschal: Rücken → Kopf, Glöckchen: Pfote → Rücken).
Fundorte: Eierladen (Gewöhnlich/Episch), Ausstatter (Gewöhnlich/Selten), Dungeon (Selten/Episch), Quest (Krone).
