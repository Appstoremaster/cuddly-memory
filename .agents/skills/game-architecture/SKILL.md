---
name: game-architecture
description: Game Development und Architektur für Godot 4 - Szenenaufbau, Daten, Signale, Zustände, Speichern, Erweiterbarkeit, Testbarkeit.
quelle: Freebuff-Konto-Skill des Nutzers (Stand 25.12.2026)
---

# Game Development und Architektur (Godot 4)

- Schichten trennen: Daten (Resources/`.tres` oder JSON), Regeln/Simulation (reine GDScript-Klassen ohne Knoten), Darstellung (Szenen, Animation, Audio). Regeln müssen ohne Szene testbar sein.
- Datengetrieben: Items, Pflanzen, Gegner, Räume, Rezepte, Kosten und Kurven in Resources/Tabellen. Stabile String-IDs. Neue Felder mit Standardwert ergänzen. Neue Inhalte nur durch neue Daten, nicht durch Kerncode-Änderungen.
- Kommunikation: Signale nach oben, Methodenaufrufe nach unten. EventBus (Autoload) nur für seltene globale Ereignisse. Wer sendet, kennt die Empfänger nicht.
- Zustände: endliche Zustandsmaschine (enum + match oder State-Klassen) für Spielphasen, Kämpfe, Szenen und Tiere. Keine verstreuten bool-Flags.
- Zeit: eine Quelle für Spielzeit (Ticks, Pause, Zeitraffer). Nicht `Time.get_ticks_msec()` und Timer mischen. Pause über `get_tree().paused` und `process_mode`. Offline-Zeit über Unix-Zeitstempel, gedeckelt.
- Speichern: versioniertes Schema (`save_version`), Migrationen für alte Stände, atomar schreiben (temp + rename), Pfade unter `user://`, keine Knoten serialisieren. Save, Load und Migrationen testbar halten.
- Zufall: eigener `RandomNumberGenerator` mit Seed pro System (Karte, Loot, Kampf), abgeleitete Seeds. Kein globaler Zufall in der Simulation.
- Erweiterbarkeit: kleine Szenen, klare Schnittstellen, Feature-Flags für Halbfertiges, keine tiefen Vererbungsketten.
- Performance: Object Pools für Projektile, VFX und Zahlen. Signale statt Polling. Keine Arbeit pro Frame ohne Änderung (dirty flags). Kein `await` im Hot-Path.
- Dokumentation: kurze Notizen zu Systemgrenzen, Save-Schema und Datenfeldern. Namen einheitlich in einer Sprache.
