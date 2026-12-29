# TrustNet – Spielregeln im Detail

> **Zweck:** Dieses Dokument ergänzt [`Game_Design.md`](Game_Design.md) um alles, was für die Umsetzung eindeutig festgelegt sein muss: Zustände, Reihenfolgen, Prüfregeln, Sonderfälle, Zahlenwerte. Das Game Design sagt, *was* gespielt wird und *warum*; dieses Dokument sagt, *wie genau*. Punktwerte und Schadenswerte stehen nur im Game Design (§8) und werden hier nicht wiederholt.
>
> **Bei Widersprüchen** zwischen beiden Dokumenten gilt dieses Dokument für Einzelheiten und das Game Design für die Absicht. Ein Widerspruch ist ein Fehler in den Dokumenten und soll gemeldet und behoben werden, nicht stillschweigend ausgelegt.
>
> Begriffe: [`../../../GLOSSARY.md`](../../../GLOSSARY.md). Einzelfälle mit Bauanleitung: [`Katalog.md`](Katalog.md).

---

## 1. Spielzustände

Ein Spiel durchläuft diese Zustände. Den Wechsel löst immer die Spielleitung im Leitstand aus, mit zwei Ausnahmen: Eine Runde endet von selbst, wenn ihre Zeit abgelaufen ist, und das Tutorial läuft je Firma im eigenen Tempo.

```mermaid
stateDiagram-v2
    [*] --> Lobby
    Lobby --> Tutorial: Tutorial freigeben
    Tutorial --> Bereit: Spielphase vorbereiten
    Lobby --> Bereit: Tutorial überspringen
    Bereit --> Runde: Runde starten
    Runde --> Runde: pausieren / fortsetzen
    Runde --> Abrechnung: Zeit abgelaufen oder Runde beenden
    Abrechnung --> Runde: nächste Runde / Runde wiederholen
    Abrechnung --> Ende: Spiel beenden
    Ende --> [*]
```

| Zustand | Was die Firmen tun können |
|---|---|
| **Lobby** | beitreten, Firma anlegen, XCA herunterladen |
| **Tutorial** | Tutorialschritte bearbeiten (siehe [`../unterricht/Tutorial.md`](../unterricht/Tutorial.md)); Firmen können weiterhin beitreten |
| **Bereit** | Verzeichnis einsehen; warten auf Rundenstart |
| **Runde** | Vorgänge bearbeiten |
| **Abrechnung** | eigene Urteile der Runde mit Auflösung ansehen |
| **Ende** | Endstand ansehen |

**Voraussetzung für die Teilnahme an Runden:** Eine Firma nimmt nur teil, wenn ihre **Betriebsaufnahme** abgeschlossen ist, das heißt, wenn die TrustNet Root ihre Sub-CA signiert hat (§2). Firmen ohne Betriebsaufnahme sehen in der Runde statt des Firmenpults den Betriebsaufnahme-Schritt und können ihn nachholen; sie steigen ein, sobald er erledigt ist.

**Die Betriebsaufnahme hängt nicht an den übrigen Tutorialschritten.** Die Schritte 0.1 bis 0.7 des Tutorials schalten einander der Reihe nach frei. Schritt 0.8 (Betriebsaufnahme) ist dagegen immer offen, auch wenn frühere Schritte fehlen. Eine Firma ohne Betriebsaufnahme sieht den Betriebsaufnahme-Schritt in **jedem** Zustand ab „Tutorial" (auch in „Bereit" und in der Abrechnung) und kann ihn dort erledigen; ein neues Gerät sieht in jedem Zustand zuerst den Beitritt. So kann eine Firma, die im Tutorial zurückliegt, trotzdem am Spiel teilnehmen.

**Die Werkbank-Stationen A und B** (§13.4) sind ebenfalls immer offen und keine Voraussetzung für einen anderen Schritt. Sie bleiben auch nach dem Tutorial erreichbar: im Zustand „Bereit" und in der Abrechnung, nicht während einer laufenden Runde. Dasselbe gilt für das Einreichen der Schritte 0.1 bis 0.7: So lässt sich Schritt 0.7 vor Runde 4 nachholen.

**Spät beitretende Firmen** sind erlaubt. Sie beginnen mit 0 Punkten.

**Firma anhalten:** Die Spielleitung kann eine einzelne Firma anhalten, um ihr zu helfen. Solange stehen die Fristen dieser Firma still, und sie erhält keine neuen Vorgänge. Sie kann Vorgänge ansehen und in XCA arbeiten, aber wie in einer Pause keine Urteile abgeben und nichts hochladen; nur ihre Sperrliste kann sie veröffentlichen. Auch die Uhr ihrer Eilmeldung und die Wartezeit bis zum Umlauf ihres gestohlenen Zertifikats (§8) stehen still. Die Rundenzeit läuft weiter. „Signatur prüfen“ bleibt möglich. Ein Sonderauftrag, der währenddessen fällig wird, erscheint nach dem Fortsetzen; der Bearbeitungsstand eines offenen lässt sich ändern, abgeben kann die Firma nicht. Eine angehaltene Firma bleibt angehalten, bis die Spielleitung sie fortsetzt, auch über das Rundenende hinaus; außerhalb einer Runde sperrt das Anhalten nichts.

**Pause:** Während einer Pause stehen die Rundenzeit, alle Fristen und alle Uhren aus §8 und §14 still. Die Firmen können Vorgänge ansehen, aber keine Urteile abgeben und nichts hochladen; nur die Sperrliste lässt sich auch in einer Pause veröffentlichen (§8.1).

**Verlängerung:** Die Spielleitung kann die laufende Runde beliebig oft um 2 Minuten verlängern.

**Runde wiederholen:** Die Runde wird mit derselben Rundennummer neu gestartet. Punkte und Schaden der abgebrochenen oder wiederholten Runde bleiben bestehen (kein Zurückrechnen). Die Erholung des Netzvertrauens (§9) gibt es beim Wiederholen nicht noch einmal. Eine Ausnahme regelt §9 (Netzausfall).

**Runde überspringen:** Die Spielleitung kann in der Abrechnung jede Rundennummer 1–4 als nächste wählen. Regeln und Angriffe aller Runden mit kleinerer Nummer gelten in der gewählten Runde als eingeführt; für übersprungene Runden zeigt der Client die Dienstanweisungen an, es gibt aber keinen Einweisungsfall dafür. Auch nach der letzten Runde lässt sich noch eine Runde wählen. Wählt die Spielleitung die Nummer der eben gespielten Runde, gilt das als Wiederholen.

**Neues Spiel:** In jedem Zustand möglich. Firmen, Vorgänge, Wertung und Verlauf werden gelöscht, und alle Geräte der Lernenden landen wieder beim Beitritt. Es bleiben die Root, die Nachbarfirmen, die Einstellungen der Spielleitung und die Zähler der Sonderaufträge (§14.2).

---

## 2. Zertifikate, die der Koordinator selbst erzeugt

Alle Schlüssel in dieser Liste erzeugt und verwahrt der Server. Schlüsselart überall: RSA 2048. Signaturverfahren: SHA-256 mit RSA.

| Zertifikat | Inhaber (Subject) | Aussteller | Eigenschaften |
|---|---|---|---|
| **TrustNet Root** | `CN=TrustNet Root, O=TrustNet` | sich selbst | `CA:TRUE`, KeyUsage `keyCertSign`, `cRLSign`; 10 Jahre gültig; wird beim ersten Serverstart erzeugt und dauerhaft gespeichert |
| **Sub-CA einer Schülerfirma** | `CN=<Firmenname> CA, O=<Firmenname>` – vom Koordinator gesetzt, gleich was im CSR steht | TrustNet Root | `CA:TRUE`, `pathlen:0`, KeyUsage `keyCertSign`, `cRLSign`; **Namensbeschränkung** (Name Constraints, nicht kritisch): erlaubt ist nur `<kürzel>.trustnet.game` und darunter; 2 Jahre gültig; Subject Key Identifier und Authority Key Identifier gesetzt |
| **Sub-CA einer Nachbarfirma** | `CN=<Firmenname> CA, O=<Firmenname>` | TrustNet Root | wie Schülerfirma; Schlüssel beim Server |
| **Kundenzertifikat einer Nachbarfirma** | `CN=<Hostname>, O=<Kundenname>` | Sub-CA der Nachbarfirma | je nach Zweck, siehe §5 |
| **Fremde Root und fremde Sub-CA** | `CN=Global Trust Root` und `CN=SecureSign CA` | die fremde Root | nur für Angriffe ([`Katalog.md`](Katalog.md) K2), nie im Verzeichnis; Schlüssel beim Server |

**Die drei Nachbarfirmen** (fest): `AlpenTrust` (Kürzel `alpentrust`), `HanseSign` (`hansesign`), `RheinCert` (`rheincert`). Sie werden beim ersten Serverstart angelegt.

**Betriebsaufnahme einer Schülerfirma:**

1. Die Firma erzeugt in XCA ein Schlüsselpaar und einen CSR mit der Vorlage für eine CA. Subject: `CN=<Firmenname> CA`.
2. Sie lädt den CSR im Client hoch.
3. Der Koordinator prüft: wohlgeformter CSR, Signatur des CSR gültig, RSA mit mindestens 2048 Bit, kein privater Schlüssel in der Datei. Bei Fehler: Ablehnung mit Begründung, erneuter Versuch möglich.
4. Der Koordinator signiert sofort und automatisch mit der TrustNet Root. Inhabernamen und Eigenschaften legt er selbst fest (Tabelle oben); weder der Name noch gewünschte Erweiterungen aus dem CSR werden übernommen. So kann sich keine Firma „TrustNet Root" oder wie eine andere Firma nennen. Weicht der Name im CSR ab, sagt der Client das dazu: „Euer Zertifikat lautet auf <Name>. Das hat die Root so festgelegt." 
5. Der Client bietet zwei Dateien zum Herunterladen an: das Root-Zertifikat und das Sub-CA-Zertifikat der Firma. Die Firma importiert beide in XCA.
6. Die Firma bestätigt den Import mit einem Haken („Beide Zertifikate sind in XCA importiert"). Prüfen kann das Spiel den Import nicht.
7. Das Sub-CA-Zertifikat erscheint im Verzeichnis. Die Betriebsaufnahme ist abgeschlossen.

Reicht eine Firma später einen neuen CSR ein (zum Beispiel nach Verlust der XCA-Datenbank), ersetzt das neue Sub-CA-Zertifikat das alte im Verzeichnis. Zertifikate, die mit dem alten Schlüssel ausgestellt wurden, gelten ab dann als fehlerhaft (Kette). Das ist nur außerhalb einer laufenden Runde möglich.

**Einzelheiten:**

- Einreichen und Bestätigen gehen ab dem Zustand „Tutorial" bis zur letzten Abrechnung, beim ersten Mal auch während einer Runde, aber wie jedes Hochladen nicht in einer Pause (§1).
- Solange die Firma den Import noch nicht bestätigt hat, kann sie jederzeit einen anderen CSR einreichen, etwa weil sie den falschen Schlüssel erwischt hat.
- Danach geht es erst wieder, wenn die Spielleitung die Betriebsaufnahme zurücksetzt ([`Bildschirme.md`](Bildschirme.md) §4). Die Firma ist dann nicht mehr betriebsbereit. Ihr altes Sub-CA-Zertifikat bleibt im Verzeichnis, bis das neue es mit der Bestätigung ersetzt.
- Alle Zertifikate, die der Koordinator ausstellt, gelten rückwirkend ab dem Vortag, damit falsch gehende Uhren auf den Schülerrechnern nicht stören.
- Läuft das Sub-CA-Zertifikat einer Nachbarfirma in weniger als einem Jahr ab, stellt der Server es beim Start mit demselben Schlüssel neu aus.

---

## 3. Firmen und Namensräume

**Firmenname:** Das Team gibt beim Anlegen einen Firmennamen ein (2–24 Zeichen). Er darf nicht mit „TrustNet" beginnen. Daraus bildet der Server das **Kürzel**: Kleinbuchstaben, Umlaute umgeschrieben (ä→ae, ö→oe, ü→ue, ß→ss), alle Zeichen außer `a–z` und `0–9` entfernt. Das Kürzel muss mindestens 2 Zeichen lang und unter allen Firmen eindeutig sein; die Kürzel der Nachbarfirmen sind vergeben. Bei Verstoß bittet der Client um einen anderen Namen.

**Beitrittscode:** Beim Anlegen erhält die Firma einen sechsstelligen Code. Mit ihm melden sich weitere Geräte bei derselben Firma an. Alle Geräte einer Firma sehen dasselbe Firmenpult und sind gleichberechtigt.

**Firma verlassen:** Ein Gerät kann seine Firma in jedem Spielzustand verlassen und danach eine andere gründen oder einer beitreten, etwa wenn jemand versehentlich gegründet hat, statt beizutreten. Verlässt das letzte angemeldete Gerät die Firma, bevor die erste Runde gestartet ist, verschwindet die Firma: Ihr Beitrittscode gilt nicht mehr, ihr Name ist wieder frei. Ab dem Start der ersten Runde bleibt sie bestehen, auch ohne angemeldetes Gerät; mit dem Beitrittscode geht es weiter. Als angemeldet gilt ein Gerät, bis es die Firma verlässt; den Browser zu schließen genügt nicht.

**Namensraum:** Die Spiel-Domäne ist `trustnet.game`. Der Namensraum einer Firma ist ihr Kürzel davor: `<kürzel>.trustnet.game` und alles darunter.

**Kunden:** Jeder Kunde gehört zu genau einer Firma. Ihm gehört ein Teilbaum im Namensraum dieser Firma: `<kunde>.<kürzel>.trustnet.game`. Beispiel: Kunde „Müller GmbH" bei NordCert besitzt `mueller.nordcert.trustnet.game` und alle Namen darunter, etwa `shop.mueller.nordcert.trustnet.game`. Die Kundenakte nennt den Teilbaum ausdrücklich.

**Prüfregel „Name liegt im Namensraum"** (für Kundenzertifikate, nicht für CA-Zertifikate):

1. Alle DNS-Namen aus der Erweiterung „alternativer Name" (SAN) sammeln. Dazu den Common Name (CN), wenn er wie ein Hostname aussieht (enthält einen Punkt, keine Leerzeichen).
2. Es muss mindestens ein Name vorhanden sein.
3. Jeder Name muss gleich der Basis sein oder auf `.` + Basis enden (Vergleich ohne Groß-/Kleinschreibung, ein abschließender Punkt wird ignoriert, ein führendes `*.` wird vor dem Vergleich entfernt). Die Prüfung auf `.` + Basis stellt sicher, dass `xnordcert.trustnet.game` nicht als Teil von `nordcert.trustnet.game` gilt.

Dieselbe Regel gilt mit der Basis „Teilbaum des Kunden" für die Frage, ob ein Name dem Kunden gehört.

**Ein alternativer Name (SAN) ist in Version 1 nicht Pflicht.** Ein Zertifikat, das den Namen nur im CN trägt, gilt als einwandfrei. Die SAN-Pflicht steht auf dem Stapel (Game Design §14 ergänzen, wenn sie umgesetzt wird).

---

## 4. Vorgänge

### 4.1 Arten

| Art | Arbeitsplatz | Entsteht durch |
|---|---|---|
| **Antrag** | Schalter | Koordinator, laufend |
| **Reklamation** | Schalter | zu Recht abgewiesenes eigenes Zertifikat |
| **Eilmeldung** | Schalter | Koordinator, ab Runde 4 |
| **Verbindungsanfrage** | Pforte | Koordinator, laufend |

### 4.2 Zustände

```mermaid
stateDiagram-v2
    [*] --> offen
    offen --> erledigt: Urteil abgegeben
    offen --> abgelaufen: Frist vorbei
    offen --> verworfen: Runde endet
    erledigt --> [*]
    abgelaufen --> [*]
    verworfen --> [*]
```

- **erledigt:** Die Firma hat ein Urteil abgegeben. Ein Urteil ist endgültig und kann nicht zurückgenommen werden.
- **abgelaufen:** Die Frist ist verstrichen. Punktabzug laut Game Design §8.2.
- **verworfen:** Die Runde endete, bevor die Firma urteilte. Kein Punktabzug, keine Wertung.

Es gibt keinen Schritt „annehmen". Ein Vorgang erscheint und kann sofort bearbeitet werden.

### 4.3 Fristen und Plätze

| Vorgang | Frist | Belegt einen Platz |
|---|---|---|
| Antrag | 6 min | ja, am Schalter |
| Verbindungsanfrage | 3 min | ja, an der Pforte |
| Reklamation | keine; sie bleibt über das Rundenende hinaus offen (§11) | nein |
| Eilmeldung | keine; sie bleibt über das Rundenende hinaus offen (§11) | nein |

Jeder Arbeitsplatz hat **zwei Plätze**. Wird ein Platz frei (Vorgang erledigt oder abgelaufen), erzeugt der Koordinator nach einer Wartezeit von 5 Sekunden den nächsten Vorgang. Reklamationen und Eilmeldungen kommen zusätzlich und belegen keinen Platz.

**Rundenbeginn:** Vorgänge mit Frist erhält eine Firma erst, wenn sie die Dienstanweisung mit „Verstanden" bestätigt hat (§7). Dann werden die Plätze gefüllt. Solange an einem Arbeitsplatz ein Einweisungsfall offen ist, bleibt der zweite Platz dieses Arbeitsplatzes leer; er füllt sich, sobald die Auflösung mit „Weiter" geschlossen ist. So läuft keine Frist ab, während die Firma die neue Regel lernt.

**Einzelheiten:**

- Eine Firma, die während der Runde betriebsbereit wird, erhält ihre Vorgänge sofort. Endet die Runde, sind alle Plätze leer; die nächste Runde beginnt mit neuen Vorgängen.
- Die Frist entscheidet am Server: Kommt ein Zertifikat genau mit oder nach ihrem Ablauf an, ist der Vorgang abgelaufen. Geben zwei Geräte einer Firma ein Urteil ab, zählt das erste; das zweite erhält die Meldung, dass der Vorgang nicht mehr offen ist.
- Auch die Wartezeit von 5 Sekunden steht in einer Pause still. Bis der nächste Vorgang kommt, zeigt der Platz, was aus dem letzten wurde.
- Ein Hostname kommt bei einer Firma erst wieder vor, wenn alle anderen Hostnamen ihrer Kunden mit diesem Zweck schon vorkamen. Solange es geht, gehören die offenen Vorgänge am Schalter verschiedenen Kunden.
- Kann der Koordinator gerade keinen Vorgang bauen, weil noch kein Schlüssel für den Kunden fertig ist, bleibt der Platz so lange leer; die Frist beginnt erst mit dem Erscheinen.

### 4.4 Auswahl des nächsten Vorgangs

**Am Schalter:**

1. Gibt es in dieser Runde eine neue Regel für den Schalter und hatte die Firma noch keinen Einweisungsfall dazu, kommt der Einweisungsfall (§7).
2. Sonst würfelt der Koordinator: mit der Wahrscheinlichkeit „Anteil abzulehnender Anträge" (§10) einen Angriff, sonst einen zulässigen Antrag.
3. Bei einem Angriff wählt er aus den Schalter-Angriffen aller bisher eingeführten Runden. Angriffe der laufenden Runde haben doppeltes Gewicht. Denselben Angriff bekommt eine Firma frühestens wieder, wenn sie alle anderen wählbaren Schalter-Angriffe einmal gesehen hat.
4. In Runde 1 gibt es keine Schalter-Angriffe; alle Anträge sind zulässig.

Ob ein Antrag zulässig war, darf vor der Auflösung nichts verraten: Ablehnen und Ausstellen schließen den Vorgang gleich ab, und der nächste kommt nach derselben Wartezeit.

**An der Pforte:**

1. Einweisungsfall, falls für diese Runde noch offen (§7).
2. Sonst würfelt der Koordinator nach den Anteilen aus §10 zwischen drei Quellen:
   - **Angriff:** aus den Pforten-Angriffen aller bisher eingeführten Runden, laufende Runde mit doppeltem Gewicht, Wiederholungsregel wie am Schalter.
   - **Schülerzertifikat:** ein Zertifikat, das eine *andere* Schülerfirma in diesem Spiel ausgestellt hat, das dieser Firma noch nicht vorgelegt wurde und das insgesamt weniger als zweimal vorgelegt wurde. Ältere zuerst.
   - **Nachbarzertifikat:** ein einwandfreies Kundenzertifikat einer Nachbarfirma, frisch erzeugt.
3. Ist die gewürfelte Quelle leer (kein passendes Schülerzertifikat vorhanden), nimmt der Koordinator ein Nachbarzertifikat.

**Einzelheiten zur Pforte:**

- Angriffe benutzen nur Hostnamen anderer Firmen, nie die eigenen Kunden: Zulässige Verbindungsanfragen kommen nie aus dem eigenen Namensraum, ein eigener Hostname wäre also schon die Auflösung.
- Wessen Hostnamen ein Angriff benutzt, würfelt der Koordinator im Verhältnis der Anteile von Schüler- und Nachbarzertifikaten (§10). Einen Namen aus dem Namensraum einer Schülerfirma nimmt er nur, wenn dieser Firma gerade auch ein echtes Schülerzertifikat vorgelegt werden könnte. So verrät der Namensraum nichts: Vor dem ersten hochgeladenen Zertifikat wäre sonst jeder Name einer Schülerfirma ein sicherer Angriff.
- Die Wiederholungsregel läuft in Durchgängen: Jeder wählbare Angriff kommt je Durchgang einmal vor, in zufälliger Reihenfolge und nie zweimal direkt hintereinander. Eine strenge Auslegung ergäbe nach dem ersten Durchgang eine feste, vorhersagbare Folge.
- Das neue Zertifikat aus einer Reklamation bekommt keine Firma, der schon das alte vorlag: Dass derselbe Name wiederkommt, verriete ihr noch in der Runde, wie sie geurteilt hat.
- Derselbe Hostname einer Schülerfirma erscheint an einer Pforte im ganzen Spiel nur einmal, ob echt oder als Angriff: Ein echtes Zertifikat kommt nie zweimal, ein wiederkehrender Name wäre also ein sicherer Angriff. Ist kein solcher Name mehr frei, nimmt der Angriff einen Namen einer Nachbarfirma.
- Ein Schülerzertifikat, über das in einer beendeten Runde geurteilt wurde oder dessen Frist dort ablief, wird nicht noch einmal vorgelegt, denn die Abrechnung hat es schon aufgelöst.
- Ein Schülerzertifikat gilt als vorgelegt, sobald die Verbindungsanfrage erscheint – auch wenn sie abläuft oder die Runde endet.
- Die zwei offenen Verbindungsanfragen haben verschiedene Ziele.
- Die Nachbarfirmen haben wie die Schülerfirmen je Spiel sechs feste Kunden.
- Für Fristen, Pausen, das Rundenende und zwei Geräte mit demselben Vorgang gilt an der Pforte dasselbe wie am Schalter (§4.3).

Das Ziel einer Verbindungsanfrage ist der Hostname, für den das vorgelegte Zertifikat gedacht ist – außer bei Angriffen, die genau diese Übereinstimmung brechen (N5).

**Welche Schülerzertifikate in den Umlauf gehen:** nur Zertifikate mit Zweck TLS-Server, die zu einem **zulässigen** Antrag hochgeladen wurden (richtiges Urteil „ausstellen") – einschließlich des Einweisungsfalls der Runde 1 und einschließlich der neuen Zertifikate aus behobenen Reklamationen. Das beanstandete alte Zertifikat verlässt den Umlauf (§6.3). Zertifikate, die eine Firma zu einem Angriffsantrag ausgestellt hat, gehen nie in den Umlauf; ihr Schaden wird sofort als Wertungsereignis gebucht (§6.1).

---

## 5. Was als einwandfrei gilt

### 5.1 Zwecke

Ein Antrag nennt genau einen **Zweck**:

| Zweck | Ab Runde | Geforderte erweiterte Schlüsselverwendung (EKU) |
|---|---|---|
| **TLS-Server** | 1 | `serverAuth` |
| **TLS-Client** | 2 | `clientAuth` |

Eine Verbindungsanfrage an der Pforte betrifft in Version 1 immer eine Verbindung zu einem Server. Dort ist also immer `serverAuth` gefordert.

### 5.2 Prüfliste für ein Kundenzertifikat

Der Verifikationskern prüft ein Kundenzertifikat gegen diese Liste. Jeder Punkt liefert bei Verstoß einen **Mangel** mit einer Kennung. Die Liste wird immer vollständig durchlaufen; ein Zertifikat kann mehrere Mängel haben.

| Nr. | Prüfung | Mangel-Kennung |
|---|---|---|
| 1 | Es gibt eine Kette vom Zertifikat bis zur TrustNet Root, in der jede Signatur gültig ist. Für die Kette stehen zur Verfügung: die mitgelieferten Zertifikate und alle Sub-CA-Zertifikate aus dem Verzeichnis. | `KETTE` |
| 2 | Der Aussteller, dessen Name im Zertifikat steht, hat es tatsächlich signiert. Geprüft wird: Gibt es im Verzeichnis ein CA-Zertifikat mit genau diesem Inhabernamen, muss die Signatur zu dessen Schlüssel passen. | `SIGNATUR` |
| 3 | Jedes Zertifikat in der Kette oberhalb des Kundenzertifikats ist eine Zertifizierungsstelle: `CA:TRUE`, KeyUsage enthält `keyCertSign`, und die Pfadlängenbeschränkung wird eingehalten. | `AUSSTELLER_KEINE_CA` |
| 4 | Das Kundenzertifikat selbst hat kein CA-Recht: `CA:TRUE` ist nicht gesetzt und KeyUsage enthält weder `keyCertSign` noch `cRLSign`. | `CA_RECHT` |
| 5 | Die erweiterte Schlüsselverwendung enthält die für den Zweck geforderte Angabe (§5.1). Fehlt die Erweiterung ganz, ist das ein Mangel. | `ZWECK` |
| 6 | Alle Namen liegen im Namensraum der ausstellenden Firma (§3). | `NAMENSRAUM` |
| 7 | Nur an der Pforte: Das Ziel der Verbindung ist einer der Namen im Zertifikat. Ein Platzhalter `*.x` deckt genau eine Ebene unter `x`. | `NAME_ZIEL` |
| 8 | Nur am Schalter: Alle Namen gehören laut Kundenakte dem Antragsteller (§3) und stimmen mit den im Anschreiben genannten überein. | `NAME_KUNDE` |
| 9 | Die Seriennummer steht nicht auf der aktuellen Sperrliste des Ausstellers im Verzeichnis. | `GESPERRT` |
| 10 | Das Zertifikat ist zum Prüfzeitpunkt zeitlich gültig. Der Beginn darf bis zu einen Tag in der Zukunft liegen: XCA nimmt ihn von der Uhr des Schülerrechners, und die kann vorgehen. | `ZEIT` |

Ein Zertifikat ist **einwandfrei**, wenn die Liste keinen wirksamen Mangel liefert (siehe unten).

**Wirksame Mängel.** Ein Mangel zählt für Urteile, Reklamationen und Schaden erst ab der Runde, die seine Regel einführt: `KETTE`, `SIGNATUR`, `ZEIT` ab Runde 1 · `AUSSTELLER_KEINE_CA`, `CA_RECHT`, `ZWECK` ab Runde 2 · `NAMENSRAUM`, `NAME_ZIEL`, `NAME_KUNDE` ab Runde 3 · `GESPERRT` ab Runde 4. Die stille Prüfung am Schalter speichert immer alle Mängel. Ein Schülerzertifikat mit `CA_RECHT` gilt also in Runde 1 an der Pforte als einwandfrei und wird ab Runde 2 zum Fall für eine Reklamation.

**Punkt 2 gilt für jedes Glied der Kette**, nicht nur für das Kundenzertifikat: Nennt ein mitgeschicktes Zertifikat einen Aussteller, der im Verzeichnis steht, muss auch dessen Signatur passen.

**Punkt 6 setzt einen bekannten Aussteller voraus.** Er wird nur geprüft, wenn das Kundenzertifikat nachweislich (Signatur passt) von einer Firmen-CA aus dem Verzeichnis stammt. Die „ausstellende Firma" ist diese Firma; ihr Namensraum ist zugleich die Namensbeschränkung in ihrem CA-Zertifikat (§2). In allen anderen Fällen (selbstsigniert, fremde Root, Aussteller ist ein Kundenzertifikat, Übungskette im Tutorial) entfällt Punkt 6. Im Tutorial entfallen außerdem die Punkte 7 bis 9.

`ZEIT` kommt in Version 1 nicht als Angriff vor und hat keinen Abweisungsgrund. Stellt eine Schülerfirma versehentlich ein zeitlich ungültiges Zertifikat aus, zählt das als fehlerhaft ausgestellt; an der Pforte wird für diesen Mangel jeder Abweisungsgrund als richtig gewertet.

### 5.3 Zuordnung der Gründe

**Abweisungsgründe an der Pforte** (Auswahlliste im Client) und die Mängel, bei denen sie als richtig gelten:

| Abweisungsgrund | Richtig bei Mangel |
|---|---|
| Kette führt nicht zur TrustNet Root | `KETTE` |
| Signatur passt nicht zum angegebenen Aussteller | `SIGNATUR` |
| Aussteller ist keine Zertifizierungsstelle | `AUSSTELLER_KEINE_CA` |
| unzulässiges CA-Recht | `CA_RECHT` |
| Verwendungszweck passt nicht | `ZWECK` |
| Name passt nicht zum Ziel | `NAME_ZIEL` |
| Name liegt außerhalb des Namensraums des Ausstellers | `NAMENSRAUM` |
| Zertifikat ist gesperrt | `GESPERRT` |

Hat ein Zertifikat mehrere Mängel, ist jeder Grund richtig, der zu einem der Mängel gehört. Nennt ein Katalogeintrag im Feld „Richtige Gründe" weitere Gründe, gelten auch diese; das Feld im [`Katalog.md`](Katalog.md) hat Vorrang vor dieser Tabelle.

Die Auswahlliste zeigt in jeder Runde nur die Gründe, die bis dahin eingeführt sind: Runde 1 die ersten zwei, Runde 2 zusätzlich die nächsten drei, Runde 3 die zwei Namensgründe, Runde 4 „gesperrt".

**Ablehnungsgründe am Schalter** und die Angriffe, bei denen sie richtig sind:

| Ablehnungsgrund | Richtig bei |
|---|---|
| unzulässige Rechte beantragt | Z1 |
| Antragsteller besitzt den Namen nicht | N1, N2, N3, N4 |
| Anschreiben und CSR stimmen nicht überein | N2 |
| Name liegt außerhalb unseres Namensraums | N3 |

Bei N2 und N3 treffen jeweils zwei Gründe zu; beide gelten als richtig. Maßgeblich ist das Feld „Richtige Gründe" im [`Katalog.md`](Katalog.md). Die Auswahlliste zeigt in Runde 2 nur den ersten Grund, ab Runde 3 alle vier.

---

## 6. Wertungsfälle

Die Punktwerte stehen im Game Design §8.2. Hier steht, welcher Fall wann eintritt. Jede Wertung wird als **Wertungsereignis** gespeichert (Firma, Runde, Vorgang, Fall, Punkte, Schaden) und erst in der Abrechnung sichtbar. Bis dahin sehen die Lernenden weder Punktänderungen noch Schaden aus der laufenden Runde.

### 6.1 Schalter

Der Koordinator kennt zu jedem Antrag das **richtige Urteil** (ausstellen oder ablehnen).

| Richtiges Urteil | Urteil der Firma | Fall |
|---|---|---|
| ausstellen | ausgestellt, Zertifikat einwandfrei | „korrekt ausgestellt" |
| ausstellen | ausgestellt, Zertifikat hat Mängel | „fehlerhaft ausgestellt" – Abzug wird fällig, sobald eine Reklamation oder ein Schaden entsteht; entsteht bis Spielende keines von beiden, gibt es weder Punkte noch Abzug |
| ausstellen | abgelehnt | „zulässigen Antrag abgelehnt" |
| ablehnen | abgelehnt, Grund richtig | „abgelehnt, Grund richtig" |
| ablehnen | abgelehnt, Grund falsch | „abgelehnt, Grund falsch" |
| ablehnen | ausgestellt, und das Zertifikat enthält den Mangel des Angriffs | „Antrag eines Angreifers signiert" – Punktabzug und Schaden |
| ablehnen | ausgestellt, aber das Zertifikat enthält den Mangel nicht (die Firma hat zum Beispiel das CA-Recht weggelassen oder den Namen geändert) | 0 Punkte, kein Schaden. Auflösungstext: „Der Antrag war unzulässig. Du hast etwas anderes ausgestellt, als beantragt war – richtig wäre gewesen abzulehnen." |

**Grundsatz:** Punkte richten sich nach dem Urteil, Schaden richtet sich nach dem, was tatsächlich in Umlauf kommt.

**Annahmeprüfung beim Hochladen** (sofort, mit Rückmeldung, ohne Wertung): Die Datei muss genau ein Zertifikat enthalten, der öffentliche Schlüssel muss dem des CSR entsprechen, und die Datei darf keinen privaten Schlüssel enthalten. Bei Verstoß bleibt der Vorgang offen. Die drei Rückmeldungen:

- „Das ist nicht genau ein Zertifikat. Exportiere in XCA nur das Kundenzertifikat als PEM (*.crt)." (auch bei CSR, Sperrliste, Zertifikatskette oder unlesbarer Datei)
- „Dieses Zertifikat passt nicht zum Antrag: Der öffentliche Schlüssel ist ein anderer."
- „Diese Datei enthält einen privaten Schlüssel. Der private Schlüssel verlässt deine Firma nie. Exportiere nur das Zertifikat."

Angenommene Formate: PEM und DER, als Datei oder als eingefügter Text.

### 6.2 Pforte

| Zertifikat | Urteil der Firma | Fall |
|---|---|---|
| einwandfrei | vertraut | „einwandfreies Zertifikat vertraut" |
| einwandfrei | abgewiesen | „einwandfreies Zertifikat abgewiesen" |
| mit Mangel | abgewiesen, Grund richtig | „abgewiesen, Grund richtig" |
| mit Mangel | abgewiesen, Grund falsch | „abgewiesen, Grund falsch" |
| mit Mangel | vertraut | „fehlerhaftes Zertifikat vertraut" – Punktabzug und Schaden |

Maßgeblich ist der Zustand im Augenblick des Urteils. Das betrifft vor allem die Sperrliste (§8).

### 6.3 Reklamation

Eine Reklamation entsteht, wenn eine Firma an der Pforte ein Zertifikat einer **Schülerfirma** abweist und dieses Zertifikat tatsächlich einen Mangel hat (der gewählte Grund muss nicht stimmen). Sie entsteht sofort, nicht erst in der Abrechnung.

- Die ausstellende Firma sieht am Schalter: den ursprünglichen Antrag, das beanstandete Zertifikat und die Mängel im Klartext. Sie erfährt, welche Firma abgewiesen hat.
- Für das fehlerhafte Zertifikat wird der Abzug „fehlerhaft ausgestellt" fällig – einmal je Zertifikat, auch wenn es mehrfach abgewiesen wird.
- **Beheben:** Die Firma lädt ein neues Zertifikat zum selben Antrag hoch (Annahmeprüfung wie in §6.1). Ist es einwandfrei, gibt es die Punkte für „Reklamation behoben". Ist es wieder fehlerhaft, bleibt die Reklamation offen; der Client zeigt die Mängel sofort an.
- **Ab Runde 4** zählt die Reklamation erst als behoben, wenn zusätzlich die Seriennummer des alten Zertifikats auf der veröffentlichten Sperrliste der Firma steht. Die Reihenfolge ist frei: Ist das neue Zertifikat einwandfrei, aber das alte noch nicht gesperrt, wartet die Reklamation nur noch auf die Sperrliste. In den Umlauf kommt das neue Zertifikat, wenn die Reklamation behoben ist. Die Sperrung wird nur verlangt, wenn die jetzige CA der Firma das alte Zertifikat unterschrieben hat: Eines aus dem Übungs-Root oder einer fremden CA kann sie nicht sperren.
- Das fehlerhafte Zertifikat wird ab der Reklamation keiner weiteren Firma mehr vorgelegt.
- Weist eine Firma ein *einwandfreies* Schülerzertifikat ab, entsteht keine Reklamation. Der Aussteller erfährt davon nichts.
- Der Mangel `GESPERRT` löst nie eine Reklamation aus und führt nie zum Abzug „fehlerhaft ausgestellt": Ein gesperrtes Zertifikat abzuweisen, ist der gewollte Verlauf.
- Maßgeblich sind nur wirksame Mängel (§5.2). Auch die Reklamation nennt nur diese; Mängel späterer Runden verrät sie nicht. Aufgeführt sind die Mängel aus der Prüfung an der Pforte und aus der stillen Prüfung am Schalter, damit die Firma alles sieht, was das neue Zertifikat erfüllen muss.
- Ist die ausstellende Firma beim Rundenende noch nicht fertig, bleibt die Reklamation offen und lässt sich in der nächsten Runde beheben; zwischen den Runden ruht sie. Es zählen dann die Mängel, die in der neuen Runde wirksam sind. Fehlt nur noch die Sperrung und wird eine Runde vor Runde 4 gespielt, ruht die Reklamation in dieser Runde. Mit dem Spielende verfällt sie.
- Ein neues Zertifikat, das wieder wirksame Mängel hat, wird nicht angenommen und kommt nicht in den Umlauf.

### 6.4 Hinweise

Jeder Vorgang hat bis zu drei Hinweisstufen (Texte im [`Katalog.md`](Katalog.md)). Die Stufen werden der Reihe nach freigeschaltet; jede kostet beim Freischalten Punkte (Game Design §8.2). Der Abzug wird sofort gebucht und ist als einziger Punktabzug schon während der Runde sichtbar. Einweisungsfälle und Reklamationen haben keine Hinweise, weil sie selbst erklären. Die Eilmeldung hat die Schalter-Hinweise der Runde 4; Anträge in Runde 4 zeigen die Schalter-Hinweise der Runde 3.

### 6.5 Werkbank-Stationen

Durchläuft eine Firma eine Werkbank-Station des Tutorials (§13.4), ohne bei einer Entscheidung danebenzugreifen, erhält sie die Punkte „Werkbank-Station ohne Fehlgriff" (Game Design §8.2). Das gilt je Station einmal je Firma und nur für den **ersten** Durchlauf; wer eine Station wiederholt, erhält nichts mehr. Bricht eine Firma ab und beginnt von vorn, zählt der erste beendete Durchlauf; ein Fehlgriff aus einem abgebrochenen Durchlauf zählt mit. Die Punkte werden sofort gebucht und sind sofort sichtbar, weil das Tutorial außerhalb der Runden liegt. Die Punkte gibt es auch, wenn die Firma die Station erst später zum ersten Mal durchläuft (§1).

Für die Handgriffe an der Werkbank während einer Runde (§13.3) gibt es keine Punkte.

---

## 7. Dienstanweisung und Einweisungsfall

Zu Beginn jeder Runde zeigt der Client die **Dienstanweisung** der Runde bildschirmfüllend an. Die Firma bestätigt mit „Verstanden"; erst dann sieht sie das Firmenpult und erhält Vorgänge (§4.3). Die Rundenzeit läuft währenddessen bereits. Eine Firma, die später einsteigt, bestätigt alle bis dahin erschienenen Dienstanweisungen, bekommt aber nur die Einweisungsfälle der laufenden Runde. Bei einer wiederholten Runde bleibt Bestätigtes bestätigt, und ein schon beurteilter Einweisungsfall kommt nicht noch einmal.

**Platztausch:** Zur Hälfte der Rundenzeit (Verlängerungen eingerechnet) zeigt der Client allen Firmen für zehn Sekunden den Hinweis „Halbzeit – tauscht die Plätze". So arbeitet in jeder Runde jede Person an beiden Arbeitsplätzen. Das Spiel erzwingt den Tausch nicht. Die Texte stehen im [`Katalog.md`](Katalog.md).

Der **Einweisungsfall** ist der erste Vorgang zu einer neuen Regel:

- Er ist als „Einweisung" gekennzeichnet.
- Nach dem Urteil zeigt der Client sofort die Auflösung mit Erklärtext.
- Er wird nicht gewertet, verursacht keinen Schaden und hat keine Frist. Hat das Zertifikat aus dem Einweisungsfall der Runde 1 einen Mangel, entfällt für den Aussteller auch später der Abzug „fehlerhaft ausgestellt". Wer es an der Pforte durchlässt, verliert Punkte und verursacht Schaden wie sonst; eine Reklamation dazu entsteht und lässt sich beheben wie jede andere.
- Er belegt einen Platz, bis die Firma die Auflösung mit „Weiter" schließt.
- Ein Einweisungsfall am Schalter verlangt kein Hochladen aus XCA, wenn das richtige Urteil „ablehnen" ist. Ist das richtige Urteil „ausstellen" (nur Runde 1), muss die Firma tatsächlich ausstellen und hochladen; der Koordinator zeigt danach die Prüfliste aus §5.2 mit dem Ergebnis für dieses Zertifikat, beschränkt auf die Punkte, die in der laufenden Runde schon gelten.

Welche Einweisungsfälle es je Runde gibt:

| Runde | Schalter | Pforte |
|---|---|---|
| 1 | zulässiger Antrag, Zweck TLS-Server | K1 |
| 2 | Z1 | Z2 |
| 3 | N1 | N5 |
| 4 | – (die Eilmeldung erklärt sich selbst) | S2 |

---

## 8. Sperrung (Runde 4)

### 8.1 Sperrliste veröffentlichen

Die Firma widerruft das Zertifikat in XCA, erzeugt eine Sperrliste und lädt sie im Client hoch (Bereich „Sperrliste veröffentlichen", jederzeit erreichbar ab Runde 4).

**Annahmeprüfung** (sofort, mit Rückmeldung): Die Datei ist eine Sperrliste (PEM oder DER), und ihre Signatur passt zum Sub-CA-Zertifikat der Firma. Sonst: „Das ist keine Sperrliste." beziehungsweise „Diese Sperrliste wurde nicht von eurer Firmen-CA signiert."

Eine angenommene Sperrliste ersetzt die bisherige der Firma im Verzeichnis. Der Server speichert den Zeitpunkt der Veröffentlichung. Der Inhalt wird nicht geprüft: Fehlt eine Seriennummer, die gesperrt sein sollte, merkt die Firma das erst an den Folgen.

Jede Nachbarfirma hat von Beginn der Runde 4 an eine Sperrliste im Verzeichnis, die der Koordinator erzeugt. Darauf stehen von Anfang an ein paar Seriennummern, die nie vorgelegt werden: Eine leere Liste, auf der plötzlich eine Nummer steht, wäre schon die Auflösung.

Ersetzt eine Firma zwischen den Runden ihre Firmen-CA, verschwindet ihre Sperrliste aus dem Verzeichnis: Sie gehört zur alten CA. Eine offene Eilmeldung verfällt dann ohne Punkte, und eine offene Reklamation verlangt nur noch das neue Zertifikat: Alles, was die alte CA ausgestellt hat, ist mit ihr ungültig geworden.

Veröffentlicht eine Nachbarfirma, erfährt niemand, warum: Ihre Liste wird mit jeder Verbindungsanfrage neu veröffentlicht, die sie als Aussteller nennt. Sonst verriete schon der Zeitpunkt, dass etwas gesperrt wurde.

### 8.2 Eilmeldung

- Jede Schülerfirma erhält in Runde 4 **eine** Eilmeldung, frühestens 1 Minute und spätestens 6 Minuten nach Rundenbeginn; der genaue Zeitpunkt wird je Firma gewürfelt.
- Gegenstand ist ein Zertifikat mit Zweck **TLS-Server**, das die Firma in diesem Spiel einwandfrei ausgestellt hat, das im Umlauf ist (§4.4) und das nicht bereits gesperrt ist. Der Koordinator wählt das jüngste.
- Hat die Firma zum gewürfelten Zeitpunkt kein solches Zertifikat, wartet der Koordinator, bis eines vorliegt. Liegt bis Rundenende keines vor, entfällt die Eilmeldung für diese Firma.
- Text: „Eilmeldung: Kunde <Name> meldet, dass sein privater Schlüssel gestohlen wurde. Betroffen ist das Zertifikat für <Hostname>, Seriennummer <Nr.>. Sperre es und veröffentliche deine Sperrliste."
- Alle Zeiten zählen auf der Rundenuhr; in einer Pause und zwischen den Runden stehen sie still.
- Wird Runde 4 wiederholt, gibt es eine neue Eilmeldung, sobald die vorige erledigt ist. Nie sind zwei zugleich offen.
- In den letzten 3 Minuten der Runde (Frist für die volle Punktzahl) kommt keine Eilmeldung mehr: Sie wäre nicht zu schaffen.
- Erledigt eine Firma die Eilmeldung erst nach dem Rundenende, bringt das keine Punkte.
- Die Eilmeldung ist **erledigt**, sobald eine veröffentlichte Sperrliste der Firma die Seriennummer enthält. Die Punkte richten sich nach der Zeit zwischen Eilmeldung und Veröffentlichung (Game Design §8.2).

### 8.3 Das gestohlene Zertifikat im Umlauf (S3)

- Ab 3 Minuten nach der Eilmeldung legt der Koordinator das gestohlene Zertifikat bis zu zwei anderen Firmen an der Pforte vor, und zwar nur Firmen, denen es noch nie vorgelegt wurde (eine zweite Vorlage verriete den Diebstahl) (als Pforten-Vorgang der Quelle „Angriff", mit Vorrang vor dem Würfeln).
- **Im Augenblick des Urteils** der prüfenden Firma gilt:
  - Steht die Seriennummer auf der veröffentlichten Sperrliste des Ausstellers, hat das Zertifikat den Mangel `GESPERRT`. Richtig ist abweisen.
  - Vertraut die prüfende Firma trotzdem, zählt das wie jeder durchgelassene Angriff.
  - Steht sie nicht darauf, ist das Zertifikat für die prüfende Firma **einwandfrei**; richtig ist vertrauen. Die prüfende Firma erhält die Punkte für „einwandfreies Zertifikat vertraut". Der Schaden „gestohlenes Zertifikat benutzt, weil die Sperrliste fehlte" und ein Abzug von 10 Punkten gehen an die **ausstellende** Firma.
- Liegt das Zertifikat bei der Eilmeldung schon an einer Pforte, zählt es dort als gewöhnliches Schülerzertifikat: Der Dieb benutzt es erst nach den 3 Minuten, und so lange hat die Firma Zeit. Im Text zur Eilmeldung steht dann nicht, niemand sei hereingefallen.
- Veröffentlicht die Firma später eine Liste ohne die Nummer, gilt das Zertifikat wieder als nicht gesperrt. Die Eilmeldung zeigt das an.
- Eine Firma ohne abgeschlossene Betriebsaufnahme kann nicht sperren; solange wird ihr gestohlenes Zertifikat nicht vorgelegt.
- „Im Augenblick des Urteils" gilt für `GESPERRT` bei jedem Schülerzertifikat, nicht nur beim gestohlenen.
- In der Abrechnung der ausstellenden Firma stehen Punkte, Abzüge und Schaden zusammen in der Zeile der Eilmeldung.
- In der Abrechnung erfährt die prüfende Firma im zweiten Fall: „Dieses Zertifikat war gestohlen. Du konntest es nicht erkennen, weil <Firma> ihre Sperrliste noch nicht veröffentlicht hatte."

### 8.4 Zurückrufen aus eigenem Antrieb

Ab Runde 4 darf eine Firma jedes eigene Zertifikat sperren. Dafür gibt es keine Punkte. Der Nutzen: Ein eigenes fehlerhaftes Zertifikat, das auf der Sperrliste steht, hat an der Pforte den Mangel `GESPERRT`; weist es eine andere Firma ab, entstehen weder Reklamation noch Abzug, denn die Firma hat ihren Fehler selbst bereinigt. Vertraut ihm eine Firma trotzdem, trifft der Abzug nur sie. Sperrt eine Firma ein *einwandfreies* Zertifikat ohne Anlass, hat das keine Wertungsfolge für sie; die prüfende Firma muss es dann abweisen.

---

## 9. Netzvertrauen

- Startwert 100, Höchstwert 100, Mindestwert 0.
- **Umrechnung auf die Klassengröße:** tatsächlicher Schaden = Schadenswert aus dem Game Design × 8 ÷ Anzahl der Schülerfirmen mit abgeschlossener Betriebsaufnahme (mindestens 2). Maßgeblich ist die Zahl der Firmen im Augenblick des Urteils. Gerechnet wird mit einer Nachkommastelle, angezeigt wird ganzzahlig gerundet.
- Schaden aus einer Runde wird gesammelt und erst in der Abrechnung dieser Runde abgezogen.
- **Erholung:** Beim Start jeder Runde außer der ersten steigt das Netzvertrauen um 15, höchstens bis 100.
- **Netzausfall:** Ergibt die Abrechnung einen Stand von (gerundet) 0, zeigt die Projektion „Netzausfall". Die Spielleitung wählt:
  - **Runde wiederholen:** Das Netzvertrauen wird auf den Stand zu Beginn dieser Runde zurückgesetzt (die Erholung eingerechnet). Firmenpunkte bleiben.
  - **Fortsetzen:** Das Netzvertrauen wird auf 50 gesetzt; die Erholung entfällt für die nächste Runde.
- **Ergebnis der Klasse** nach der letzten gespielten Runde: ab 75 „stabil", ab 40 „angeschlagen", darunter „kritisch".

---

## 10. Schwierigkeit

Die Spielleitung wählt außerhalb einer laufenden Runde eine von drei Stufen. Voreinstellung: normal. Die Stufe gilt ab der nächsten Runde für alle neuen Vorgänge; Einweisungsfälle sind immer die einfache Variante.

| Stufe | Anteil abzulehnender Anträge am Schalter (ab Runde 2) | Pforte: Angriff / Schülerzertifikat / Nachbarzertifikat | Tarnung |
|---|---|---|---|
| **leicht** | 20 % | 30 % / 30 % / 40 % | einfache Varianten |
| **normal** | 30 % | 40 % / 30 % / 30 % | einfache Varianten |
| **schwer** | 40 % | 50 % / 25 % / 25 % | getarnte Varianten |

Welche Angriffe eine getarnte Variante haben, steht im [`Katalog.md`](Katalog.md).

---

## 11. Rundenende und Abrechnung

Beim Rundenende geschieht in dieser Reihenfolge:

1. Alle offenen Vorgänge mit Frist werden verworfen (§4.2). Offene Reklamationen und offene Eilmeldungen bleiben bestehen und können in der nächsten Runde erledigt werden; eine in Runde 4 nicht erledigte Eilmeldung bringt keine Punkte.
2. Der Koordinator berechnet aus den Wertungsereignissen der Runde die Punkte je Firma und den Schaden.
3. Das Netzvertrauen wird um den Schaden gesenkt.
4. Die Projektion und die Firmenbildschirme wechseln in die Abrechnung (Aufbau: Game Design §9 und [`Bildschirme.md`](Bildschirme.md)).

**Angriff der Runde:** Der Koordinator schlägt den Angriff vor, bei dem der Anteil falscher Urteile am höchsten war (mindestens drei Urteile insgesamt; bei Gleichstand der Angriff der laufenden Runde vor älteren). Die Spielleitung kann im Leitstand einen anderen wählen.

Hatte kein Angriff drei Urteile, gilt der höchste Anteil unter den übrigen: So hat auch eine kleine Klasse einen Angriff der Runde. Gab es gar keinen Angriff, entfällt der Schritt.

**Rangliste:** nach Firmenpunkten absteigend; bei Gleichstand die Firma mit weniger verursachtem Schaden vorn. Ist auch der Schaden gleich, teilen sich die Firmen den Rang. Aufgeführt sind nur Firmen, die ihre Betriebsaufnahme abgeschlossen haben.

**Fällig in einer späteren Runde:** Wird der Abzug „fehlerhaft ausgestellt" erst in einer späteren Runde fällig, steht er in deren Abrechnung als eigene Zeile. Ein fehlerhaftes Zertifikat, für das noch nichts fällig ist, erscheint in der Abrechnung seiner Runde mit 0 Punkten und seinen wirksamen Mängeln.

**Einweisungsfälle** zählen weder bei den Vorfällen an der Projektion noch beim Angriff der Runde mit.

**Beispiel beim Angriff der Runde:** Gezeigt wird ein eigens gebautes Beispiel mit einem Kunden einer Nachbarfirma, damit an der Projektion keine Schülerfirma genannt wird.

---

## 12. Konfiguration

Alle Zahlenwerte dieses Dokuments und des Game Designs stehen in **einer** Konfigurationsdatei, damit sie nach einem Probespiel ohne Änderung am Programm justiert werden können. Mindestens:

| Wert | Voreinstellung |
|---|---|
| Rundendauer (5 bis 60 min; Voreinstellung für den Leitstand) | 12 min |
| Verlängerungsschritt | 2 min |
| Plätze je Arbeitsplatz | 2 |
| Wartezeit bis zum Nachrücken | 5 s |
| Frist Antrag / Verbindungsanfrage | 6 min / 3 min |
| Anteile je Schwierigkeitsstufe | Tabelle §10 |
| Gewicht der Angriffe der laufenden Runde | 2 |
| höchste Zahl der Vorlagen eines Schülerzertifikats | 2 |
| Eilmeldung: frühester / spätester Zeitpunkt | 1 min / 6 min |
| Umlauf des gestohlenen Zertifikats nach | 3 min |
| Zahl der Firmen, denen es vorgelegt wird | 2 |
| Frist für die volle Punktzahl bei der Sperrliste | 3 min |
| Punktwerte | Game Design §8.2 |
| Schadenswerte, Bezugsgröße 8 Firmen | Game Design §8.1 |
| Startwert, Erholung, Wert nach Netzausfall | 100 / 15 / 50 |
| Schwellen für das Klassenergebnis | 75 / 40 |
| Abzug je Nutzung eines gestohlenen Zertifikats ohne Sperrliste | 10 |
| Runden, in denen an der Pforte von Hand geprüft wird (§13.3) | nur Runde 1 |
| Punkte je Werkbank-Station ohne Fehlgriff | 5 |
| Sonderaufträge: aus / einzeln / Duell | einzeln |
| Duell: Zusatzpunkte für den Sieg | 5 |
| Einbruchsversuch: Frist zum Wählen / zum Abwehren | 40 s / 90 s |
| Sonderauftrag: frühester / spätester Zeitpunkt in der Runde | 3 min / 7 min |
| Sonderauftrag: Frist ab Erscheinen | 3 min |
| Sonderauftrag: Punkte für „gelöst" | 10 |
| Namen-Blitz: nötige richtige Antworten von 8 | 7 |

Stellt die Spielleitung im Leitstand eine kürzere Rundendauer ein, rücken die spätesten Zeitpunkte von Eilmeldung und Sonderauftrag so weit nach vorn, dass die zugehörige Frist noch in die Runde passt; bei der Eilmeldung zusätzlich eine Minute, in der das gestohlene Zertifikat umläuft.

---

## 13. Werkbank und Kettenbild

### 13.1 Zweck

Die Werkbank macht sichtbar, was eine Signatur ist. Sie zeigt das Signieren und das Prüfen in Einzelschritten und rechnet dabei mit den echten Werten des Zertifikats, das gerade vorliegt. Sie wird an drei Stellen benutzt: in zwei Stationen des Tutorials (§13.4), beim Prüfwerkzeug „Signatur prüfen" an der Pforte (§13.3) und – als Kettenbild – in den Auflösungen (§13.5).

Die Werkbank liefert Tatsachen. Sie sagt nie, ob einem Zertifikat zu vertrauen ist.

### 13.2 Was die Werkbank zeigt

Ein Zertifikat erscheint auf der Werkbank in zwei Teilen:

| Teil | Bedeutung | Technisch |
|---|---|---|
| **Inhalt** | alle Angaben des Zertifikats: Inhaber, Aussteller, Seriennummer, Gültigkeit, öffentlicher Schlüssel des Inhabers, Erweiterungen | die Bytes, über die signiert wird (`tbsCertificateBytes`) |
| **Signatur** | der Wert, den der Aussteller angehängt hat | `signature` |

Dazu kommen drei Handgriffe:

| Handgriff | Eingabe | Ergebnis |
|---|---|---|
| **Prüfsumme berechnen** | Inhalt | die Prüfsumme des Inhalts (SHA-256) |
| **Signatur öffnen** | Signatur und ein öffentlicher Schlüssel, den der Lernende durch Auswahl eines Zertifikats bestimmt | die Prüfsumme, die der Aussteller beim Signieren hineingelegt hat – oder „Mit diesem Schlüssel lässt sich die Signatur nicht öffnen" |
| **Vergleichen** | beide Prüfsummen | „gleich" oder „verschieden" |

Darstellung der Werte: Prüfsummen und Signaturen als Hexadezimalzeichen, gekürzt auf die ersten 16 Zeichen mit „…"; ein Klick zeigt den ganzen Wert. Lässt sich eine Signatur nicht öffnen, zeigt die Werkbank trotzdem die ersten 16 Zeichen dessen, was herauskommt, mit dem Zusatz „kein lesbares Ergebnis" – so sehen die Lernenden, dass der falsche Schlüssel Datenmüll liefert und keine Fehlermeldung aus dem Nichts.

Private Schlüssel erscheinen nur als Symbol (geschlossenes Schloss mit dem Namen des Besitzers). Ihr Wert wird nie angezeigt und liegt bei Zertifikaten der Lernenden auch nicht auf dem Server.

**Ergebnissatz:** Sind beide Prüfsummen gleich, lautet er „Die Signatur von <Inhaber> passt zum Schlüssel von <gewähltes Zertifikat> (<Herkunft>)." In jedem anderen Fall „… passt **nicht** zum Schlüssel von …". Der Satz ist derselbe wie bisher beim Werkzeug „Signatur prüfen" ([`Bildschirme.md`](Bildschirme.md) §2.9).

**Voraussetzung:** Die Einzelschritte lassen sich nur für Signaturen nach dem Verfahren „SHA-256 mit RSA" (PKCS#1 v1.5) zeigen. Alle Zertifikate des Koordinators benutzen es (§2), XCA benutzt es mit RSA-Schlüsseln als Voreinstellung. Liegt ein anderes Verfahren vor, zeigt die Werkbank nur den Ergebnissatz und den Hinweis „Für dieses Signaturverfahren gibt es keine Einzelschritte."

### 13.3 Prüfen von Hand an der Pforte

In den Runden, die in der Konfiguration dafür vorgesehen sind (Voreinstellung: nur Runde 1), läuft „Signatur prüfen" so ab:

1. Der Lernende wählt, gegen welches Zertifikat geprüft wird (aus dem Verzeichnis oder mitgeschickt) – wie bisher.
2. Die Werkbank öffnet sich mit dem Inhalt und der Signatur des geprüften Zertifikats und dem öffentlichen Schlüssel des gewählten Zertifikats.
3. Der Lernende löst **„Prüfsumme berechnen"** und **„Signatur öffnen"** aus, in beliebiger Reihenfolge.
4. Sobald beide Werte da sind, stellt die Werkbank sie nebeneinander, vergleicht sie und zeigt den Ergebnissatz.

Bricht der Lernende vorher ab, gibt es kein Ergebnis. Das Ergebnis wandert wie bisher in die Liste der Prüfergebnisse des Vorgangs.

In allen anderen Runden erledigt „Signatur prüfen" die Schritte 3 und 4 in einem Klick (**Kurzprüfung**) und zeigt sofort den Ergebnissatz. Über „Schritte zeigen" lässt sich dieselbe Darstellung aufklappen.

Die Einweisungsfälle der Runde 1 werden von Hand geprüft wie jeder andere Vorgang der Runde.

Die Fristen ändern sich dadurch nicht. Das Prüfen von Hand kostet je Signatur zwei zusätzliche Klicks; ob 3 Minuten für eine Verbindungsanfrage in Runde 1 reichen, ist im Probespiel zu beobachten.

### 13.4 Werkbank-Stationen im Tutorial

Es gibt zwei Stationen: **A „Signieren von Hand"** und **B „Prüfen von Hand"**. Ihr Inhalt – jeder Schritt, jede Entscheidung mit ihren Antworten und Erklärungen – steht in [`../unterricht/Tutorial.md`](../unterricht/Tutorial.md).

- **Daten:** Station A benutzt das Sub-CA-Zertifikat, das die Firma im Tutorialschritt 0.5 eingereicht hat (Prüfpunkt P4), zusammen mit ihrem Übungs-Root (P2). Station B benutzt das Server-Zertifikat aus Schritt 0.6 (P5) mit Sub-CA und Übungs-Root. Fehlt der Firma eines davon, benutzt die Station die **Beispielkette** des Koordinators: `Beispiel-Root` → `Beispiel-CA` → `www.beispiel.test`. Der Koordinator erzeugt sie beim ersten Serverstart nach den Regeln aus §2; sie steht nicht im Verzeichnis und kommt im Spiel nicht vor.
- **Ablauf:** Eine Station besteht aus Schritten. Ein Schritt ist entweder ein Handgriff (§13.2) oder eine **Entscheidung** mit mehreren Antworten. Bei einer falschen Antwort zeigt die Station sofort die zugehörige Erklärung; der Lernende wählt erneut. Die Station ist bestanden, wenn alle Schritte erledigt sind.
- **Offen:** Die Stationen sind immer offen (§1) und beliebig oft wiederholbar.
- **Gemeinsamer Stand:** Alle Geräte einer Firma sehen denselben Durchlauf. Er benutzt bis zum Ende die Zertifikate, mit denen er begonnen hat.
- **Wertung:** §6.5.
- **Manipulationsversuch** (Station B): Die Werkbank ändert auf Knopfdruck ein Feld im Inhalt (Basiseinschränkung „CA: Nein" wird zu „CA: Ja"). Der Lernende berechnet die Prüfsumme neu und sieht, dass sie nicht mehr zur Signatur passt. Der Server bildet dazu den veränderten Inhalt und dessen Prüfsumme; das veränderte Zertifikat wird nirgends gespeichert.

### 13.5 Kettenbild

Das Kettenbild zeigt das Ergebnis der Kettenprüfung für ein Zertifikat als Zeichnung, von links (vorgelegtes Zertifikat) nach rechts (Vertrauensanker):

- **Je Zertifikat ein Kasten** mit Inhaber, „CA: Ja/Nein" und der Herkunft („vorgelegt", „mitgeschickt", „aus dem Verzeichnis").
- **Je Signatur ein Pfeil** zum Kasten des Ausstellers, beschriftet mit „Signatur passt" oder „Signatur passt nicht".
- **Das Ende der Kette** ist entweder die TrustNet Root, gekennzeichnet als „Vertrauensanker", oder der Kasten „kein Vertrauensanker" mit dem Grund: „Aussteller <Name> steht nicht im Verzeichnis" oder „selbst signiert".
- **Die Stelle des Mangels** ist markiert. Mängel, die nicht an der Kette hängen (Zweck, Name, Sperrung), stehen als Zeile unter dem Kasten des betroffenen Zertifikats.

Für die Zeichnung sucht der Koordinator den Aussteller eines Zertifikats zuerst im Verzeichnis (nach dem Inhabernamen), dann unter den mitgeschickten Zertifikaten. Die Mängel selbst stammen unverändert aus der Prüfliste (§5.2); das Kettenbild rechnet nichts Eigenes aus.

**Wo es erscheint:** in der Auflösung eines Einweisungsfalls an der Pforte, in einer Reklamation (für das beanstandete Zertifikat), in der Abrechnung der Firma bei jedem Pforten-Fall und an der Projektion beim Angriff der Runde, wenn dieser ein Angriff an der Pforte ist.

**Wo es nicht erscheint:** bei offenen Vorgängen. Das Kettenbild enthält die Auflösung und fällt unter die Geheimhaltung ([`../technik/Architektur.md`](../technik/Architektur.md) §8).

---

## 14. Sonderaufträge

### 14.1 Was ein Sonderauftrag ist

Ein Sonderauftrag ist ein Minispiel mit eindeutiger Lösung. Er ist **kein Vorgang** im Sinn von §4: Er belegt keinen Platz, hat kein Urteil, verursacht keinen Schaden und geht nicht in die Abrechnung der Urteile ein. Die neun Arten stehen im Game Design §6.1, ihr Aufbau und ihre Lösung in [`Katalog.md`](Katalog.md) §8.

### 14.2 Ziehung

- Zu Beginn jeder Runde zieht der Koordinator **eine Art** für alle Firmen.
- Ziehbar ist eine Art, wenn (a) sie umgesetzt ist, (b) ihre Mindestrunde nicht größer ist als die laufende Rundennummer und (c) sie in diesem Spiel noch nicht gezogen wurde. Bei einer wiederholten Runde (§1) wird neu gezogen; die Art der abgebrochenen Runde gilt als gezogen.
- Unter den ziehbaren Arten bevorzugt der Koordinator die, deren Mindestrunde **gleich** der laufenden Rundennummer ist, damit der Sonderauftrag zum Thema der Runde passt. Gibt es keine solche, nimmt er alle ziehbaren. Aus dieser Auswahl wählt er zufällig unter denen, die **in früheren Spielen am seltensten** gezogen wurden. Dafür führt er je Art einen Zähler, der „Neues Spiel" übersteht.
- Ist keine Art ziehbar oder sind Sonderaufträge ausgeschaltet, gibt es in dieser Runde keinen.

### 14.3 Ablauf

1. Jede Firma, die an der Runde teilnimmt, erhält den Sonderauftrag zu einem eigenen, zufälligen Zeitpunkt zwischen dem frühesten und dem spätesten Zeitpunkt (Konfiguration). Ist die Firma zu diesem Zeitpunkt angehalten oder das Spiel pausiert, erscheint er, sobald es weitergeht.
2. Die **Ausprägung** baut der Koordinator je Firma eigens (andere Namen, andere Reihenfolge, andere Blindgänger), damit Abschreiben nicht hilft.
3. Der Sonderauftrag erscheint am Firmenpult als eigene Karte über den beiden Spalten, mit Frist. Jedes Gerät der Firma kann ihn öffnen; bearbeitet wird er gemeinsam (der Stand ist je Firma, nicht je Gerät). Ändert der Teampartner etwas, während ein Gerät abgibt, wird die Abgabe nicht angenommen, damit niemand etwas abgibt, das er nicht gesehen hat.
4. Die Firma bearbeitet ihn und drückt **„Abgeben"**. Es gibt genau eine Abgabe.
5. Sofort danach zeigt der Client die Auflösung: gelöst oder nicht, die richtige Lösung und den Erklärtext.
6. Läuft die Frist ab oder endet die Runde, verschwindet der Sonderauftrag ohne Wertung. „Liegen lassen" schließt ihn vorzeitig, ebenfalls ohne Wertung.

Während einer Pause kann nichts abgegeben werden; die Frist steht still. Eintragen, prüfen und liegen lassen sind möglich.

### 14.4 Wertung

„Gelöst" bringt die Punkte aus Game Design §8.2, alles andere 0 Punkte. Es gibt keinen Abzug und keinen Schaden. Die Punkte werden als Wertungsereignis sofort gebucht und sind sofort sichtbar – wie die Hinweiskosten (§6.4). In der Abrechnung der Firma steht der Sonderauftrag als eigene Zeile.

Wann eine Art als gelöst gilt, steht bei der Art im Katalog. Hinweise (§6.4) gibt es für Sonderaufträge nicht.

### 14.5 Werkzeuge im Sonderauftrag

Wo eine Art Zertifikate zeigt, stehen „Einsehen" und „Signatur prüfen" (als Kurzprüfung, §13.3) zur Verfügung. Das Verzeichnis bleibt erreichbar.

### 14.6 Duell

Steht die Einstellung der Spielleitung auf „Duell", gelten diese Abweichungen von §14.3:

- **Gruppen:** Zu Rundenbeginn lost der Koordinator unter den teilnehmenden Schülerfirmen Paare aus. Bei ungerader Zahl gibt es eine Dreiergruppe. Paarungen aus früheren Runden desselben Spiels werden vermieden, solange das möglich ist. Nimmt nur eine Firma teil, spielt sie einzeln.
- **Gleiche Bedingungen:** Alle Firmen einer Gruppe erhalten **dieselbe Ausprägung** zum **selben Zeitpunkt**. Ist zu diesem Zeitpunkt eine Firma der Gruppe angehalten oder hat sie die Dienstanweisung noch nicht bestätigt, spielt die Gruppe in dieser Runde einzeln.
- **Sichtbar:** Jede Firma sieht den Namen der Gegenseite und ob diese schon abgegeben hat – nicht, ob richtig. Die Projektion zählt die Lösungen einer Gruppe deshalb erst mit, wenn dort niemand mehr abgeben kann.
- **Sieg:** Die erste **richtige** Abgabe einer Gruppe gewinnt das Duell (maßgeblich ist die Uhr des Servers). Die Siegerfirma erhält zusätzlich zu den Punkten für „gelöst" die Zusatzpunkte für den Sieg. Jede weitere richtige Abgabe erhält die Punkte für „gelöst". Gibt niemand richtig ab, gibt es keinen Sieger.
- **Auflösung:** wie in §14.3, ergänzt um „Duell gewonnen" oder „<Firma> war schneller" oder, wenn die Gegenseite noch nicht richtig abgegeben hat und man selbst falsch lag, „Das Duell ist noch offen".

Später beigetretene oder später betriebsbereite Firmen spielen in der laufenden Runde einzeln.

### 14.7 Einbruchsversuch

Der Einbruchsversuch ([`Katalog.md`](Katalog.md) §8, SA9) ist nur ziehbar, wenn die Einstellung auf „Duell" steht. Er läuft in zwei Abschnitten, die für alle Firmen einer Gruppe gleichzeitig beginnen. In einem Paar greift jede Firma die andere an; in einer Dreiergruppe greift A B an, B C und C A.

1. **Angriff wählen** (Frist: 40 Sekunden). Jede Firma wählt verdeckt einen Angriff aus der Liste der Pforten-Angriffe, die bis zur laufenden Runde eingeführt sind, und eine von drei Positionen (erste, zweite oder dritte Anfrage). Wählt eine Firma nicht rechtzeitig, wählt der Koordinator zufällig für sie.
2. **Abwehren** (Frist: 90 Sekunden). Der Koordinator baut für jede Firma drei Verbindungsanfragen wie im gewöhnlichen Spiel, mit Zielen bei Nachbarfirmen: zwei einwandfreie (Katalog P1) und an der gewählten Position den gewählten Angriff. Die Firma prüft mit den Werkzeugen aus §14.5 und gibt einmal ab: welche Anfrage gefälscht ist und mit welchem Abweisungsgrund.

**Ergebnis je Firma:**

| Als Verteidiger | Wertung |
|---|---|
| richtige Anfrage und richtiger Grund (§5.3) | „abgewehrt": Punkte für „gelöst" |
| alles andere, auch keine Abgabe | „eingedrungen": 0 Punkte; die angreifende Firma gewinnt das Duell und erhält die Zusatzpunkte für den Sieg |

Beide Firmen eines Paars können also zugleich abwehren, zugleich eindringen oder je eines von beidem. Schaden für das Netzvertrauen entsteht nie. Die Auflösung zeigt jeder Firma beide Seiten: was sie selbst gewählt hat und ob es durchkam, und welcher Angriff gegen sie lief, mit Kettenbild und Erklärtext des Angriffs aus dem Katalog.

Die Regel „erste richtige Abgabe gewinnt" aus §14.6 gilt für den Einbruchsversuch nicht.

Der Einbruchsversuch ist nur ziehbar, wenn mindestens zwei Schülerfirmen an der Runde teilnehmen. Spielt eine Firma nach §14.6 einzeln (Gegenseite angehalten, später betriebsbereit), wählt der Koordinator den Angriff gegen sie zufällig; sie wehrt nur ab und kann kein Duell gewinnen.

**Sonderfälle:** Haben alle Firmen einer Gruppe gewählt, beginnt das Abwehren sofort. Dringt ein Angriff durch, während die angreifende Firma selbst noch abwehrt, sieht sie ihre Zusatzpunkte erst nach der eigenen Abgabe. Die Frist zum Wählen läuft für die ganze Gruppe gemeinsam in Spielzeit; ist eine Firma dann angehalten, wählt der Koordinator für sie. Beim Abwehren steht die Frist einer angehaltenen Firma still. „Liegen lassen" heißt beim Wählen, dass der Koordinator wählt, und beim Abwehren „eingedrungen". Endet die Runde, bevor eine Firma abgegeben hat, gilt für sie keines von beidem, und die angreifende Firma erhält nichts. Wer einzeln spielt, beginnt gleich mit dem Abwehren.
