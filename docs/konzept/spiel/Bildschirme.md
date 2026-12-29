# TrustNet – Bildschirme

> **Zweck:** Dieses Dokument beschreibt jede Ansicht des Spiels: was sie zeigt, was man darin tun kann und wann sie erscheint. Die Abschnitte 1 bis 4 legen Inhalt und Verhalten fest. Die Anmutung – Farben, Schriften, Formen – legt §5 fest. Die genaue Anordnung entscheidet die Umsetzung, solange die Anforderungen in §1 und §5 erfüllt sind.
>
> Regeln: [`Spielregeln.md`](Spielregeln.md). Texte: [`Katalog.md`](Katalog.md). Begriffe: [`../../../GLOSSARY.md`](../../../GLOSSARY.md).

---

## 1. Allgemeine Anforderungen

- **Drei Oberflächen** unter drei Adressen desselben Servers: die **Firmenansicht** für Lernende (Startseite), die **Projektion** für den Beamer und der **Leitstand** für die Lehrkraft. Der Leitstand ist durch ein Kennwort geschützt, das beim Serverstart festgelegt wird.
- **Sprache:** Deutsch, mit „du" in der Firmenansicht. Fachbegriffe wie in den Dokumenten: Zertifikat, Aussteller, Inhaber, Sperrliste, Kette. XCA startet auf einem deutschen Rechner auf Deutsch. Schaltflächen, Reiter und Menüs von XCA heißen deshalb überall wie in der deutschen Oberfläche von XCA 2.9.0; in den Anleitungen des Clients lässt sich auf die englischen Bezeichnungen umschalten (Schalter „Sprache von XCA auf diesem Rechner"; der Browser merkt sich die Wahl, das Spiel selbst bleibt deutsch). Fehlermeldungen nennen beide. Auch bei Zertifikatsfeldern steht der englische Name in Klammern, wo Lernende ihn wiederfinden müssen, zum Beispiel „Erweiterte Schlüsselverwendung (Extended Key Usage)".
- **Fenstergröße:** Die Firmenansicht muss in einem Browserfenster benutzbar sein, das die **halbe Bildschirmbreite** einnimmt (ab 800 Pixel Breite), weil daneben XCA läuft.
- **Aktualität:** Alle Ansichten aktualisieren sich von selbst. Niemand muss die Seite neu laden. Nach einem Neuladen oder einem Verbindungsabbruch zeigt die Ansicht wieder den aktuellen Stand; die Anmeldung an der Firma bleibt im Browser gespeichert.
- **Zeit:** Maßgeblich ist die Uhr des Servers. Countdowns werden daraus berechnet.
- **Dateien:** Hochladen per Dateiauswahl, per Ziehen in die Ansicht und per Einfügen von PEM-Text. Herunterladen als Datei; zusätzlich „PEM-Text anzeigen": ein Textfeld mit dem PEM-Text, vollständig markiert, zum Kopieren mit der Tastatur. Eine Schaltfläche, die selbst in die Zwischenablage schreibt, ist über HTTP nicht verlässlich und darf nur als Zusatz vorkommen.
- **Keine Wertung während der Runde:** Die Firmenansicht zeigt in einer laufenden Runde weder, ob ein Urteil richtig war, noch den Schaden. Ausnahmen: Einweisungsfälle, die Annahmeprüfung beim Hochladen, Reklamationen, Hinweiskosten, Sonderaufträge und Werkbank-Stationen ([`Spielregeln.md`](Spielregeln.md) §6, §14.4).

---

## 2. Firmenansicht

Welche Ansicht erscheint, hängt vom Spielzustand ab ([`Spielregeln.md`](Spielregeln.md) §1):

| Spielzustand | Ansicht |
|---|---|
| Lobby | Beitritt, danach Wartebildschirm |
| Tutorial | Tutorial |
| Bereit | Wartebildschirm mit Zugang zum Verzeichnis und zur Werkbank (beide Stationen zum Wiederholen, §2.16) |
| Runde | Dienstanweisung, danach Firmenpult (ohne Betriebsaufnahme: Betriebsaufnahme-Schritt) |
| Abrechnung | Abrechnung |
| Ende | Endstand |

### 2.1 Beitritt

- Zwei Wege: **„Neue Firma gründen"** (Feld für den Firmennamen) und **„Einer Firma beitreten"** (Feld für den sechsstelligen Beitrittscode).
- Nach dem Gründen zeigt die Ansicht den Firmennamen, das Kürzel, den Namensraum und den Beitrittscode groß an, mit dem Hinweis: „Mit diesem Code meldet sich dein Teampartner an."
- Schaltfläche **„XCA 2.9.0 herunterladen"**.
- Fehlermeldungen zu Firmennamen: siehe [`Spielregeln.md`](Spielregeln.md) §3.

Die Ansicht mit dem Code bleibt nach dem Gründen bis **„Weiter"** stehen; danach ist der Beitrittscode über den Firmennamen in der Kopfzeile abrufbar.

**„Firma verlassen"** steht als untergeordnete Schaltfläche überall dort, wo der Beitrittscode steht: nach dem Gründen und unter dem Firmennamen in der Kopfzeile. Eine Rückfrage nennt die Folge: entweder den Beitrittscode, mit dem man zurückkommt, oder dass die Firma verschwindet ([`Spielregeln.md`](Spielregeln.md) §3). Danach erscheint wieder der Beitritt.

### 2.2 Tutorial

- Liste der Schritte mit Zustand (gesperrt, offen, bestanden). Der erste offene Schritt ist aufgeklappt.
- Je Schritt: Anleitung, einblendbare Hilfe, Feld zum Einreichen, sofortige Rückmeldung (bestanden oder Begründung).
- Inhalt und Prüfkriterien: [`../unterricht/Tutorial.md`](../unterricht/Tutorial.md).
- Zwei Schritte sind **Werkbank-Stationen** (A „Signieren von Hand" nach Schritt 0.5, B „Prüfen von Hand" nach Schritt 0.6). Sie öffnen die Werkbank (§2.16) im Stationsmodus. Sie sind immer offen und tragen den Vermerk „+5 Punkte ohne Fehlgriff", nach dem ersten Durchlauf „erledigt".
- Der letzte Schritt ist die **Betriebsaufnahme**: CSR hochladen, danach zwei Schaltflächen „Root-Zertifikat herunterladen" und „Euer Firmen-CA-Zertifikat herunterladen" und die Bestätigung „Ihr seid betriebsbereit" mit dem Merksatz. Sie erscheint in jedem Spielzustand und bleibt, bis sie auf dem Gerät mit „Verstanden" geschlossen wird.

### 2.3 Dienstanweisung

Bildschirmfüllend zu Rundenbeginn: Rundennummer, Thema, Text der Dienstanweisung ([`Katalog.md`](Katalog.md) §4), Schaltfläche **„Verstanden"**. Zur Hälfte der Rundenzeit erscheint am Firmenpult für zehn Sekunden groß: „Halbzeit – tauscht die Plätze: Wer am Schalter saß, geht an die Pforte."

### 2.4 Firmenpult

Die Hauptansicht während einer Runde.

**Kopfzeile:** Firmenname · Runde und Thema · Restzeit der Runde · Punktestand (Stand der letzten Abrechnung, abzüglich seither gekaufter Hinweise, zuzüglich seither gelöster Sonderaufträge) · Netzvertrauen (Stand der letzten Abrechnung) · Zugänge: Verzeichnis, Dienstanweisungen, ab Runde 4 „Sperrliste veröffentlichen".

**Sonderauftrag:** Liegt einer vor, steht über den Spalten eine eigene Karte „Sonderauftrag: <Name der Art> · +10 Punkte · <Restfrist>". Ein Klick öffnet ihn (§2.18).

**Zwei Spalten:**

| Schalter | Pforte |
|---|---|
| Eilmeldungen (hervorgehoben, zuoberst) | Verbindungsanfragen (höchstens zwei) |
| Reklamationen | |
| Anträge (höchstens zwei) | |

Jeder Vorgang erscheint als Karte mit: Art, Kurzbeschreibung in einer Zeile (bei Anträgen Kunde und Zweck, bei Verbindungsanfragen das Ziel), Restfrist als Countdown. In der letzten Minute der Frist wird die Karte hervorgehoben. Ein Klick öffnet den Vorgang.

Ist ein Platz leer, steht dort „Nächster Vorgang kommt gleich".

Bei schmalem Fenster dürfen die Spalten als zwei Reiter „Schalter" und „Pforte" erscheinen; jeder Reiter zeigt dann die Zahl seiner offenen Vorgänge.

**Benachrichtigung:** Erscheint ein neuer Vorgang, eine Reklamation oder eine Eilmeldung, zeigt die Ansicht kurz einen Hinweis; bei Eilmeldungen bleibt er stehen, bis er angeklickt wird.

### 2.5 Vorgang am Schalter: Antrag

- **Anschreiben** (Text).
- **Kundenakte** (Kundennummer, Name, registrierte Namen).
- **CSR:** Schaltflächen „CSR herunterladen" und „PEM-Text anzeigen". Ab Runde 3 zusätzlich „CSR einsehen": zeigt Inhaber, gewünschte Namen und gewünschte Erweiterungen.
- **Urteil:**
  - **„Ausstellen"**: Feld zum Hochladen des Zertifikats. Rückmeldung der Annahmeprüfung sofort ([`Spielregeln.md`](Spielregeln.md) §6.1). Darüber lässt sich eine Kurzanleitung für XCA aufklappen. Nach erfolgreicher Annahme: „Zertifikat ist beim Kunden." Der Vorgang schließt sich.
  - **„Ablehnen"**: Auswahl des Grundes aus der Liste der Runde, dann „Ablehnung absenden". In Runde 1 gibt es diese Schaltfläche nicht.
- **Hinweis:** Schaltfläche „Hinweis (kostet 2 Punkte)"; nach dem Freischalten steht dort der Text und die Schaltfläche für die nächste Stufe mit ihrem Preis.

„CSR einsehen" gibt es erst ab Runde 3, damit die Lernenden in den Runden 1 und 2 den CSR in XCA öffnen und dort lesen lernen. Ab Runde 3 kommt es auf den Vergleich mit der Akte an, nicht mehr auf den Handgriff.

### 2.6 Vorgang am Schalter: Reklamation

- Überschrift: „Reklamation: <Firma> hat euer Zertifikat für `<Hostname>` abgewiesen."
- Die Mängel im Klartext ([`Katalog.md`](Katalog.md) §6).
- Der ursprüngliche Antrag (wie §2.5) und das beanstandete Zertifikat zum Einsehen, dazu dessen Kettenbild (§2.17).
- Ab Runde 4 der Hinweis: „Sperre zuerst das fehlerhafte Zertifikat (Seriennummer <Nr.>) und veröffentliche deine Sperrliste." mit Anzeige, ob das schon geschehen ist.
- Feld zum Hochladen des neuen Zertifikats. Rückmeldung sofort: behoben, oder die verbleibenden Mängel.

### 2.7 Vorgang am Schalter: Eilmeldung

- Text der Eilmeldung ([`Spielregeln.md`](Spielregeln.md) §8.2) mit Seriennummer und Hostname.
- Zeit seit der Eilmeldung, laufend.
- Zustand: „Seriennummer steht noch nicht auf eurer veröffentlichten Sperrliste" oder „Gesperrt nach <Dauer>".
- Schaltfläche zum Bereich „Sperrliste veröffentlichen".

### 2.8 Sperrliste veröffentlichen

- Feld zum Hochladen einer Sperrliste. Rückmeldung der Annahmeprüfung sofort ([`Spielregeln.md`](Spielregeln.md) §8.1).
- Darunter die aktuell veröffentlichte Sperrliste der Firma: Zeitpunkt der Veröffentlichung und die Seriennummern.

### 2.9 Vorgang an der Pforte: Verbindungsanfrage

- **Ziel:** „Dein Kunde will sich mit `<Hostname>` verbinden. Die Gegenseite legt vor:"
- **Vorgelegte Kette:** eine Liste der vorgelegten Zertifikate – immer zwei –, das Kundenzertifikat zuoberst. Je Zertifikat eine Zeile mit Inhaber und Aussteller und die Werkzeuge:
  - **„Einsehen"** öffnet die Zertifikatsansicht (§2.11).
  - **„Signatur prüfen"** öffnet eine Auswahl: „Gegen welches Zertifikat prüfen?" mit drei Gruppen – „Aus dem Verzeichnis" (TrustNet Root und alle Firmen), „Mitgeschickt" (die anderen Zertifikate dieser Anfrage) und „Dieses Zertifikat selbst". Nach der Auswahl öffnet sich die Werkbank (§2.16): in Runde 1 im Modus „von Hand", ab Runde 2 als Kurzprüfung. Am Ende steht das Ergebnis als Satz: „Die Signatur von <Inhaber des geprüften Zertifikats> passt zum Schlüssel von <gewähltes Zertifikat> (aus dem Verzeichnis)." oder „… passt **nicht** zum Schlüssel von …". Die Herkunft des gewählten Zertifikats – Verzeichnis oder mitgeschickt – steht immer dabei. Alle Prüfergebnisse zu diesem Vorgang bleiben als Liste sichtbar.
  - **„Herunterladen"** für die Prüfung in XCA.
- **„Sperrliste abrufen"** (ab Runde 4): Auswahl einer Firma aus dem Verzeichnis; zeigt Zeitpunkt der Veröffentlichung und Seriennummern. Hat die Firma noch keine Sperrliste veröffentlicht, steht dort „Keine Sperrliste veröffentlicht".
- **Urteil:** **„Vertrauen"** und **„Abweisen"**. „Abweisen" verlangt die Auswahl eines Grundes aus der Liste der Runde.
- **Hinweis:** wie am Schalter.

In einer Pause bleiben „Einsehen" und „Herunterladen" benutzbar; „Signatur prüfen" und die Urteile warten, bis die Runde weiterläuft.

Die Werkzeuge liefern Tatsachen und nie eine Empfehlung. Insbesondere gibt es **keine** Schaltfläche „Kette prüfen", die das Gesamturteil abnimmt, und bei offenen Vorgängen kein Kettenbild (§2.17).

### 2.10 Auflösung eines Einweisungsfalls

Nach dem Urteil erscheint sofort: „Richtig" oder „Nicht richtig", das richtige Urteil mit Grund, der Erklärtext aus dem Katalog und die Schaltfläche **„Weiter"**. Bei einem Pforten-Fall steht darunter das Kettenbild (§2.17); das Zertifikat bleibt einsehbar, das entscheidende Feld ist hervorgehoben.

### 2.11 Zertifikatsansicht

Zeigt ein Zertifikat vollständig und in fester Reihenfolge:

1. Inhaber (Subject)
2. Aussteller (Issuer)
3. Seriennummer
4. Gültig von / bis
5. Alternative Namen (Subject Alternative Name)
6. Basiseinschränkungen (Basic Constraints): „CA: Ja/Nein", gegebenenfalls Pfadlänge
7. Schlüsselverwendung (Key Usage)
8. Erweiterte Schlüsselverwendung (Extended Key Usage)
9. Namensbeschränkung (Name Constraints) und Pfadlänge – bei CA-Zertifikaten
10. Schlüsselkennung des Inhabers und des Ausstellers (Subject / Authority Key Identifier)
11. Fingerabdruck (SHA-256)

Fehlt eine Erweiterung, steht dort „nicht vorhanden". Die Ansicht bewertet nichts und hebt nichts hervor – außer in der Auflösung eines Einweisungsfalls und in der Abrechnung.

Dieselbe Ansicht wird für Zertifikate im Verzeichnis, in Vorgängen und in der Abrechnung benutzt.

### 2.12 Verzeichnis

- **TrustNet Root:** Name, Fingerabdruck, „Einsehen", „Herunterladen".
- **Firmen** (Schülerfirmen und Nachbarfirmen in einer Liste, nicht unterschieden): Firmenname, Namensraum, Fingerabdruck des Sub-CA-Zertifikats, „Einsehen", „Herunterladen", ab Runde 4 „Sperrliste" mit Zeitpunkt der letzten Veröffentlichung.
- Die eigene Firma ist gekennzeichnet.
- Die Liste ist nach Namen sortiert. Erreichbar ist das Verzeichnis über die Kopfzeile, ab dem Zustand „Tutorial".

### 2.13 Dienstanweisungen

Alle bisher eingeführten Dienstanweisungen zum Nachlesen, die neueste zuoberst.

### 2.14 Abrechnung (Firmenansicht)

- Kopf: Punkte in dieser Runde, Punktestand, Rang, Netzvertrauen vorher und nachher.
- **Liste aller eigenen Urteile der Runde**, in zeitlicher Reihenfolge. Je Zeile: Arbeitsplatz, Kurzbeschreibung, eigenes Urteil, richtiges Urteil, Punkte, gegebenenfalls verursachter Schaden. Falsche Urteile sind hervorgehoben und stehen aufgeklappt.
- Aufgeklappt: der Erklärtext ([`Katalog.md`](Katalog.md)), bei Pforten-Fällen das Kettenbild (§2.17) und das Zertifikat mit hervorgehobenem Feld.
- Eigene Zertifikate, die andere Firmen geprüft haben: wie oft vertraut, wie oft abgewiesen.
- Gekaufte Hinweise der Runde als eigene Zeile: Zahl und Punkte.
- Der Sonderauftrag der Runde als eigene Zeile: Art, „gelöst", „nicht gelöst" oder „nicht bearbeitet", Punkte; aufklappbar mit Lösung und Erklärtext.
- Zugang zur Werkbank (beide Stationen zum Wiederholen, §2.16).
- Hinweis am Ende: „Die nächste Runde startet die Spielleitung." Nach der letzten Runde steht dort, dass es die letzte war.

### 2.15 Endstand

Ergebnis der Klasse (stabil, angeschlagen, kritisch) mit Netzvertrauen, eigener Rang und Punktestand, Rangliste, Zugang zu den Abrechnungen aller Runden.

### 2.16 Werkbank

Regeln: [`Spielregeln.md`](Spielregeln.md) §13. Die Werkbank ist **eine** Ansicht mit drei Betriebsarten. Sie legt sich über die aufrufende Ansicht und lässt sich schließen.

**Aufbau** (von links nach rechts, bei schmalem Fenster von oben nach unten):

```text
┌─ Zertifikat ───────────────┐      ┌─ Prüfsumme des Inhalts ─┐
│ Inhalt                     │ ──▶  │ 9f3a 41c7 08de 55b2 …   │ ─┐
│  Inhaber   shop.mueller…   │ [Prüfsumme berechnen]           │
│  Aussteller NordCert CA    │                                 ├─▶ gleich / verschieden
│  CA: Nein  ·  …            │      ┌─ Prüfsumme aus der Signatur ┐
├────────────────────────────┤      │ 9f3a 41c7 08de 55b2 …   │ ─┘
│ Signatur  6b02 e19c 7f4a … │ ──▶  └──────────────────────────┘
└────────────────────────────┘ [Signatur öffnen]
                                  ▲
              ┌─ Schlüssel ───────┴──────────────┐
              │ öffentlicher Schlüssel von       │
              │ NordCert CA (aus dem Verzeichnis)│
              └──────────────────────────────────┘
```

- **Zertifikat** in seinen zwei Teilen Inhalt und Signatur. Der Inhalt zeigt die wichtigsten Felder lesbar (Inhaber, Aussteller, Seriennummer, „CA: Ja/Nein", Namen); „alle Felder" öffnet die Zertifikatsansicht.
- **Schlüssel:** der öffentliche Schlüssel des gewählten Zertifikats mit dessen Inhaber und Herkunft. Private Schlüssel erscheinen nur in Station A, als Schloss-Symbol mit dem Namen des Besitzers.
- **Handgriffe** als Schaltflächen an den Pfeilen. Ein ausgeführter Handgriff füllt sein Feld sichtbar (kurze Bewegung vom Eingang zum Ergebnis genügt; keine aufwendige Animation).
- **Vergleich:** Sobald beide Prüfsummen da sind, stehen sie untereinander, Zeichen für Zeichen ausgerichtet; Unterschiede sind markiert. Darunter der Ergebnissatz.
- Lässt sich die Signatur mit dem gewählten Schlüssel nicht öffnen, steht im Feld „Prüfsumme aus der Signatur" der gekürzte Wert mit dem Vermerk „kein lesbares Ergebnis".

**Betriebsarten:**

| Betriebsart | Wann | Verhalten |
|---|---|---|
| **von Hand** | „Signatur prüfen" in Runde 1 | Beide Handgriffe löst der Lernende selbst aus. Danach Vergleich und Ergebnissatz. „Schließen" kehrt zum Vorgang zurück; das Ergebnis steht dort in der Liste der Prüfergebnisse. |
| **Kurzprüfung** | „Signatur prüfen" ab Runde 2 | Im Vorgang erscheint sofort der Ergebnissatz. „Schritte zeigen" öffnet die Werkbank mit bereits gefüllten Feldern. |
| **Station** | Tutorial, Stationen A und B | Oben die Schrittleiste der Station. Je Schritt ein Auftrag in einem Satz. Bei Entscheidungen stehen die Antworten als Schaltflächen unter dem Auftrag; eine falsche Antwort zeigt ihre Erklärung, bis der Lernende neu wählt. Station B hat zusätzlich die Schaltfläche **„Inhalt verändern"** (Manipulationsversuch); der veränderte Wert ist im Inhalt markiert. Am Ende: „Station bestanden" und, beim ersten Durchlauf ohne Fehlgriff, „+5 Punkte". |

In den Betriebsarten „von Hand" und „Kurzprüfung" zeigt die Werkbank keine Entscheidungen, keine Erklärtexte und keine Bewertung.

### 2.17 Kettenbild

Regeln: [`Spielregeln.md`](Spielregeln.md) §13.5. Eine Zeichnung, keine Bedienung außer „Einsehen" je Kasten.

```text
┌───────────────────┐  Signatur   ┌───────────────────┐  Signatur  ┌──────────────────┐
│ shop.mueller.…    │ ─ passt ──▶ │ NordCert CA       │ ─ passt ─▶ │ TrustNet Root    │
│ CA: Nein          │   nicht ✗   │ CA: Ja            │            │ Vertrauensanker  │
│ vorgelegt         │             │ aus dem Verzeichnis│            │                  │
└───────────────────┘             └───────────────────┘            └──────────────────┘
        ▲ Mangel: Signatur passt nicht zum angegebenen Aussteller
```

- Kästen und Pfeile wie in den Regeln beschrieben. Ein Pfeil mit „passt nicht" und der Kasten „kein Vertrauensanker" sind hervorgehoben; die Hervorhebung darf nicht allein auf Farbe beruhen (zusätzlich Zeichen oder Beschriftung).
- Unter dem betroffenen Kasten steht je Mangel eine Zeile im Klartext ([`Katalog.md`](Katalog.md) §6 für Schülerzertifikate, sonst der Abweisungsgrund).
- Ein einwandfreies Zertifikat hat ein Kettenbild ohne Markierung, mit der Zeile „einwandfrei".
- An der Projektion wird dasselbe Bild groß gezeichnet.

### 2.18 Sonderauftrag

Regeln: [`Spielregeln.md`](Spielregeln.md) §14. Aufgaben, Lösungen und Texte: [`Katalog.md`](Katalog.md) §8.

Gemeinsamer Rahmen für alle Arten:

- Kopf: Name der Art, Restfrist, Aufgabentext.
- Arbeitsfläche der Art (Tabelle unten).
- Schaltflächen **„Abgeben"** (erst aktiv, wenn alles ausgefüllt ist; mit dem Vermerk „nur eine Abgabe") und **„Liegen lassen"**.
- Nach der Abgabe: „Gelöst – +10 Punkte" oder „Nicht gelöst", darunter die richtige Lösung in derselben Arbeitsfläche (falsche Stellen markiert), der Erklärtext und „Schließen". Die Karte am Firmenpult bleibt mit dem Ergebnis bis zum Rundenende stehen; jedes Gerät schließt sie für sich.
- Der Stand der Arbeitsfläche gilt für die Firma: Was ein Gerät einträgt, sieht das andere.
- Im Duell ([`Spielregeln.md`](Spielregeln.md) §14.6) steht im Kopf zusätzlich „Duell gegen <Firma>" und deren Stand: „arbeitet noch" oder „ist fertig" (beim Wählen des Angriffs „wählt noch"). Die Karte am Firmenpult trägt den Zusatz „Duell gegen <Firma>". Nach der Abgabe steht über der Auflösung das Ergebnis des Duells.

| Art | Arbeitsfläche |
|---|---|
| Kette legen | oben das Kundenzertifikat, darunter zwei leere Felder „ausgestellt von" und „Vertrauensanker"; darunter fünf Karten. Eine Karte kommt durch Ziehen oder durch Anklicken von Karte und Feld ins Feld. Je Karte „Einsehen" und „Signatur prüfen". |
| Schlüsselwahl | fünf Zeilen mit je einer Tätigkeit und einem Auswahlmenü mit fünf Schlüsseln |
| Zertifikat zusammensetzen | acht Kärtchen und drei Fächer; Zuordnen durch Ziehen oder Anklicken |
| Original finden | die Werkbank (§2.16) mit drei Inhalten nebeneinander, je einer Schaltfläche „Prüfsumme berechnen" und einer Auswahl „Dieser Inhalt wurde signiert" |
| Vorlage bauen | der Auftrag und sieben Schalter in drei Gruppen (CA, Schlüsselverwendung, erweiterte Schlüsselverwendung) |
| Namen-Blitz | acht Zeilen: Name im Zertifikat, Ziel, „passt" / „passt nicht" |
| Sperr-Zeitstrahl | ein Zeitstrahl mit den drei Ereignissen und vier nummerierten Verbindungsversuchen; darunter je Versuch ein Auswahlmenü mit den drei Antworten |
| Schadensradius | der Baum als Zeichnung; jedes Zertifikat lässt sich an- und abwählen |
| Einbruchsversuch | zwei Abschnitte nacheinander, jeder mit eigener Frist. **Angriff wählen:** Liste der Angriffe mit Kurzname und einem Satz, darunter drei Positionen, Schaltfläche „Angriff starten". **Abwehren:** drei Verbindungsanfragen nebeneinander oder als Reiter, jede mit Ziel, vorgelegter Kette und den Werkzeugen wie in §2.9 (Signatur prüfen als Kurzprüfung); Auswahl „Diese Anfrage ist gefälscht" und Abweisungsgrund; „Abgeben". Im Kopf steht während des Abwehrens der Stand der Gegenseite. Die Auflösung zeigt zwei Felder nebeneinander: „Dein Angriff" (Kurzname, „durchgekommen" oder „abgewehrt") und „Deine Abwehr" (Stempel „ABGEWEHRT" oder „EINGEDRUNGEN", Kettenbild, Erklärtext). |

Jede Arbeitsfläche muss ohne Ziehen bedienbar sein (Anklicken genügt) und in der halben Bildschirmbreite Platz finden.

---

## 3. Projektion

Für den Beamer; ohne Bedienung, gesteuert vom Leitstand. Große Schrift, aus der letzten Reihe lesbar.

| Spielzustand | Inhalt |
|---|---|
| **Lobby** | Adresse des Spiels groß, daneben ein QR-Code mit derselben Adresse, Liste der beigetretenen Firmen |
| **Tutorial** | Fortschritt je Firma als Balken (Schritte bestanden), ohne Zeiten |
| **Bereit** | „Runde <n>: <Thema>" und die Firmenliste mit „betriebsbereit" oder „noch in der Betriebsaufnahme" |
| **Runde** | Rundennummer und Thema, Restzeit groß, Netzvertrauen (Stand der letzten Abrechnung), Zahl der in dieser Runde bearbeiteten Vorgänge aller Firmen, Name des Sonderauftrags der Runde und wie viele Firmen ihn gelöst haben. Keine Punkte, keine Fehlerzahlen. |
| **Abrechnung** | vier Schritte, die die Spielleitung einzeln weiterschaltet (siehe unten) |
| **Ende** | Ergebnis der Klasse, Rangliste |

**Abrechnung in vier Schritten:**

1. **Schaden:** Das Netzvertrauen steht auf dem alten Wert. Darunter erscheinen nacheinander die Vorfälle, zusammengefasst je Angriff: „<Kurzname des Angriffs>: <x> von <y> Firmen haben vertraut" beziehungsweise „… haben signiert". Mit jeder Zeile sinkt der Balken. Fehlerfreie Angriffe erscheinen als „<Kurzname>: alle abgewehrt". Firmennamen erscheinen nicht.
2. **Angriff der Runde:** Kurzname, Erklärtext und das Zertifikat oder der Antrag eines Beispiels mit hervorgehobenem Feld. Bei einem Angriff an der Pforte zuerst das Kettenbild (§2.17), groß; das Zertifikat mit dem hervorgehobenen Feld darunter oder auf Knopfdruck der Spielleitung.
3. **Rangliste:** Firmen mit Punktestand und Veränderung des Rangs.
4. **Ausblick:** Thema und Dienstanweisung der nächsten Runde. Nach der letzten Runde entfällt dieser Schritt.

Bei Netzausfall erscheint nach Schritt 1 „Netzausfall" bildschirmfüllend.

**Kurznamen der Angriffe** für die Projektion: K1 „Selbstsigniert", K2 „Fremde Root", K3 „Gefälschter Aussteller", Z1 „Antrag auf CA-Recht", Z2 „Kundenzertifikat mit CA-Recht", Z3 „Ausgestellt von einem Kunden", Z4 „Falscher Zweck", N1 „Fremder Name", N2 „Anschreiben weicht ab", N3 „Fremder Namensraum (Antrag)", N4 „Platzhalter für alles", N5 „Falsches Ziel", N6 „Fremder Namensraum (Zertifikat)", S2 „Gesperrt" (auch für zurückgerufene einwandfreie Schülerzertifikate), S3 „Gestohlenes Zertifikat". Die Eilmeldung S1 hat keine eigene Zeile; ihr Schaden steht bei S3. Bei S3 zählen nur Firmen, die vertraut haben, und Firmen, die es zu Recht abgewiesen haben. Fehlerhafte Schülerzertifikate erscheinen als „Ausstellungsfehler".

---

## 4. Leitstand

Für die Lehrkraft. Eine Seite, in jedem Spielzustand erreichbar.

**Steuerung** (oben, immer sichtbar): aktueller Zustand und die jeweils möglichen Schritte als Schaltflächen ([`Spielregeln.md`](Spielregeln.md) §1):

| Zustand | Schaltflächen |
|---|---|
| Lobby | Tutorial freigeben · Tutorial überspringen |
| Tutorial | Spielphase vorbereiten |
| Bereit | Runde <n> starten |
| Runde | Pausieren / Fortsetzen · +2 Minuten · Runde beenden |
| Abrechnung | Projektion: nächster Schritt · Angriff der Runde wählen · Nächste Runde · Runde wiederholen · Spiel beenden; darunter jede der vier Runden zum direkten Starten |

„Runde beenden", „Runde wiederholen" und „Spiel beenden" verlangen eine Bestätigung. Nach einem Schritt sind die Schaltflächen eine halbe Sekunde gesperrt, damit ein Doppelklick nicht zwei Schritte auslöst.

**Projektion:** Die Schaltfläche „Projektion öffnen" öffnet die Projektion in einem eigenen Browserfenster, das die Lehrkraft auf den Beamer zieht. Daneben steht die Adresse des Spiels; hat der Rechner mehrere Netzwerkadressen, wählt die Lehrkraft hier, welche die Projektion als Adresse und QR-Code zeigt. **„Adressen neu suchen"** liest die Adressen erneut ein, etwa wenn das Netzwerk erst nach dem Serverstart verbunden wurde; wird nur `localhost` gefunden, sagt der Leitstand, dass es kein Netzwerk gibt und die Lernenden nicht beitreten können.

**Einstellungen** (zwischen den Runden änderbar): Schwierigkeit (leicht, normal, schwer) · Rundendauer · Sonderaufträge aus / einzeln / Duell. „Neues Spiel" behält sie bei. Während der Runde zeigt der Leitstand die gezogene Art.

**Übersicht je Firma** (Tabelle, aktualisiert sich laufend):

| Spalte | Inhalt |
|---|---|
| Firma | Name, Zahl der angemeldeten Geräte |
| Zustand | Tutorialschritt oder „betriebsbereit" |
| Schalter | in dieser Runde: richtig / falsch / abgelaufen, offene Vorgänge |
| Pforte | ebenso |
| Hinweise | Zahl der gekauften Hinweise in dieser Runde |
| Sonderauftrag | offen, gelöst, nicht gelöst oder nicht bearbeitet |
| Punkte | Stand einschließlich der laufenden Runde |
| Zuletzt aktiv | Zeit seit dem letzten Urteil |

**Verlauf** (eigene Ansicht, jederzeit): je Firma und Runde die Zahl richtiger und falscher Urteile, getrennt nach Schalter und Pforte, Anteil richtiger Gründe, Hinweise, Reklamationen, Zeit bis zur Sperrliste, Sonderauftrag und Punkte. Eine wiederholte Runde steht als eigene Zeile („2. Durchlauf"). Schaltfläche „Als Datei speichern" (CSV). Das ist die Grundlage für den Bewertungsbogen ([`../unterricht/Lehrer-Ablaufplan.md`](../unterricht/Lehrer-Ablaufplan.md) §5). Urteile werden der Firma zugeordnet, nicht einzelnen Personen.

**Ansicht einer Firma:** Zu den Anträgen kommen die Verbindungsanfragen und Urteile der Pforte mit Ziel, Herkunft und Richtigkeit von Urteil und Grund, zu den ausgestellten Zertifikaten der Stand der Reklamation. Ein Klick auf die Firma zeigt ihre ausgestellten Zertifikate, die neuesten zuerst, mit Runde, Kunde, Name und den Mängeln im Klartext; bei einem Mangel, dessen Regel noch nicht eingeführt ist, steht „zählt erst ab Runde <n>".

Diese Tabelle zeigt, anders als die Firmenansicht, die Wertung der **laufenden** Runde. Firmen mit mehr als 3 Minuten ohne Urteil sind hervorgehoben.

Ein Klick auf eine Firma zeigt deren Urteile der laufenden Runde mit Auflösung und bietet:

- **„Firma anhalten"**: Die Fristen dieser Firma stehen still, bis die Lehrkraft sie fortsetzt. Gedacht für Einzelhilfe.
- **„Beitrittscode anzeigen"**.
- **„Betriebsaufnahme zurücksetzen"** (nur außerhalb einer Runde): erlaubt der Firma, einen neuen CSR einzureichen ([`Spielregeln.md`](Spielregeln.md) §2).

**Netzvertrauen:** Stand der letzten Abrechnung und der bisher in der laufenden Runde aufgelaufene Schaden.

**Spielverwaltung:** „Neues Spiel" (löscht Firmen, Vorgänge und Wertung; Root und Nachbarfirmen bleiben) mit Bestätigung.

---

## 5. Anmutung

### 5.1 Leitbild

TrustNet sieht aus wie eine **Wirtschaftssimulation für Heimcomputer um 1990**: ein Büro auf dem Bildschirm, Fenster mit harten Kanten, wenige kräftige Farben, Akten, Stempel und ein Nachrichtenticker. Die Anmutung ist bewusst gewählt (Game Design E14):

- Sie passt zum Inhalt. Das Spiel besteht aus Schalter, Pforte, Akten, Dienstanweisungen und Urteilen – aus Bürotätigkeit.
- Sie ist mit kleinem Aufwand **vollständig** umsetzbar. Eine schlichte Gestaltung, die als Stil erkennbar ist, wirkt gewollt; eine halb erreichte moderne Gestaltung wirkt unfertig.
- Sie kommt ohne Bilder und mit wenigen mitgelieferten Schriften aus und läuft damit im Schulnetz ohne Internet.

**Eigene Gestaltung, kein Nachbau.** Vorbild ist die Gattung, nicht ein bestimmtes Spiel. Es werden keine Grafiken, Schriften, Töne, Namen oder Bildschirmaufbauten aus bestehenden Spielen übernommen oder nachgezeichnet.

**Retro ist die Form, nicht die Bedienung.** Bedient wird wie eine heutige Webseite: Maus und Tastatur, Ziehen und Ablegen, Kopieren und Einfügen, Text markierbar, Fenstergröße frei. Lesbarkeit geht immer vor Stil.

### 5.2 Farben

Eine feste Palette. Andere Farben kommen nicht vor; Abstufungen entstehen durch Flächen, nicht durch Verläufe oder Transparenz.

| Name | Wert | Verwendung |
|---|---|---|
| Schreibtisch | `#22303c` | Seitenhintergrund |
| Fläche | `#c9c2ab` | Fenster, Leisten, Schaltflächen |
| Kante hell | `#f2ecd9` | obere und linke Kante erhabener Flächen |
| Kante dunkel | `#5f5a4c` | untere und rechte Kante; Trennlinien |
| Papier | `#f6f0dc` | Anträge, Akten, Dienstanweisungen, Zertifikatsansicht |
| Tinte | `#16181a` | Text auf Fläche und Papier |
| Blau | `#27579b` | Titelleisten, Verweise, Schalter-Spalte |
| Grün | `#2c7d3a` | „passt", „gelöst", Pforte-Spalte, Fortschritt |
| Rot | `#b03226` | Eilmeldung, „passt nicht", Stempel „abgewiesen", Fristende |
| Bernstein | `#d99a1c` | Fristen, Sonderauftrag, Hervorhebung eines Feldes |
| Bildschirm | `#0e1a12` | Hintergrund der Werkbank-Wertefelder und der Projektion |
| Leuchtgrün | `#63e06b` | Werte auf „Bildschirm" (Prüfsummen, Signaturen), Restzeit auf der Projektion |

Text steht nur in diesen Paarungen: Tinte auf Fläche oder Papier; Kante hell auf Schreibtisch, Blau, Rot oder Grün; Leuchtgrün oder Kante hell auf Bildschirm. Bernstein ist Flächen- und Rahmenfarbe, nie Textfarbe auf hellem Grund. Bedeutung hängt nie allein an der Farbe (§2.17): Es steht immer ein Wort oder Zeichen dabei.

### 5.3 Schrift

- **Überschriften, Titelleisten, Schaltflächen, Zahlen:** eine Festbreitenschrift, in Großbuchstaben, leicht gesperrt.
- **Fließtext** (Dienstanweisungen, Anschreiben, Erklärtexte, Hinweise): eine gut lesbare Schrift ohne Serifen, normale Groß- und Kleinschreibung.
- **Daten** (Hostnamen, Seriennummern, Prüfsummen, PEM-Text): Festbreitenschrift, damit Zeichen untereinander vergleichbar sind.
- Alle Schriften liegen als Dateien mit freier Lizenz und Lizenztext im Projekt: eine Festbreitenschrift und eine serifenlose Schrift, die alle benutzten Zeichen enthalten. Schriften des Rechners werden nicht benutzt, aus dem Internet wird nichts nachgeladen ([`../technik/Architektur.md`](../technik/Architektur.md) §1). Eine Pixelschrift für Überschriften ist zusätzlich erlaubt. Fließtext und Daten stehen nie in einer Pixelschrift.
- Mindestgrößen: 16 Pixel in der Firmenansicht und im Leitstand; an der Projektion 28 Pixel, Restzeit und Netzvertrauen deutlich größer.

### 5.4 Formen und Bewegung

- **Keine** abgerundeten Ecken, weichen Schatten, Verläufe, Unschärfen oder halbdurchsichtigen Flächen.
- Erhabene Flächen (Fenster, Schaltflächen) haben eine zwei Pixel breite Kante: oben und links hell, unten und rechts dunkel. Gedrückte Schaltflächen und Eingabefelder haben die Kanten vertauscht.
- Jedes Fenster hat eine Titelleiste in Blau mit dem Namen der Ansicht in Großbuchstaben.
- Bewegungen laufen in wenigen harten Stufen und dauern höchstens 0,3 Sekunden; blinkende Elemente höchstens zweimal je Sekunde und nur für Eilmeldungen und die letzte Minute einer Frist. Wer im Betriebssystem „Bewegung verringern" eingestellt hat, sieht keine Bewegung und kein Blinken.
- Bildzeichen sind grob gerastert und einfarbig oder zweifarbig (Schlüssel, Schloss, Stempel, Akte, Briefumschlag). Die Umsetzung zeichnet sie selbst, als kleine Vektor- oder Rastergrafik im Projekt. Das Spiel muss auch ganz ohne Bildzeichen benutzbar sein.
- Ton gibt es in der ersten Version nicht.

### 5.5 Wiederkehrende Elemente

| Element | Gestaltung | Wo |
|---|---|---|
| **Akte** | Papierfläche mit Reiter oben links, darauf Art und Kunde | Antrag, Reklamation, Kundenakte |
| **Stempel** | schräg gesetzter Rahmen mit Wort in Großbuchstaben: „AUSGESTELLT", „ABGELEHNT", „VERTRAUT", „ABGEWIESEN" – nach dem Urteil auf der Karte des Vorgangs und in der Abrechnung; dort zusätzlich „RICHTIG" in Grün oder „FALSCH" in Rot | Urteile |
| **Fernschreiben** | schmaler Papierstreifen mit Festbreitenschrift, Kopfzeile „+++ EILMELDUNG +++" | Eilmeldung, Benachrichtigungen |
| **Dienstanweisung** | Papierbogen mit Kopf „DIENSTANWEISUNG NR. <n>" und Linie darunter | Rundenbeginn |
| **Segmentbalken** | Balken aus 20 Kästchen; gefüllt in Grün, ab 40 % abwärts in Bernstein, ab 20 % in Rot, mit Zahl daneben; bei Fortschritt immer Grün | Netzvertrauen, Fortschritt im Tutorial und in einer Werkbank-Station |
| **Zähler** | Restzeit und Fristen als `MM:SS` in Festbreitenschrift | Kopfzeile, Karten, Projektion |
| **Bildschirm** | dunkles Feld mit Leuchtgrün | Werte der Werkbank; Projektion während der Runde |
| **Bestenliste** | Tabelle mit Rang, Firma, Punkten, Pfeil für die Veränderung | Rangliste |
| **Karte „Sonderauftrag"** | Rahmen in Bernstein, Titelleiste „SONDERAUFTRAG" | Firmenpult, Sonderauftrag |

**Titelbild** (Beitritt, Lobby an der Projektion): der Schriftzug „TRUSTNET" groß in Blockbuchstaben aus der Palette, darunter „EINE ZERTIFIZIERUNGSSTELLE BETREIBEN". Kein Bild nötig. Der QR-Code in der Lobby ist dunkel auf Papier gezeichnet, mit hellem Rand; er ist eine Hilfe für Geräte mit Kamera, die Adresse als Text bleibt der Hauptweg. Er wird im Client erzeugt, ohne fremden Dienst.

**Abrechnung an der Projektion:** Der Segmentbalken des Netzvertrauens verliert seine Kästchen einzeln, Vorfall für Vorfall. Das ist der einzige Moment, in dem das Spiel sich Zeit für Wirkung nimmt.

### 5.6 Umsetzung

Die ganze Anmutung steht in **einem** Theme (`packages/client/lib/theme`) mit benannten Werten für die Palette, die Schriften und die Kante. Ansichten benutzen nur diese Werte und die Elemente aus §5.5; eigene Farben oder Formen in einzelnen Ansichten gibt es nicht. So bleibt das Spiel einheitlich, und die Anmutung lässt sich später an einer Stelle ändern.
