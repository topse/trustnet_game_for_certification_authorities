# Lehrer-Ablaufplan & Bewertungsbogen

> Lehrerseitiges Dokument (nicht für Lernende). Es steuert die Durchführung der Lernsituation **TrustNet: Eine Zertifizierungsstelle betreiben**. Das Spiel ist in [`../spiel/Game_Design.md`](../spiel/Game_Design.md) beschrieben, das Tutorial in [`Tutorial.md`](Tutorial.md), der Leitstand in [`../spiel/Bildschirme.md`](../spiel/Bildschirme.md) §4.

## 0. Zeitübersicht

| Block | Dauer | Kurzinhalt |
|---|---|---|
| Tutorial | ~90 min | XCA kennenlernen, Übungskette bauen, an der Werkbank von Hand signieren und prüfen, Betriebsaufnahme |
| Einführung | 5 min | Spielziel und Bedienung |
| **Spiel** | **68 min** | vier Runden zu je 12 min Spiel und etwa 5 min Abrechnung |
| Nachbereitung | ~17 min | Reflexion, Übertragung auf die Web-PKI |

Zusammen 180 Minuten ohne Puffer. **Empfohlen sind zwei Termine von je 90 Minuten:** Termin 1 Tutorial, Termin 2 Einführung, Spiel und Nachbereitung. Der Spielstand bleibt dazwischen erhalten, und die Lernenden behalten ihre XCA-Datenbank. Im Einzelblock von 180 Minuten geht jede Verzögerung zulasten der Nachbereitung.

---

## 1. Vor dem Block – Checkliste

| ✓ | Punkt |
|---|---|
| ☐ | Spiel-Server auf dem Lehrerrechner gestartet; Adresse von einem Schülerrechner aus erreichbar |
| ☐ | XCA-2.9.0-ZIP liegt im Download-Ordner des Servers und lässt sich vom Beitrittsbildschirm laden |
| ☐ | Probelauf des Tutorials bis zur Betriebsaufnahme auf einem Schülerrechner |
| ☐ | Projektion auf dem Beamer geöffnet, Leitstand auf dem Lehrerrechner |
| ☐ | Schwierigkeit gewählt (Voreinstellung: normal) |
| ☐ | Zweierteams eingeteilt; pro Team ein oder zwei Rechner |
| ☐ | Referenzkarte ausgedruckt – ein Exemplar pro Person |
| ☐ | Beobachtungsbogen (Abschnitt 5) je Team bereit |

---

## 2. Tutorial (~90 min)

Schrittplan: [`Tutorial.md`](Tutorial.md).

| Zeit | Lehrkraft | Lernende | Hinweise |
|---|---|---|---|
| 0–5 | Projektion am Beamer öffnen (zeigt Adresse und QR-Code) oder Adresse an die Tafel; Referenzkarte austeilen; im Leitstand „Tutorial freigeben" | Firma gründen, Teampartner tritt mit Code bei, XCA herunterladen und starten | Firmenname frei wählbar; daraus entsteht der Namensraum |
| 5–70 | herumgehen; die Projektion zeigt den Fortschritt je Firma | Schritte 0.1–0.6, dazwischen die Werkbank-Stationen A (nach 0.5) und B (nach 0.6) | Stolperstein 0.5: richtiger Signierer. An den Stationen nicht durchklicken lassen: Bei jeder Entscheidung soll das Team sich erst einigen. Eine fehlerfreie Station bringt 5 Punkte. |
| 70–80 | Sperrung bei Bedarf einmal vorführen | Schritt 0.7 | |
| 80–90 | auf den Merksatz hinweisen: ab jetzt nur noch mit der Firmen-CA signieren | Schritt 0.8 Betriebsaufnahme | die Projektion zeigt, welche Firmen betriebsbereit sind |

Die Werkbank-Stationen sind der Teil des Tutorials, in dem es nicht um Klickwege geht, sondern darum, was eine Signatur ist. Wer hier Zeit sparen muss, kürzt bei Schritt 0.7 (siehe §6), nicht bei den Stationen: In Runde 1 prüfen die Lernenden jede Signatur mit denselben Handgriffen.

Ziel: Alle Firmen sind betriebsbereit. Eine Firma, die es nicht schafft, kann die Betriebsaufnahme während der ersten Runde nachholen und steigt dann ein.

---

## 3. Spiel (73 min)

### 3.1 Einführung · 5 min

Im Leitstand „Spielphase vorbereiten". Im Plenum erklären:

- **Ziel:** Die Klasse hält das Netzvertrauen über vier Runden stabil. Jeder Angriff, der durchkommt, kostet alle.
- **Zwei Arbeitsplätze:** am Schalter Anträge signieren oder ablehnen (in XCA), an der Pforte vorgelegten Zertifikaten vertrauen oder sie abweisen (im Browser). Zur Hälfte jeder Runde Plätze tauschen.
- **Keine Sofortkorrektur:** Ob ein Urteil richtig war, zeigt erst die Abrechnung.
- **Reden ist erlaubt:** Wer bei einer anderen Firma einen Fehler findet, sagt es ihr.

### 3.2 Die vier Runden

Jede Runde läuft gleich ab:

| Zeit | Lehrkraft | Lernende | Projektion |
|---|---|---|---|
| 0 | „Runde starten" | Dienstanweisung lesen, „Verstanden" | Runde, Thema, Restzeit |
| 0–12 | beobachten (Leitstand: Übersicht je Firma); Firmen ohne Urteil seit 3 Minuten ansprechen; bei Bedarf „+2 Minuten" | Einweisungsfall, dann Vorgänge bearbeiten | Restzeit, Zahl bearbeiteter Vorgänge |
| 3–10 | nichts zu tun: Jede Firma erhält einmal den Sonderauftrag der Runde (freiwilliges Minispiel, höchstens 3 Minuten Frist, +10 Punkte; im Leitstand zwischen den Runden umstellbar auf „aus" oder, sobald umgesetzt, „Duell": zwei Firmen gegeneinander) | Sonderauftrag lösen oder liegen lassen | Name des Sonderauftrags, Zahl der Firmen, die ihn gelöst haben |
| 6 | nichts zu tun: Das Spiel ruft „Halbzeit – Plätze tauschen" aus | Plätze tauschen | |
| 12–17 | Abrechnung moderieren: vier Schritte einzeln weiterschalten; beim Angriff der Runde die Leitfrage stellen und eine Firma erklären lassen | eigene Abrechnung lesen, Fragen stellen | Schaden, Angriff der Runde, Rangliste, Ausblick |

| Runde | Thema | Worauf achten | Leitfrage für die Abrechnung |
|---|---|---|---|
| 1 | Kette und Vertrauensanker | Kundenzertifikate, die mit dem Übungs-Root signiert wurden (führt zu Reklamationen); Firmen, die „Signatur prüfen" gegen ein *mitgeschicktes* Zertifikat ausführen; Firmen, die an der Werkbank klicken, ohne hinzusehen (in dieser Runde wird von Hand geprüft) | „Der Aussteller hieß genauso wie eine echte Firma. Woran war die Fälschung trotzdem zu erkennen?" |
| 2 | Verwendungszweck und CA-Recht | falsche Vorlage in XCA; Kette über ein Kundenzertifikat wird übersehen, weil alle Signaturen gültig sind | „Was könnte jemand mit einem Kundenzertifikat anfangen, das CA-Recht trägt?" |
| 3 | Namen | Teams lesen das Anschreiben statt den CSR | „Wer trägt die Verantwortung dafür, dass ein Name dem Antragsteller gehört?" |
| 4 | Sperrung | Widerruf in XCA ohne neue Sperrliste; Sperrliste nicht hochgeladen | „Warum konnte die prüfende Firma den Diebstahl nicht erkennen – und wer hätte es verhindern können?" |

### 3.3 Eingriffe der Spielleitung

| Situation | Eingriff im Leitstand |
|---|---|
| viele Firmen kommen nicht hinterher | „+2 Minuten"; für die nächste Runde Schwierigkeit „leicht" |
| fast alle Urteile richtig | für die nächste Runde Schwierigkeit „schwer" |
| eine Regel ist nicht angekommen (viele gleiche Fehler in der Abrechnung) | „Runde wiederholen" |
| die Zeit wird knapp | Runde 4 hat Vorrang vor Runde 3, weil nur dort in XCA gesperrt wird; in der Abrechnung die nächste Runde frei wählen |
| ein Team hängt fest | „Firma anhalten", helfen, fortsetzen |
| ein Team hat seine XCA-Datenbank verloren | zwischen zwei Runden „Betriebsaufnahme zurücksetzen"; das Team wiederholt Schritt 0.8 |
| Netzausfall (Netzvertrauen bei 0) | Runde wiederholen oder mit 50 fortsetzen; vorher gemeinsam klären, welcher Angriff am meisten gekostet hat |

> Moderationshinweis: Die Projektion nennt in der Abrechnung keine Firmen. Wer falsch geurteilt hat, sieht es am eigenen Bildschirm. Einzelne Teams nicht vor der Klasse herausstellen.

---

## 4. Nachbereitung (~17 min)

| Zeit | Inhalt | Sozialform |
|---|---|---|
| 0–8 | Reflexionsgespräch | Plenum |
| 8–14 | Übertragung auf die reale Web-PKI: Trust-Store des Browsers, Prüfung der Domain-Inhaberschaft durch die CA, automatisierte Zertifikate, Sperrprüfung, reale Fälle von Fehlausstellung und Vertrauensentzug | Plenum/Impuls |
| 14–17 | schriftliche Kurzreflexion, offene Fragen (bei Zeitnot als Hausaufgabe) | Einzelarbeit |

### Reflexionsfragen

**Zum Spielverlauf:**
- Welcher Angriff hat euch am meisten überrascht?
- Welches falsche Urteil ärgert euch am meisten – und was würdet ihr jetzt anders prüfen?
- Wann habt ihr mit einer anderen Firma gesprochen, und was hat es gebracht?

**Zum Fachlichen:**
- Warum genügt es nicht, dass ein Zertifikat „echt aussieht"? Was genau beweist eine Signatur, und was nicht?
- Warum ist ein Kundenzertifikat mit CA-Recht so gefährlich?
- Am Schalter: Was bestätigt eine CA eigentlich, wenn sie signiert? Was muss sie dafür vorher geprüft haben?
- Warum reicht es nicht, ein Zertifikat zu widerrufen – was muss zusätzlich geschehen, und wer muss mitspielen?

**Zur Übertragung:**
- Wo übernimmt euer Browser die Rolle der Pforte? Welche der Prüfungen macht er?
- Woher kennt der Browser seinen Vertrauensanker?
- Im Spiel durfte jede Firma nur für ihren Namensraum ausstellen. Wie ist das bei echten CAs?

**Zur Arbeitsweise:**
- Wie habt ihr euch im Team die Arbeit geteilt? Was hat der Platzwechsel verändert?
- Sorgfalt gegen Tempo: Wie habt ihr entschieden?

---

## 5. Beobachtungs- und Bewertungsbogen

**Grundsatz:** Bewertet wird die **gezeigte Kompetenz**, nicht der Rang im Spiel. Gewichtung **60 % Fach / 40 % personal**. Skala je Kriterium: **3 = sicher · 2 = überwiegend · 1 = ansatzweise · 0 = nicht erkennbar**.

Für die Fachkriterien liefert der Leitstand in der Ansicht „Verlauf" je Firma die Zahl richtiger und falscher Urteile je Runde und Arbeitsplatz, auch als Datei zum Speichern. Das Spiel ordnet Urteile der Firma zu, nicht der Person; wer was beigetragen hat, zeigt nur die Beobachtung. Maßgeblich ist die Entwicklung über die Runden.

**Team / Firma:** ____________________  **Mitglieder:** ____________________

### Fachkompetenz (60 %)

| Kriterium | Beobachtung | 3 | 2 | 1 | 0 |
|---|---|---|---|---|---|
| Zertifizierungsstelle aufgebaut (Tutorial P1–P7) | | ☐ | ☐ | ☐ | ☐ |
| Schalter: Anträge korrekt ausgestellt bzw. begründet abgelehnt | | ☐ | ☐ | ☐ | ☐ |
| Pforte: Zertifikate systematisch geprüft, Mängel treffend benannt | | ☐ | ☐ | ☐ | ☐ |
| Sperrung und Sperrliste korrekt und zügig | | ☐ | ☐ | ☐ | ☐ |

### Personale Kompetenz (40 %)

| Kriterium | Beobachtung | 3 | 2 | 1 | 0 |
|---|---|---|---|---|---|
| Teamarbeit, Platzwechsel Schalter/Pforte | | ☐ | ☐ | ☐ | ☐ |
| Umgang mit eigenen Fehlern (Reklamationen behoben, Abrechnung genutzt) | | ☐ | ☐ | ☐ | ☐ |
| Austausch mit anderen Firmen, sachliche Hinweise | | ☐ | ☐ | ☐ | ☐ |
| Beiträge in Abrechnung und Reflexion | | ☐ | ☐ | ☐ | ☐ |

**Notiz / Gesamteindruck:** ________________________________________________

---

## 6. Störungen

| Situation | Reaktion |
|---|---|
| Server abgestürzt oder Lehrerrechner neu gestartet | Server neu starten; der Spielstand ist gespeichert, die laufende Runde ist pausiert und wird im Leitstand fortgesetzt |
| ein Schülerrechner fällt aus | am Ersatzrechner mit dem Beitrittscode der Firma anmelden (Leitstand: „Beitrittscode anzeigen"); die XCA-Datenbank muss mitgenommen werden, sonst Betriebsaufnahme zurücksetzen |
| Seiten aktualisieren sich nicht von selbst | der Client fragt dann in Abständen ab; kein Eingriff nötig |
| Tutorial dauert zu lang | Schritt 0.7 (Sperren) überspringen lassen und vor Runde 4 kurz vorführen; Schritt 0.8 ist Pflicht |
