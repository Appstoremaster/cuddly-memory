# Schnittstellen Runde 4: Runs, Sammeln, Schilder (verbindlich)

Stand: 26.12.2026 · Agent 1 (Lead). Gilt für Logik-, Welt/UI-, Daten- und Test-Agenten.
Grafik-Regel unverändert: nur `Sprite2D` + PNG-Platzhalter, kein `Polygon2D`, kein `_draw()`.

## 1. GameState (core, Lead – bereits eingebaut)

- `GEBIETE_BASIS` (9): hof, stadt, kolosseum, waldsee, kreuzung, **nordpfad**, sackgasse, waldlichtung, westland.
- Konstanten: `SAMMELPLAETZE = ["holzfaellerlager", "erzmine", "steinbruch"]`, `SAMMEL_MAX_TIERE = 2`,
  `RUN_DAUER_SEKUNDEN = 240.0`, `RUN_MAX_TIERE = 5`.
- Spielstand neu: `runs` `{gesamt, beste_runde, beste_punkte}`, `sammelplaetze` `{spot: [tier_ids]}`,
  `gebiete_besucht` `[gebiet_ids]` (wird bei `gebiet_wechseln` ergänzt; Standard `["hof"]`).
- Methoden: `runs_daten() -> Dictionary`; `run_eintragen(runde: int, punkte: int)`; `beute_gutschreiben(beute: Dictionary)`
  (nur IDs aus `RESSOURCEN_BASIS`, nur positive Mengen); `sammelplaetze() -> Dictionary`;
  `sammelplatz_tiere(spot_id) -> Array`; `sammelplatz_tiere_setzen(spot_id, tier_ids: Array) -> bool`
  (max. 2, nur eigene Tiere, keine Doppelung; ein Tier wird vorher aus anderen Spots entfernt);
  `gebiete_besucht() -> Array`; `gebiet_besucht(id) -> bool`.
- EventBus neu: `runs_geaendert`, `sammelplaetze_geaendert`.
- Main (`scenes/main/main.gd`) ruft jede Sekunde `SammelLogik.anwenden(GameState, schritt)` (nur im normalen Spiel).

## 2. `scripts/runs/run_autobattler.gd` (Logik-Agent)

`class_name RunAutobattler extends RefCounted`

- Konstanten (Spiegel von `data/runs.json`): `DAUER_SEKUNDEN = 240.0`, `MAX_TIERE = 5`, `RUNDEN_SEKUNDEN = 3.0`,
  `MINIBOSS_ALLE = 5`, `BOSS_ALLE = 10`.
- `static func gebiete() -> Array` – Einträge `{id, name, beschreibung, beute_faktor: {holz,erz,stein,gold}, punkte_faktor}`
  aus `data/runs.json` (Fallback: waldlichtung, kreuzung, sackgasse).
- `static func gebiet_info(gebiet_id: String) -> Dictionary` – Eintrag oder `{}`.
- `static func format_zeit(sekunden: float) -> String` – `"M:SS"` (240.0 → `"4:00"`, 59.0 → `"0:59"`, 0 → `"0:00"`; aufgerundet).
- Felder: `dauer`, `verbleibend`, `gebiet_id`, `tier_ids` (Array), `runde` (1-basiert, aktueller Gegner), `besiegte`,
  `team_hp`, `team_hp_max`, `gegner_name`, `gegner_hp`, `gegner_hp_max`, `gegner_art` (`"normal"|"miniboss"|"boss"`),
  `punkte` (int), `beute` (`{"holz": float, "erz": float, "stein": float, "gold": float}`), `beendet` (bool),
  `sieg` (bool), `aufgegeben` (bool), `letzter_fehler` (String), `eingetragen` (bool).
- `func starte(tier_ids: Array, gebiet_id: String, seed: int = 0) -> bool`
  – akzeptiert 1..5 **eindeutige**, in `data/tiere.json` bekannte Tier-IDs und eine Gebiets-ID aus `runs.gebiete`.
  Sonst `false` + `letzter_fehler` (nichts gestartet). Bei Erfolg: Felder zurücksetzen, `team_hp_max = team_hp =`
  Summe `kampf.basis_leben`, Gegner für Runde 1 erzeugen. Deterministisch über `seed` (`RandomNumberGenerator`).
- `func tick(delta: float) -> Array` – gibt kurze Ereignis-Texte zurück; tut nichts nach `beendet`.
  - `verbleibend` um `delta` senken; bei `<= 0`: `verbleibend = 0`, `beendet = true`, `sieg = true` (falls nicht vorher
    besiegt), Ende.
  - Alle `RUNDEN_SEKUNDEN` (Rundentakt über `runden_zeit`): Team-Schaden =
    Summe `kampf.basis_angriff` × `(1 + 0.03 × (runde - 1))` × Zufall 0,9..1,1. Gegner-HP sinkt. Ist der Gegner
    besiegt: Beute `holz +1.0, erz +1.0, stein +1.0, gold +0.5` × `beute_faktor` des Gebiets (× 2 bei Miniboss, × 4 bei
    Boss); Punkte `+ int(10 × punkte_faktor × (2|4))`; `besiegte += 1`; `runde += 1`; neuer Gegner. Sonst schlägt der
    Gegner zurück: Team-Schaden **`(2.0 + runde × 0.3)`** × 1,5 (Miniboss) / × 2,2 (Boss) × Zufall 0,9..1,1; bei
    `team_hp <= 0`: `team_hp = 0`, `beendet = true`, `sieg = false`.
    > Korrektur nach Combat/Idle-Gegenprüfung (26.12.2026): Statt des Entwurfs `(6 + runde × 0.8)` gilt `(2.0 + runde × 0.3)`,
    > weil mit der Entwurfsformel jedes 5-Tier-Team verloren hätte (stärkstes Team stirbt Runde ~25).
  - Gegner: normal `HP = 40 + runde × 8`, Miniboss (jeder 5. Gegner) `110 + runde × 10`, Boss (jeder 10. Gegner)
    `220 + runde × 14`; Namen aus fester Liste (z. B. Wildschwein, Fuchs, Wolf, Schlange, Igel; Miniboss „Alpha-Wolf“,
    Boss „Waldtroll“). **Rundenbegriff:** `runde` ist die 1-basierte Gegner-Nummer; gekämpft wird alle 3 s (80 Takte in
    240 s = 4:00). Gegner brauchen je nach HP mehrere Takte, daher endet ein regulärer Lauf nach 80 Takten mit
    `sieg = true` (Team lebt) und teamabhängig z. B. `besiegte = 30`, `runde = 31` (= `besiegte + 1`), nicht mit 80/81.
- `func ergebnis() -> Dictionary` – `{beendet, sieg, aufgegeben, runde, besiegte, punkte, beute, gebiet_id, tier_ids,
  dauer, verbleibend}` (Kopien).
- `func werte_anwenden(game_state: Object) -> Dictionary` – nur einmal (`eingetragen`): `game_state.beute_gutschreiben(beute)`
  und `game_state.run_eintragen(besiegte, punkte)`; gibt `ergebnis()` zurück. Vor `beendet` → leeres Dictionary,
  kein Eintrag.
- `func aufgeben(game_state: Object) -> Dictionary` – beendet den Run (`beendet = true`, `sieg = false`, `aufgegeben = true`)
  und schreibt die bis dahin gesammelte Beute/Punkte über `werte_anwenden` gut.

## 3. `scripts/runs/sammel_logik.gd` (Logik-Agent)

`class_name SammelLogik extends RefCounted`

- `const FALLBACK` – `holzfaellerlager`: `{name: "Holzfällerlager", ressource: "holz", ertrag_pro_tier_minute: 2.0}`,
  `erzmine`: `{name: "Erzmine", ressource: "erz", ertrag_pro_tier_minute: 1.5}`,
  `steinbruch`: `{name: "Steinbruch", ressource: "stein", ertrag_pro_tier_minute: 2.0}`.
- `static func konfiguration() -> Dictionary` – `data/runs.json` → `"sammelplaetze"`, sonst `FALLBACK`.
- `static func spot_info(spot_id: String) -> Dictionary` – `{name, ressource, ertrag_pro_tier_minute}` oder `{}`.
- `static func ertrag_pro_minute(spot_id: String, anzahl_tiere: int) -> float` – 0 bei ungültigem Spot oder `<= 0`.
- `static func ertrag(spot_id: String, anzahl_tiere: int, sekunden: float) -> float` – Menge für `sekunden` (0 bei ungültig).
- `static func anwenden(game_state: Object, sekunden: float) -> Dictionary` – für alle drei Spots:
  `anzahl = game_state.sammelplatz_tiere(spot).size()`, Menge = `ertrag(...)`; bei Menge > 0
  `game_state.ressource_addieren(ressource, menge)`. Rückgabe `{spot_id: {"ressource": id, "menge": float}}` (nur Spots
  mit Menge > 0; sonst leeres Dict für den Spot weglassen). Negative/0 Sekunden → `{}` ohne Gutschrift.

## 4. UI-Panels und Welt (Welt/UI-Agent)

- `scenes/ui/guide_panel.gd` (`class_name GuidePanel`): `oeffnen()`, `ist_offen()`, `schliessen()`, `text_zeilen() -> Array`.
  Kompakt: Titel „Guide & Fortschritt“, **max. 4 kurze Mechanik-Zeilen** (Tiere/Wege/F150; Run 4:00 bis 5 Tiere
  Auto-Kampf; Sammeln im Ressourcenlager; Schilder in der Waldlichtung) + **eine Fortschrittszeile** aus GameState
  (`Gebiete x/9 · Tiere n · Runs k · Bester Run: r Gegner / p Punkte`). Schließen-Knopf.
- `scenes/ui/run_setup_panel.gd` (`class_name RunSetupPanel`): `oeffnen()`, `ist_offen()`, `schliessen()`,
  `gewaehlte_tiere() -> Array`, `gewaehltes_gebiet() -> String`, `tiere_umschalten(tier_id) -> bool`
  (true = jetzt gewählt; 6. Tier wird abgelehnt, max. 5), `gebiet_waehlen(gebiet_id) -> bool`,
  `run_starten() -> bool`. Zeigt eigene Tiere aus `GameState.alle_tiere()` als Toggle, Gebiete aus
  `RunAutobattler.gebiete()`, Knopf „Run starten (4:00)“ (nur mit ≥ 1 Tier aktiv) → startet das Run-Panel.
- `scenes/ui/run_panel.gd` (`class_name RunPanel`): `starten(tier_ids: Array, gebiet_id: String) -> bool`,
  `ist_offen()`, `ist_beendet()`, `timer_text() -> String`, `runde() -> int`, `fortschritt(sekunden: float) -> void`
  (ruft `RunAutobattler.tick`), `aufgeben() -> void`, `schliessen() -> void`, `ergebnis_text() -> String`.
  Anzeige: Titel „Run · <Gebiet>“, Timer `m:ss` (Start „4:00“), Runde, Team-HP, Gegner + HP, 3–4 Zeilen Log,
  Knopf „Aufgeben“. Bei Ende: `werte_anwenden(GameState)` einmal, Ergebnisanzeige (Sieg/Niederlage, Runde, Beute) + „Schließen“.
- `scenes/ui/sammel_panel.gd` (`class_name SammelPanel`): `oeffnen(spot_id: String)`, `ist_offen()`, `schliessen()`,
  `spot_id() -> String`, `tier_umschalten(tier_id) -> bool`, `gewaehlte_tiere() -> Array`, `ertrag_text() -> String`.
  Max. 2 Tiere je Spot (3. Klick abgelehnt), speichert über `GameState.sammelplatz_tiere_setzen(...)` + `SaveManager.speichern()`.
- Schilder/Lagerfeuer/Spots im Welt-Layout (`scenes/world/gebiet_layout.gd`): Tipp öffnet das jeweilige Panel
  (CanvasLayer, über HUD); Panels melden `ist_offen()` für `Main._ist_modal_offen()`. Während ein Run läuft (`RunPanel.ist_offen()`
  und nicht beendet): Tore/andere Panel-Aktionen zeigen einen kurzen Hinweis statt zu wechseln (kein Gebietswechsel mitten im Run).

## 5. Daten (`data/runs.json`, Agent 5)

```json
{
  "dauer_sekunden": 240,
  "max_tiere": 5,
  "runden_sekunden": 3.0,
  "miniboss_alle": 5,
  "boss_alle": 10,
  "gebiete": [
    {"id": "waldlichtung", "name": "Waldlichtung", "beschreibung": "Ausgewogen.", "beute_faktor": {"holz": 1.0, "erz": 1.0, "stein": 1.0, "gold": 1.0}, "punkte_faktor": 1.0},
    {"id": "kreuzung", "name": "Wald-Kreuzung", "beschreibung": "Mehr Begegnungen, mehr Punkte.", "beute_faktor": {"holz": 0.8, "erz": 0.8, "stein": 0.8, "gold": 1.2}, "punkte_faktor": 1.25},
    {"id": "sackgasse", "name": "Ressourcenlager", "beschreibung": "Mehr Rohstoffe.", "beute_faktor": {"holz": 1.4, "erz": 1.4, "stein": 1.4, "gold": 0.7}, "punkte_faktor": 0.9}
  ],
  "sammelplaetze": {
    "holzfaellerlager": {"name": "Holzfällerlager", "ressource": "holz", "ertrag_pro_tier_minute": 2.0},
    "erzmine": {"name": "Erzmine", "ressource": "erz", "ertrag_pro_tier_minute": 1.5},
    "steinbruch": {"name": "Steinbruch", "ressource": "stein", "ertrag_pro_tier_minute": 2.0}
  },
  "sammel_max_tiere_pro_spot": 2
}
```
