---
name: godot-4-gdscript
description: Godot 4 und GDScript - typisierter Code, Szenen, Signale, Ressourcen, Lebenszyklus, Fallstricke.
quelle: Freebuff-Konto-Skill des Nutzers (Stand 25.12.2026)
---

# Godot 4 und GDScript

- Stand prüfen: Godot 4.x (Dezember 2026: 4.8-stabil). Projektversion in `project.godot` lesen. Keine Godot-3-APIs: `CharacterBody2D` statt `KinematicBody2D`, `await` statt `yield`, `.instantiate()` statt `.instance()`, `Time.get_ticks_msec()` statt `OS.get_ticks_msec()`, `PackedStringArray`, `deg_to_rad`, `@export`/`@onready`.
- Statisch typisieren: `var x: int`, `func f(a: Sprite2D) -> void`, `@export var speed: float = 120.0`, `@onready var label: Label = $Label`. Typed Arrays und Dictionaries (ab 4.4) nutzen, wo sinnvoll. Warnungen ernst nehmen.
- Szenen klein halten, Composition statt tiefer Vererbung. Szenen per `preload()` oder `@export var scene: PackedScene`; kein `load()` im Hot-Path; keine absoluten Node-Pfade.
- Signale typisiert deklarieren (`signal picked(item_id: String, amount: int)`). Verbindungen in `_ready`, dynamische in `_exit_tree` trennen. Kein Querzugriff über viele Ebenen; EventBus nur für seltene globale Ereignisse.
- Lebenszyklus: `_ready` läuft nach den Kindern. `_process(delta)` für Sichtbares, `_physics_process(delta)` für Physik/Gameplay. Timer über `Timer` oder `await get_tree().create_timer(t).timeout`. Kein `await` in `_process`.
- Ressourcen (`.tres`/`.res`) für Daten. Geladene Resources sind geteilt: Für veränderbare Instanzen `duplicate(true)` nutzen.
- GDScript-4-Feinheiten: Lambdas, `Callable`, `bind()`. `int / int` ist Ganzzahldivision, Float mit `/ 2.0` erzwingen. Vor Zugriff auf möglicherweise freigegebene Objekte `is_instance_valid()` prüfen. Nach `queue_free()` keine Referenz mehr nutzen.
- Stil: klare Namen, kurze Funktionen mit einer Aufgabe, `enum` statt bool-Wildwuchs, keine Magic Numbers, Fehler nicht still schlucken (`push_warning`, `push_error`, `assert` in Debug).
- Vor Abgabe: headless auf Parse- und Skriptfehler prüfen (`godot --headless --path . --quit`), Szenen starten, Ausgabe auf Fehler lesen.
