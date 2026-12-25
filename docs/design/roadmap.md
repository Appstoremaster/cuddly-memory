# Roadmap – Prototyp und danach

Stand: 25.12.2026 · Agent 5 · Grundlage: Auftrag `PROMPT_REBUFF_FARM.md`, `docs/plan.md`, `tests/REVIEW.md`.

## 1. Prototyp – was echt ist

- **Kernlogik (Agent 1):** Godot 4.8, Projektdatei, `GameState`, `SaveManager` (versioniert, atomar, Uhr-Marke wird
  beim Laden zurückgeschrieben), `Zeitquelle` (UTC, Cap 12 h, High-Water-Mark, Toleranz 120 s), `Datenlader`,
  Gebiets-Router, Autosave, Speichern bei Pause/Beenden, Zurück-Taste → Hof.
- **Grafik-Bausteine (Agent 2):** Vektor-Comic im Stil-Leitfaden; Hof-Hintergrund als eigene Szene mit Schnittstelle,
  Farmhaus und Stall mit Dach und Front, Deko-Skripte, drei Skelett-Rigs (Katze, Ziege, Ente) mit Sockets
  `kopf`/`ruecken`/`pfote` und den Animationen `stehen` und `laufen`, Strohhut als Socket-Accessoire.
- **Design und Daten (Agent 5):** 16 Tierarten, 30 Items, 16 Accessoires, 5 Gebiete, 13 Gebäude, 16 Quellen,
  10 Rezepte, Kurven; drei Design-Dokumente; automatischer Anti-Softlock-Test (13 Tests im Runner).
- **Spielbare Grundfunktionen (Agent 3 und 4, laufen parallel):** Hof und weitere Gebiete wechseln, Gebäude
  platzieren und verschieben mit Speichern, HUD, Tiere antippen und informieren, füttern/streicheln, zur Arbeit
  schicken, Accessoire über Socket anlegen.

## 2. Prototyp – was Platzhalter ist

| Bereich | Platzhalter | Wird ersetzt durch |
| --- | --- | --- |
| Tier-Rigs | 13 von 16 Arten haben `"rig": ""` → markierter Vektor-Platzhalter | eigene Rigs unter `res://assets/rigs/<tier>/<tier>.tscn` mit gleicher Schnittstelle, Pfad in `tiere.json` |
| Gebäude-Grafiken | Nur Farmhaus und Stall haben echte Grafik; Lager, Deko, Rathaus, Kolosseum, Eierladen, Ausstatter: `"grafik": ""` | eigene Szenen unter `res://assets/art/gebaeude/` bzw. `assets/art/deko/`, Pfad in `gebaeude.json` |
| Accessoire-Grafiken | Nur Strohhut hat Grafik; 15 weitere zeichnet Agent 4 als Platzhalter | Szenen unter `res://assets/rigs/accessoires/`, Pfad in `accessoires.json` |
| Gebiets-Hintergründe | Hof hat echten Hintergrund; Wildpfad, Lichtung, Bergwerk, Stadt nutzen einfache Platzhalter-Flächen | eigene Hintergrund-Szenen je Gebiet (wie `assets/art/hof/hof_hintergrund.tscn`) |
| Kämpfe / Runs / Dungeons / Kolosseum | nicht implementiert; Lichtung und Kolosseum sind Platzhalter-Screens | rundenbasierte Simulation (feste Ticks, Seed), Teamwahl, Miniboss/Boss-Takt, Belohnungen |
| Brutkasten, Eier-Brut, Crafting, Quests, Eierladen, Ausstatter | Daten vorhanden (`quellen.json`, `rezepte.json`, `accessoires.json`), aber nur Platzhalter-Screens | Shop-/Crafting-/Brut-Logik auf den vorhandenen Daten |
| Markt, Edelsteine, Skins, Deko-Shop | offen | siehe unten |
| Audio | keine Musik/Sounds | ruhige Schleifen, kurze SFX, Busse Musik/SFX/UI |

## 3. Danach – geplante Reihenfolge

1. **Qualitäts-Pass Grafik** (ausdrücklich vom Nutzer vorgemerkt): Gebäude, Schatten und Tier-Rigs (alle 16 Arten)
   sowie die vier fehlenden Gebiets-Hintergründe im endgültigen Stil. Die Pipeline bleibt austauschbar: gleicher
   Pfad, gleicher Fußpunkt-Ursprung, gleiche Rig-Schnittstelle (`zustand_setzen`, `socket`, `accessoire_anlegen`),
   Datenpfade in `tiere.json`/`gebaeude.json`/`accessoires.json`. Kein Code in `scenes/` oder `core/` muss dafür
   angefasst werden. Dazu 3D-freie Zustands-Animationen: `fressen`, `schlafen`, `spielen`, `arbeiten`.
2. **Kampf und Spielmodi:** Regelklasse in `core/` (feste Ticks, eigener Seed), Run mit 3 Minuten (einstellbar
   4 Minuten, nie länger), Miniboss alle 5, Boss alle 10, endlos skalierend; Automatik später (schlechter als
   manuell), 3×-Tempo im Spiel freischaltbar; Dungeons (nur manuell, seltene Accessoires); Kolosseum
   (1-gegen-mehrere, 9 Ränge à 3 Siege, nur manuell, Gold).
3. **Farm-Tiefe:** Brutkasten (Ei → Brutzeit → Tier, nie ein bereits besessenes Tier, erschöpfte Quellen),
   Angel-Brunnen mit garantieren Zufallsfunden (`garantie_n`), Ausstatter- und Eierladen-Rezepte, Futter und
   Zuneigung, Lagerkapazität und Ausbau (Farmhaus, Basis, Lager, Stall; keine Bauzeiten), Offline-Ertrag aus
   `offline_cap_stunden` und Tierraten.
4. **Quests und Freischaltungen:** `q_kolosseum`, `q_bergwerk`, `q_eierladen`, `q_lichtung` als echte Aufgaben
   (Ziel, Belohnung, Anzeige). Erst dann können einzelne Aktivitäten auch per Quest gesperrt werden; Pflichtinhalte
   bleiben questfrei, damit der Anti-Softlock-Test weiter gilt.
5. **Online, Gilden, Tausch:** Zeitquelle ist bereits austauschbar (`core/zeitquelle.gd`), damit Server-Validierung
   von Offline-Zeit und Claims möglich bleibt. Online-Modus mit optionaler Konto-Anbindung, Gilden, Tausch von
   Figuren und Items – **niemals Tausch von Tieren** (jede Art bleibt genau einmal im Besitz).
6. **Monetarisierung:** Entscheidung offen (der Nutzer legt sie fest). Leitplanken: Edelsteine nur für Skins,
   Designs, Deko; kein Pay-to-Win; keine Energie; keine harten Zeitlimits.
7. **Release:** Android-Export (Debug-APK zuerst), dann AAB für Google Play (targetSdk 36), Release-Key außerhalb
   des Repos, Datenschutz und Credits (`assets/CREDITS.md`, Godot-MIT-Hinweis).

## 4. Offene Punkte und Abhängigkeiten

- **Build-Werkzeuge fehlen (Stand 25.12.2026):** JDK 17, Android-SDK (`platform-tools`, `platforms;android-36`,
  `build-tools;36.1.0`, `cmdline-tools`) und Debug-Keystore fehlen; die Export-Templates 4.8 sind vorhanden.
  Ohne diese Werkzeuge ist keine Debug-APK baubar. Details und Befehle: `tests/REVIEW.md`.
- **Kein Android-Gerät/Emulator:** Laufzeit im Querformat/Vollbild kann nur auf einem echten Gerät geprüft werden.
- **Schema-Wünsche an Agent 1 (optional):** Quest-Felder für Voraussetzungen (`voraussetzung_tier`,
  `voraussetzung_quest`), wenn das Questsystem kommt; aktuell bewusst weggelassen, weil es noch keine Quest-Logik gibt.
- **Prototyp-Entscheidung Quests:** Alle fünf Gebiete sind ab Start über den Hof erreichbar; `GameState` startet mit
  allen fünf Gebieten als freigeschaltet. Quests sperren daher keine Gebiete, sondern schalten Aktivitäten frei.
