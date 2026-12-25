# cuddly-memory – Tier-Farm-Idle-Prototyp (Godot 4)

**Farming Fighters** (Package `de.farmingfighters.prototype`). Godot-4-Projekt (GDScript) für Android, Querformat, Vollbild.
Auftrag und Abnahmekriterien: [PROMPT_REBUFF_FARM.md](PROMPT_REBUFF_FARM.md).
Regeln für alle Agenten: [AGENTS.md](AGENTS.md).

## Stand

AP0 (Projektgerüst) ist fertig. Stiltest und Test-Setup laufen. Der Plan steht in [docs/plan.md](docs/plan.md).

## Ordner

| Ordner | Inhalt |
| --- | --- |
| `core/` | Kernsysteme ohne Grafik (Agent 1): Zustand, Speichern, Offline-Zeit, EventBus |
| `scenes/main/` | Hauptszene und Verkabelung (Agent 1) |
| `scenes/world/`, `scenes/ui/` | Gebiete, Tore, Gebäude-Platzierung, HUD (Agent 3) |
| `scenes/animals/`, `scripts/animals/` | Tier-Rigs, Zustände, Interaktion, Accessoires (Agent 4) |
| `data/` | Datendateien (Agent 5), `data/schema/` (nur Agent 1) |
| `assets/art/`, `assets/rigs/` | Grafik und Skelett-Rigs (Agent 2) |
| `tests/` | Tests (Agent 6) |
| `docs/recherche/` | Rechercheergebnisse mit Quellen |
| `docs/plan.md` | Projektplan, Arbeitspakete, offene Fragen |
| `docs/design/`, `docs/aufgaben/` | Design-Dokumente (Agent 5), Aufgabenblätter (Agent 1) |
| `.agents/skills/` | Installierte Skills für alle Agenten |
| `tools/` | Hilfsskripte (Godot holen, Git-Worktrees anlegen) |
