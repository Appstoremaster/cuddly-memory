# Review gegen die Abnahme-Checkliste (Stand AP0)

Stand: 25.12.2026 · Agent 6 (QA & Build) · Grundlage: Auftrag Abschnitt 10 (`PROMPT_REBUFF_FARM.md`).
Nichts ist als erledigt markiert, was nicht existiert oder nicht geprüft wurde.

Legende: **offen** = nicht vorhanden/nicht prüfbar · **teilweise** = Kernlogik getestet, Darstellung/UI offen ·
**erledigt** = geprüft und in Ordnung.

| # | Abnahmekriterium | Stand | Wie geprüft / Befund |
| --- | --- | --- | --- |
| 1 | APK startet im Querformat im Vollbild | offen | Preset „Android Debug“ angelegt (Querformat über `project.godot`: `handheld/orientation=0`, `screen/immersive_mode=true`). Export-Versuch scheitert an fehlendem JDK 17, Android-SDK (platform-tools) und Debug-Keystore. Kein Android-Gerät/Emulator vorhanden; Start nicht prüfbar. |
| 2 | Hof in 3/4-Perspektive und Stil aus Abschnitt 2 (keine Pixel-Optik) | offen | Stiltest überarbeitet: luftiger Hof, gestaffelter Hintergrund (Hügel + Baumhaine), weichere Farben/Schatten, Katze/Ziege/Ente als Skelett-Rigs. Vorschau `assets/art/stiltest/stiltest_vorschau.png` von Agent 1 angesehen; Freigabe durch den Nutzer steht aus (Stiltest-Gate). |
| 3 | Wechsel zu Wildpfad, Lichtung und Stadt und zurück | teilweise | Kernlogik durch automatische Tests grün: `gebiet_wechseln` nur bei freigeschalteten Gebieten, `hof` ist Start, „zurück zum Hof“ über Zurück-Taste in `main.gd` (Code gelesen, nicht am Gerät geprüft). Gebietsszenen (`scenes/world/*.tscn`) fehlen noch (Agent 3); `Main` zeigt bis dahin graue Platzhalter und eine Platzhalter-Navigation. Nicht im Spielfenster geprüft. |
| 4 | Mindestens Katze, Ziege und Ente mit Laufen, Fressen, Schlafen, Spielen | teilweise | Drei Rigs (Katze, Ziege, Ente) von Agent 2 vorhanden, mit Animationen `stehen` und `laufen` (in der Stiltest-Szene läuft `stehen`; `laufen` ist angelegt, aber nicht im Bild geprüft). Fressen/Schlafen/Spielen und Einbindung ins Spiel fehlen (Agent 4, nach dem Gate). |
| 5 | Tier antippen, Infos sehen, interagieren | offen | Info-Panel/Interaktion noch nicht vorhanden (Agent 4). |
| 6 | Ein Tier zur Arbeit schicken und dort mit Animation sehen | teilweise | Zustand durch Test grün: `tier_arbeit_setzen` setzt `arbeitsort`, `zustand="arbeiten"`, `beschaeftigung="arbeit"`; Zurückholen setzt `laufen`/`frei`. Arbeitsort-Darstellung und Animation fehlen (Agent 4). |
| 7 | Ein Accessoire über Socket auf einem Tier platzieren, es bewegt sich mit | teilweise | Zustand durch Test grün: `accessoire_anlegen` je Slot (`kopf`, `ruecken`, `pfote`), Leeren, unbekannter Slot/Tier = false. Im Stiltest geprüft: Katze als Skelett-Rig, Strohhut am `socket_kopf` wandert in einem zweiten Screenshot-Lauf mit der Animation mit. Platzierung im Spiel über UI fehlt (Agent 4). |
| 8 | Ein Gebäude verschieben, die Position bleibt gespeichert | teilweise | Kernlogik durch Test grün: `gebaeude_verschieben` → `speichern` → `neues_spiel` → `laden` ergibt Position auf 0,01 px genau wieder. Ziehen mit Finger/Maus in der Hof-Szene fehlt (Agent 3). Nicht im Spielfenster geprüft. |
| 9 | Design-Dokumente: Tierliste, Progression, Roadmap | offen | `docs/design/` ist leer; Agent 5 startet nach dem Stiltest-Gate. |
| 10 | Datendateien + automatischer Anti-Softlock-Test bestanden | offen | Datendateien fehlen noch (`data/` enthält nur `schema/`). Der Runner führt `res://data/pruefungen/test_*.gd` automatisch mit; dort liegt noch keine Datei. Fallback ohne Datendateien ist getestet (Startkatze, Standard-Cap 12 h, Spielstart ohne Daten). |
| 11 | Liste: Was ist echt, was ist Platzhalter, was kommt als Nächstes | offen | `docs/abschluss.md` wird am Ende von Agent 1 geschrieben. |

## Automatische Tests (Stand AP0)

Aufruf:

```
"$HOME/godot-tools/editor/Godot_v4.8-stable_win64_console.exe" --headless --path . --script res://tests/run_tests.gd
```

- Dateien: `tests/test_basis.gd` (Framework), `tests/run_tests.gd` (Runner), `tests/test_zeitquelle.gd`,
  `tests/test_save_manager.gd`, `tests/test_game_state.gd`, `tests/test_datenlader.gd`.
- Letzter Lauf nach Korrektur durch Agent 1: **33 Tests, 173 Prüfungen, 0 Fehler** (Exit-Code 0).
  Der frühere Befund in `core/save_manager.gd` (siehe unten) ist behoben.
- Vor dem ersten Lauf in einer frischen Kopie einmal `--headless --path . --import` ausführen
  (baut den `class_name`-Cache für `Zeitquelle` und `Datenlader`).
- Der Runner richtet die Autoloads `EventBus`, `GameState`, `SaveManager` selbst unter `root` ein, weil Godot
  im `--script`-Modus keine Autoloads startet.
- Schutz gegen stille Laufzeitfehler: Führt eine Testdatei weniger Tests aus als sie hat, oder läuft eine
  Testmethode ohne eine einzige Prüfung durch, meldet der Runner einen Fehler.
- Grenze: GDScript hat kein `try/catch`. Ein Laufzeitfehler mitten in einer Testmethode nach der ersten Prüfung
  beendet nur diese Methode; das sieht der Runner nicht. Die Ausgabe ist deshalb auf `SCRIPT ERROR` zu prüfen.

## Build-Status Android (Debug-APK)

**Kurz:** JDK 17, Android-SDK und Debug-Keystore fehlen weiterhin. Ein echter APK-Bau ist damit hier nicht möglich;
zusätzlich gibt es kein Android-Gerät und keinen Emulator zum Testen.

| Prüfpunkt | Ergebnis |
| --- | --- |
| Godot 4.8 Editor | vorhanden: `C:/Users/peter/godot-tools/editor/Godot_v4.8-stable_win64_console.exe` (4.8.stable) |
| Export-Templates 4.8 | vorhanden in `C:/Users/peter/AppData/Roaming/Godot/export_templates/4.8.stable/`: `android_debug.apk`, `android_release.apk`, `web_nothreads_debug.zip`, `web_nothreads_release.zip`. **Keine** Windows-/Linux-Templates. |
| Java-SDK 17 | **fehlt**: `C:/Users/peter/AppData/Roaming/Godot/java-sdk-17` existiert nicht. Auf dem Rechner gibt es nur ein JRE 8 (`C:/Program Files/Java/jre1.8.0_431`, kein `javac`/`keytool`). |
| Android-SDK | **fehlt**: `C:/Users/peter/AppData/Roaming/Godot/android-sdk` existiert nicht. |
| Debug-Keystore | **fehlt**: `C:/Users/peter/AppData/Roaming/Godot/keystores/debug.keystore` existiert nicht (in den Editor-Settings eingetragen, Passwort `android`). |
| Export-Preset | `export_presets.cfg` angelegt: „Android Debug“ (Package `de.farmingfighters.prototype`, Landscape über Projekt, `arm64-v8a`, APK = `gradle_build/export_format=0`, kein Gradle-Build, Immersive Mode an, keine Berechtigungen gesetzt) und „Desktop-Test“ (Windows, runnable=false). |

Export-Versuch (Befehl und Ausgabe):

```
"$HOME/godot-tools/editor/Godot_v4.8-stable_win64_console.exe" --headless --path . --export-debug "Android Debug" build/farmingfighters-debug.apk
```

Exit-Code: **1** · `build/` bleibt leer. Kernmeldung:

```
ERROR: Cannot export project with preset "Android Debug" due to configuration errors:
Debug-Keystore wurde weder in den Editoreinstellungen noch im Profil konfiguriert.
Fehlerhafte Java-SDK-Einrichtung.
Das Android-SDK-Paket ‚platform-tools‘ konnte nicht gefunden werden.
ERROR: Project export for preset "Android Debug" failed.
```

Desktop-Versuch (`--export-debug "Desktop-Test" build/farmingfighters-desktop.exe`): Exit-Code 1, weil die
Windows-Templates `windows_debug_x86_64.exe` / `windows_release_x86_64.exe` nicht installiert sind.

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

## Befund in `core/` (von Agent 1 behoben)

**Behebung (Agent 1):** `SaveManager.laden()` schreibt die aktualisierten Zeitstempel jetzt sofort atomar in
dieselbe Datei zurück (`_datei_schreiben`). Testlauf danach: 33 Tests, 173 Prüfungen, 0 Fehler (Exit-Code 0).

**Datei:** `core/save_manager.gd`, Funktion `laden`, Zeilen 63–73 (Fehler sichtbar im Test
`tests/test_save_manager.gd :: test_offline_zeit_beim_laden`).

**Ursache:** `laden()` rechnet die Offline-Zeit aus den Zeitstempeln der Datei aus und setzt die neue Marke
(`uhr_marke_utc`, `zuletzt_gesehen_utc`) nur im Speicher von `GameState`. Die Datei bleibt unverändert, bis das
nächste Speichern läuft (Autosave nach 30 s, Gebietswechsel, Pause). Wird dieselbe Datei vorher ein zweites Mal
geladen (z. B. App wird innerhalb von 30 s beendet oder abstürzt, oder eine Sicherung wird zurückkopiert), wird
dieselbe Offline-Zeit noch einmal gutgeschrieben: erster Ladevorgang 3600 s, zweiter Ladevorgang mit gleicher Uhr
ebenfalls 3600 s statt 0 s.

**Vorschlag (Agent 1):** Am Ende von `laden()` die aktualisierten Zeitstempel sofort auf die Datei schreiben
(z. B. `speichern(pfad)`), oder die Marke in einer kleinen Begleitdatei ablegen, bevor `EventBus.spielstand_geladen`
gesendet wird. Erwartung des vorhandenen Tests: zweites Laden derselben Datei mit gleicher Zeit liefert 0 Sekunden.

**Sonst keine Befunde.** `DirAccess.rename_absolute` überschreibt auf Windows ein vorhandenes Ziel
(Test `test_zweites_speichern_ueberschreibt` grün), `.tmp`-Dateien bleiben nicht liegen.

## Offene Punkte / Wünsche

- `project.godot`: keine Änderung nötig. Wunsch für später: `config/icon` setzen, sobald ein Icon existiert.
- `data/`: `data/pruefungen/` wird vom Runner automatisch mitgelesen, sobald Agent 5 Dateien `test_*.gd` anlegt.
  Jede Testklasse braucht `var pruefer` (sonst meldet der Runner einen Fehler).
- `tests/` ist bei `export_presets.cfg` über `exclude_filter="tests/*"` aus dem APK ausgeschlossen.
