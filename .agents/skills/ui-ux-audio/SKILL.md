---
name: ui-ux-audio
description: UI/UX und Audio für mobile Spiele - HUD, Touch-Menüs, Kontraste, klare Rückmeldung, Audio-Busse, reduzierte Bewegung.
quelle: Freebuff-Konto-Skill des Nutzers (Stand 25.12.2026)
---

# UI/UX und Audio

- Eine klare Informationshierarchie: Was kann ich jetzt tun, was habe ich, was kommt als Nächstes? Wichtige Ressourcen und Ziele immer sichtbar, Details in Menüs. HUD-Leisten ruhig halten und nicht mit Hintergrunddetails überladen.
- Menüs als Szenen mit Zustandsmaschine (öffnen, schließen, Zurück-Taste). Modals blockieren die Szene darunter sichtbar; Schließen über Zurück-Taste und klaren „X“-Knopf. Kein Menü ohne Ausweg.
- Touch-Bedienung: Ziele ≥ 44–48 dp, Abstände, keine Hover-Abhängigkeit, erstes Tippen zeigt Hinweis, zweites führt aus, wo Missklicks drohen. Ziehen mit Vorschau, Slots mit klarer Ablagezone. Scrollen mit Trägheit, Listen groß genug.
- Feedback: Jede Aktion braucht sofortige Rückmeldung (Zahl, Ton, kleine Animation, Hervorhebung). Fehler nicht nur rot markieren, sondern den Grund nennen („Zu wenig Gold“). Erfolg feiern, aber kurz.
- Zahlen und Text: lesbar formatieren (Tausenderpunkte, große Zahlen kurz wie 12,4 k), Kontrast mindestens 4,5:1 für Text, dunkle Kontur oder Schatten auf hellen Flächen, Schriftgrößen auf Handy nicht unter 14–16 px effektiv. Eine Sprache pro Projekt konsistent.
- Barrierefreiheit: Option „Bewegung reduzieren“ (Schnee, Sway, Flackern, Rauch aus), Textgröße/Lesbarkeit, keine reinen Farbunterscheidungen (auch Form/Symbol), Pause und Zeitraffer, keine blinkenden Flächen.
- Audio: Busse `Master`, `Music`, `SFX`, `UI`; Lautstärke getrennt einstellbar und gespeichert. Ruhige Schleifenmusik pro Stimmung (Tag, Abend, Run), kurze klare SFX (Klick, Münze, Ernte, Treffer), UI-Töne leiser als Weltgeräusche.
- Sound-Design: keine schrillen Spam-Töne bei Auto-Kämpfen (Dichte begrenzen, gleiche Töne dämpfen), Variation über Pitch ±5–10 %, Stille als Stilmittel. Audio pausiert im Hintergrund (`NOTIFICATION_APPLICATION_PAUSED`).
- Performance: keine Audio-Streams pro Frame erzeugen, Schleifen vorladen, nur sichtbare/aktive Quellen abspielen, SFX-Pool begrenzen.
- Tests: Klickpfade auf kleinen Bildschirmen und mit Notch, Zurück-Taste, Menü öffnen/schließen, Speichern der Einstellungen, Lautstärke-Regler, Kontrast auf Schnee und Nacht.
