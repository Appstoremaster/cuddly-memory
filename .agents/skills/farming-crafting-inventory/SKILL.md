---
name: farming-crafting-inventory
description: Farming, Crafting und Inventar - Anbauzyklen, Produktionsketten, Items, Stacks, Crafting, Handel, Saves.
quelle: Freebuff-Konto-Skill des Nutzers (Stand 25.12.2026)
---

# Farming, Crafting und Inventar

- Item-Datenbank zuerst: stabile String-IDs, Name, Icon, Kategorie, Seltenheit, `max_stack`, Wert, Tags. Alles datengetrieben.
- Inventar als reine Datenklasse: Slots `{item_id, amount, meta}`. Operationen add/remove/move/split/merge/swap mit klaren Rückgabewerten (Rest, Erfolg). Stack-Logik: gleiche ID und gleiche Meta bis `max_stack`, dann nächster Slot. Kapazität, Overflow (Truhe, Postfach, Boden) und Signal „voll“.
- Farming-Zyklus: Zustände (leer → gesät → keimt → wächst → reif → geerntet). Wachstum über Zeitstempel oder Spielzeit-Ticks. Gießen, Boden und Dünger als Modifikatoren der Dauer. Ernte liefert Menge und Qualität über eigenen RNG.
- Tierhaltung: Produkte pro Zeit, Versorgung/Futter, Zuneigung. Ertrag über Zeitstempel nachrechnen (auch offline), Cap beachten.
- Produktionsketten: Verarbeitung als Daten (Rezept: Inputs → Outputs, Dauer, Gebäude, Freischaltung). Mehrere Stufen planbar, ohne Zwang (Zwischenlager, klare Anzeige).
- Crafting/Shop/Handel: Rezepte und Angebote als Daten. Transaktionen atomar: prüfen → entnehmen → hinzufügen; bei Fehler nichts ändern. Preise aus zentraler Tabelle.
- Qualität/Boni: Qualitätsstufen als Daten mit Multiplikator, keine Sonderfälle im Code.
- Zeit und Offline: beim Laden Zeitdifferenz berechnen und Felder, Tiere, Öfen nachrechnen. Begrenzen (Cap), damit nichts Unendliches entsteht.
- Persistenz: Saves versionieren. Inventar und Felder mit IDs speichern, nie mit Objekt-Indizes. Migrationen bei Umbenennungen. Tests mit vollem Inventar und Randfällen.
- UI-Anbindung: UI hört auf Signale (`changed`) und liest nur Daten. Ziehen, Teilen, Zusammenführen mit Touch und Maus. Sortier- und Filterfunktionen. Bestätigung bei Wegwerfen/Verkaufen.
- Tests: add/remove/stack/split, Wachstum mit festen Zeitpunkten, Offline-Cap, Rezept-Transaktionen, Kapazitätsgrenzen.
