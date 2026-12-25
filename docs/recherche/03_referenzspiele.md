# Referenzspiele: übertragbare Prinzipien

Nur Prinzipien. Keine Namen, Figuren, Grafiken oder Sounds werden übernommen.

## 1. Runen, Teams und Arena (Summoners War)

- **Feste Slot-Rollen:** Wenige Slots übernehmen die wichtigen Entscheidungen (Prozentwerte, Tempo), die übrigen nur flache Werte. Für uns: 4 Accessoire-Plätze mit klar verschiedenen Rollen.
- **Set-Boni in Blöcken:** Teile wirken zusammen (z. B. 2 gleiche Teile = Bonus). Build entsteht aus Set-Effekt plus Hauptwerten.
- **Substats mit geregelter Zufallsprogression:** Anzahl steigt mit Seltenheit, max. 4, nie gleich dem Hauptwert und nie doppelt. Verbesserungen bei festen Stufen fügen einen Substat hinzu oder erhöhen einen.
- **Kleines Team mit Leitfigur:** 4 Einheiten, eine davon Anführer mit bonus. Für unsere Runs: bis zu 5 Tiere, eines als Anführer.
- **Aufstieg über Schwellen:** Rangaufstieg über Punkte, obere Ränge über Platzierung; Saison-Reset mit Belohnung. Für das Kolosseum: Quest-Aufstieg statt Saison.

Quellen: https://summonerswar.fandom.com/wiki/Runes · https://swstarters.com/guides/summoners-war-rune-guide · https://summonerswar.fandom.com/wiki/Arena · https://summonerswar.spokland.com/battle_map/arena

## 2. Stil und Lesbarkeit (Hay Day)

- **Touch-first, Ziehen als Kern:** Ziehen mit Kontextinfo, Tippen bleibt für Menüs.
- **Zustand am Objekt ablesen:** Wachstum, Hunger und Reife über die Grafik zeigen, nicht über schwebende Symbole.
- **Warme, helle Palette mit funktionaler Farbcodierung:** wenige UI-Farben (z. B. Gold = Münzen), hoher Kontrast, klare Symbole.
- **Feste erhöhte Schrägansicht:** keine Kameradrehung, Zoom optional. Querformat als Ausgangspunkt.
- **Animation als Feedback:** Tiere reagieren auf Berührung, kleine Umgebungsdetails belohnen Neugier.
- **Kein erzwungenes Tutorial:** Produktionsketten sind ohne Erklärung nachvollziehbar, kein „falsches“ Spielen.

Quellen: https://www.4gamer.net/games/243/G024362/20180323168 · https://app.famitsu.com/20131114_264696 · https://www.deconstructoroffun.com/blog//2013/01/behind-success-of-hay-day.html

## 3. 3/4-Top-Down-Perspektive (alte Pokémon-Spiele)

- **Achsenparalleles Raster:** Boden quadratisch (keine Rauten), Objekte zeigen Oberseite **und** Front.
- **Ein Kameraanteil für alle Assets:** Anteil der sichtbaren Oberseite einmal festlegen (z. B. ein Drittel der Höhe), runde Dinge als flache Ellipsen.
- **Gebäude = Dach + Frontfassade**, keine Seitenwände. Dach und Fassade als getrennte, wiederverwendbare Teile.
- **Tiefensortierung nach Fußpunkt (Y-Sort),** nicht nach Sprite-Mitte. Zweitschlüssel gegen Flackern.
- **Verdeckung über Ebenen:** Boden separat; „über Charakter“-Ebene für Baumkronen, Dächer, Überhänge. Eine Höhenstufe pro Sprite entscheidet, über welcher Schicht es liegt.
- **Kollision nur auf dem Fußabdruck:** kleine Box um die Füße; so kann man hinter Kronen und Wänden verschwinden, während der Kopf überlappt.

Quellen: https://gridwright.store/blog/three-quarter-view-pixel-art · https://opengameart.org/content/chapter-3-perspectives · https://grunt-lucas.github.io/porytiles-user-docs/gba-decomp-tileset-system.html · https://github.com/pret/pokeemerald/wiki/Triple-layer-metatiles/979d7417921c7c937504a3915e4602ff02f48bf0

## 4. Musical-Theater (Pokémon Schwarz/Weiß): Accessoires platzieren

- **Anker-Slots statt freier Position:** Eine Handvoll Slots (Kopf, Gesicht, Körper, Arme …). Welche Slots nutzbar sind, hängt von der Art ab.
- **Primär- und Ausweich-Anker pro Teil:** Ein Teil hat einen Standard-Slot und optional einen zweiten, damit mehr Teile passen. Tippen auf ein Körperteil filtert die Liste passender Teile.
- **Overlay am Charakter:** Accessoires werden am Anker im Skeleton-Baum gebunden und mit ihm gerendert.
- **Korrektur zur Vorgabe:** Im Original gibt es **keine** freie Positionierung. Der Auftrag erlaubt freie Pixel-Koordinaten nur als dokumentierte Ausnahme. Standard bleibt der Socket-Anker mit Offset, Scale und Rotation.

Quellen: https://bulbapedia.bulbagarden.net/wiki/Prop · https://bulbapedia.bulbagarden.net/wiki/Pokemon_Musical · https://www.serebii.net/blackwhite/pokemonmusical.shtml

## 5. Arena-Questreihe (The Elder Scrolls IV: Oblivion)

- **Leiter mit festen Stufen:** 9 Ränge, Aufstieg nach je 3 Siegen; Rangtitel und Gold steigen mit dem Rang.
- **Gegnermix und Skalierung:** Gegner wechseln Art, Ausrüstung und Verhalten und liegen etwas über dem Spieler.
- **1-gegen-viele als Höhepunkte:** Meist 1v1, an festen Stellen 2–3 Gegner als Checkpoints. Passt direkt zum Kolosseum (1-gegen-mehrere, nur manuell, kein Zeitlimit).
- **Klare Schleife:** Match anfordern, vorbereiten, kämpfen, Belohnung abholen, nächstes Match.
- **Endlos-Endgame nach dem Titel:** Wiederholbare, mitwachsende Kämpfe mit skalierter Belohnung.

Quellen: https://en.uesp.net/wiki/Oblivion:Arena_(faction) · https://en.uesp.net/wiki/Oblivion:Arena_Combatants · https://www.gamepressure.com/theelderscrolls4oblivion/the-arena-stages/z31194d

## Einschränkungen der Recherche

- Hay Day: Der exakte Kamerawinkel ist nicht primärquellenbelegt; belegt sind feste Ansicht ohne Drehung sowie Pan/Zoom.
- Summoners War: Exakte Punktschwellen der Ränge unterscheiden sich je Quelle.
- Oblivion: Die Zahl der Kämpfe wird je nach Zählung mit 21 oder 22 angegeben.
