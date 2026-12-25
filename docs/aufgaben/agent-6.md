# Aufgabenblatt Agent 6 (Tests, Review, Android-Build)

**Eigentum:** `tests/`, `export_presets.cfg`.
**Nicht anfassen:** `project.godot`, `core/`, `data/`, `scenes/`, `assets/`, `scripts/`.

## Test-Framework (Vorgabe für alle)
- Runner: `tests/run_tests.gd` (`extends SceneTree`), Aufruf:
  `"$HOME/godot-tools/editor/Godot_v4.8-stable_win64_console.exe" --headless --path . --script res://tests/run_tests.gd`
  Exit-Code 0 = alle Tests grün, 1 = mindestens ein Fehler. Gibt am Ende eine Zusammenfassung aus
  (`TESTS_OK <n>` oder `TESTS_FEHLER <f>` und je Fehler eine Zeile).
- Testdateien: `res://tests/test_*.gd` und `res://data/pruefungen/test_*.gd` (Agent 5), jeweils `extends RefCounted`,
  Methoden `test_*() -> void`. Der Runner setzt vor jedem Test `pruefer` (Instanz von `tests/test_basis.gd`) als
  Eigenschaft oder global; Helfer: `pruefer.pruefe_wahr(bedingung, meldung)`, `pruefer.pruefe_gleich(ist, soll, meldung)`,
  `pruefer.pruefe_nicht_gleich(...)`, `pruefer.pruefe_nahe(ist, soll, toleranz, meldung)`.
- Autoloads stehen im `--script`-Modus **nicht** zur Verfügung. Der Runner richtet sie selbst ein: Skripte laden,
  Instanzen als Knoten unter der Wurzel benennen (`EventBus`, `GameState`, `SaveManager`) oder direkt instanziieren.
  `Datenlader` und `Zeitquelle` sind `class_name`-Klassen und direkt nutzbar.

## Aufgaben
1. Test-Framework + Kern-Tests:
   - `Zeitquelle.offline_berechnen`: 0, normale Dauer, Cap, negative Zeit (Uhr zurück), Toleranz 120 s, Marke wird nie gesenkt.
   - `SaveManager`: Roundtrip (speichern → laden → Werte gleich), zweites Speichern überschreibt, Temp-Datei bleibt nicht
     liegen, kaputte JSON-Datei liefert `false`, fehlende Datei liefert `false`, Offline-Zeit beim Laden korrekt
     (feste Zeitstempel), erster Start gibt keine Offline-Zeit. Testpfade unter `user://test_...` und danach löschen.
   - `GameState`: Startkatze vorhanden, jede Art nur einmal (`tier_hinzufuegen` doppelt = false), Ressourcen nie negativ,
     `ressource_abbuchen` bei zu wenig = false, Gebäude verschieben + speichern + laden = Position erhalten,
     Accessoire je Slot setzbar, unbekannter Slot = false, Gebiet wechseln nur wenn freigeschaltet, `aus_dict`
     ergänzt fehlende Felder.
   - `Datenlader`: fehlende Datei = {}, fehlende Datendateien crashen nicht.
2. `export_presets.cfg`: Android-Preset „Android Debug“ (Package `de.farmingfighters.prototype`, Landscape, `arm64-v8a`,
   Debug-APK, Immersive Mode an, keine unnötigen Berechtigungen) und ein Desktop-Test-Preset.
3. Android-Build-Status prüfen und dokumentieren (nichts erfinden):
   - Godot 4.8 Editor: `$HOME/godot-tools/editor/Godot_v4.8-stable_win64_console.exe`
   - Export-Templates 4.8 sind installiert (`$HOME/AppData/Roaming/Godot/export_templates/4.8.stable/`).
   - Editor-Settings zeigen `java_sdk_path = C:/Users/peter/AppData/Roaming/Godot/java-sdk-17` und
     `android_sdk_path = C:/Users/peter/AppData/Roaming/Godot/android-sdk` – beide Pfade existieren derzeit nicht.
   - Versuch: `"...console.exe" --headless --path . --export-debug "Android Debug" build/farmingfighters-debug.apk`
     (Zielordner `build/` ist in `.gitignore`). Ergebnis und Fehlermeldung wörtlich in den Bericht.
   - Offene Schritte für den APK-Build kurz auflisten (JDK 17, Android-SDK: cmdline-tools, platform-tools, build-tools,
     Plattform; wo sie laut Editor-Settings hin müssen). Nichts Großes herunterladen, nichts am System ändern.
4. Review gegen die Abnahme-Checkliste (Abschnitt 10 des Auftrags) vorbereiten: `tests/REVIEW.md` mit Haken und
   Befunden, Stand AP0.

## Übergabe
Geänderte Dateien, ausgeführte Befehle mit Ergebnis (Testanzahl, Fehler, Export-Versuch), offene Punkte,
Wünsche an `project.godot`/Schema.
