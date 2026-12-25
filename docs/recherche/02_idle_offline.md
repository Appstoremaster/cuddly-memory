# Idle-Mechaniken und Offline-Fortschritt

## Zeitquellen in Godot

- `Time.get_unix_time_from_system()` liefert UTC-Sekunden, hängt aber an der **Systemuhr**, die der Nutzer verstellen kann.
- `Time.get_ticks_msec()` / `get_ticks_usec()` sind monoton, laufen aber nur seit dem Start der Engine.
- Regel: **innerhalb** einer Sitzung monotone Ticks nutzen, **zwischen** Sitzungen UTC-Wanduhr mit Absicherung. Immer UTC speichern, nie Lokalzeit.

## Formel für Offline-Fortschritt

- `elapsed = clamp(now_utc - last_seen_utc, 0, CAP)`; `reward = elapsed * rate`.
- Negatives Delta ergibt 0. Den gespeicherten Zeitstempel dabei **nicht** senken.
- **High-Water-Mark (Ratchet):** höchste je akzeptierte Wanduhrzeit speichern. Bei zurückgedrehter Uhr nichts gutschreiben und die Marke stehen lassen. So zahlt „zurückdrehen, warten, vordrehen“ nicht doppelt.
- Kleine Rückwärtssprünge (bis ca. 2 Minuten) als normale Uhrkorrektur behandeln.
- **Cap:** Offline-Zeit hart begrenzen (Vorschlag 8–12 h, einstellbar). Der Cap ist der eigentliche Regler für Rückkehr und begrenzt den Schaden von Uhr-Manipulation.
- Kein Simulieren über Frames: geschlossene Formel verwenden.

## Android-spezifisch

- `SystemClock.elapsedRealtime()` ist monoton seit dem Boot (inklusive Deep Sleep), startet bei Neustart aber neu.
- In Godot ab 4.4 über `JavaClassWrapper.wrap("android.os.SystemClock")` erreichbar (nur im Android-Build).
- Auf Android gibt es kein `NOTIFICATION_WM_CLOSE_REQUEST`. Die App kann jederzeit im Hintergrund beendet werden.
- Deshalb: Speichern bei `NOTIFICATION_APPLICATION_PAUSED`, zusätzlich periodisch (z. B. alle 30 s) und beim Zurück-Button.

## Server-Validierung (später)

- Architektur so anlegen, dass die Zeitquelle austauschbar ist (`core/`-Klasse mit `now_utc()` und `elapsed()`), damit später Serverzeit und idempotente Claims (`claim_id`) möglich sind.
- Bei Ranglisten, Handel oder bezahlter Währung gehört die Uhr auf den Server. Play Integrity und Play Billing serverseitig prüfen.
- Für den reinen Offline-Prototyp genügen Cap und Ratchet. Nicht hart bestrafen: Reisen oder eine falsche Uhr nach Batteriewechsel sehen wie Cheaten aus.

## Quellen

- Godot Time-Klasse: https://docs.godotengine.org/en/stable/classes/class_time.html
- Android SystemClock: https://developer.android.com/reference/android/os/SystemClock
- Offline Progress (Incremental Games): http://incrementalgames.org/guides/how-to-implement-offline-progress
- Quit-Requests: https://docs.godotengine.org/en/stable/tutorials/inputs/handling_quit_requests.html
- JavaClassWrapper: https://docs.godotengine.org/en/stable/tutorials/platform/android/javaclasswrapper_and_androidruntimeplugin.html
- Play Integrity: https://developer.android.com/google/play/integrity/beta/standard
- Play Billing (Verify purchases): https://developer.android.com/google/play/billing/security
