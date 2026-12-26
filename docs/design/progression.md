# Progression, Wirtschaft und Meilensteine

Stand: 26.12.2026 · Agent 5 · Zahlen aus `data/kurven.json`, `data/tiere.json`, `data/items.json`, `data/quellen.json`.
Alle Zeitangaben sind Richtwerte für einen entspannten Prototyp-Spieler (2–4 Sitzungen pro Tag, freiwillig).

## Zeithorizonte und Meilensteine

### Tag 1 (10–20 Minuten Spielzeit)

- Startkatze begrüßen, Zufallsfunde `holz`, `stein`, `beere` entdecken.
- Alle neun Gebiete ansehen: Hof (groß, scrollbar, Zaun), Stadt (deutlich größer als ein Bildschirm, scrollbar;
  Rathaus mittig, Ausrüstungsladen, Eierladen in Eiform, Oststraße mit F150-Rückfahrt), Kolosseum (gewundener Nordweg,
  anfangs von Wachen mit gekreuzten Speeren versperrt – frei nach dem Besuch des Waldsees), Unbenanntes Land
  (offener Westweg, begehbarer Platzhalter), Waldsee (Waldgebiet mit großem See, Teich, Fluss nach Südwesten,
  Angelplatz – kein Brunnen), Kreuzung (Wald-Kreuzung mit kleinem Fluss und begehbarer Brücke), Nordpfad (Waldweg,
  Platzhalter), Ressourcenlager/Sackgasse (Holzfällerlager, Erzmine, Steinbruch – drei Sammel-Spots mit Tierauswahl),
  Waldlichtung (ewige Dämmerung, Lagerfeuer, Schilder „Guide“ und „Run“).
- Ersten Fund an Land ziehen: Ente (Waldsee, Garantie nach 6 Besuchen) oder erstes Ei beim Angeln am Angelplatz
  am Waldsee (Ziege/Huhn/Schaf, Garantie nach 8–10 Versuchen).
- Erstes Tier zur Arbeit schicken (Ziege → Holz, Ente → Stein) und den Ertrag sehen.
- Futter aus 2 Beeren mischen, ein Tier füttern und streicheln (Zuneigung steigt).
- Ein Gebäude im Hof verschieben; Position bleibt nach Neustart erhalten.
- Strohhut im Eierladen entdecken (120 Gold) oder über den Test-Handel anlegen.
- Ziel am Tagesende: 2–4 Tierarten.

### Woche 1 (je 20–40 Minuten, 5–7 Tage)

- 6–8 Tierarten: Waldsee-Eier komplett (Ziege, Huhn, Schaf), Ente, Frosch, dazu Eichhörnchen oder Hund an der Waldlichtung.
- Brutkasten verstehen: Ei einsetzen, Brutzeit (240–480 s) abwarten, schlüpfen sehen.
- Erste Ausstatter-Rezepte: Futter, Wollstoff, Zaunbausatz, Blumenkasten, Leckerli.
- Erster Run an der Waldlichtung (4 Minuten, bis zu 5 Tiere, Miniboss jeder 5., Boss jeder 10. Gegner; Runde 4:
  Test-Run als Auto-Battler mit Tier- und Gebietswahl – 4 Minuten statt früher 3 Minuten).
- Kolosseum Rang 1–3 (Quest `q_kolosseum`, 3 Siege je Rang, Gold 50 → 150 pro Sieg, Richtwert). Der Nordweg in der
  Stadt wird frei, sobald der Waldsee im Süden besucht wurde.
- Erstes Dungeon in der Erzmine im Ressourcenlager (Belohnung: seltenes Accessoire, z. B. Flügelumhang, Ruhestein, Federkissen).
- Ausbau: Lager (80 Holz, 40 Stein), danach Stall-Stufe 2 (Richtwert 120 Holz, 60 Stein).
- Ziel am Wochenende: 8 Arten, 1 seltenes Accessoire, Lager gebaut.

### Monat 1 (langfristig, tägliche kurze Sitzungen)

- 12–13 Tierarten, inklusive Maulwurf, Esel, Fledermaus, Taube und Kuh (Stadt-Eier im Eierladen).
- Ressourcenlager mit Erzmine, Steinbruch und Holzfällerlager als Erz-, Stein- und Holzquelle im Vollbetrieb (Maulwurf 2,0 Stein/min, Esel 1,5 Erz/min); dazu Idle-Sammel-Spots mit bis zu 2 Tieren je Spot (Holz 2,0/min·Tier, Erz 1,5/min·Tier, Stein 2,0/min·Tier laut `data/runs.json`).
- Kolosseum Ränge 4–6 (1-gegen-mehrere, deutlich schwerer als Dungeons, nur manuell, kein Zeitlimit).
- Alle Hof-Ausbaustufen mindestens Stufe 3 (Farmhaus, Basis, Lager, Stall).
- Erste epische Accessoires aus Dungeons (z. B. Sonnensegel) und Accessoire-Sets über alle vier Plätze
  (Kopf, Hals, Rücken, Pfote) zusammenstellen.
- Ziel nach Monat 1: 13 Arten, 6 Accessoires, alle 9 Gebiete voll genutzt.

### Monat 3 (Sammlungs- und Langzeitziel)

- Alle 16 Tierarten im Roster (Fuchs und Eule als seltene Eier aus Waldlichtung/Ressourcenlager, Garantie nach je 14 Versuchen).
- Kolosseum Ränge 7–9 und Endlos-Kämpfe nach dem Titel (Prinzip aus der Recherche zu Oblivion-Arenen).
- Dungeons auf höchster Stufe für legendäre Artefakte; Krone über die Kolosseums-Quest.
- Deko- und Skin-Sammlung (Edelsteine nur für Skins, Designs, Deko – siehe unten).
- Ziel nach Monat 3: vollständige Sammlung, alle Passiven auf Stufe 10 mindestens der Lieblingstiere.

## Wirtschaft

### Einnahmen (Richtwerte aus den Daten)

| Quelle | Menge | Hinweis |
| --- | --- | --- |
| Ziege (Arbeit) | 2,5 Holz/min = 150 Holz/h | bester Holzlieferant im Hof |
| Eichhörnchen (Arbeit) | 2,0 Holz/min = 120 Holz/h | Waldlichtung |
| Maulwurf (Arbeit) | 2,0 Stein/min = 120 Stein/h | Erzmine im Ressourcenlager |
| Esel (Arbeit) | 1,5 Erz/min = 90 Erz/h | Erzmine im Ressourcenlager |
| Ente (Arbeit) | 1,2 Stein/min = 72 Stein/h | Waldsee |
| Katze (Arbeit) | 0,8 Holz/min = 48 Holz/h | Starttier, weniger als Spezialisten |
| Tierprodukte | Milch 1,2/h · Frühstücksei 1,5/h · Wolle 1,0/h · Honig 0,8/h · Daunenfeder 1,0/h · Butter 0,8/h | Wolle ab 20, Honig ab 10, Butter ab 30 Zuneigung |
| Rezepte | Veredelung: Wolle 4 → Wollstoff (Wert 30) · Beere 2 → Futter (Wert 4) | Ausstatter, Farmhaus, Eierladen, Brutkasten |
| Runs (Waldlichtung, Schild „Run“) | Gold + Rohstoffe (Holz, Erz, Stein) + Punkte; seltene Eier (Biene, Fuchs) geplant | 4 Minuten (240 s; Runde 4, früher 3 Minuten), Auto-Battler-Test-Run, Miniboss/Boss-Takt, Beute je Run-Gebiet |
| Dungeons (Erzmine im Ressourcenlager) | seltene Accessoires | nur manuell, kein Zeitlimit |
| Sammel-Spots (Ressourcenlager) | Holz, Erz, Stein im Hintergrund (Idle) | 2 Tiere je Spot, Raten laut `data/runs.json` (2,0 / 1,5 / 2,0 pro Tier und Minute) |
| Kolosseum (nördlich der Stadt; Nordweg erst nach Waldsee-Besuch frei) | Gold (Hauptquelle für Gold) | 1-gegen-mehrere, nur manuell, kein Zeitlimit |
| Quests | einmalige Belohnungen (Gold, Accessoires, Freischaltungen) | `q_kolosseum`, `q_bergwerk`, `q_eierladen`, `q_lichtung` |

### Ausgaben (Senken)

| Senke | Beispiele (aus `data/gebaeude.json`, `data/accessoires.json`) |
| --- | --- |
| Hof-Ausbau | Farmhaus 50 Holz · Stall 40 Holz + 20 Stein · Lager 80 Holz + 40 Stein · Brunnen 30 Stein + 10 Holz |
| Deko | Zaun 5 Holz · Baum 10 Holz · Blumenbeet 2 Holz + 2 Stein · Stein 1 Stein |
| Stadt-Dienste | Rathaus, Ausrüstungsladen, Eierladen (Eiform) und Kolosseum sind feste Dienste ohne Baukosten (Platzhalter) |
| Accessoires | Eierladen 90–650 Gold · Ausstatter 130–320 Gold |
| Rezepte | Materialverbrauch (Wolle, Federn, Honig, Milch, Beeren) |
| Brutkasten-Service | `brutkissen` aus 2 Wolle + 2 Daunenfeder |

### Bilanz und Regeln

- Eine Sitzung von 10–30 Minuten soll einen sinnvollen Kauf erlauben (z. B. 100–150 Gold für ein gewöhnliches
  Accessoire oder 50 Holz für ein Ausbau-Upgrade). Holz und Stein kommen aus Arbeit, Gold aus Kolosseum, Runs
  und Quests; Edelsteine sind **keine** Spielressource.
- Lagerkapazität begrenzt Rohstoffe (Ausbaustufe Lager erhöht sie). Keine Bauzeiten: Ausbau ist sofort fertig.
- Offline-Fortschritt: `offline_cap_stunden = 12` (SaveManager/Zeitquelle). Maximaler Offline-Ertrag eines
  Spezialisten: Ziege 2,5/min × 720 min = 1800 Holz, Esel 1,5/min × 720 = 1080 Erz. Kein Bestrafen bei Abwesenheit.
- Kein Pay-to-Win, keine Energie, keine harten Zeitlimits, kein Verlust von Wichtigem.

## Runs, Dungeons und Kolosseum

### Wildfahrten / Runs (Waldlichtung, Quest `q_lichtung`)

- Team: bis zu 5 Tiere aus dem eigenen Roster, Tierauswahl am Schild „Run“ in der Waldlichtung.
- Zeitlimit: **240 Sekunden** (4 Minuten). Runde 4: Der frühere 3-Minuten-Scope (180 s) ist abgelöst; das
  Test-Run-Zeitlimit ist fest 4 Minuten. `data/runs.json` (`dauer_sekunden = 240`) und `kurven.json`
  (`zeitlimit_sekunden = 240`, `zeitlimit_erweiterbar_sekunden = 0`) stimmen überein. Niemals länger.
- Rundenbasiert im festen Takt: alle 3 s ein Rundentakt (`runden_sekunden = 3.0`), also 80 Takte in 240 s = 4:00.
  `runde` ist die 1-basierte Gegner-Nummer; Miniboss jeder 5. Gegner (`miniboss_alle = 5`), Boss jeder 10. Gegner
  (`boss_alle = 10`). Ein Gegner braucht je nach HP mehrere Takte; nach 80 Takten endet der Run regulär mit Sieg
  (Team lebt) und z. B. 30 besiegten Gegnern.
- Prototyp (Runde 4): **Test-Run als Auto-Battler** (`scripts/runs/run_autobattler.gd`), deterministisch mit Seed
  und ohne manuelle Eingriffe. Gebietswahl zwischen Waldlichtung, Wald-Kreuzung und Ressourcenlager (Beute- und
  Punktefaktoren in `data/runs.json`). Später optionale Automatik mit festen Wenn-dann-Regeln; manuelles Spiel
  bleibt stärker. 3×-Tempo wird später im Spiel freigeschaltet (nicht mit Edelsteinen kaufbar).
- Belohnung im Test-Run: Rohstoffe (Holz, Erz, Stein) und Gold je besiegtem Gegner sowie Punkte für die Bestenliste
  (`runs`: gesamt, beste_runde, beste_punkte); seltene Eier (Biene, Fuchs) bleiben für den Ausbau geplant. Keine
  Pflichtquelle hängt nur am Run-Erfolg (Garantie-Funde sind auch über Erkundungen erreichbar).

### Dungeons (Erzmine im Ressourcenlager, Quest `q_bergwerk`)

- Raidartige Bosse, **nur manuell**, kein Zeitlimit.
- Belohnung: seltene Artefakte = Accessoires mit `fundort: dungeon` (Flügelumhang, Ruhestein, Federkissen).
- Deutlich schwerer als Runs, aber mit klarer Vorwarnung der Angriffe (Fairness-Prinzip).

### Kolosseum (nördlich der Stadt, Quest `q_kolosseum`)

- Teamwahl vor jedem Kampf, **1 gegen mehrere** Gegner (2–3 Gegner, Spiegel-Matches erlaubt).
- Aufstieg über 9 Ränge, je 3 Siege ein Rang (Prinzip aus der Oblivion-Recherche). Richtwerte Gold pro Sieg:
  Rang 1–3: 50 / 100 / 150 · Rang 4–6: 200 / 300 / 400 · Rang 7–9: 500 / 700 / 1000. Champion 1500.
- **Deutlich schwerer als Dungeons**, nur manuell, kein Zeitlimit. Belohnung: Gold.
- Nach Rang 9: endlose Ehrenkämpfe mit skalierter Belohnung.

## Ausbau (keine Bauzeiten)

| Gebäude | Rolle | Stufen (Richtwerte) |
| --- | --- | --- |
| Farmhaus | Herz des Hofes, Futter mischen, Rezepte | 1: Start · 2: +10 % Ertrag · 3: 2. Rezeptplatz · 4: +15 % Ertrag · 5: Meisterküche (Leckerli-Bonus) |
| Basis (Hof) | Verwaltung, Statistik, spätere Gilden-Aufgaben | 1–5: mehr Lagergrundfläche, Quest-Slots |
| Lager | Kapazität für Rohstoffe und Tierprodukte | 1: 1000 · 2: 2000 · 3: 5000 · 4: 10000 · 5: 25000 |
| Stall | Arbeitsplatz für Ziege, Schaf, Kuh | 1–5: +10 % Arbeitstempo je Stufe, mehr Tierplätze für Arbeit |

Kosten wachsen weich exponentiell (jede Stufe ca. ×1,6 in Holz/Stein, ab Stufe 3 zusätzlich Erz oder Gold).
Die konkreten Kosten stehen im Spiel in `data/gebaeude.json` (Basispreise) plus Kurve; Bauzeiten gibt es nicht.

## Edelsteine und Monetarisierung

- **Edelsteine nur für Skins, Designs und Deko.** Keine Edelsteine für Tempo 3×, Zeitlimits, Energie oder Kampfvorteile.
- **Monetarisierung ist offen.** Leitplanken: kein Pay-to-Win, keine Druckwerbung, keine harten Zeitlimits;
  denkbar sind rein kosmetische Edelstein-Pakete und optionale, freiwillige Bonusbelohnungen. Entscheidung trifft
  der Nutzer später; die Daten enthalten keine Edelstein-Preise.

## Anti-Softlock-Regeln (automatisch geprüft)

Der Test `data/pruefungen/test_anti_softlock.gd` prüft bei jedem Testlauf:
1. Fixpunkt ab Startkatze (Pool `holz`, `stein`, `beere` + Startgebiet Hof): alle 16 Tierarten, alle 9 Gebiete,
   alle Rezepte und alle Pflichtmaterialien (Basis-Ressourcen, Pool-Items, Rezept-Zutaten, Arbeits- und
   Produkt-Items) sind erreichbar. Gold gilt als erreichbar, sobald Stadt (Kolosseum) und Waldlichtung (Runs) offen sind.
   Die Tor-Sperre am Stadt-Nordtor (`sperre: waldsee_besucht`) gilt im Fixpunkt als aufhebbar, weil der Waldsee
   ohne Sperre erreichbar ist. Die Gegenprobe zeigt: Ohne den Südwestweg zum Waldsee bleibt das Kolosseum gesperrt.
2. Jede Tierart hat genau eine Pflichtquelle; jede Ei-Quelle hat ein Ei-Item mit Kategorie `ei` und eine Brutzeit > 0;
   Zufallsquellen haben `garantie_n >= 1`.
3. Jedes Accessoire hat Vorteil, Nachteil sowie je mindestens einen positiven und negativen Wert; alle vier Slots
   (Kopf, Hals, Rücken, Pfote) sind abgedeckt; maximal erlaubte Wertnamen.
4. Passive genau auf Stufe 3, 6 und 10; alle IDs eindeutig; alle Referenzen gültig.
5. Gegenprobe mit absichtlich kaputten Daten (fehlende Quelle, unerreichbare Zutat, abgeschnittener Ausgang):
   Die Erreichbarkeitsprüfung muss die Lücken erkennen.
6. Runs und Sammelplätze (Runde 4): `data/runs.json` hat 4 Minuten (240 s), höchstens 5 Tiere, 3 Run-Gebiete und
   3 Sammel-Spots (Holz 2,0, Erz 1,5, Stein 2,0 pro Tier und Minute); `kurven.run.zeitlimit_sekunden` passt dazu.
   9 Gebiete inkl. Nordpfad, Kreuzung mit 4 echten Ausgängen; nur der Hof-Südweg ist ein Platzhalter-Ausgang ohne Ziel.
7. Tutorials und Ausrüstung (Runde 5): `data/tutorials.json` hat 9 Gebiets-Einträge (Titel = Gebietsname) und
   Mechanik-Einträge inkl. gebündelter Sammel-Übersicht (Holzfällerlager, Erzmine, Steinbruch mit Raten aus
   `runs.json`); Texte höchstens 160 Zeichen, 2–4 Schritte je höchstens 100 Zeichen. Vier Accessoire-Slots `kopf`,
   `hals`, `ruecken`, `pfote` sind mit Teilen abgedeckt (19 Accessoires). Angezeigt werden die Tutorials im
   Einstellungen-Panel; in der Spielwelt stehen nur kurze Namen und Hinweise.
