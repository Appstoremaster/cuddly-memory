# Auftrag: Godot-4-Prototyp für ein Tier-Farm-Idle-Spiel (Android, Querformat)

Du bist der **Lead-Agent (Agent 1)**. Dies ist ein **komplett neues Repository (Greenfield)** – es gibt **keinen Altbestand**, den du prüfen oder übernehmen musst. Lies diesen Auftrag vollständig, bevor du Dateien anlegst. Antworte und dokumentiere auf Deutsch.

## 0. Ziel, Grenzen & Scope-Priorität
Ich will zuerst einen **spielbaren Look-and-Feel-Prototyp** in **Godot 4 (GDScript)** für Android (Querformat, Vollbild). Ich möchte prüfen, ob mir **Perspektive, Grafik, Navigation und Animationen** gefallen.

- **Im Prototyp müssen laufen:** Hof, Gebietswechsel, Tiere mit Animationen, Antippen und Interagieren, Gebäude platzieren.
- **Grundsteine (keine tiefe Mechanik):** Datenmodell, Platzhalter-Bildschirm, Design-Dokumente. Die gesamte Vision unten muss bei Architektur und Daten mitgedacht werden.
- **Scope-Priorität bei Zeitdruck:**
  1. Skelett-Animation + Accessoire-Socket (Kern, damit der Prototyp prüfbar ist).
  2. Hof, Gebietswechsel (Wildpfad, Lichtung, Stadt), Gebäude platzieren & Speichern (zuerst mit Platzhaltern).
  3. Stadt-Details zuletzt.

## 1. Vorgehen, bevor Code entsteht
1. **Neues Repo initialisieren:** Prüfe die leere Repo-Struktur, richte `.gitignore` (Godot 4), Basis-Ordner und Git Worktree-Struktur ein.
2. **Recherche** (Quellen in `docs/recherche/`):
   - Engine-Setup für 2D auf Android mit Godot 4
   - Idle-Mechaniken und Offline-Fortschritt
   - Runen-System, Teams und Arena in Summoners War
   - Stil und Lesbarkeit bei Hay Day
   - Top-Down-/3/4-Perspektive der alten Pokémon-Spiele
   - Musical-Theater aus Pokémon Schwarz/Weiß (Accessoires frei platzieren)
   - Arena-Questreihe in Oblivion
   - Wege zu rechtlich nutzbaren Grafiken (Lizenzen)
   - Übernimm nur Prinzipien; keine fremden Figuren, Grafiken, Namen oder Sounds.
3. **Skills:**
   - Liste vorhandene Skills in `.agents/skills` und `.claude/skills` auf (falls vorhanden).
   - Suche und installiere passende Skills (Godot 4, Game Design, 2D-Animation, Android, UI, Testen, Code-Review). Lies jeden Skill vor der Installation und nenne Quelle und Zweck.
4. **Plan vorlegen:** Ordnerstruktur, Arbeitspakete, offene Fragen. **Warte auf mein OK.**

## 2. Stil, Perspektive & Grafik-Pipeline
- Android, Querformat, Vollbild.
- Top-Down in 3/4-Ansicht wie alte Pokémon-Spiele: Dächer **und** Fronten sichtbar, Objekte verdecken sich korrekt, Tiefe.
- Grafik: comicartig, glatte Linien, detailreich, warm, **nicht surreal**. Qualitätsmaßstab: Hay Day, auch Summoners War. **Keine Pixel-Optik.**
- **Stiltest-Gate:** Zuerst eine Hof-Szene mit Katze, Ziege, Ente, zwei Gebäuden und Deko. **Stopp für Agent 2, 3, 4 und 5 bis zur Freigabe.** Agent 1 und 6 dürfen in der Zeit Code-Grundgerüste ohne Grafik bauen.
- **KI-Bildgenerierung:** Prüfe, ob ein Bildwerkzeug verfügbar ist. Wenn nicht, liefere fertige Bild-Prompts mit Format und Dateinamen.
- **Stil-Leitfaden** mit Referenzbild zuerst (Farben, Linien, Licht, Blickwinkel, Größen).
- **Skelett & Platzhalter:** Tiere als getrennte Körperteile mit transparentem Hintergrund per Skelett animieren. Platzhalter klar kennzeichnen und leicht austauschbar halten.

## 3. Welt (nicht begehbar, man tippt sich durch)
- **Hof** (Startbildschirm): Ausgänge links, rechts und unten; Tore antippen wechselt das Gebiet. Gebäude und Deko sind frei platzierbar.
- **Wildpfad:** Brunnen zum Angeln, Frösche; beim Angeln Eier möglich.
- **Wildfahrtlichtung:** Start der Runs.
- **Bergwerk** und weitere Arbeitsorte.
- **Stadt:** Rathaus (Statistiken, später Gilden), Kolosseum, Eierladen (Starter-Eier, Zubehör, Verbesserungen, Brutkasten-Services), Ausstatter (Material-basiert).
- **NPCs:** Quests und Hinweise; manche Orte (z. B. Kolosseum) erst über Quests freischalten.

## 4. Tiere (Kern des Spiels)
- **Sammlung vs. Kampf:** Im Besitz/Roster gibt es jede Tierart **genau einmal** (kein Kauf/Tausch/Doppel im Besitz). Im Kampf und Kolosseum dürfen mehrere Gegner derselben Art und Spiegel-Matches vorkommen.
- **Eine Quelle pro Tier:** Ei oder direkter Fund; Ei liefert nie ein bereits besessenes Tier; erschöpfte Quelle liefert keine weiteren Tiere/Eier dieser Art. Nie dauerhaft verpassbar; Zufallsfunde mit Garantie nach N Versuchen.
- **Werte & Entwicklung:** Level, Zuneigungslevel, 4 Ausrüstungsplätze, passive Fähigkeiten auf Stufe 3, 6 und 10.
- **Arbeit & Brut:** Ressourcen über Zeit je nach Tier; Eier aus allen Bereichen im Brutkasten ausbrüten.
- **Starter Katze:** Zufallsfunde aus einem Pool von 3 Items (weniger Menge als Spezialisten, öffnet Wege).
- **Sichtbarkeit & Interaktion:** Immer sichtbar, wo jedes Tier ist; Hof (laufen, fressen, schlafen, spielen), Arbeitsort (Arbeitsanimation), streicheln/füttern.
- **Lieferobjekt:** Tierliste-Vorschlag (12–20 Arten) mit Rolle, Arbeit, Ressource, Passiven, Kampfstil, Ei-Quelle und Freischaltreihenfolge.

## 5. Ausrüstung (Artefakte)
- Wie Summoners-War-Runen, aber nur **4 Plätze** (Accessoires/Kleidung, keine Angriffswaffen).
- Jedes Teil hat **Vor- und Nachteile**.
- **Platzierung:** Standard sind **Socket-Anker** (z. B. Kopf, Rücken, Pfote) mit Offset, Größe (Scale) und Drehung (Rotation), damit Accessoires mit der Animation mitwandern. Freie Pixel-Koordinaten je Tier/Pose nur als Ausnahme in den Daten.

## 6. Spielsysteme (Grundsteine)
- **Idle:** Stein, Holz, Erz, Tierprodukte; Offline-Fortschritt aus verstrichener Zeit berechnen (Architektur so anlegen, dass spätere Online-/Server-Validierung möglich bleibt).
- **Kampfgrundlage:** Rundenbasiert nach Geschwindigkeit; Basisangriff + später/per Ausrüstung freigeschaltetes Special.
- **Runs:** Bis zu 5 Tiere, festes Zeitlimit 3 Min. (einstellbar 4 Min., nicht verlängerbar); manuell zuerst, Automatik später (feste Wenn-dann-Regeln, schlechter als manuell), optional 3x Tempo im Spiel freischaltbar (nicht mit Edelsteinen); alle 5 Runden Miniboss, alle 10 Boss, endlos skalierend.
- **Dungeons:** Raidartige Bosse, nur manuell, kein Zeitlimit, Belohnung: seltene Artefakte.
- **Kolosseum:** Teamwahl, Quest-Aufstieg, 1-gegen-mehrere-Kämpfe, deutlich schwerer als Dungeons, nur manuell, kein Zeitlimit, Belohnung: Gold.
- **Ausbau & Ökonomie:** Farmhaus, Basis, Lager, Stall; **keine Bauzeiten**; Edelsteine nur für Skins/Designs/Deko; Monetarisierung jetzt offen.
- **Später:** Online-Modus, Gilden, Tausch von Figuren/Items (**keine Tiere**).

## 7. Progression & Anti-Softlock
- Meilensteine vorschlagen für Tag 1, Woche 1, Monat 1 und Monat 3.
- **Kein Softlock:** Jedes Tier und Pflichtmaterial hat einen erreichbaren Weg ab der Startkatze; jede Tierart hat genau eine Quelle.
- Tiere, Items, Gebiete und Rezepte als Datendateien anlegen + automatischer Test für den Abhängigkeitsgraphen.

## 8. Multi-Agenten-Betrieb (Git Worktrees)
- 5–6 Agenten in eigenen **Git Worktrees** und Branches.
- **`project.godot` und gemeinsame Datenformate/Schemata ändert nur Agent 1** (andere melden Änderungswünsche).
- **Lead zuerst allein:** Projektgerüst, `AGENTS.md`, gemeinsame Datenformate, Schnittstellen und `docs/aufgaben/agent-1.md`..`agent-6.md`.
- **Agenten-Zuschnitt:**
  - Agent 1 (Lead): Architektur, Szenen-Verkabelung, Speichern, Merges, Qualität, finale APK
  - Agent 2: Grafik, Stil-Leitfaden, Stiltest, Skelett-Rig & Socket-Setup
  - Agent 3: Welt, Gebietswechsel, Gebäude platzieren & persistieren, Basis-UI
  - Agent 4: Tier-Verhalten, Interaktion, Accessoire-Placement auf Sockets, Platzhalter-Screens
  - Agent 5: Game Design (Tierliste 12–20, Progression), Datendateien, automatischer Anti-Softlock-Test
  - Agent 6: Tests, Code-Review, Android-Export & APK-Build
- Kein Agent ändert Dateien eines anderen ohne Absprache über den Lead.

## 9. Mehrfach prüfen & Audit-Regeln
1. Jeder Agent testet seine eigene Arbeit.
2. Agent 6 prüft unabhängig gegen diesen Auftrag, Punkt für Punkt.
3. Agent 1 führt zusammen, löst Konflikte (inkl. Szenen/Ressourcen), testet erneut und baut eine installierbare **APK**.
4. **Behaupte nichts als getestet, was nicht wirklich ausgeführt wurde.**

## 10. Abnahme des Prototyps
- [ ] APK startet im Querformat im Vollbild
- [ ] Hof in 3/4-Perspektive und Stil aus Abschnitt 2 (keine Pixel-Optik)
- [ ] Wechsel zu Wildpfad, Lichtung und Stadt und zurück
- [ ] Mindestens Katze, Ziege und Ente mit Laufen, Fressen, Schlafen, Spielen
- [ ] Tier antippen, Infos sehen, interagieren
- [ ] Ein Tier zur Arbeit schicken und dort mit Animation sehen
- [ ] Ein Accessoire über Socket auf einem Tier platzieren, es bewegt sich mit
- [ ] Ein Gebäude verschieben, die Position bleibt gespeichert
- [ ] Design-Dokumente: Tierliste, Progression, Roadmap
- [ ] Datendateien + automatischer Anti-Softlock-Test bestanden
- [ ] Liste: Was ist echt, was ist Platzhalter, was kommt als Nächstes