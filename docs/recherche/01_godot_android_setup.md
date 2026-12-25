# Godot 4: 2D-Projekt für Android (Querformat, Vollbild)

Stand der Engine: **Godot 4.8-stable** (veröffentlicht 10.12.2026, neueste stabile Version).

## Renderer

- Für 2D auf Android **Compatibility** (OpenGL/GLES3) wählen. Das ist die breiteste Gerätebasis und die Empfehlung der Docs für 2D.
- In `project.godot` setzen: `rendering/renderer/rendering_method="gl_compatibility"` **und** `rendering_method.mobile="gl_compatibility"`.
- `Mobile` (Vulkan) und `Forward+` nur auf neueren Geräten testen; nicht als Standard für den Prototyp.

## Auflösung und Skalierung

- Logische Basis **1280×720** (16:9), `display/window/stretch/mode="canvas_items"`, `display/window/stretch/aspect="expand"`.
  So gibt es keine schwarzen Balken auf 20:9-Geräten.
- UI mit Ankern und Containern bauen. Notches über `DisplayServer.get_display_safe_area()` beachten (auch nach dem ersten Frame und nach Resume).
- Querformat: `display/window/handheld/orientation = 0` (Landscape, Standard).

## Vollbild

- Android-Exportoption `screen/immersive_mode` blendet die Systemleisten aus (Standard aktiv).
- Ab 4.5 gibt es `screen/edge_to_edge` (Standard aus), um randlos unter die Systemleisten zu zeichnen. Auf echtem Gerät prüfen.

## Touch

- `InputEventScreenTouch` (press/release, `index`, `double_tap`, `long_press`) und `InputEventScreenDrag`.
- `input_devices/pointing/emulate_mouse_from_touch` ist standardmäßig `true`: Ein Finger erzeugt zusätzlich Mausklicks. Nicht doppelt behandeln.
- `emulate_touch_from_mouse` für Desktop-Tests.
- Touchziele mindestens 44–48 dp.

## Export (APK) und Voraussetzungen

| Godot | JDK | Platform-Tools | Build-Tools | Platform | NDK / CMake |
| --- | --- | --- | --- | --- | --- |
| 4.3 / 4.4 | OpenJDK 17 | 34.0.0+ | 34.0.0 | 34 | r23c / 3.10.2.4988404 |
| 4.5 | OpenJDK 17 | 35.0.0+ | 35.0.0 | 35 | r28b / 3.10.2.4988404 |
| 4.8 | noch nicht geprüft (siehe offene Punkte) | – | – | – | – |

- Export-Templates müssen **exakt zur Engine-Version** passen (`Godot_v4.8-stable_export_templates.tpz`, ca. 1,35 GB).
- Preset-Felder: `package/unique_name` (Package-Name früh festlegen, auf Google Play unveränderlich), `version/code`, `version/name`, `architectures/arm64-v8a`, Keystore, „Export With Debug“ aus.
- AAB für Google Play, APK nur zum Testen.
- Google Play verlangt seit 31.08.2026 **targetSdk 36** (API 36). Für den Prototyp (Debug-APK) unwichtig, für eine spätere Veröffentlichung entscheidend.
- Android SDK und JDK 17 sind in dieser VM **nicht installiert** und müssen zuerst eingerichtet werden (ca. 2–3 GB).

## Quellen

- Godot 4.5 Android-Export: https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_android.html
- Multiple resolutions: https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html
- Renderer-Übersicht: https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html
- Touch-Eingabe: https://docs.godotengine.org/en/stable/tutorials/inputs/input_examples.html
- Export-Klasse Android: https://docs.godotengine.org/en/4.5/classes/class_editorexportplatformandroid.html
- Releases (4.8-stable): https://github.com/godotengine/godot/releases/tag/4.8-stable
