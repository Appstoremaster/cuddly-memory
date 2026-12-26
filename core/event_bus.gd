extends Node
## Globaler EventBus (Autoload "EventBus").
## Nur seltene, globale Ereignisse. Wer sendet, kennt die Empfänger nicht.
## Gehört Agent 1. Änderungswünsche an Agent 1 melden.

signal gebiet_gewechselt(gebiet_id: String)
signal ressourcen_geaendert(ressource_id: String, neuer_wert: float)
signal tier_geaendert(tier_id: String)
signal tier_hinzugefuegt(tier_id: String)
signal gebaeude_geaendert(instanz_id: String)
signal weg_geaendert(instanz_id: String)
signal weg_werkzeug_geaendert
signal fortschritt_geaendert(schluessel: String)
signal runs_geaendert
signal sammelplaetze_geaendert
signal spielstand_geladen()
signal spielstand_gespeichert()
signal hinweis(text: String)
