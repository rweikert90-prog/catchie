# Catchie – Anweisungen für Claude Code

Lies vor jeder Arbeit **`UEBERGABE.md`** in diesem Repository vollständig. Dort stehen Ziel, Entscheidungen, Aufbau des Codes, Design, aktueller Stand, offene Punkte und Fahrplan.

Kurz das Wichtigste:
- Roman ist **kein Programmierer**. Antworte auf Deutsch, einfach und ohne Fachchinesisch. Schritte, die er selbst machen muss, als nummerierte Klick-Anleitung.
- Die ganze App steckt in `index.html` (kein Build, kein Framework). Nach **jeder** Änderung die Cache-Version in `sw.js` erhöhen.
- Oberste Regel: extrem einfache Bedienung, ein Fang in 3 Taps, alle Texte auf Deutsch.
- Vor Abweichungen von `UEBERGABE.md` nachfragen. Vor dem Push selbst testen (`python3 -m http.server 8000`), dann pushen (Branch `main`, GitHub Pages ist nach 1–2 Minuten live) und kurz erklären, was neu ist.
- Wenn du Entscheidungen triffst oder Funktionen änderst, `UEBERGABE.md` (Abschnitte 6, 8, 9, 10) mit aktualisieren.

**Wenn Roman nur „arbeite bitte damit weiter“ sagt:** Fasse in 3–5 Sätzen zusammen, wo das Projekt steht, nenne die nächsten offenen Punkte aus `UEBERGABE.md` (Abschnitt 9 und 10, zuerst „Supabase verbinden“) und frage, womit du anfangen sollst.
