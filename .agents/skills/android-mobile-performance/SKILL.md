---
name: android-mobile-performance
description: Android und Mobile-Performance für Godot 4 - Querformat, Touch, Safe Areas, Renderer, Budgets, Export, Akku.
quelle: Freebuff-Konto-Skill des Nutzers (Stand 25.12.2026)
---

# Android und Mobile-Performance (Godot 4)

- Format: Querformat fest, logische Basis 16:9 (z. B. 640×360), `stretch/mode = canvas_items`, `aspect = expand` für 20:9. UI mit Ankern/Containern; Safe Area über `DisplayServer.get_display_safe_area()` auch nach dem ersten Frame und nach Resume; HUD an Notches/Kameraecken anpassen.
- Touch: `InputEventScreenTouch`/`InputEventScreenDrag` oder `Input.get_vector`; Touchziele ≥ 44–48 dp (ca. 9 mm), genug Abstand. Keine Hover-Information als einzige Quelle. Ziehen mit klarer Vorschau und Ablagezone. Erster Tipp = Hinweis, zweiter = Aktion, wo Missklicks drohen.
- Lebenszyklus: bei `NOTIFICATION_APPLICATION_PAUSED` Logik/Audio stoppen und speichern; bei `RESUMED` Offline-Zeit über Unix-Zeitstempel nachrechnen (Cap, z. B. 12 h) und neu zeichnen. Zurück-Taste (`NOTIFICATION_WM_GO_BACK_REQUEST`) schließt das oberste Menü, sonst zum Hof; nie unerwartet beenden.
- Renderer: für 2D zuerst Compatibility (OpenGL, breite Gerätebasis), Mobile (Vulkan) auf neueren Geräten testen, Forward+ meiden. `Engine.max_fps` 60 (30 im Spartakt), `physics_ticks_per_second` so niedrig wie möglich.
- Budgets als Ziel: 60 fps Mittelklasse, ≥ 30 fps Einstiegsgeräte, < 150 Draw Calls pro Gebiet, < 150 MB Speicher, Gebietswechsel < 500 ms, Start < 3 s. Immer auf echtem Gerät messen (Monitore, Profiler, Logcat), erst messen, dann optimieren.
- Technik: Atlanten, `TileMapLayer` statt vieler Einzelsprites, Object Pools für VFX/Zahlen/Projektile, keine Allokationen (Arrays, Strings, Dictionaries) im Hot-Path, Signale statt Polling, `VisibleOnScreenEnabler2D` für Offscreen-Logik, Szenen klein halten und bei Bedarf laden (`preload` nur für Kerninhalte).
- Licht/VFX: `CanvasModulate` für Tageszeit statt Vollflächen-Overlays; `PointLight2D` sparsam (4–8, kleine Texturen, keine Schattenkarten auf schwachen Geräten); `CPUParticles2D` bevorzugen, `GPUParticles2D` nur für wenige Effekte; Bildschirm-Schnee im `CanvasLayer`, nicht als Weltobjekte.
- Speichern: nur `user://`, atomar (temp + rename), versioniert, kein Schreiben pro Frame; Autosave bei Gebietswechsel und Pause. Keine sensitiven Daten im Klartext.
- Export (Godot 4.x): Android-SDK/Java-SDK über den Editor einrichten; Test-Preset APK nur `arm64-v8a`, Play-Preset AAB; Package-Name früh festlegen (auf Play unveränderlich); Google Play verlangt API 36 (seit 31.08.2026); Release-Key sicher außerhalb des Repos, Berechtigungen minimal, Immersive/Vollbild und Edge-to-Edge testen.
- Geräte-Checkliste: kleiner Bildschirm, Notch, Rotation gesperrt, Hintergrund/Resume, Flugmodus, lautlos, Energiesparen/Thermal, Logcat auf Fehler.
