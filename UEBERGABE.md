# Catchie – Projektübergabe für Claude Code (Stand 22.12.2026)

Diese Datei beschreibt, worum es bei Catchie geht, wie die App gebaut ist und wie wir zusammenarbeiten. Claude Code soll sie vor jeder Arbeit lesen.

---

## 1. Worum es geht

- **Catchie – das digitale Fangbuch:** Web-App für modernes Raubfischangeln (Hecht, Zander, Barsch, Rapfen, Waller). Fangbuch, Beißindex, Wetter, Plätze, Auswertungen, Freunde, Minispiele.
- **Besitzer:** Roman, **kein Programmierer**, freiberuflich. Angelt selbst in Süddeutschland und den Niederlanden.
- **Oberste Regel:** extrem einfache Bedienung. Ein Fang ist in **3 Taps** gespeichert (Fisch-Umriss → Köder → Speichern), nichts eintippen, große Tippflächen, mit nassen Händen bedienbar.
- **Arbeitsweise:**
  - Erklärungen einfach, auf Deutsch, ohne Fachchinesisch.
  - Schritte, die Roman selbst machen muss (Konten, Klicks in GitHub/Supabase), als nummerierte Klick-Anleitung.
  - Vor Abweichungen vom Briefing nachfragen. Vor dem Hochladen selbst testen, dann pushen und kurz erklären, was neu ist.
  - Sprache der App: **nur Deutsch**.

---

## 2. Zugänge & Veröffentlichung

- **App online:** https://rweikert90-prog.github.io/catchie/
- **Repository:** `rweikert90-prog/catchie` (öffentlich, Branch `main`). Öffentlich, weil GitHub Pages im kostenlosen Tarif nur für öffentliche Repos geht. Es stehen keine Geheimnisse im Code.
- **Veröffentlichung:** GitHub Pages, Deploy from branch `main` / root. Nach einem Push nach 1–2 Minuten live.
- **Service Worker:** Bei **jeder** Änderung die Cache-Version in `sw.js` erhöhen (aktuell `catchie-v9`). Neue Dateien in die `CORE`-Liste aufnehmen.
- Zeigt das Handy noch die alte Version: App ganz schließen und neu öffnen.
- **Briefing (Claude Doc):** https://claude.ai/artifact/Hc2KxLgwnkPwDsDPAtHxcx – Produkt-, Technik- und Design-Briefing, Abschnitt „Aktueller Stand“.
- **Alte Vorschau (Claude-Artefakt):** https://claude.ai/artifact/EFKDQFwJmfjhKBt46qecXJ – **wird nicht mehr gepflegt.** Artefakte dürfen kein GPS, keine Wetterabfragen und keine Kartenbilder laden.

### Lokal testen
```
python3 -m http.server 8000
# dann http://localhost:8000 öffnen
```
GPS und Service Worker brauchen `localhost` oder https. Daten liegen in IndexedDB `catchie` (Stores `catches` und `meta`).

---

## 3. Wichtige Entscheidungen (mit Begründung)

| Entscheidung | Warum |
|---|---|
| Web-App (PWA), kein App Store | Läuft auf jedem Handy, Icon auf dem Homescreen, keine Store-Kosten. Capacitor später möglich. |
| Eine einzige `index.html`, kein Build, kein Framework | Bleibt für einen Nicht-Programmierer nachvollziehbar. Ursprünglich war React/Vite geplant, ging in der Cloud-Umgebung nicht (keine Paketinstallation). |
| Claude schreibt den Code, nicht Lovable | Code gehört Roman, keine Credits. |
| Fangbuch lokal (IndexedDB), Sicherung als Datei | Kein Konto nötig. Daten bleiben auf dem Gerät. |
| Supabase nur für Login, Freunde, geteilte Fänge | GitHub Pages kann keine Konten speichern. |
| Open-Meteo statt wetter.com | wetter.com hat keine freie Schnittstelle mehr (nur kostenpflichtiges B2B „METEONOMIQS“). |
| OpenStreetMap/Leaflet statt Google Maps | Kein Konto, kein Rechnungskonto, Kacheln dürfen zwischengespeichert werden. |
| Beißindex selbst berechnet | Es gibt keine freie Beißindex-Schnittstelle. |
| Schonzeiten als eigener Menüpunkt, **keine** Warnung nach dem Fang | Ausdrücklicher Wunsch: man soll es vorher wissen, nicht nachher ertappt werden. |
| Spots immer privat, geteilte Fänge **ohne Standort** | Raubfischangler halten Spots geheim. GPS wird auch aus Fotos entfernt. |
| Alle Angeln **nicht** angebunden | Keine Schnittstelle; auf Romans Wunsch gestrichen. |
| Köderfarbe und Wassertiefe weggelassen | Eingabe schlank halten, geht über die Notiz. |
| Platz beim Fang bleibt optional | Ausdrücklicher Wunsch. Fänge innerhalb von 500 m werden automatisch einem Platz zugeordnet. |

---

## 4. Aufbau des Repositorys

```
index.html            Die ganze App (~1.450 Zeilen): HTML, CSS je Abschnitt, ein Skript am Ende
sw.js                 Service Worker (App, Leaflet, Supabase-JS, Schriften, max. 600 Kartenkacheln)
supabase.sql          Tabellen + Zugriffsregeln für Login/Freunde (einmal im Supabase SQL Editor ausführen)
manifest.webmanifest  Homescreen-Icon (icon.svg, icon-180/192/512.png)
README.md, .nojekyll
```

- **Bibliotheken per CDN (jsdelivr):** Leaflet 1.9.4, supabase-js 2.45.4 (wird erst bei Bedarf nachgeladen). Schriften: Space Grotesk, Inter (Google Fonts).
- **Externe Dienste:** Open-Meteo (Wetter, bis 92 Tage zurück), OpenStreetMap-Kacheln, Esri World Imagery (Satellit), Nominatim (Bundesland aus GPS), Supabase.

### Orientierung im Skript von `index.html` (Abschnittsmarken `// ----------`)
- **Speicher:** `idb()`, `dbAll/dbPut/dbDel`, `mGet/mSet` (Schlüssel-Wert in Store `meta`).
- **Zustand:** `catches`, `lures` ({custom, use}), `lastLen`, `sessions` (Angeltage), `live` (laufender Angeltag), `spots`, `me` (letzte Position), `settings` ({theme, pass, region}), `GM.best` (Spiel-Rekorde).
- **meta-Schlüssel:** `lures`, `lastLen`, `sessions`, `live`, `spots`, `me`, `scores`, `settings`, `lastRegion`, `lastBackup`, `wx:<lat,lon>` und `hist:<lat,lon>` (Wetter-Cache), `geo:<lat,lon>` (Region-Cache).
- **Fang-Objekt:** `{id, ts, k (hecht|zander|barsch|rapfen|waller|sonst), sub, l (cm), w (kg), lures[], photos[] (verkleinerte JPEG-Data-URLs, max. 5), rel, vis (private|friends), note, la, lo, spot, wx{temp,p,trend,d,ws,wd,cl,pr}, bi, moon, session, wxPending, syncPending, sharedAt}`.
- **Navigation per Hash:** `#faenge`, `#prognose`, `#plaetze`, `#freunde`, gesteuert in `show()`. Bottom Sheets über `openS()` / `closeS()`, Schließen durch den Nutzer über `askClose()`. Offene Sheets und Spiele liegen als Schritt im Browser-Verlauf (`pushLayer()` / `popLayer()`), damit „Zurück“ sie schließt. Seitenwechsel im Code deshalb immer über `go()`.
- **Fischarten:** Objekt `F` mit SVG-Pfaden (viewBox 80×40) für die Umriss-Icons; `svgFish()`, in Spielen `drawFish()` über Path2D.
- **Wichtige Funktionen:** `openCatch()` + Save-Handler (Fang erfassen/bearbeiten), `enrich()` (GPS + Wetter + Beißindex an Fang hängen), `renderList()` / `renderStats()` / `anaHtml()` (Fangbuch, Statistik, Auswertung), `renderPrognose()`, `initMap()` / `renderSpots()`, `openReg()` (Schonzeiten), `openSettings()`, `renderFriends()` / `syncCatch()` (Supabase), `GAMES` (Minispiele).
- **Sonne & Mond:** Objekt `AS` (eigene Formeln nach SunCalc, offline): `AS.events()`, `AS.illum()`, `AS.phaseName()`.
- **Wetter & Beißindex:** Objekt `WX`: `url()`, `parse()`, `trend()`, `bite()`, `word()`, `windows()`.

---

## 5. Design „Night Session“

- **Dunkel (Markenlook; die App startet auf „Automatisch“ und folgt dem Handy):** Hintergrund #0B1215 · Flächen #141E22 / #1A262B · Linien #22313A · Text #F2F5F4 · gedämpft #8FA3A8
- **Akzente:** Signal-Limette #C6FF3D (Hauptaktion, gut/offen) · Köder-Orange #FF7A1A (Warnung, fallender Druck, schlecht) · Daten-Blau #3FB8FF (Kurven, Statistik-Balken)
- **Beißindex nach Wert:** `--b1` bis `--b4` (Schlecht orange, Mäßig gelb, Gut grün, Top Limette), Zuordnung über `WX.col()`. Die Zahl oder das Wort steht immer dabei.
- **Fischarten:** Hecht #4ADE80 · Zander #FACC15 · Barsch #FB923C · Rapfen #93C5FD · Waller #A78BFA · Sonstiges #94A3B8
- **Hellmodus** über `:root[data-ui=light]` (eigene Variablen, dunklere Akzente, weiße Schrift auf Grün über `--on`; Texte mindestens 4,5:1 Kontrast). Minispiele bleiben immer dunkel. Umschaltbar in den Einstellungen: Automatisch / Dunkel / Hell.
- **Schriften:** Space Grotesk (Überschriften, Zahlen), Inter (Text). Zahlen sind die Helden: groß und fett. Nur diese Größen: 12, 14, 16, 18, 22, 28, 44 px.
- **Formen:** Karten 16 px Radius, Bottom Sheets statt neuer Seiten, Linien-Icons (keine Emojis), Tippflächen mindestens 44 px.
- **Menü unten:** Fänge · Prognose · großer „+“-Button · Plätze · Freunde. Profil-Menü oben rechts: Profil & Freunde, Schonzeiten und Mindestmaße, Minispiele, Einstellungen.

---

## 6. Was die App heute kann

**Fänge**
- Schnell-Erfassung: Fisch-Umriss antippen. Größe per Scroll-Rad wie beim Wecker (10–200 cm, steht auf der letzten Länge der Art, gilt aber erst nach Drehen oder Antippen, sonst „ohne Maß“), optional Gewicht-Räder. Köder-Chips stehen direkt unter den Fischen, vor der Größe (Mehrfachauswahl, die sechs häufigsten zuerst, Rest über „Alle Köder“), eigene Köder dauerhaft gespeichert (lange drücken = umbenennen/ausblenden). Bis zu 5 Fotos. „Sonstiges“ mit Kurzliste (Forelle, Döbel, Aal …). Zeitpunkt per Rad änderbar (auch nachträglich). Spracheingabe („Hecht 82 Gummifisch“, falls der Browser sie kann). Unter „Mehr“: zurückgesetzt, Sichtbarkeit, Notiz. Ein Tipp daneben oder „Zurück“ verwirft Eingaben nur nach Rückfrage. Alle Fenster lassen sich nach unten wegwischen, mit derselben Rückfrage.
- Automatisch dazu: GPS, Wetter zum Fangzeitpunkt, Luftdruck-Trend (3 h), Beißindex, Mondphase. Offline wird das Wetter später nachgeladen.
- Fangliste nach Tagen, Filter nach Art, Jahreswechsel. Detailansicht mit Galerie, Wetter, Minikarte (Pin verschiebbar), Bearbeiten, Löschen.
- „Ich bin am Wasser“: Angeltag mit Uhr. Am Ende lädt die App das Wetter jeder Stunde nach (Grundlage für „Fänge pro Stunde“). Läuft er länger als 12 Stunden, fragt die App nach: Dauer nachtragen, weiterlaufen lassen oder nicht zählen (`askLive()`).

**Statistik & Auswertung** (Umschalter Fangbuch | Statistik, folgt Jahr und Fischart)
- Überblick: Anzahl inkl. Vorjahresvergleich, Ø-Länge, Anteil zurückgesetzt, Angeltage (davon ohne Fang), Stunden, Fänge pro Stunde.
- **Erkenntnisse:** automatisch formulierte Muster (positiv grün, schwach orange) und häufigste Kombination zweier Bedingungen. Ab 6 Fängen. Ab 8 erfassten Stunden am Wasser wird mit Fängen pro Stunde verglichen statt mit Anteilen.
- **Bedingungen beim Fang:** Mondphase, Tageszeit (Dämmerung aus echtem Sonnenstand), Luftdruck-Trend, Luftdruck-Höhe, Bewölkung, Wind, Temperatur, Niederschlag, Beißindex, jeweils mit meistgenutztem Köder.
- Fänge nach Art, Top-Köder, Rekorde je Art, Fänge pro Monat, Top-Plätze.

**Prognose**
- Beißindex 0–100 für jetzt mit Begründung. Gewichtung: Luftdruck-Trend 30 %, Solunar 25 %, Dämmerung 20 %, Bewölkung 15 %, Wind 10 %. Wörter: Top ≥ 80, Gut ≥ 60, Mäßig ≥ 40, sonst Schlecht.
- Beste Zeiten heute/morgen über 24 h (Nacht abgedunkelt; empfohlen werden nur kommende Stunden, ab etwa 16 Uhr zusätzlich das beste Fenster von morgen), Wetter jetzt, Luftdruck-Kurve (48 h Prognose oder Historie 7/30/90 Tage mit Fängen als Punkte), 7-Tage-Übersicht, Sonne und Mond.
- Ortswahl: Mein Standort oder gespeicherte Plätze. Unter Index 40 erscheint die Karte „Heute zäh? Eine Runde Drill?“.

**Plätze**
- Leaflet-Karte (OSM / Satellit), Pins für Plätze und Fänge. Platz anlegen: „Hier speichern“, „Kartenmitte speichern“ oder lange drücken. Platz-Detail: Fänge, beste Köder, Prognose für diesen Platz, Navigation (Google Maps), VISplanner-Link bei Plätzen in den Niederlanden.

**Schonzeiten und Mindestmaße**
- Region automatisch per GPS (Nominatim, erkannt am Länderkürzel wie `DE-BE`, weil Berlin und Hamburg kein Bundesland liefern) oder manuell. Außerhalb von Deutschland und den Niederlanden fragt die App nach der Region. 16 Bundesländer + Niederlande, je Art Schonzeit, Mindestmaß, Status heute („offen“ / „Schonzeit bis …“). Daten in der Konstante `REG`.
- Quellen: Hecht, Zander, Barsch laut heutedirekt.de (Stand der Verordnungen 30.09.2026). Rapfen und Wels laut blinker.de bzw. Landesverordnung, teils „keine Angabe“. Niederlande: Snoek ab 1.3., Snoekbaars/Baars ab 1.4. jeweils bis zum letzten Samstag im Mai.

**Minispiele** (offline, Rekorde lokal)
- Anschlag! (Reaktion), Drill-Duell (Spannung halten), Zielwurf (Wischen, Wind), Hakenflucht (3 Spuren ausweichen, Zander/Hecht/Waller ab 500/1000/2000 m).

**Einstellungen**
- Sicherungs-Erinnerung auf der Fänge-Seite nach 10 neuen Fängen seit der letzten Sicherung („Später“ verschiebt um 10 weitere).
- Hell/Dunkel, Sicherung herunterladen/wiederherstellen (JSON inkl. Fotos und Einstellungen), CSV-Export für Excel, Region, VISpas-Art, Speicherschutz-Status (`navigator.storage.persist`), alles löschen.

**Freunde** (fertig gebaut, **noch nicht verbunden**)
- Anmeldung per E-Mail-Code (kein Passwort, funktioniert auch in der Homescreen-App), Benutzername, Freunde per @Name anfragen/annehmen, Feed mit Foto, Petri Heil. Geteilt werden nur Fänge mit „Sichtbar für: Freunde“, ohne Standort.

---

## 7. Supabase verbinden (offener Hauptpunkt)

Solange `SB_URL` und `SB_KEY` in `index.html` leer sind, zeigt der Freunde-Tab „Bald verfügbar“. So wird es live:

1. Roman legt auf supabase.com ein Projekt `catchie` an (Region Central EU / Frankfurt). Alternativ: Supabase-Connector in claude.ai verbinden, dann kann Claude das Projekt anlegen.
2. `supabase.sql` im SQL Editor ausführen (Tabellen `profiles`, `friendships`, `shared_catches`, `reactions`, Funktion `are_friends`, Bucket `photos`, alle Zugriffsregeln).
3. Authentication → URL Configuration: Site URL und Redirect URL `https://rweikert90-prog.github.io/catchie/`.
4. Authentication → Email Templates: in **„Magic link or OTP“ und „Confirm sign up“** die Zeile `Dein Catchie-Code: {{ .Token }}` ergänzen (neue Nutzer bekommen die zweite Vorlage, sonst kommt kein Code).
   - **Vorher eigenen Mailversand (SMTP) einrichten, sonst geht dieser Schritt nicht:** Neue Projekte im kostenlosen Tarif können die Vorlagen ohne eigenen Mail-Anbieter nicht ändern. Außerdem schickt Supabase sonst nur an Mitglieder des eigenen Teams und höchstens 2 Mails pro Stunde (Stand 22.12.2026). Im kostenlosen Tarif möglich.
5. Project URL und anon/publishable key in `index.html` bei `const SB_URL='', SB_KEY='';` eintragen, `sw.js`-Version erhöhen, pushen.
6. Mit zwei Konten testen: Anmelden, Profil, Freund anfragen, annehmen, Fang auf „Freunde“ stellen, Feed und Foto prüfen.

Der Supabase-Code ist **ungetestet gegen einen echten Server** (in der bisherigen Umgebung gab es keinen Netzzugang). Beim ersten Verbinden Fehler im Browser-Log prüfen. Dabei auch prüfen: Wer eine Anfrage erhält, darf nur `status` ändern, nicht `requester` oder `addressee` (Spaltenrecht in `supabase.sql`).

---

## 8. Verlauf

1. **05.12.:** Briefing, Name „Catchie“, Entscheidung Web-App + GitHub, Design „Night Session“.
2. **05./06.12.:** Schritt 1–4: Grundgerüst, Fangbuch, Statistik mit Jahreswechsel, Prognose, Karte, Plätze. Umzug von der Artefakt-Vorschau auf GitHub Pages.
3. **06.12.:** Minispiele, Luftdruck-Historie. Review mit 12 Verbesserungen: Offline-Start, Sicherung, Zeit ändern, 24-h-Prognose, strengerer Beißindex, Hellmodus, Einstellungen, Schonzeiten, Login/Freunde vorbereitet.
4. **08.12.:** Auswertungssystem (Erkenntnisse, Bedingungen beim Fang, Fänge pro Stunde aus Angeltagen).
5. **22.12.:** Übergabe an Claude Code.
6. **22.12.:** Abgleich mit dem Code: Region Berlin/Hamburg, Einstellungen in der Sicherung, Tippflächen mindestens 44 px, Service Worker auch auf `localhost`, Lücke bei Freundschaftsanfragen in `supabase.sql` geschlossen.
7. **22.12.:** Design- und Bedienungsprüfung (Hallmark, Impeccable). Paket 1 umgesetzt: keine erfundenen Längen, nur kommende beste Zeiten, Balkenbreite, Zurück-Taste, Rückfrage vor dem Verwerfen, VISplanner-Knopf nur für die Niederlande.
8. **22.12.:** Paket 2 umgesetzt: Köder über der Größe, Fenster wegwischen, Nachfrage bei vergessenem Angeltag, Sicherungs-Erinnerung.
9. **22.12.:** Paket 3 (Design) umgesetzt: Beißindex-Farben nach Wert, kompakterer Kopf, ruhigere Statistik (Liste statt Kästen, Bedingung per Auswahlfeld), Hellmodus-Kontrast, sieben Schriftgrößen, alte Vorschau-Texte entfernt. Nebenbei behoben: Kartenknöpfe lagen über Fenstern und Spielen, Luftdruck-Wert zu klein, Fischfarben nach Umschalten hell/dunkel.

---

## 9. Bekannte Grenzen & offene Punkte

- **Supabase nicht verbunden** (siehe Abschnitt 7).
- **Kaum mit echten Daten getestet:** Regionserkennung, Wetter am Fang, Prognose und Karte sind am Mac mit echten Antworten kurz geprüft (22.12.). Supabase noch gar nicht. GPS und Praxisbetrieb auf dem Handy testen.
- **Spiele und Beißindex** am Handy ausprobieren und Schwierigkeit bzw. Skala nachjustieren.
- **Schonzeiten:** Rapfen und Wels teils ohne Angabe, Quellen widersprechen sich teilweise. Vor jeder Saison prüfen. In der App steht immer der Hinweis, dass Landesverordnung und Gewässerordnung verbindlich sind.
- **Daten pro Gerät:** Fangbuch liegt nur im Browser. Handy und PC getrennt, Übertragung über die Sicherungsdatei. iPhone: Safari und Homescreen-App haben getrennte Speicher.
- **Spracheingabe** hängt vom Browser ab (auf iPhones nicht immer verfügbar).
- **Esri-Satellit:** für privat in Ordnung, vor einer öffentlichen Freigabe Lizenz prüfen. OSM-Kacheln: bei vielen Nutzern eigenen Kachel-Anbieter nehmen.
- **VISplanner:** nur ein Link. Die Viswaterkaart von Sportvisserij Nederland ist nicht frei verfügbar (Anfrage offen).
- **Kamera:** Foto-Button öffnet je nach Handy Kamera oder Galerie.

---

## 10. Fahrplan

**Als Nächstes**
- Supabase verbinden und mit Freunden testen
- Praxistest am Wasser, Feedback einarbeiten

**Version 2**
- Persönlicher Beißindex, der aus eigenen Fängen und Angeltagen lernt
- Köder-Tipp „Dein Tipp für heute“ aus eigenen Daten
- Pegel und Wassertemperatur über PEGELONLINE (Flüsse)
- Jahresrückblick zum Teilen („Wrapped“)
- Ranglisten unter Freunden (Fänge, Minispiele)
- Offline-Kartenausschnitte rund um markierte Plätze
- Push-Benachrichtigung bei Top-Beißindex an Lieblingsplätzen
- VISpas-Ampel auf der Karte (nur nach Datenfreigabe)
- App-Store-Version über Capacitor
