# Review gegen die Abnahme-Checkliste (Abschlussrunde AP2–AP4)

Stand: 26.12.2026 · Agent 6 (QA & Build) · Grundlage: Auftrag Abschnitt 10 (`PROMPT_REBUFF_FARM.md`).
Nichts ist als erledigt markiert, was nicht selbst ausgeführt oder angesehen wurde. Es lief alles auf Windows
mit Godot 4.8-stable; **kein** Android-Gerät und **kein** Emulator.

Legende: **offen** = nicht vorhanden/nicht prüfbar · **teilweise** = nur ein Teil selbst geprüft ·
**erledigt** = geprüft und in Ordnung (Einschränkungen stehen dabei).

## Abnahme-Checkliste (11 Punkte)

| # | Abnahmekriterium | Stand | Nachweis / Befund |
| --- | --- | --- | --- |
| 1 | APK startet im Querformat im Vollbild | **offen** | Projekt und Preset sind richtig gesetzt: `project.godot` (`window/handheld/orientation=0`, 1280×720, `canvas_items`/`expand`), `export_presets.cfg` „Android Debug“ (`screen/immersive_mode=true`, `arm64-v8a`, APK). Der Export scheitert aber an fehlendem JDK 17, Android-SDK und Debug-Keystore (siehe Build-Status). Kein Gerät/Emulator → Start nicht prüfbar. |
| 2 | Hof in 3/4-Perspektive und Stil aus Abschnitt 2 (keine Pixel-Optik) | **erledigt** (Prototyp) | `hof.png` selbst angesehen: Vektor-Comic mit weichen Konturen und warmen Farben, Hintergrund-Szene (`assets/art/hof/hof_hintergrund.tscn`), Farmhaus und Stall mit Dach **und** Front, Deko, drei Tiere, Tore, HUD. Keine Pixel-Optik. Vom Nutzer am 25.12.2026 für den Prototyp freigegeben (Auflage: Grafik strikt austauschbar, Feinschliff später). Grafik wird nur über `grafik` (Gebäude/Deko) und `rig` (Tiere) bzw. die dokumentierten Szenen-Schnittstellen geladen; interne Art-Knoten werden nicht angesprochen. Einschränkung: Deko-Pfade stehen im Code-Fallback, nicht in den Daten (Befund 5). |
| 3 | Wechsel zu Wildpfad, Lichtung und Stadt und zurück | **erledigt** (ohne Gerät) | Tore werden aus `data/gebiete.json` gebaut (Hof: links → Wildpfad, rechts → Stadt, unten → Lichtung; Wildpfad: rechts → Hof, unten → Bergwerk; Lichtung/Bergwerk/Stadt mit Rückweg). `scenes/world/pruefung_platzierung.gd`: **35 Prüfungen, 0 Fehler** (u. a. Tor Hof→Wildpfad, Wildpfad→Hof, Stadt mit 4 Diensten und Rückweg, alle 5 Szenen vorhanden). Screenshots `stadt.png`, `wildpfad.png`, `lichtung.png`, `bergwerk.png` selbst angesehen. Zurück-Taste → Hof: `scenes/main/main.gd:108-115` (Code gelesen, nicht am Gerät geprüft). |
| 4 | Mindestens Katze, Ziege und Ente mit Laufen, Fressen, Schlafen, Spielen | **teilweise** | Nach Agent-6-Befund 1–3 von Agent 1 behoben: Tiere starten verteilt (`START_POSITIONEN` in `core/game_state.gd`), Laufweite ±150 px bei 72 px/s, Zustandsdauern 1,2–6,5 s (`scripts/animals/tier.gd`). In neuen Screenshots von Agent 1 (`docs/vorschau/01_hof.png`, `08_hof_spielen.png`): drei Tiere frei verteilt sichtbar, bei der Katze der hüpfende Ball (Spielen). Futterschale (`_fressen_zeichnen`) und „Z“ (`_schlafen_zeichnen`) sind im Code und in der Zustandsmaschine, wurden aber in keinem Screenshot erwischt. Rigs mit `stehen`/`laufen` und Socket-Bones. Nicht auf Gerät geprüft. |
| 5 | Tier antippen, Infos sehen, interagieren | **erledigt** (ohne Gerät) | `panel.png` selbst angesehen: Info-Panel mit Name, Level, Rolle, Zuneigung + Balken, Beschäftigung, Beschreibung, Arbeit, Passiven, Arbeitsort-Auswahl, „Zur Arbeit schicken“, „Streicheln“, „Füttern (1 Futter)“, Accessoire-Auswahl je Slot. `scripts/animals/pruefung_tiere.gd`: **50 Prüfungen, 0 Fehler** (Trefferfläche findet die Katze, leere Stelle trifft nicht, Panel öffnet, Streicheln erhöht Zuneigung und zeigt Reaktion, Füttern ohne Futter ändert nichts / mit Futter wird 1 Futter verbraucht). Längere Texte sind nur per Scrollen sichtbar (Scrollbalken vorhanden) – kein Fehler. |
| 6 | Ein Tier zur Arbeit schicken und dort mit Animation sehen | **erledigt** (Logik/Prüfung; Optik im Screenshot schwach) | `pruefung_tiere.gd`: Katze im Hof als arbeitend markiert (`arbeit_aktiv`, Zustand `ARBEITEN`, Position am Arbeitsplatz), im Bergwerk bei der Arbeit sichtbar, „Zurück holen“ beendet den Zustand, Arbeitszustand bleibt nach Speichern/Laden erhalten. Code: `tier.gd` (`setze_aufstellung`, `arbeiten`-Zeichnung mit Spitzhacke und Staub), `tier_verwaltung.gd` (`_standort`). In `arbeit.png` ist das Werkzeug nur schwach zu erkennen (Befund 3). |
| 7 | Ein Accessoire über Socket auf einem Tier platzieren, es bewegt sich mit | **erledigt** (Prototyp, ohne Gerät) | `accessoires.png`: Katze mit Strohhut (`socket_kopf`), Ziege mit markiertem Platzhalter-Rucksack. `pruefung_tiere.gd:216-251`: Accessoire hängt als Kind des Bone `socket_kopf`, Abnehmen entfernt es, Ausweich-Slot wird genutzt, unbekannter Slot wird abgelehnt, bleibt nach Speichern/Laden erhalten. Rigs Katze/Ziege/Ente bieten dieselbe Schnittstelle (`zustand_setzen`, `socket`, `accessoire_anlegen`, `socket_namen`). Hut wandert im Stiltest mit der Animation mit (Agent-2-Nachweis). Pfote-Platzhalter an der Ente im Screenshot kaum zu sehen (Befund 7); alle Teile außer dem Strohhut sind markierte Platzhalter. |
| 8 | Ein Gebäude verschieben, die Position bleibt gespeichert | **erledigt** (ohne echte Maus im Fenster) | `scenes/world/pruefung_platzierung.gd`: Maus- und Touch-Ziehen verschieben Farmhaus/Stall, Tippen verschiebt nichts, Ziehen über den Rand wird begrenzt, Position ist nach Speichern → neues Spiel → Laden auf 0,01 px erhalten; Tippen auf das Rathaus öffnet den Dialog und verschiebt es nicht. `gebiet_layout.gd:629-656`: nach dem Verschieben wird sofort `SaveManager.speichern()` aufgerufen (Hinweis „Verschoben – Position gespeichert.“), zusätzlich Autosave alle 30 s, bei Pause und beim Schließen (`main.gd`). |
| 9 | Design-Dokumente: Tierliste, Progression, Roadmap | **erledigt** | `docs/design/tierliste.md` (16 Arten mit Rolle, Gebiet, Quelle inkl. N/Zeit, Arbeit, Produkt, Kampfstil, Seltenheit; Passiven 3/6/10; Kampfwerte; Freischaltreihenfolge), `docs/design/progression.md` (Meilensteine Tag 1, Woche 1, Monat 1, Monat 3; Wirtschaft; Runs/Dungeons/Kolosseum; Ausbau ohne Bauzeiten; Edelsteine nur für Skins/Designs/Deko; Anti-Softlock-Regeln), `docs/design/roadmap.md` (Prototyp echt/Platzhalter, Danach, offene Punkte). Stichproben gegen die Daten stimmen: Katze 0,8 Holz/min im Hof, Ziege 2,5 Holz/min + Milch 1,2/h + `ei_ziege` (Wildpfad, N=8, 300 s), Ente 1,2 Stein/min + Daunenfeder 1,0/h + `fund_ente` (Wildpfad, N=6), Kuh Butter 0,8/h ab Zuneigung 30 + `ei_kuh` (Stadt, N=12, 420 s); Runs 180 s / erweiterbar 60 s / Miniboss alle 5 / Boss alle 10. |
| 10 | Datendateien + automatischer Anti-Softlock-Test bestanden | **erledigt** | Alle 8 JSON-Dateien gültig und geladen: 16 Tierarten, 30 Items, 16 Accessoires (alle Slots, je Vorteil + Nachteil, positiver und negativer Wert), 5 Gebiete, 13 Gebäude, 10 Rezepte, 16 Quellen (genau eine Pflichtquelle je Tierart, `garantie_n >= 1` bei allen Ei-/Fundquellen, 9 Ei-Items mit je genau einem Quellen-Eintrag). Anti-Softlock-Test inhaltlich gelesen (`data/pruefungen/test_anti_softlock.gd`, 13 Tests): Fixpunkt-Erreichbarkeit ab Startkatze über Ausgänge, Quellen, Arbeit/Produkte, Gold (Stadt + Lichtung) und Rezepte; genau eine Pflichtquelle je Tier; Passive 3/6/10; Accessoire-Regeln; Gegenproben mit absichtlich kaputten Daten (Ente ohne Quelle → unerreichbar; unerreichbare Zutat → Rezept nicht herstellbar; Hof ohne Ausgang zur Stadt → Stadt und Kuh unerreichbar). Hinweis: Der Fixpunkt behandelt Quests als erreichbar, sobald `quests` definiert sind; die aktuellen Daten sperren kein Gebiet per Quest (Befund 9). |
| 11 | Liste: Was ist echt, was ist Platzhalter, was kommt als Nächstes | **erledigt** | `docs/abschluss.md` (Agent 1) mit echt / Platzhalter / nächste Schritte / offenen APK-Schritten; `docs/plan.md` Abschnitt 9 und `README.md` auf den Endstand gebracht; Vorschaubilder in `docs/vorschau/`. |

## Automatische Prüfläufe (26.12.2026)

Godot: `C:/Users/peter/godot-tools/editor/Godot_v4.8-stable_win64_console.exe` (4.8.stable).

| Lauf | Befehl | Ergebnis |
| --- | --- | --- |
| Start/Parse | `--headless --path . --quit` | Exit 0, **0** Zeilen mit `SCRIPT ERROR` / `ERROR` / `WARNING` |
| Test-Runner | `--headless --path . --script res://tests/run_tests.gd` | Exit 0 · **6 Dateien · 52 Tests · 1797 Prüfungen · 0 Fehler** · `TESTS_OK 52` · 0 `SCRIPT ERROR` |
| Welt/Gebäude (Agent 3) | `--headless --path . --script res://scenes/world/pruefung_platzierung.gd` | Exit 0 · **35 Prüfungen, 0 Fehler** |
| Tiere/Accessoires (Agent 4) | `--headless --path . --script res://scripts/animals/pruefung_tiere.gd` | Exit 0 · **PRUEFUNG_OK 50 Prüfungen** |

Tests je Datei im Runner:

| Datei | Tests | Inhalt |
| --- | --- | --- |
| `tests/test_zeitquelle.gd` | 9 | Offline-Zeit: 0, normal, Cap, Uhr zurück, Toleranz, Marke nie gesenkt |
| `tests/test_save_manager.gd` | 10 | Roundtrip, Überschreiben, kein `.tmp`-Rest, kaputte/fehlende Datei, Offline-Zeit beim Laden inkl. Cap, Uhr zurück, neuer Spielstand |
| `tests/test_game_state.gd` | 9 | Startkatze, jede Art nur einmal, Ressourcen nie negativ, Gebäude verschieben + speichern + laden, Accessoire-Slots, Gebietswechsel, `aus_dict`-Defaults |
| `tests/test_datenlader.gd` | 5 | Fehlende Datei = {}, fehlende Datendateien stürzen nicht ab, Standard-Cap |
| `tests/test_prototyp_start.gd` | 6 | **neu (Agent 6):** `prototyp_start_anwenden` – `neues_spiel()` bleibt bei Startkatze und 0 Ressourcen; Starttrio kommt mit `quelle = "prototyp"`, Katze bleibt `"start"`; Folgeaufruf (`false`) ändert nichts und füllt nichts auf; `frisches_spiel = true` schreibt `start_ressourcen` einmal gut; bestehende Tiere/Werte bleiben; jede Art nur einmal |
| `data/pruefungen/test_anti_softlock.gd` | 13 | Anti-Softlock (Agent 5), siehe Punkt 10 |

Grenzen der Tests: GDScript hat kein `try/catch`; ein Laufzeitfehler nach der ersten Prüfung einer Testmethode
würde nur durch fehlende Test-/Prüfungszahlen oder `SCRIPT ERROR` auffallen (Ausgabe darauf geprüft, 0 Treffer).
Der Fall „`data/kurven.json` fehlt“ konnte nicht ausgeführt werden, weil die Datendateien nicht verändert werden
dürfen; laut Code (`Datenlader.laden` liefert `{}`, Standardwerte `[]` und `{}`) ist `prototyp_start_anwenden`
dann wirkungslos.

Screenshots (in `build/pruefung/`, nach der Prüfung gelöscht; Spielfenster kurz geöffnet, nichts am System geändert):
`hof.png` (70 Bilder), `hof_spaet.png` (1000 Bilder), `stadt.png`, `wildpfad.png`, `lichtung.png`, `bergwerk.png`,
`panel.png`, `arbeit.png`, `accessoires.png` (+ Ausschnitt `duck_crop.png`), `dienst.png`. Alle selbst angesehen.

## Build-Status Android (Debug-APK)

**Kurz:** JDK 17, Android-SDK und Debug-Keystore fehlen weiterhin. Ein echter APK-Bau ist hier nicht möglich;
zusätzlich gibt es kein Android-Gerät und keinen Emulator zum Testen.

| Prüfpunkt | Ergebnis |
| --- | --- |
| Godot 4.8 Editor | vorhanden: `C:/Users/peter/godot-tools/editor/Godot_v4.8-stable_win64_console.exe` (4.8.stable) |
| Export-Templates 4.8 | vorhanden in `C:/Users/peter/AppData/Roaming/Godot/export_templates/4.8.stable/`: `android_debug.apk`, `android_release.apk`, `web_nothreads_debug.zip`, `web_nothreads_release.zip`. **Keine** Windows-/Linux-Templates. |
| Java-SDK 17 | **fehlt**: `C:/Users/peter/AppData/Roaming/Godot/java-sdk-17` existiert nicht. Auf dem Rechner gibt es nur JRE 8 (`C:/Program Files/Java/jre1.8.0_431`, kein `javac`/`keytool`). |
| Android-SDK | **fehlt**: `C:/Users/peter/AppData/Roaming/Godot/android-sdk` existiert nicht. |
| Debug-Keystore | **fehlt**: `C:/Users/peter/AppData/Roaming/Godot/keystores/debug.keystore` existiert nicht (in den Editor-Settings eingetragen, Passwort `android`). |
| Export-Preset | `export_presets.cfg` (unverändert): „Android Debug“ (Package `de.farmingfighters.prototype`, Landscape über Projekt, `arm64-v8a`, APK = `gradle_build/export_format=0`, kein Gradle-Build, Immersive Mode an, keine Berechtigungen) und „Desktop-Test“ (Windows, runnable=false). `exclude_filter="tests/*"`. |

Export-Versuch (26.12.2026):

```
"$HOME/godot-tools/editor/Godot_v4.8-stable_win64_console.exe" --headless --path . --export-debug "Android Debug" build/farmingfighters-debug.apk
```

Exit-Code: **1** · keine APK in `build/`. Kernmeldung:

```
ERROR: Cannot export project with preset "Android Debug" due to configuration errors:
Debug-Keystore wurde weder in den Editoreinstellungen noch im Profil konfiguriert.
Fehlerhafte Java-SDK-Einrichtung.
Das Android-SDK-Paket ‚platform-tools‘ konnte nicht gefunden werden.
ERROR: Project export for preset "Android Debug" failed.
```

Desktop-Versuch (frühere Runde): Exit-Code 1, weil die Windows-Templates fehlen (nicht installiert).

### Offene Schritte für die Debug-APK

1. **JDK 17** (z. B. Eclipse Temurin 17, ZIP) nach `C:/Users/peter/AppData/Roaming/Godot/java-sdk-17` entpacken.
   Danach muss es `.../java-sdk-17/bin/java.exe` und `.../bin/keytool.exe` geben (diese Pfade stehen bereits in den
   Editor-Settings).
2. **Android-SDK** nach `C:/Users/peter/AppData/Roaming/Godot/android-sdk` installieren (Commandline-Tools von
   Google, dann per `sdkmanager`): `platform-tools`, `platforms;android-36`, `build-tools;36.1.0`,
   `cmdline-tools;latest`. (Godot 4.8 nutzt laut `config.gradle` compileSdk/targetSdk 36, minSdk 24, buildTools 36.1.0.
   NDK 29.0.14206865 nur für Gradle-Builds nötig, nicht für die einfache APK.)
3. **Debug-Keystore** anlegen (Pfad wie in den Editor-Settings), sobald `keytool` da ist:
   `keytool -keyalg RSA -genkeypair -alias androiddebugkey -keypass android -keystore "C:/Users/peter/AppData/Roaming/Godot/keystores/debug.keystore" -storepass android -dname "CN=Android Debug,O=Android,C=US" -validity 9999 -deststoretype pkcs12`
   (Ordner `keystores` vorher anlegen.)
4. Danach erneut exportieren:
   `"$HOME/godot-tools/editor/Godot_v4.8-stable_win64_console.exe" --headless --path . --export-debug "Android Debug" build/farmingfighters-debug.apk`
5. APK prüfen (Paketname, Querformat, Signatur) und auf einem Android-Gerät installieren/testen. Beides ist in
   dieser Umgebung nicht möglich (kein `adb`, kein Gerät/Emulator).

## Befunde für Agent 1 (priorisiert, nicht von Agent 6 geändert)

**Nachtrag Agent 1 (26.12.2026):** Befund 1 (Startpositionen), 2 (`prototyp_start_vergeben` als Merker, Aufruf
idempotent) und 3 (Laufweite 150 px, Tempo 72 px/s, längere Zustandsdauern) sind behoben; Befund 8 (Doku) ist mit
`docs/abschluss.md` und dem aktualisierten `docs/plan.md` erledigt. Nach den Korrekturen liefen: Test-Runner
**52 Tests / 1797 Prüfungen / 0 Fehler**, Welt-Prüfung **35/0**, Tier-Prüfung **50/0**, headless **0 Fehler**.
Die Punkte 4–7 und 9–10 bleiben als Hinweise für den Qualitäts-Pass offen.

1. **mittel – Starttiere überlappen dauerhaft (behoben):** Alle Tiere starten auf derselben Position `[640, 420]`
   (`core/game_state.gd`, Default in `tier_hinzufuegen`), und `scripts/animals/tier.gd:41-42` begrenzt freie
   Bewegung auf ±46 px um den Heimatpunkt (`LAUF_WEITE`). Dadurch stehen Katze, Ziege und Ente aufeinander
   (`hof.png`, `hof_spaet.png` nach 1000 Bildern) und verdecken sich gegenseitig – auch die Zustands-Hinweise
   (Futterschale, „Z“, Ball). Vorschlag: unterschiedliche Startpositionen je Tier (z. B. in
   `prototyp_start_anwenden` oder `tier_verwaltung.gd` für Tiere ohne gespeicherte Position).
2. **klein – `prototyp_start_anwenden(true)` ist nicht idempotent:** `core/game_state.gd:51-67` schreibt
   `start_ressourcen` bei jedem Aufruf mit `true` erneut gut (im Test: 12 statt 6 Holz). `scenes/main/main.gd:67`
   ruft die Funktion nur einmal je neuem Spiel auf → im normalen Ablauf kein Fehler. Vorschlag: Merker im Spielstand
   (z. B. `prototyp_start_vergeben`) oder Aufruf absichern.
3. **klein – Hof wirkt wenig lebendig:** Laufweite ±46 px bei 44 px/s sieht eher wie Stehen mit leichtem Wackeln
   aus; Fressen/Schlafen/Spielen waren in meinen zwei Screenshots nicht zu sehen. Vorschlag: Laufweite auf
   ±90–140 px erhöhen, Zustandsdauern etwas länger, Hinweise größer (für den Prototyp-Eindruck „die Tiere leben“).
4. **klein – Kopplung an `assets/art/` im Fallback:** `scripts/animals/tier.gd:14` und
   `scripts/animals/platzhalter_accessoire.gd:8` preloaden `res://assets/art/vektor/comic_zeichner.gd` für Schatten,
   Platzhalter und Zustands-Hinweise. Grafik-Szenen werden nur über Daten/Schnittstellen genutzt; die Auflage
   „Grafik strikt austauschbar“ ist nicht verletzt, aber ein Zeichenhelfer in `assets/art/` bleibt eine Kopplung.
   Vorschlag: Helfer nach `scripts/` verschieben.
5. **klein – Deko-Grafikpfade nur im Code-Fallback:** `data/gebaeude.json` hat für Deko `grafik: ""`;
   die Pfade stehen in `scenes/world/gebiet_layout.gd:72-79`. Austausch klappt über diese eine Stelle, ein reiner
   Datenaustausch braucht zuerst `grafik`-Einträge. Beim Qualitäts-Pass Daten füllen und Fallback bereinigen.
6. **klein – Stadt-Platzhalter überlappen leicht:** `stadt.png` zeigt Rathaus/Eierladen und Ausstatter/Kolosseum
   dicht an dicht (`GEBAEUDE_FALLBACK`-Größen in `gebiet_layout.gd:80-83`, Positionen `:111-114`). Nur Platzhalter,
   Stadt-Details sind laut Scope zuletzt.
7. **klein – Pfote-Platzhalter an der Ente schwer erkennbar:** in `accessoires.png` (Ausschnitt geprüft) ist der
   Platzhalter-Ring am Fuß kaum zu sehen. Funktion ist geprüft; reine Optik des Platzhalters.
8. **Doku – Endstand fehlt:** `docs/abschluss.md` (Abnahmepunkt 11) fehlt; `docs/plan.md` Abschnitt 9 sagt noch
   „Jetzt laufen AP2/AP3/AP4“, Abschnitt 2/7 beschreiben die frühere VM-Umgebung. `project.godot` hat
   `config/icon` noch nicht gesetzt.
9. **Hinweis – Quests im Anti-Softlock-Test:** Der Fixpunkt behandelt Quests als erreichbar, sobald sie in
   `kurven.quests` stehen (`test_anti_softlock.gd:102-112`). Aktuelle Daten sperren kein Gebiet per Quest → kein
   Softlock-Risiko. Vor echten Quest-Sperren muss der Test Quest-Voraussetzungen mitprüfen.
10. **Hinweis – kein Audio:** Es gibt keine Musik/Sounds. Nicht Teil der Abnahme-Checkliste, aber in der Roadmap
    als offen führen.

## Frühere Befunde (erledigt)

- `core/save_manager.gd::laden()` schrieb die neue Uhr-Marke nicht zurück → von Agent 1 behoben (`_datei_schreiben`),
  Test `test_offline_zeit_beim_laden` grün.
- `scenes/world/gebiet_layout.gd:303`: `zusammen[schluessel] == ""` mit booleschem Wert (`platzierbar`) löste
  `SCRIPT ERROR: Invalid operands 'bool' and 'String'` aus → von Agent 1 behoben (Typ-Prüfung), headless 0 Fehler.
- Zurück-Taste wechselte das Gebiet trotz offenem Panel → `main.gd:241-251` (`_ist_modal_offen()`) prüft Panels mit
  `ist_offen()`; im Code gelesen, nicht auf Gerät geprüft.

## Offene Punkte / Wünsche

- `project.godot`: keine Änderung nötig; `config/icon` setzen, sobald es ein Icon gibt.
- `data/`: keine Schema-Änderung nötig; optional `grafik` für Deko/Gebäude füllen (Befund 5).
- `tests/`: `build/pruefung/` wurde aufgeräumt; `build/vorschau/` gehört Agent 1.
