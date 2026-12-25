---
name: roguelite-dungeons
description: Roguelike und prozedurale Dungeons - Seeds, Raumgraphen, Erreichbarkeit, Inhalt, Builds, Schwierigkeit, Tests.
quelle: Freebuff-Konto-Skill des Nutzers (Stand 25.12.2026)
---

# Roguelite und prozedurale Dungeons

- Reproduzierbarkeit: jeder Run hat einen Seed. Eigener `RandomNumberGenerator` pro System (Karte, Loot, Kampf) mit abgeleiteten Seeds (z. B. `hash(seed, "loot", raum_index)`). Kein globaler Zufall in der Simulation. Seed im Save.
- Karte zuerst als Daten: Grid aus Raum-IDs/Zelltypen. Generator (Raum-Rechtecke + Gänge, BSP, Drunkard Walk, WFC) erzeugt Daten; Darstellung baut danach Tiles. Logik ohne Szenen testbar.
- Raumgraph: Räume als Knoten, Gänge als Kanten. Start, Boss, Schatz, Ereignis, Kampf, Pause. Kritischer Pfad mit Mindestanzahl Kämpfe, optionale Abzweige für Belohnung.
- Erreichbarkeit prüfen: Flood Fill von Start. Alle Räume und Übergänge erreichbar. Keine Sackgassen ohne Belohnung. Invarianten prüfen (kein Softlock, Start nie auf Boss, Ausgang erreichbar).
- Run-Struktur: Etappen/Stockwerke mit klarer Entscheidung (2–3 Optionen: Pfad, Ereignis, Belohnung). Risiko gegen Belohnung abwägen. Builds über Relikte, Fähigkeiten und Team-Synergien. Belohnungen datengetrieben.
- Inhalt gewichtet: Tabellen mit Gewichten pro Raumtyp/Stockwerk, Seltenheiten, einmalige Räume (Boss, Ereignis) ausschließen, Duplikate begrenzen. Neue Räume und Gegner nur per Daten.
- Raumvorlagen: handgebaute Bausteine (Prefabs) mit Regeln (Größe, Türen, erlaubte Gegner), Variation über Deko und Spiegelung. Prozedural nur, wo es Spaß macht.
- Fairness: Angriffe und Gefahren sichtbar ankündigen, kein plötzlicher Tod ohne Information. Schwierigkeit über Datenkurven steuern.
- Lesbarkeit: Minimap (nur bekannte Räume), Raum-Icons, Fortschritt, klares Ziel pro Etappe. Auf dem Handy kleine, klare Kamera.
- Tests: Generator mit 100+ Seeds und Invarianten (Erreichbarkeit, Raumanzahl, keine Überlappung, Start und Boss vorhanden). Gleicher Seed = gleiche Karte. Loot-Gewichte und Grenzen prüfen.
- Performance: Karte einmal erzeugen, Tiles günstig setzen (`TileMapLayer`, Chunks), Pfadsuche und Flood Fill cachen, nichts pro Frame.
