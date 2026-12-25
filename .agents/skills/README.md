# Skills für dieses Projekt

## Vorhandene Skills vor der Installation

- `.agents/skills/`: existierte nicht.
- `.claude/skills/`: existierte nicht.
- Im Freebuff-Konto vorhanden: 15 Skills (u. a. mooswinkel-*, godot-4-gdscript, game-architecture,
  cozy-game-design, progression-balancing-idle, farming-crafting-inventory, roguelite-dungeons,
  auto-battle-combat, pixel-art-animation-vfx, android-mobile-performance, ui-ux-audio,
  brainstorming, writing-plans, executing-plans, find-skills, skill-creator, mcp-builder, agent-browser).
- Externe Skill-Quelle (z. B. Skills-Marktplatz) nicht nötig, weil die Konto-Skills die geforderten Themen abdecken.

## Installierte Skills

Alle wurden vor der Installation gelesen und als Kopie unter `.agents/skills/<name>/SKILL.md` abgelegt.
Quelle: **Freebuff-Konto-Skills** des Nutzers (Stand 25.12.2026).

| Skill | Zweck im Projekt | Agenten |
| --- | --- | --- |
| `godot-4-gdscript` | Typisiertes GDScript, Szenen, Signale, Godot-4-Fallstricke, headless-Prüfung | 1, 3, 4, 6 |
| `game-architecture` | Schichten, datengetrieben, Zustände, Speichern, Zufall, Testbarkeit | 1, 3, 4, 5 |
| `cozy-game-design` | Belohnung, Lernkurve, kein Druck, Atmosphäre | 5, 2, 4 |
| `progression-balancing-idle` | Zeithorizonte, Kurven, Wirtschaft, Offline-Deckel, Simulation | 5, 1 |
| `farming-crafting-inventory` | Items, Inventar, Produktionsketten, Tierhaltung, Rezepte | 5, 1 |
| `roguelite-dungeons` | Seeds, Wellen, Erreichbarkeit, faire Zufallsinhalte (Runs/Dungeons) | 5, 1 |
| `auto-battle-combat` | Rundenkampf, Spezialangriffe, Determinismus, Balancierung | 5, 1 |
| `android-mobile-performance` | Querformat, Safe Areas, Touch, Renderer, Akku, Export, Geräte-Checkliste | 1, 3, 6 |
| `ui-ux-audio` | HUD, Menüs, Zurück-Taste, Kontrast, Audio-Busse | 3, 4, 2 |

## Bewusst nicht installiert

| Skill | Grund |
| --- | --- |
| `pixel-art-animation-vfx` | Der Auftrag verlangt ausdrücklich **keine Pixel-Optik**. |
| `mooswinkel-*` | Gehört zu einem anderen Projekt. |
| `mcp-builder`, `skill-creator`, `find-skills`, `agent-browser` | Kein Bezug zum Prototyp-Auftrag. |

## Prozess-Skills

`brainstorming`, `writing-plans` und `executing-plans` bleiben als Konto-Skills verfügbar und werden nicht
kopiert.

## Lücke

Für **Testen** und **Code-Review** gibt es keinen eigenen Konto-Skill. Diese Themen decken die Testregeln der
 oben genannten Skills, die Abnahme-Checkliste im Auftrag und `docs/aufgaben/agent-6.md` ab.
