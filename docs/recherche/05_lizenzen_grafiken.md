# Rechtlich nutzbare Grafiken, KI-Bilder und Lizenzdokumentation

Kein Rechtsrat. Bei bezahlten Assets oder Veröffentlichung juristisch prüfen.

## Lizenzquellen

- **Kenney** (kenney.nl): alle Assets CC0, kommerziell erlaubt, keine Namensnennung nötig. Logo von Kenney nicht separat verwenden.
- **OpenGameArt:** Lizenz pro Asset verschieden (CC0, CC-BY, CC-BY-SA, OGA-BY, GPL). Bei mehreren angebotenen Lizenzen genügt eine. CC-BY-SA ist für Closed-Source-Shops heikel, weil keine Zusatzbeschränkungen erlaubt sind → für uns besser CC0 oder CC-BY.
- **itch.io:** Keine plattformweite Lizenz; jeder Creator legt sie selbst fest. Fehlt sie, beim Creator fragen. Generierte KI-Inhalte müssen kenntlich gemacht werden.
- **CC0** = keine Attribution verlangt (Credit trotzdem gut). **CC-BY 4.0** = TASL: Title, Author, Source, License; Änderungen kennzeichnen.
- Meiden: NC (keine kommerzielle Nutzung), ND (keine Bearbeitung), SA, GPL in Closed-Source, „royalty-free“ ohne konkrete Lizenz.

## KI-generierte Bilder

- US Copyright Office (Jan 2025): Rein KI-Generiertes ist nicht urheberrechtsfähig; Schutz entsteht nur an menschlich geschaffenen Elementen (Auswahl, Anordnung, Bearbeitung).
- Deutschland: § 2 Abs. 2 UrhG verlangt eine persönliche geistige Schöpfung. Ohne menschlichen Anteil regelmäßig kein Schutz → fremde KI-Bilder kaum exklusiv nutzbar, eigene nicht wirksam gegen Kopien geschützt.
- Zusatzrisiken: Ähnlichkeit zu Trainingsdaten/Stilen, Marken- und Persönlichkeitsrechte.
- Praxis: Kern-Art aus CC0 oder mit dokumentiertem Eigenanteil; KI ergänzend. Tool, Modell, Prompt und Datum festhalten.
- EU AI Act Art. 50 (ab 2.8.2026): Anbieter kennzeichnen maschinenlesbar; Deployer offenbaren Deepfakes (Ausnahme u. a. eindeutig künstlerische Werke).
- Google Play Policy zu KI-Inhalten: Pflicht zu Meldewegen für Apps, die selbst KI-Inhalte erzeugen. Für statische KI-Grafiken nicht einschlägig.

## Dokumentation im Repo

- `assets/CREDITS.md` mit einer Zeile pro Asset: Pfad · Titel · Autor · Quell-URL · Lizenz + Version + URL · Abrufdatum · Änderungen · KI ja/nein (Tool, Prompt) · kommerziell erlaubt.
- Original-Lizenztexte unter `assets/licenses/` ablegen.
- Godot: MIT-Text der Engine (`Engine.get_license_text()`) und `GODOT_COPYRIGHT.txt` in den Credits aufführen.

## Quellen

- Kenney: https://kenney.nl/support
- OpenGameArt FAQ: https://opengameart.org/content/faq
- CC Attribution (TASL): https://wiki.creativecommons.org/wiki/Recommended_practices_for_attribution
- itch.io Quality Guidelines: https://itch.io/docs/creators/quality-guidelines
- CC BY 4.0: https://creativecommons.org/licenses/by/4.0/deed
- US Copyright Office Part 2: https://www.copyright.gov/ai/Copyright-and-Artificial-Intelligence-Part-2-Copyrightability-Report.pdf
- EU AI Act Art. 50: https://ai-act-service-desk.ec.europa.eu/en/ai-act/article-50
- UrhG § 2: https://www.gesetze-im-internet.de/urhg/__2.html
- Godot Lizenzen: https://docs.godotengine.org/en/stable/tutorials/legal/complying_with_licenses.html
- Google Play KI-Inhalte: https://support.google.com/googleplay/android-developer/answer/13985936?hl=en
