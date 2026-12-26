# cuddly-memory – Tier-Farm-Idle-Prototyp (Godot 4)

**Farming Fighters** (Package `de.farmingfighters.prototype`). Godot-4-Projekt (GDScript) für Android, Querformat, Vollbild.
Auftrag und Abnahmekriterien: [PROMPT_REBUFF_FARM.md](PROMPT_REBUFF_FARM.md).
Regeln für alle Agenten: [AGENTS.md](AGENTS.md).

## Stand

**Runde 3 (26.12.2026):** Stadt auf 3200×1800 vergrößert (Rathaus mittig, Ausrüstungsladen, Eierladen in Eiform), geschwungener Nordweg mit fernem Kolosseum, anfangs gesperrt durch Speer-Wachen (frei nach Waldsee-Besuch, kurzer Hinweis beim Tippen), neues begehbares „Unbenanntes Land“ im Westen, Waldsee als Waldgebiet mit großem See, Teich und Fluss nach Südwesten (kein Brunnen, Angelplatz). Zurück-Taste/Escape führt zurück in den Hof. Details: `docs/welt_topologie.md`, `tests/REVIEW.md` Abschnitt „Runde 3“.

**Runde 2 (26.12.2026):** Die Vektor-Pipeline ist gestoppt. Alle Grafiken sind jetzt austauschbare `Sprite2D`-Nodes
mit PNG-Platzhaltern in `assets/art/` (1:1 überschreibbar, Liste: `assets/art/PLATZHALTER.md`, Stil: `docs/stil_leitfaden.md`).
Neue Welt mit 7 Gebieten und Nahtstellen (`docs/welt_topologie.md`): großer, scrollbarer Hof (3200×2000, `Camera2D` mit
Clamping, transparenter Zaun, platzierbare Wege im Hay-Day-Prinzip mit Speichern), Stadt mit Rathaus, Ausrüstungsladen,
Eierladen in Eiform, Nordweg zum Kolosseum mit Speer-Wachen, Westtor und Südweg zum Waldsee, Kreuzung mit Fluss und
Brücke, Waldlager (Holzfällerlager, Erzmine, Steinbruch) und Waldlichtung in ewiger Dämmerung. Oranger Ford F150 am
Westausgang des Hofs: Tipp startet die Fahrt in die Stadt (Motorsound synthetisiert), Rückfahrt aus der Stadt nach rechts.
Tiere sind reine Sprite-Tiere ohne Hüte/Default-Accessoires. Alles Weitere (echt / Platzhalter / nächste Schritte /
offene APK-Schritte): [docs/abschluss.md](docs/abschluss.md).
Plan: [docs/plan.md](docs/plan.md) · Review: [tests/REVIEW.md](tests/REVIEW.md) · Vorschau: `docs/vorschau/`.

## Ordner

| Ordner | Inhalt |
| --- | --- |
| `core/` | Kernsysteme ohne Grafik (Agent 1): Zustand, Speichern, Offline-Zeit, EventBus |
| `scenes/main/` | Hauptszene und Verkabelung (Agent 1) |
| `scenes/world/`, `scenes/ui/` | Gebiete, Tore, Gebäude-Platzierung, HUD (Agent 3) |
| `scenes/animals/`, `scripts/animals/` | Tiere als Sprite2D-Placeholder, Zustände, Interaktion, Accessoires (Agent 4) |
| `data/` | Datendateien (Agent 5), `data/schema/` (nur Agent 1) |
| `assets/art/` | PNG-Platzhalter (1:1 überschreibbar) + `PLATZHALTER.md` + Stil-Referenz (Agent 2) |
| `tests/` | Tests (Agent 6) |
| `docs/recherche/` | Rechercheergebnisse mit Quellen |
| `docs/plan.md` | Projektplan, Arbeitspakete, offene Fragen |
| `docs/design/`, `docs/aufgaben/` | Design-Dokumente (Agent 5), Aufgabenblätter (Agent 1) |
| `.agents/skills/` | Installierte Skills für alle Agenten |
| `tools/` | Hilfsskripte (Godot holen, Git-Worktrees anlegen) |
