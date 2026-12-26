# Abschlussbericht – Farming Fighters (Prototyp)

Stand: 26.12.2026 · Agent 1 (Lead) · Godot 4.8-stable · Windows-Rechner des Nutzers
Grundlage: [PROMPT_REBUFF_FARM.md](../PROMPT_REBUFF_FARM.md) · Unabhängiges Review: [tests/REVIEW.md](../tests/REVIEW.md)

> **Nachtrag Runde 2 (26.12.2026):** Der Nutzer hat die Vektor-Pipeline gestoppt. Es gelten jetzt
> [docs/welt_topologie.md](welt_topologie.md) (7 Gebiete, Hof 3200×2000 scrollbar, transparenter Zaun,
> platzierbare Wege, F150 mit Motorsound) und die PNG-Platzhalter-Pipeline (`Sprite2D` + PNG in `assets/art/`,
> 1:1 überschreibbar, Manifest `assets/art/PLATZHALTER.md`, Stil `docs/stil_leitfaden.md`). Alle Aussagen unten
> zu Skelett-Rigs, Strohhut, Wildpfad/Lichtung/Bergwerk und Vektor-Comic beschreiben den alten Stand (Runde 1).
> Geprüfter Stand Runde 2: `tests/REVIEW.md` Abschnitt „Runde 2“ (72 Tests, 2895 Prüfungen, 0 Fehler;
> Welt-Prüfung 250/0; Tier-Prüfung 232/0; Gegenprüfungen Grafik/Welt und Code/Tests bestanden).
> Die Debug-APK bleibt offen (JDK 17, Android-SDK, Debug-Keystore fehlen; kein Gerät/Emulator).
>
> **Nachtrag Runde 3 (26.12.2026):** Stadt (3200×1800) und angrenzende Gebiete umgebaut: Rathaus mittig,
> Ausrüstungsladen, Eierladen in Eiform, F150-Rückfahrt nach rechts; geschwungener Nordweg zum Kolosseum
> (Kolosseum klein im Hintergrund), anfangs durch Speer-Wachen mit gekreuzten Speeren gesperrt (kurzer Hinweis,
> frei nach Waldsee-Besuch); neues begehbares „Unbenanntes Land“ westlich der Stadt; Waldsee (2400×1400) als
> Waldgebiet mit großem See, Teich und Fluss nach Südwesten, ohne Brunnen, mit Angelplatz. Zurück-Taste/Escape → Hof.
> Geprüft: 82 Tests · 3314 Prüfungen · 0 Fehler; Welt-Prüfung 352/0; Tier-Prüfung 261/0; Gegenprüfungen Welt
> (Übergänge) und Navigation/UX bestanden; Details `tests/REVIEW.md` Abschnitt „Runde 3“.

## 1. Kurzfassung

Der Prototyp ist spielbar auf dem Desktop (Godot-Fenster, 1280×720, Querformat-Layout) und deckt bis auf den
**APK-Build/Start** alle Abnahmepunkte ab. Die Debug-APK konnte **nicht gebaut werden**, weil JDK 17, Android-SDK und
Debug-Keystore auf dem Rechner fehlen (Details in Abschnitt 5 und `tests/REVIEW.md`). Auf einem Android-Gerät
wurde nichts gestartet (kein Gerät, kein Emulator).

| # | Abnahmepunkt | Stand |
| --- | --- | --- |
| 1 | APK startet im Querformat im Vollbild | **offen** – Build-Werkzeuge fehlen, kein Gerät |
| 2 | Hof in 3/4-Ansicht, Stil, keine Pixel-Optik | erledigt (Stiltest vom Nutzer freigegeben) |
| 3 | Wechsel Wildpfad, Lichtung, Stadt und zurück | erledigt (auch Bergwerk) |
| 4 | Katze, Ziege, Ente mit Laufen, Fressen, Schlafen, Spielen | teilweise (Laufen + Spielen im Bild gesehen, Fressen/Schlafen im Code und Test, nicht im Screenshot erwischt) |
| 5 | Tier antippen, Infos sehen, interagieren | erledigt |
| 6 | Tier zur Arbeit schicken, dort mit Animation sehen | erledigt (Logik + Screenshot) |
| 7 | Accessoire über Socket, bewegt sich mit | erledigt (Prototyp; nur Strohhut hat echte Grafik) |
| 8 | Gebäude verschieben, Position bleibt gespeichert | erledigt |
| 9 | Design-Dokumente: Tierliste, Progression, Roadmap | erledigt (`docs/design/`) |
| 10 | Datendateien + Anti-Softlock-Test bestanden | erledigt |
| 11 | Liste: echt / Platzhalter / Nächstes | erledigt (dieses Dokument) |

## 2. Was ist echt (funktioniert und ist getestet)

- **Projekt:** Godot 4.8, GDScript, Renderer Compatibility, 1280×720, `canvas_items`/`expand`, Querformat,
  Vollbild-Option im Android-Preset, Autoloads `EventBus`, `GameState`, `SaveManager`.
- **Kernsysteme (`core/`):** Spielzustand (Tiere, Gebäude, Ressourcen, Gebiete, Quests), Speichern/Laden als
  versioniertes JSON unter `user://` (atomar über `.tmp` + Umbenennen), Offline-Zeit mit 12-h-Cap und
  High-Water-Mark (Uhr zurückdrehen bringt nichts, Marke wird sofort zurückgeschrieben), Datenlader für JSON.
  Autosave alle 30 s, bei Pause, Gebietswechsel und beim Schließen.
- **Welt:** Hof mit echtem Vektor-Hintergrund (Hügel, Baumhaine, Teich, Wege), Farmhaus und Stall mit Dach und
  Front, Deko; Ausgänge links → Wildpfad, rechts → Stadt, unten → Lichtung (aus `data/gebiete.json`);
  alle 5 Gebiete vorhanden, Rückwege zum Hof, HUD mit Ressourcen (Stein, Holz, Erz, Gold, Futter), Gebietsname,
  Hinweis-Einblendung, Knopf „Zum Hof“.
- **Gebäude verschieben:** Ziehen mit Maus und Touch, Randbegrenzung, Hervorhebung; Position wird sofort
  gespeichert und ist nach Neustart wieder da. Tippen verschiebt nichts.
- **Tiere:** Katze, Ziege, Ente als Skelett-Rigs (`Skeleton2D` + `Bone2D` + `Polygon2D`, Sockets `socket_kopf`,
  `socket_ruecken`, `socket_pfote`, Animationen `stehen`/`laufen`). Zustandsmaschine Laufen, Stehen, Fressen,
  Schlafen, Spielen (automatischer Wechsel im Hof) und Arbeiten (aus dem Spielstand). Antippen öffnet das
  Info-Panel: Name, Level, Zuneigung, Rolle, Beschäftigung, Beschreibung, Arbeitsplatz-Auswahl,
  „Zur Arbeit schicken/Zurück holen“, Streicheln, Füttern (verbraucht 1 Futter), Accessoire-Auswahl je Slot.
- **Accessoires:** Strohhut hängt am `socket_kopf` der Katze und wandert mit der Animation mit; Slot-Logik für
  `kopf`, `ruecken`, `pfote` inkl. Ausweich-Slot ist getestet.
- **Daten & Design:** 8 JSON-Dateien (16 Tierarten, 30 Items, 16 Accessoires, 5 Gebiete, 13 Gebäude, 10 Rezepte,
  16 Quellen, Kurven); `docs/design/tierliste.md`, `progression.md` (Meilensteine Tag 1, Woche 1, Monat 1,
  Monat 3), `roadmap.md`; Anti-Softlock-Test (13 Tests, Erreichbarkeit ab Startkatze per Fixpunkt, Gegenproben).
- **Tests (alle grün):** Test-Runner 52 Tests / 1797 Prüfungen; Welt-Prüfung (Agent 3) 35 Prüfungen;
  Tier-Prüfung (Agent 4) 50 Prüfungen; headless-Start 0 Fehler.
- **Prototyp-Starthilfe:** Damit Katze, Ziege und Ente sofort sichtbar sind, ergänzt `Main` beim Start das
  Starttrio und Startvorräte (Holz 6, Stein 6, Futter 4) aus `data/kurven.json` (`prototyp_start_tiere`,
  `start_ressourcen`). Im fertigen Spiel sind beide Listen leer; `GameState.neues_spiel()` startet weiter nur
  mit der Startkatze.

## 3. Was ist Platzhalter (klar als `[PLATZHALTER]` markiert)

- **Gebiete:** Wildpfad (Brunnen, Frösche), Lichtung (Run-Start), Bergwerk (Stolleneingang), Stadt
  (Rathaus, Kolosseum, Eierladen, Ausstatter) sind einfache Platzhalter-Bühnen mit Vektor-Formen.
- **Stadt-Dienste und tiefe Mechanik:** Brutkasten, Eierladen, Ausstatter, Kolosseum, Rathaus öffnen
  Platzhalter-Dialoge mit Kurzbeschreibung.
- **Tiere:** 13 von 16 Tierarten haben noch keinen Rig (zeigen Platzhalter); nur Katze, Ziege, Ente haben
  Skelett-Rigs.
- **Accessoires:** nur der Strohhut hat eine Grafik; alle anderen Teile nutzen markierte Vektor-Platzhalter
  (Hut, Rucksack, Pfotenband).
- **Gebäude/Deko:** Nur Farmhaus und Stall haben eigene Art-Szenen; Deko nutzt Vektor-Platzhalter aus
  `scenes/world/gebiet_layout.gd`.
- **Nicht implementierte Mechanik:** Idle-Produktion (Offline-Sekunden werden berechnet, aber nicht in
  Ressourcen umgerechnet), Kämpfe, Runs, Dungeons, Kolosseum, Brutkasten, Crafting, Questsystem,
  Online/Gilden/Tausch, Audio, App-Icon.

## 4. Was kommt als Nächstes (Vorschlag, priorisiert)

1. **Debug-APK bauen und auf Gerät prüfen:** JDK 17, Android-SDK, Debug-Keystore einrichten (Abschnitt 5),
   APK exportieren, Start im Querformat/Vollbild, Touch, Pause/Resume testen.
2. **Qualitäts-Pass Grafik (Auflage des Nutzers):** Gebäude, Schatten, Tier-Rigs auf Endniveau heben; Deko- und
   Stadt-Grafikpfade in `data/gebaeude.json` füllen; Austausch läuft schon heute nur über `grafik`/`rig` und die
   Hintergrund-Szene `assets/art/hof/hof_hintergrund.tscn`.
3. **Idle und Arbeit:** Produktionsraten aus `kurven.json` auf Hof und Arbeitsorte anwenden, Offline-Ertrag
   daraus berechnen und anzeigen, Arbeitsanimationen an echten Arbeitsorten.
4. **Inhalte:** Runs (Lichtung), Dungeon (Bergwerk), Kolosseum (Stadt), Brutkasten/Eierladen/Ausstatter/Rathaus,
   Questsystem mit Freischaltungen; weitere Tier-Rigs und Accessoire-Grafiken.
5. **Feinschliff:** Audio (Busse Master/Music/SFX/UI), App-Icon, weitere Tests, Release-Key und AAB für Google Play
   (targetSdk 36).

## 5. Offene Build-Schritte für die Debug-APK

Godot 4.8 und die Export-Templates 4.8 (inkl. `android_debug.apk`) sind auf dem Rechner vorhanden.
Es fehlen (in den Editor-Settings sind die Pfade schon eingetragen):

1. **JDK 17** nach `C:/Users/peter/AppData/Roaming/Godot/java-sdk-17` (mit `bin/java.exe` und `bin/keytool.exe`).
   Auf dem Rechner gibt es nur JRE 8.
2. **Android-SDK** nach `C:/Users/peter/AppData/Roaming/Godot/android-sdk` mit `platform-tools`,
   `platforms;android-36`, `build-tools;36.1.0`, `cmdline-tools;latest`.
3. **Debug-Keystore** nach `C:/Users/peter/AppData/Roaming/Godot/keystores/debug.keystore` (Befehl in
   `tests/REVIEW.md`).
4. Dann: `godot --headless --path . --export-debug "Android Debug" build/farmingfighters-debug.apk`
5. APK auf einem Android-Gerät installieren und prüfen (in dieser Umgebung nicht möglich).

Der letzte Export-Versuch endete mit Exit-Code 1 (Keystore, Java-SDK, `platform-tools` fehlen).

## 6. Einstieg und Dateien

- **Spiel starten (Fenster):** `"$HOME/godot-tools/editor/Godot_v4.8-stable_win64_console.exe" --path .`
- **Tests:** `"$HOME/godot-tools/editor/Godot_v4.8-stable_win64_console.exe" --headless --path . --script res://tests/run_tests.gd`
- **Vorschaubilder:** `docs/vorschau/` (`01_hof.png`, `02_info_panel.png`, `03_accessoires.png`, `04_arbeit.png`,
  `05_stadt_platzhalter.png`, `06_wildpfad_platzhalter.png`, `07_dienst_platzhalter.png`, `08_hof_spielen.png`)
- **Review/Abnahme:** `tests/REVIEW.md` · **Plan:** `docs/plan.md` · **Stil-Leitfaden:** `docs/stil_leitfaden.md`
- **Schema:** `data/schema/schema.md` · **Design:** `docs/design/` · **Aufgaben:** `docs/aufgaben/`
