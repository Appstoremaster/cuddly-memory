---
name: auto-battle-combat
description: Automatische Kämpfe und Kampfsysteme - feste Ticks, Zustände, Spezialangriffe, Trefferchance, Determinismus, Lesbarkeit.
quelle: Freebuff-Konto-Skill des Nutzers (Stand 25.12.2026)
---

# Auto-Battle und Kampfsysteme

- Simulation und Darstellung trennen: Der Kampf läuft als reine Regelklasse in festen Ticks (z. B. 10–20 pro Sekunde) mit eigenem Seed. Die Szene liest nur Ereignisse (Angriff, Treffer, Tod, Spezial bereit) und spielt Animationen.
- Zeitstruktur: Zustände je Kämpfer (Bereit, Windup, Strike, Recover, Betäubt, Tot). Dauern als Daten; Angriffsintervall = Basis − Tempo-Faktor mit Untergrenze. Kein `delta` in der Regelberechnung, nur Ticks.
- Schadensformel zentral und dokumentiert: Basis + Angriff, multiplikative Boni in fester Reihenfolge, Rüstung als Mitigation mit Untergrenze 1, Schild vor Leben, Dornen/Raserei als klar benannte Modifikatoren. Werte auf Min/Max begrenzen.
- Treffer und Ausweichen: Chance aus Stat-Differenz, Grenzen (z. B. 5–98 %), ein zentraler Wurf je Angriff. Zufall nur über Seed-RNG, nie `randf()`/`Math.random()`.
- Spezialangriffe: datengetrieben (Kosten, Cooldown, Zielregel, Schadensmultiplikator, Zusatzeffekt, Bedingung). Fehlende Einträge fallen sichtbar auf Standard zurück und werden als Lücke dokumentiert.
- Auto-Entscheidungen: Heilung/Ration nur unter klarer Schwelle, Spezial nur wenn bereit und sinnvoll; Prioritäten als einfache, testbare Regeln. Manuelle Eingriffe (Spezial, Ration, Tempo) bleiben optional und ändern den Seed nicht.
- Wellen und Bosse: Wellenplan als Daten (Kampf/Ereignis/Boss, jeder n-te Kampf Boss), Gegnerstufe und Skalierung als Formel mit Kappe. Bossphasen über HP-Schwellen und feste Zugfolge.
- Ereignisse mit Wahl: 2 Optionen, datengetrieben, Ergebnis in den Run-Modifikator-Stack; gleicher Seed und gleiche Wahl = gleiches Ergebnis.
- Lesbarkeit: klare Zustandsanzeigen (HP, Schild, Ausdauer, Spezial-CDs), Angriffe mit sichtbarer Vorwarnung, Trefferfeedback, keine unlesbaren Zahlenwolken. Tempo-Regler (1×, 2×) und Pause ändern nur die Darstellung.
- Tests: deterministische Gefechte mit festen Seeds (gleiche Eingaben = gleiches Protokoll), Schadensformel-Grenzfälle, Siegquote/Dauer über 1000 Simulationen, kein Endloskampf (Zeitlimit), Bossphasen-Schwellen, Wellenplan.
