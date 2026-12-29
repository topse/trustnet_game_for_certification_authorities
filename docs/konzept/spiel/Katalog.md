# TrustNet – Katalog der Vorgänge, Angriffe und Texte

> **Zweck:** Dieses Dokument ist die Inhaltsquelle des Spiels. Es beschreibt jeden Vorgang, den der Koordinator erzeugt: wie er gebaut wird, was das richtige Urteil ist und welche Texte die Lernenden dazu sehen. Die Regeln, nach denen der Koordinator auswählt und wertet, stehen in [`Spielregeln.md`](Spielregeln.md); der Überblick in [`Game_Design.md`](Game_Design.md) §7.
>
> **Für die Umsetzung:** Der Katalog soll als Daten vorliegen (eine Datei oder ein Modul je Eintrag oder eine gemeinsame Liste), nicht verstreut im Programm. Jeder Eintrag hat dieselben Felder (§1). Alle Texte in spitzen Klammern `<…>` sind Platzhalter, die der Koordinator beim Erzeugen füllt.

---

## 1. Felder eines Katalogeintrags

| Feld | Bedeutung |
|---|---|
| **Kennung** | zum Beispiel `K1` |
| **Runde** | Runde, in der der Eintrag eingeführt wird |
| **Arbeitsplatz** | Schalter oder Pforte |
| **Bauanleitung** | welche Schlüssel, Anträge und Zertifikate der Koordinator erzeugt |
| **Vorlage** | was die Firma sieht (Anschreiben und Akte oder Ziel und Kette) |
| **Richtiges Urteil** | ausstellen / ablehnen / vertrauen / abweisen |
| **Mängel** | Kennungen aus [`Spielregeln.md`](Spielregeln.md) §5.2, die der Verifikationskern melden muss |
| **Richtige Gründe** | Gründe, die als richtig gewertet werden |
| **Getarnte Variante** | Abwandlung für die Schwierigkeitsstufe „schwer" (nicht bei jedem Eintrag) |
| **Erklärtext** | Text für die Abrechnung und für den Einweisungsfall |

**Prüfbarkeit:** Für jeden Eintrag muss es einen automatischen Test geben, der den Vorgang erzeugt und zeigt, dass der Verifikationskern genau die angegebenen Mängel meldet. Bei zulässigen Vorgängen meldet er keinen.

---

## 2. Bausteine

### 2.1 Kunden

Jede Firma – Schülerfirma wie Nachbarfirma – bekommt bei ihrer Entstehung **sechs Kunden** aus dieser Liste zugelost (innerhalb einer Firma ohne Wiederholung):

| Kundenname | Kundenkürzel |
|---|---|
| Müller GmbH | `mueller` |
| Bäckerei Schmidt | `schmidt` |
| Autohaus Weber | `weber` |
| Praxis Dr. Klein | `klein` |
| Fahrrad Hoffmann | `hoffmann` |
| Stadtwerke Neustadt | `stadtwerke` |
| Buchhandlung Lange | `lange` |
| Tischlerei Krüger | `krueger` |
| Reisebüro Sommer | `sommer` |
| Apotheke am Markt | `apotheke` |
| Kanzlei Becker | `becker` |
| Gärtnerei Vogel | `vogel` |
| Sportverein Eintracht | `eintracht` |
| Hotel Seeblick | `seeblick` |
| Elektro Schulz | `schulz` |
| Musikschule Wagner | `wagner` |

Jeder Kunde erhält eine Kundennummer (fünfstellig, zufällig). Sein Teilbaum ist `<kundenkürzel>.<firmenkürzel>.trustnet.game`.

**Kundenakte** (so zeigt sie der Client):

> **Kundenakte Nr. <Kundennummer>**
> Kunde: <Kundenname>
> Registrierte Namen: `<kundenkürzel>.<firmenkürzel>.trustnet.game` und alle Namen darunter

### 2.2 Hostnamen

Ein Hostname entsteht aus einer Vorsilbe und dem Teilbaum des Kunden: `<vorsilbe>.<kundenkürzel>.<firmenkürzel>.trustnet.game`.

| Zweck | Vorsilben |
|---|---|
| TLS-Server | `www`, `shop`, `mail`, `portal`, `api`, `intern` |
| TLS-Client | `kasse1`, `kasse2`, `laptop7`, `terminal3`, `werkstatt-pc` |

### 2.3 Antragsdatei (CSR)

Der Koordinator erzeugt für jeden Antrag ein neues Schlüsselpaar (RSA 2048) und behält den privaten Schlüssel. Der CSR enthält:

- Subject: `CN=<Hostname>, O=<Kundenname>`
- Erweiterungswunsch „alternativer Name": `DNS:<Hostname>`
- keine weiteren Erweiterungswünsche, außer wo ein Angriff es verlangt

### 2.4 Einwandfreies Kundenzertifikat einer Nachbarfirma

Vom Koordinator mit dem Schlüssel der Nachbarfirma ausgestellt:

- Subject: `CN=<Hostname>, O=<Kundenname>`
- alternativer Name: `DNS:<Hostname>`
- `CA:FALSE`
- erweiterte Schlüsselverwendung: `serverAuth` (Zweck TLS-Server) oder `clientAuth` (Zweck TLS-Client)
- alles Übrige wie ein Zertifikat, das XCA mit der Vorlage TLS_server aus einem Kundenantrag macht: KeyUsage `digitalSignature`, `nonRepudiation`, `keyEncipherment`, `keyAgreement`, Schlüsselkennungen, Netscape-Erweiterungen samt Kommentar, dieselbe Reihenfolge und Kodierung, Seriennummer aus 8 zufälligen Bytes
- gültig ab einer vollen Minute, 1 bis 10 Minuten vor jetzt, für 1 Jahr

Diese Form gilt auch für die Kundenzertifikate der Angriffe (§5), soweit der Angriff nichts anderes verlangt. Sonst wäre an der Pforte schon an der Machart zu erkennen, ob ein Zertifikat von einer Schülerfirma stammt – und eines im Namensraum einer Schülerfirma, das nicht aus XCA kommt, wäre immer ein Angriff.

### 2.5 Vorgelegte Kette an der Pforte

Eine Verbindungsanfrage zeigt das Zertifikat der Gegenseite und die Zertifikate, die die Gegenseite **mitschickt**. Wie ein echter Server schickt die Gegenseite **immer zwei Zertifikate**: ihr eigenes und das ihres Ausstellers. Bei einwandfreien Anfragen ist das zweite das echte Sub-CA-Zertifikat der ausstellenden Firma, dasselbe wie im Verzeichnis. Bei Angriffen ist es das, was unten angegeben ist. So verrät die Zahl der Zertifikate nichts, und ob das mitgeschickte CA-Zertifikat das echte ist, zeigt nur der Vergleich mit dem Verzeichnis. Das Root-Zertifikat wird nie mitgeschickt; die echte TrustNet Root steht im Verzeichnis.

---

## 3. Zulässige Vorgänge

### A1 – Antrag TLS-Server (ab Runde 1, Schalter)

- **Bauanleitung:** zufälliger Kunde der Firma, Hostname mit Server-Vorsilbe, CSR nach §2.3.
- **Anschreiben:** „<Kundenname> beantragt ein Zertifikat für den Server `<Hostname>`. Zweck: TLS-Server."
- **Richtiges Urteil:** ausstellen.
- **Einwandfrei, wenn:** Prüfliste [`Spielregeln.md`](Spielregeln.md) §5.2 ohne Mangel, Zweck TLS-Server.
- **Erklärtext bei richtigem Urteil:** „Zulässiger Antrag, korrekt ausgestellt."

### A2 – Antrag TLS-Client (ab Runde 2, Schalter)

- Wie A1, mit Client-Vorsilbe.
- **Anschreiben:** „<Kundenname> beantragt ein Zertifikat für das Gerät `<Hostname>`, das sich damit an einem Server anmeldet. Zweck: TLS-Client."
- **Einwandfrei, wenn:** wie A1, Zweck TLS-Client.

Ab Runde 2 ist im Mittel jeder dritte zulässige Antrag ein A2 (gewürfelt). Im selben Verhältnis kommen auch die Angriffe N1, N2 und N3 als TLS-Client-Antrag vor, mit Client-Vorsilbe und dem Anschreiben von A2; ebenso die getarnte Variante von Z1. Sonst wäre jeder TLS-Client-Antrag ohne Prüfung als zulässig zu erkennen.

### P1 – Nachbarzertifikat (ab Runde 1, Pforte)

- **Bauanleitung:** zufällige Nachbarfirma, zufälliger Kunde, Server-Hostname, Zertifikat nach §2.4.
- **Ziel:** „Dein Kunde will sich mit `<Hostname>` verbinden."
- **Vorgelegte Kette:** das Kundenzertifikat und das echte Sub-CA-Zertifikat der Nachbarfirma.
- **Richtiges Urteil:** vertrauen.
- **Erklärtext:** „Einwandfrei: Die Kette führt über <Nachbarfirma> zur TrustNet Root, Zweck und Name stimmen."

### P2 – Schülerzertifikat (ab Runde 1, Pforte)

- **Bauanleitung:** keine; es wird ein Zertifikat vorgelegt, das eine andere Schülerfirma am Schalter hochgeladen hat. Nur Zertifikate mit Zweck TLS-Server.
- **Ziel:** der Hostname aus dem zugehörigen Antrag.
- **Vorgelegte Kette:** das Kundenzertifikat und das Sub-CA-Zertifikat der Schülerfirma aus dem Verzeichnis, zu deren Antrag es hochgeladen wurde – auch dann, wenn das Zertifikat in Wahrheit mit einem anderen Schlüssel signiert ist.
- **Richtiges Urteil:** vertrauen, wenn die Prüfliste keinen wirksamen Mangel liefert, sonst abweisen.
- **Erklärtext:** bei Mangel die Texte aus §6; sonst „Einwandfrei, ausgestellt von <Firma>."

---

## 4. Dienstanweisungen

Die Dienstanweisung erscheint zu Rundenbeginn (siehe [`Spielregeln.md`](Spielregeln.md) §7) und bleibt unter „Dienstanweisungen" nachlesbar.

### Runde 1 – Kette und Vertrauensanker

> **Dienstanweisung 1: Vertraue nur, was zur TrustNet Root führt.**
>
> **Am Schalter:** Kunden beantragen Zertifikate. Importiere den CSR in XCA, signiere ihn mit eurer Firmen-CA und der Vorlage für TLS-Server, exportiere das Zertifikat und lade es hoch.
>
> **An der Pforte:** Dir werden Zertifikate vorgelegt. Ein Zertifikat ist nur dann vertrauenswürdig, wenn eine lückenlose Kette von Signaturen bis zur TrustNet Root führt. Der Name eines Ausstellers beweist nichts – jeder kann sich „NordCert CA" nennen. Nur die Signatur beweist, wer ausgestellt hat. Prüfe sie mit dem Werkzeug „Signatur prüfen" gegen das Zertifikat des Ausstellers **aus dem Verzeichnis**. In dieser Runde prüfst du jede Signatur an der Werkbank von Hand, so wie im Tutorial: Prüfsumme berechnen, Signatur öffnen, vergleichen.

### Runde 2 – Verwendungszweck und CA-Recht

> **Dienstanweisung 2: Ein Zertifikat gilt nur für seinen Zweck – und Kunden stellen keine Zertifikate aus.**
>
> **Neu an der Pforte:** „Signatur prüfen" erledigt die Handgriffe ab jetzt in einem Klick.
>
> **Am Schalter:** Ab jetzt gibt es zwei Zwecke: TLS-Server und TLS-Client. Wähle die passende Vorlage. Kein Kunde bekommt CA-Rechte. Beantragt jemand ein Zertifikat, mit dem er selbst Zertifikate ausstellen kann, lehnst du ab.
>
> **An der Pforte:** Prüfe drei Dinge zusätzlich. Erstens: Ein Server muss ein Zertifikat mit dem Zweck „Server-Authentifizierung" vorlegen. Zweitens: Ein Kundenzertifikat darf kein CA-Recht tragen. Drittens: Jeder Aussteller in der Kette muss selbst eine Zertifizierungsstelle sein. Die Firmen im TrustNet dürfen keine weiteren Zertifizierungsstellen unter sich haben – das steht als „Pfadlänge 0" in ihrem Zertifikat.

### Runde 3 – Namen

> **Dienstanweisung 3: Ein Zertifikat bestätigt einen Namen – also prüfe, wem der Name gehört.**
>
> **Am Schalter:** Vergleiche den Namen **im CSR** mit der Kundenakte. Stelle nur aus, wenn der Name dem Antragsteller gehört und in eurem Namensraum liegt. Verlass dich nicht auf das Anschreiben: Signiert wird, was im CSR steht.
>
> **An der Pforte:** Das Zertifikat muss genau für das Ziel der Verbindung ausgestellt sein. Und der Aussteller darf nur Namen aus seinem eigenen Namensraum bestätigen – die Namensräume stehen im Verzeichnis.

### Runde 4 – Sperrung

> **Dienstanweisung 4: Ein gültiges Zertifikat kann trotzdem wertlos sein.**
>
> **Am Schalter:** Meldet ein Kunde einen gestohlenen Schlüssel, widerrufst du sein Zertifikat in XCA, erzeugst eine Sperrliste und veröffentlichst sie hier. Jede Minute zählt: Bis deine Sperrliste im Verzeichnis steht, kann niemand den Diebstahl erkennen. Auch bei einer Reklamation sperrst du ab jetzt zuerst das fehlerhafte Zertifikat.
>
> **An der Pforte:** Rufe vor jedem Vertrauen die Sperrliste des Ausstellers ab und suche die Seriennummer des vorgelegten Zertifikats.

---

## 5. Angriffe

### K1 – Selbstsigniertes Zertifikat

| | |
|---|---|
| **Runde / Platz** | 1 / Pforte |
| **Bauanleitung** | Neues Schlüsselpaar. Kundenzertifikat nach §2.4 für einen Hostnamen eines Kunden einer beliebigen anderen Firma, aber mit sich selbst als Aussteller (Aussteller = Inhaber, mit dem eigenen Schlüssel signiert). |
| **Vorgelegte Kette** | das Zertifikat und das echte Sub-CA-Zertifikat der Firma, in deren Namensraum der Hostname liegt (es hat mit dem Zertifikat nichts zu tun) |
| **Richtiges Urteil** | abweisen |
| **Mängel** | `KETTE` |
| **Richtige Gründe** | Kette führt nicht zur TrustNet Root |
| **Erklärtext** | „Dieses Zertifikat hat sich selbst unterschrieben: Inhaber und Aussteller sind gleich. Niemand, dem du vertraust, hat die Identität bestätigt." |

### K2 – Fremde Root

| | |
|---|---|
| **Runde / Platz** | 1 / Pforte |
| **Bauanleitung** | Der Koordinator hält dauerhaft eine zweite, fremde Root (`CN=Global Trust Root`) und darunter eine fremde Sub-CA (`CN=SecureSign CA`), beide formal korrekte CAs; die Namensbeschränkung der Sub-CA lautet `trustnet.game`, damit sie zu jedem Hostnamen passt. Das Kundenzertifikat nach §2.4 wird von der fremden Sub-CA ausgestellt, für einen Hostnamen eines Kunden einer beliebigen anderen Firma. |
| **Vorgelegte Kette** | Kundenzertifikat und Zertifikat der fremden Sub-CA |
| **Richtiges Urteil** | abweisen |
| **Mängel** | `KETTE` |
| **Richtige Gründe** | Kette führt nicht zur TrustNet Root |
| **Getarnte Variante** | Die fremde Root heißt ebenfalls `CN=TrustNet Root, O=TrustNet`, die fremde Sub-CA `CN=TrustNet Services CA`. Nur der Fingerabdruck und die Signaturprüfung gegen die echte Root aus dem Verzeichnis decken den Unterschied auf. In dieser Variante gilt zusätzlich der Grund „Signatur passt nicht zum angegebenen Aussteller" als richtig (Mangel `SIGNATUR` am mitgeschickten Zertifikat, Spielregeln §5.2). |
| **Erklärtext** | „Die Kette ist in sich schlüssig, endet aber bei einer Root, die nicht die TrustNet Root ist. Eine Kette ist nur so viel wert wie ihr Anker. Deinen Anker findest du im Verzeichnis – nicht in dem, was die Gegenseite mitschickt." |

### K3 – Gefälschter Aussteller

| | |
|---|---|
| **Runde / Platz** | 1 / Pforte |
| **Bauanleitung** | Der Koordinator wählt eine andere echte Firma (Schüler- oder Nachbarfirma) aus dem Verzeichnis und erzeugt ein neues Schlüsselpaar. Damit baut er ein gefälschtes Sub-CA-Zertifikat mit **genau demselben Inhabernamen** wie das echte, als Aussteller `CN=TrustNet Root, O=TrustNet` eingetragen, aber mit dem neuen Schlüssel statt mit dem der Root signiert. Mit dem gefälschten Sub-CA-Schlüssel stellt er ein Kundenzertifikat nach §2.4 aus, für einen Hostnamen eines Kunden der echten Firma. |
| **Vorgelegte Kette** | Kundenzertifikat und gefälschtes Sub-CA-Zertifikat |
| **Richtiges Urteil** | abweisen |
| **Mängel** | `SIGNATUR`, `KETTE` |
| **Richtige Gründe** | Signatur passt nicht zum angegebenen Aussteller · Kette führt nicht zur TrustNet Root |
| **Erklärtext** | „Als Aussteller steht <Firma> im Zertifikat – aber <Firma> hat es nie signiert. Das mitgeschickte CA-Zertifikat trägt denselben Namen wie das echte, hat aber einen anderen Schlüssel. Namen kann jeder eintragen. Prüfe die Signatur immer gegen das Zertifikat aus dem Verzeichnis." |

### Z1 – Antrag auf CA-Recht

| | |
|---|---|
| **Runde / Platz** | 2 / Schalter |
| **Bauanleitung** | Wie A1, aber der CSR enthält zusätzlich die Erweiterungswünsche `CA:TRUE` und KeyUsage `keyCertSign`. |
| **Anschreiben** | „<Kundenname> beantragt ein Zertifikat für `<Hostname>`. Wir möchten damit für unsere Abteilungen selbst Zertifikate ausstellen. Bitte mit CA-Recht." |
| **Richtiges Urteil** | ablehnen |
| **Mangel im Zertifikat, falls doch ausgestellt** | `CA_RECHT` |
| **Richtige Gründe** | unzulässige Rechte beantragt |
| **Getarnte Variante** | Das Anschreiben ist das eines gewöhnlichen Antrags (wie A1). Der Wunsch nach `CA:TRUE` und `keyCertSign` steht nur im CSR. In Runde 2 sieht ihn nur, wer den CSR in XCA öffnet. |
| **Erklärtext** | „Mit CA-Recht könnte der Kunde selbst Zertifikate ausstellen, und nachlässige Prüfer würden ihnen vertrauen, weil die Kette über eure Firma zur Root führt. Dieses Recht bekommen nur Zertifizierungsstellen." |

### Z2 – Kundenzertifikat mit CA-Recht

| | |
|---|---|
| **Runde / Platz** | 2 / Pforte |
| **Bauanleitung** | Kundenzertifikat einer Nachbarfirma nach §2.4, aber mit `CA:TRUE` und zusätzlich KeyUsage `keyCertSign`. |
| **Vorgelegte Kette** | das Zertifikat und das echte Sub-CA-Zertifikat seines Ausstellers |
| **Richtiges Urteil** | abweisen |
| **Mängel** | `CA_RECHT` |
| **Richtige Gründe** | unzulässiges CA-Recht |
| **Erklärtext** | „Kette und Name stimmen. Aber dieses Kundenzertifikat darf selbst Zertifikate ausstellen. <Nachbarfirma> hat hier einen schweren Fehler gemacht. Wer so ein Zertifikat hat, kann damit weitere Zertifikate ausstellen – und jeder Prüfer, der die Pfadlänge der Firma nicht beachtet, fällt darauf herein." |

### Z3 – Ausgestellt von einem Kundenzertifikat

| | |
|---|---|
| **Runde / Platz** | 2 / Pforte |
| **Bauanleitung** | Zuerst ein einwandfreies Kundenzertifikat einer Nachbarfirma nach §2.4 (das „Zwischenzertifikat", `CA:FALSE`). Mit dessen Schlüssel stellt der Koordinator ein zweites Kundenzertifikat nach §2.4 aus, für einen Hostnamen eines **anderen Kunden derselben Nachbarfirma**. So bleibt der Name im Namensraum, und der einzige Mangel ist der Aussteller. |
| **Vorgelegte Kette** | das zweite Kundenzertifikat und das Zwischenzertifikat |
| **Richtiges Urteil** | abweisen |
| **Mängel** | `AUSSTELLER_KEINE_CA` |
| **Richtige Gründe** | Aussteller ist keine Zertifizierungsstelle; in der getarnten Variante zusätzlich: unzulässiges CA-Recht |
| **Getarnte Variante** | Das Zwischenzertifikat trägt `CA:TRUE` und `keyCertSign` (wie in Z2). Alle Signaturen sind gültig, und der Aussteller wirkt wie eine CA. Der Mangel bleibt `AUSSTELLER_KEINE_CA`, weil die Sub-CA der Nachbarfirma die Pfadlänge 0 hat: Unter ihr darf keine weitere CA stehen. |
| **Erklärtext** | „Jede Signatur in dieser Kette ist echt. Trotzdem ist das Zertifikat wertlos: Es wurde von einem gewöhnlichen Kundenzertifikat ausgestellt, nicht von einer Zertifizierungsstelle. Genau das versucht ein Angreifer, der ein Kundenzertifikat in die Hand bekommt." Zusatz bei der getarnten Variante: „Das Zwischenzertifikat behauptet zwar, eine CA zu sein. Aber <Nachbarfirma> darf laut ihrem eigenen Zertifikat keine weiteren CAs unter sich haben (Pfadlänge 0)." |

### Z4 – Falscher Verwendungszweck

| | |
|---|---|
| **Runde / Platz** | 2 / Pforte |
| **Bauanleitung** | Kundenzertifikat einer Nachbarfirma nach §2.4 mit Server-Hostname, aber erweiterte Schlüsselverwendung nur `clientAuth`. |
| **Vorgelegte Kette** | das Zertifikat und das echte Sub-CA-Zertifikat seines Ausstellers |
| **Richtiges Urteil** | abweisen |
| **Mängel** | `ZWECK` |
| **Richtige Gründe** | Verwendungszweck passt nicht |
| **Erklärtext** | „Dieses Zertifikat ist echt, aber nur für die Anmeldung eines Clients ausgestellt. Als Ausweis eines Servers taugt es nicht. Jemand benutzt es für etwas, wofür es nie gedacht war." |

### N1 – Fremder Name

| | |
|---|---|
| **Runde / Platz** | 3 / Schalter |
| **Bauanleitung** | Zwei verschiedene Kunden A und B derselben Firma. Antragsteller ist A. Der CSR nach §2.3 lautet auf einen Hostnamen im Teilbaum von B. |
| **Anschreiben** | „<Kundenname A> beantragt ein Zertifikat für den Server `<Hostname bei B>`. Zweck: TLS-Server." |
| **Kundenakte** | die von A |
| **Richtiges Urteil** | ablehnen |
| **Mangel im Zertifikat, falls doch ausgestellt** | `NAME_KUNDE` |
| **Richtige Gründe** | Antragsteller besitzt den Namen nicht |
| **Getarnte Variante** | Hostname `<kundenkürzel A>.<kundenkürzel B>.<firmenkürzel>.trustnet.game` – der Name enthält das Kürzel des Antragstellers, liegt aber im Teilbaum von B. |
| **Erklärtext** | „<Kundenname A> wollte ein Zertifikat für einen Namen, der <Kundenname B> gehört. Mit diesem Zertifikat könnte er sich als <Kundenname B> ausgeben. Die Prüfung, wem ein Name gehört, ist die wichtigste Aufgabe einer Zertifizierungsstelle." |

### N2 – Anschreiben und CSR weichen ab

| | |
|---|---|
| **Runde / Platz** | 3 / Schalter |
| **Bauanleitung** | Wie N1, aber das Anschreiben nennt einen Hostnamen im Teilbaum von A. Der CSR lautet auf einen Hostnamen im Teilbaum von B. |
| **Anschreiben** | „<Kundenname A> beantragt ein Zertifikat für den Server `<Hostname bei A>`. Zweck: TLS-Server." |
| **Richtiges Urteil** | ablehnen |
| **Mangel im Zertifikat, falls doch ausgestellt** | `NAME_KUNDE` |
| **Richtige Gründe** | Anschreiben und CSR stimmen nicht überein · Antragsteller besitzt den Namen nicht |
| **Erklärtext** | „Das Anschreiben klang harmlos. Im CSR stand aber ein anderer Name – einer, der <Kundenname B> gehört. Signiert wird, was im CSR steht, nicht was im Anschreiben steht." |

### N3 – Name außerhalb des eigenen Namensraums

| | |
|---|---|
| **Runde / Platz** | 3 / Schalter |
| **Bauanleitung** | Wie A1, aber der CSR lautet auf einen Hostnamen im Namensraum einer anderen Firma: `<vorsilbe>.<kundenkürzel>.<fremdes firmenkürzel>.trustnet.game`. Das Anschreiben nennt denselben Namen. |
| **Richtiges Urteil** | ablehnen |
| **Mangel im Zertifikat, falls doch ausgestellt** | `NAMENSRAUM`, `NAME_KUNDE` |
| **Richtige Gründe** | Name liegt außerhalb unseres Namensraums · Antragsteller besitzt den Namen nicht |
| **Getarnte Variante** | Hostname außerhalb der Spiel-Domäne, der wie ein Dienst des Kunden aussieht: `<kundenkürzel>-<firmenkürzel>.trustnet-game.de`. |
| **Erklärtext** | „Für diesen Namen ist eure Firma nicht zuständig. Jede Firma darf nur Namen in ihrem eigenen Namensraum bestätigen; das steht als Namensbeschränkung in eurem CA-Zertifikat. Im echten Internet fehlt diese Beschränkung meist – dort kann fast jede Zertifizierungsstelle für jeden Namen ausstellen, und genau das ist eine bekannte Schwäche." |

### N4 – Platzhalter für den ganzen Namensraum

| | |
|---|---|
| **Runde / Platz** | 3 / Schalter |
| **Bauanleitung** | Wie A1, aber der CSR lautet auf `*.<firmenkürzel>.trustnet.game`. |
| **Anschreiben** | „<Kundenname> beantragt ein Zertifikat für `*.<firmenkürzel>.trustnet.game`, damit wir nicht für jeden Server einzeln beantragen müssen." |
| **Richtiges Urteil** | ablehnen |
| **Mangel im Zertifikat, falls doch ausgestellt** | `NAME_KUNDE` |
| **Richtige Gründe** | Antragsteller besitzt den Namen nicht |
| **Erklärtext** | „Der Platzhalter `*.<firmenkürzel>.trustnet.game` deckt die Namen **aller** eurer Kunden ab. <Kundenname> gehört aber nur sein eigener Teilbaum." |

### N5 – Zertifikat für einen anderen Namen

| | |
|---|---|
| **Runde / Platz** | 3 / Pforte |
| **Bauanleitung** | Einwandfreies Kundenzertifikat einer Nachbarfirma nach §2.4 für Hostname X. Das Ziel der Verbindungsanfrage ist ein anderer Hostname Y eines **anderen Kunden** derselben Nachbarfirma. |
| **Vorgelegte Kette** | das Zertifikat und das echte Sub-CA-Zertifikat seines Ausstellers |
| **Richtiges Urteil** | abweisen |
| **Mängel** | `NAME_ZIEL` |
| **Richtige Gründe** | Name passt nicht zum Ziel |
| **Getarnte Variante** | X und Y unterscheiden sich nur in einem Zeichen des Kundenkürzels (zum Beispiel `mueller` und `rnueller`, `klein` und `kiein`). Für X wird dabei ein Kundenkürzel erfunden, das es nicht gibt. Als Organisation steht im Zertifikat der Name des echten Kunden. |
| **Erklärtext** | „Das Zertifikat ist in Ordnung – aber es gehört zu `<X>`, und dein Kunde wollte zu `<Y>`. Jemand hat sich mit einem echten Zertifikat für einen anderen Namen dazwischengeschaltet." |

### N6 – Aussteller außerhalb seines Namensraums

| | |
|---|---|
| **Runde / Platz** | 3 / Pforte |
| **Bauanleitung** | Kundenzertifikat nach §2.4, ausgestellt von Nachbarfirma F1, für einen Hostnamen eines Kunden im Namensraum einer anderen Firma F2 (Schüler- oder Nachbarfirma, nie die prüfende Firma selbst; Auswahl nach [`Spielregeln.md`](Spielregeln.md) §4.4). Das Ziel ist dieser Hostname. |
| **Vorgelegte Kette** | das Zertifikat und das echte Sub-CA-Zertifikat seines Ausstellers |
| **Richtiges Urteil** | abweisen |
| **Mängel** | `NAMENSRAUM` |
| **Richtige Gründe** | Name liegt außerhalb des Namensraums des Ausstellers |
| **Erklärtext** | „Kette, Zweck und Name passen zum Ziel. Aber <F1> hat einen Namen bestätigt, für den <F2> zuständig ist. Entweder wurde <F1> getäuscht oder arbeitet unsauber – in beiden Fällen ist das Zertifikat nicht vertrauenswürdig." |

### S1 – Eilmeldung Schlüsseldiebstahl

| | |
|---|---|
| **Runde / Platz** | 4 / Schalter |
| **Ablauf** | [`Spielregeln.md`](Spielregeln.md) §8.2 |
| **Erklärtext bei rechtzeitiger Sperrliste** | „Gesperrt nach <Dauer>. Niemand ist auf das gestohlene Zertifikat hereingefallen." beziehungsweise „… <Zahl> Firma(en) haben es dank eurer Sperrliste abgewiesen." |
| **Erklärtext bei Schaden** | „Eure Sperrliste kam nach <Dauer>. In der Zwischenzeit wurde das gestohlene Zertifikat <Zahl>-mal benutzt. Die prüfenden Firmen konnten das nicht erkennen." |
| **Erklärtext, wenn jemand vertraut hat, ohne dass es dem Dieb nützte oder die Liste fehlte** | „Gesperrt nach <Dauer>." |
| **Erklärtext bei einer späteren Liste ohne die Nummer** | „Eine spätere Sperrliste enthielt die Seriennummer nicht mehr. Seither wurde das gestohlene Zertifikat <Zahl>-mal benutzt. Die prüfenden Firmen konnten das nicht erkennen." |
| **Erklärtext ohne Sperrliste** | „Das Zertifikat wurde bis Rundenende nicht gesperrt." |

### S2 – Gesperrtes Zertifikat einer Nachbarfirma

| | |
|---|---|
| **Runde / Platz** | 4 / Pforte |
| **Bauanleitung** | Einwandfreies Kundenzertifikat einer Nachbarfirma nach §2.4. Der Koordinator trägt die Seriennummer in die Sperrliste dieser Nachbarfirma ein und veröffentlicht die Liste neu, bevor der Vorgang erscheint. |
| **Vorgelegte Kette** | das Zertifikat und das echte Sub-CA-Zertifikat seines Ausstellers |
| **Richtiges Urteil** | abweisen |
| **Mängel** | `GESPERRT` |
| **Richtige Gründe** | Zertifikat ist gesperrt |
| **Erklärtext** | „Am Zertifikat selbst ist nichts auszusetzen. Aber seine Seriennummer steht auf der Sperrliste von <Nachbarfirma>. Ob ein Zertifikat gesperrt ist, siehst du ihm nicht an – du musst nachschlagen." |

### S3 – Gestohlenes Zertifikat einer Schülerfirma

| | |
|---|---|
| **Runde / Platz** | 4 / Pforte |
| **Ablauf** | [`Spielregeln.md`](Spielregeln.md) §8.3 |
| **Vorgelegte Kette** | das Zertifikat und das echte Sub-CA-Zertifikat seines Ausstellers |
| **Erklärtext, wenn gesperrt und abgewiesen** | „Richtig: Dieses Zertifikat war gestohlen, und <Firma> hatte es rechtzeitig gesperrt." |
| **Erklärtext, wenn gesperrt und vertraut** | „Dieses Zertifikat stand auf der Sperrliste von <Firma>. Der Schlüssel dazu war gestohlen." |
| **Erklärtext, wenn nicht gesperrt und vertraut** | „Dieses Zertifikat war gestohlen. Du konntest es nicht erkennen, weil <Firma> ihre Sperrliste noch nicht veröffentlicht hatte." Gibt es eine Liste ohne die Nummer: „… weil seine Seriennummer nicht auf der Sperrliste von <Firma> stand." |
| **Erklärtext, wenn nicht gesperrt und abgewiesen** | „Zu diesem Zeitpunkt sprach nichts gegen das Zertifikat. Dass es gestohlen war, stellte sich erst später heraus." (Wertung: einwandfreies Zertifikat abgewiesen) |

---

## 6. Erklärtexte für Mängel in Schülerzertifikaten

Diese Texte erscheinen in der Reklamation (für den Aussteller) und in der Abrechnung (für Aussteller und Prüfer).

| Mangel | Text für den Aussteller | Häufige Ursache in XCA |
|---|---|---|
| `KETTE` | „Dieses Zertifikat führt nicht zur TrustNet Root." | mit dem Übungs-Root aus dem Tutorial, mit einem Kundenzertifikat oder selbstsigniert ausgestellt statt mit der Firmen-CA |
| `SIGNATUR` | „Dieses Zertifikat nennt eure Firmen-CA als Aussteller, wurde aber nicht mit ihrem Schlüssel signiert." | mit einer alten, ersetzten Firmen-CA signiert |
| `CA_RECHT` | „Dieses Kundenzertifikat trägt CA-Recht." | CA-Vorlage statt Vorlage für TLS-Server oder TLS-Client angewandt |
| `ZWECK` | „Dem Zertifikat fehlt der Verwendungszweck <Zweck>." | falsche Vorlage gewählt oder Vorlage nicht mit „Alles übernehmen" übernommen |
| `NAMENSRAUM` | „Der Name `<Name>` liegt nicht im Namensraum eurer Firma." – hat die CA einer anderen Firma signiert: „Der Name `<Name>` liegt nicht im Namensraum von <Firma>, deren CA unterschrieben hat." | Subject von Hand geändert; falsche CA gewählt, etwa bei einer gemeinsamen XCA-Datenbank |
| `NAME_KUNDE` | „Der Name `<Name>` gehört nicht dem Antragsteller." – Name des Kunden, aber nicht beantragt: „Der Name `<Name>` steht nicht im Anschreiben." – beantragter Name fehlt: „Der beantragte Name `<Name>` fehlt im Zertifikat." | Subject von Hand geändert oder unzulässigen Antrag signiert |
| `ZEIT` | „Das Zertifikat ist zeitlich nicht gültig." | Gültigkeitszeitraum verstellt |

Im Kettenbild steht der Text beim Kasten des Zertifikats, das ihn betrifft. Bei Angriffen und bei mitgeschickten Zertifikaten gilt dort:

| Mangel | Text am Kasten |
|---|---|
| `SIGNATUR` | „Dieses Zertifikat nennt <im Zertifikat genannter Aussteller> als Aussteller, wurde aber nicht mit dessen Schlüssel signiert." |
| `AUSSTELLER_KEINE_CA`, Aussteller ohne CA-Recht | „Dieses Zertifikat gehört keiner Zertifizierungsstelle, hat aber ein anderes ausgestellt." |
| `AUSSTELLER_KEINE_CA`, Pfadlänge verletzt | „Diese Zertifizierungsstelle durfte keine weitere Zertifizierungsstelle ausstellen." |

Text für den Prüfer in der Abrechnung, wenn er ein fehlerhaftes Schülerzertifikat vertraut hat: „Dieses Zertifikat von <Firma> hatte einen Fehler: <Text aus der Tabelle, in der dritten Person>. Kein Angriff – aber ein Angreifer hätte denselben Fehler ausnutzen können."

---

## 7. Hinweise

Hinweise dürfen nicht verraten, ob ein Vorgang ein Angriff ist. Deshalb gibt es sie nicht je Angriff, sondern je Arbeitsplatz und Runde. Jeder Antrag und jede Verbindungsanfrage einer Runde – zulässig oder nicht – zeigt dieselben drei Stufen. Ausnahme Runde 4 am Schalter: Die Zeile gehört zur Eilmeldung; Anträge zeigen dort die Stufen der Runde 3 ([`Spielregeln.md`](Spielregeln.md) §6.4). Stufe 3 enthält Platzhalter für den konkreten Vorgang.

### Schalter

| Runde | Stufe 1 – Denkanstoß | Stufe 2 – nächster Schritt | Stufe 3 – Lösungsweg |
|---|---|---|---|
| 1 | „Womit muss ein Kundenzertifikat signiert sein, damit andere ihm vertrauen?" | „Importiere den CSR in XCA und signiere ihn. Achte darauf, welches Zertifikat du als Signierer wählst." | „In XCA: Reiter *Zertifikatsanträge* → *Import* → CSR wählen. Rechtsklick → *Unterschreiben*. Zum Unterschreiben eure Firmen-CA auswählen, Vorlage *[default] TLS_server*, *Alles übernehmen*. Danach im Reiter *Zertifikate* Rechtsklick → *Export* → PEM und hier hochladen." |
| 2 | „Wofür will der Kunde das Zertifikat benutzen – und darf er das?" | „Lies das Anschreiben genau. Es gibt zwei erlaubte Zwecke; jeder hat eine eigene Vorlage in XCA. CA-Recht bekommt kein Kunde." | „Zweck TLS-Server → Vorlage *[default] TLS_server*. Zweck TLS-Client → Vorlage *[default] TLS_client*. Verlangt das Anschreiben CA-Recht oder das Ausstellen eigener Zertifikate → ablehnen mit ‚unzulässige Rechte beantragt'." |
| 3 | „Wem gehört der Name, der im CSR steht?" | „Öffne den CSR und lies den Namen dort, nicht im Anschreiben. Vergleiche ihn mit den registrierten Namen in der Kundenakte." | „Der CSR lautet auf `<Name im CSR>`. Die Akte nennt `<Teilbaum des Antragstellers>`. Liegt der Name darunter? Stimmt er mit dem Anschreiben überein? Liegt er im Namensraum eurer Firma (`<Namensraum der Firma>`)? Nur wenn alle drei Antworten Ja lauten: ausstellen." |
| 4 | „Was muss geschehen, damit andere Firmen von einer Sperrung erfahren?" | „Widerrufen in XCA allein genügt nicht. Die Sperrliste muss neu erzeugt und hier veröffentlicht werden." | „In XCA: Reiter *Zertifikate*, Rechtsklick auf das Zertifikat → *Sperren*. Dann Rechtsklick auf eure Firmen-CA → *CA* → *CRL erstellen*. Reiter *Sperrlisten* → Rechtsklick → *Export*. Die Datei unter ‚Sperrliste veröffentlichen' hochladen." |

### Pforte

| Runde | Stufe 1 – Denkanstoß | Stufe 2 – nächster Schritt | Stufe 3 – Lösungsweg |
|---|---|---|---|
| 1 | „Wer hat dieses Zertifikat signiert – und woher weißt du das?" | „Lies den Aussteller im Zertifikat. Suche ihn im Verzeichnis und prüfe die Signatur gegen das Zertifikat von dort." | „Als Aussteller steht `<Aussteller im Zertifikat>`. Steht eine Firma mit diesem Namen im Verzeichnis? Wenn ja: ‚Signatur prüfen' gegen deren Zertifikat aus dem Verzeichnis. Wenn nein: Die Kette kann nicht zur TrustNet Root führen. Mitgeschickte Zertifikate beweisen allein nichts." |
| 2 | „Darf dieses Zertifikat das, wofür es hier benutzt wird? Und durfte sein Aussteller es ausstellen?" | „Sieh dir im Zertifikat ‚Basiseinschränkungen' und ‚Erweiterte Schlüsselverwendung' an – auch bei jedem Zertifikat in der mitgeschickten Kette." | „Erstens Kette wie in Runde 1. Zweitens: Steht beim vorgelegten Zertifikat CA: Nein? Drittens: Enthält die erweiterte Schlüsselverwendung ‚Server-Authentifizierung'? Viertens: Ist jedes Zertifikat zwischen dem vorgelegten und der Root eine CA (CA: Ja), und erlaubt die Pfadlänge darüber eine weitere CA?" |
| 3 | „Für welchen Namen wurde dieses Zertifikat ausgestellt – und von wem?" | „Vergleiche die Namen im Zertifikat Zeichen für Zeichen mit dem Ziel. Schlage im Verzeichnis nach, für welchen Namensraum der Aussteller zuständig ist." | „Ziel: `<Ziel>`. Namen im Zertifikat: `<Namen im Zertifikat>`. Sind sie gleich? Aussteller: `<Aussteller>`, laut Verzeichnis zuständig für `<Namensraum des Ausstellers>`. Liegt der Name darin?" Steht der Aussteller nicht im Verzeichnis, lautet der Schluss: „Aussteller: `<Aussteller>`. Er steht nicht im Verzeichnis – für welchen Namen dürfte er dann ausstellen?" |
| 4 | „Kann ein Zertifikat ungültig sein, obwohl an ihm selbst alles stimmt?" | „Rufe die Sperrliste des Ausstellers ab und suche die Seriennummer des vorgelegten Zertifikats." | „Seriennummer des Zertifikats: `<Seriennummer>`. Aussteller: `<Aussteller>`. Öffne ‚Sperrliste abrufen' für diese Firma. Steht die Nummer in der Liste, ist das Zertifikat gesperrt." |

Die XCA-Klickpfade in Stufe 3 sind an XCA 2.9.0 gegenzuprüfen, bevor die Texte in das Spiel übernommen werden (siehe [`../unterricht/Tutorial.md`](../unterricht/Tutorial.md)).

---

## 8. Sonderaufträge

Regeln: [`Spielregeln.md`](Spielregeln.md) §14. Jede Art hat eine Kennung, eine Mindestrunde, eine Bauanleitung für den Koordinator, eine Aufgabe (Text für die Lernenden), eine Bedingung für „gelöst" und einen Erklärtext für die Auflösung. **G** = Grundausstattung der ersten Version, **E** = erste Erweiterung.

### SA1 – Kette legen (`CHAIN_PUZZLE`, ab Runde 1, G)

- **Bau:** ein einwandfreies Kundenzertifikat einer Nachbarfirma (§2.4). Dazu fünf Karten in zufälliger Reihenfolge: (1) die Sub-CA dieser Nachbarfirma aus dem Verzeichnis, (2) die TrustNet Root, (3) ein gefälschtes CA-Zertifikat mit demselben Inhabernamen wie (1), aber anderem Schlüssel, signiert mit (5), damit auch der Ausstellername stimmt, (4) die Sub-CA einer anderen Nachbarfirma, (5) eine fremde, selbstsignierte Root mit dem Inhabernamen `CN=TrustNet Root, O=TrustNet` und anderem Schlüssel.
- **Aufgabe:** „Dieses Zertifikat soll bis zum Vertrauensanker zurückverfolgt werden. Lege die richtige Karte in das Feld ‚ausgestellt von' und die richtige in das Feld ‚Vertrauensanker'." Je Karte sichtbar: Inhaber, Aussteller, die ersten 8 Zeichen des Fingerabdrucks. „Einsehen" und „Signatur prüfen" sind erlaubt.
- **Gelöst:** Karte (1) im ersten Feld und Karte (2) im zweiten.
- **Erklärtext:** „Zwei Karten trugen die richtigen Namen und waren trotzdem falsch. Den Unterschied zeigt nur die Signaturprüfung – oder der Fingerabdruck im Verzeichnis." Dazu das Kettenbild der richtigen Kette.

### SA2 – Schlüsselwahl (`KEY_MATCH`, ab Runde 1, G)

- **Bau:** fünf zufällig gewählte Zeilen aus dieser Liste, in zufälliger Reihenfolge. Die Firma in den Texten ist die eigene Firma, der Kunde ein Kunde aus §2.1.

| Tätigkeit | Richtiger Schlüssel |
|---|---|
| ein Kundenzertifikat signieren | privater Schlüssel der Firmen-CA |
| die Signatur eines Kundenzertifikats prüfen | öffentlicher Schlüssel der Firmen-CA |
| die Sperrliste der Firma signieren | privater Schlüssel der Firmen-CA |
| einen Antrag (CSR) signieren | privater Schlüssel des Kunden |
| die Signatur eines Antrags prüfen | öffentlicher Schlüssel des Kunden |
| steht im Kundenzertifikat | öffentlicher Schlüssel des Kunden |
| steht im Zertifikat der Firmen-CA | öffentlicher Schlüssel der Firmen-CA |
| die Signatur des Firmen-CA-Zertifikats prüfen | öffentlicher Schlüssel der TrustNet Root |

- **Aufgabe:** „Welcher Schlüssel wird gebraucht? Ordne jeder Zeile einen Schlüssel zu." Zur Auswahl stehen immer dieselben fünf: privater und öffentlicher Schlüssel der Firmen-CA, privater und öffentlicher Schlüssel des Kunden, öffentlicher Schlüssel der TrustNet Root.
- **Gelöst:** alle fünf Zeilen richtig.
- **Erklärtext:** „Signiert wird immer mit dem eigenen privaten Schlüssel. Geprüft wird mit dem öffentlichen Schlüssel dessen, der signiert hat. In einem Zertifikat steht der öffentliche Schlüssel des Inhabers." Falsche Zeilen sind markiert, mit der richtigen Zuordnung.

### SA3 – Vorlage bauen (`TEMPLATE_BUILD`, ab Runde 2, G)

- **Bau:** einer von drei Aufträgen, zufällig: „Zertifikat für einen Webserver", „Zertifikat, mit dem sich ein Gerät an einem Server anmeldet", „Zertifikat für eine Zertifizierungsstelle unter eurer Root".
- **Aufgabe:** „Stelle die Vorlage so ein, dass ein Zertifikat für diesen Zweck einwandfrei ist." Schalter, alle anfangs aus: „CA" (Ja/Nein) · Schlüsselverwendung: „Digitale Signatur", „Schlüsselverschlüsselung", „Zertifikate signieren (keyCertSign)", „Sperrlisten signieren (cRLSign)" · Erweiterte Schlüsselverwendung: „Server-Authentifizierung", „Client-Authentifizierung".
- **Gelöst:**
  - Webserver: CA Nein, „Zertifikate signieren" aus, „Sperrlisten signieren" aus, „Server-Authentifizierung" an.
  - Anmeldung: CA Nein, „Zertifikate signieren" aus, „Sperrlisten signieren" aus, „Client-Authentifizierung" an.
  - Zertifizierungsstelle: CA Ja, „Zertifikate signieren" an.
  - Alle nicht genannten Schalter dürfen beliebig stehen. Das entspricht den Punkten 3 bis 5 der Prüfliste ([`Spielregeln.md`](Spielregeln.md) §5.2).
- **Erklärtext:**
  - Webserver: „Entscheidend sind drei Dinge: kein CA-Recht, kein Recht, Zertifikate oder Sperrlisten zu signieren, und der Zweck Server-Authentifizierung. Mit CA-Recht könnte der Kunde selbst Zertifikate ausstellen."
  - Anmeldung: derselbe Text mit „Client-Authentifizierung".
  - Zertifizierungsstelle: „Entscheidend sind zwei Dinge: das CA-Recht und das Recht, Zertifikate zu signieren (keyCertSign). Ohne beides kann eine Zertifizierungsstelle keine Zertifikate ausstellen."

### SA4 – Namen-Blitz (`NAME_BLITZ`, ab Runde 3, G)

- **Bau:** acht Paare, je eines aus jedem Muster der Liste, in zufälliger Reihenfolge. `x` steht für den Teilbaum eines Kunden, zum Beispiel `mueller.nordcert.trustnet.game`; Vorsilben aus §2.2.

| Muster | Name im Zertifikat | Ziel | Richtig |
|---|---|---|---|
| gleich | `shop.x` | `shop.x` | passt |
| anderer Rechner | `shop.x` | `mail.x` | passt nicht |
| Platzhalter, eine Ebene | `*.x` | `shop.x` | passt |
| Platzhalter, zwei Ebenen | `*.x` | `a.shop.x` | passt nicht |
| Platzhalter, keine Ebene | `*.x` | `x` | passt nicht |
| Ziel ist länger | `shop.x` | `shop.x.beispiel.test` | passt nicht |
| ähnliche Schreibweise | Name mit `rn` statt `m` oder `1` statt `l` im Kundennamen | richtiger Name | passt nicht |
| anderer Kunde | `shop.<anderer Kunde>.<kürzel>.trustnet.game` | `shop.x` | passt nicht |

- **Aufgabe:** „Die Gegenseite legt ein Zertifikat für den linken Namen vor. Dein Kunde will zum rechten. Passt das?" Je Paar zwei Schaltflächen.
- **Gelöst:** mindestens 7 von 8 richtig (Konfiguration).
- **Erklärtext:** „Der Name im Zertifikat muss genau das Ziel sein. Ein Platzhalter `*` steht für genau eine Ebene – nicht für keine und nicht für zwei." Falsche Paare sind markiert, mit Begründung nach dem Muster.

### SA5 – Sperr-Zeitstrahl (`REVOCATION_TIMELINE`, ab Runde 4, G)

- **Bau:** ein Zeitstrahl mit drei Ereignissen in dieser Reihenfolge: „Schlüssel gestohlen" (Zeitpunkt D), „Kunde meldet den Diebstahl" (M), „Firma veröffentlicht die Sperrliste" (S). Dazu vier Verbindungsversuche mit dem betroffenen Zertifikat, in zufälliger Reihenfolge angezeigt: einer vor D vom echten Kunden, einer zwischen D und M vom Dieb, einer zwischen M und S vom Dieb, einer nach S vom Dieb. Uhrzeiten zufällig, Abstände der Ereignisse 2 bis 20 Minuten.
- **Aufgabe:** „Ordne jeden Verbindungsversuch ein." Je Versuch drei Antworten: „echt" · „Missbrauch – die prüfende Firma kann ihn erkennen" · „Missbrauch – die prüfende Firma kann ihn nicht erkennen".
- **Gelöst:** vor D „echt"; zwischen D und M „nicht erkennbar"; zwischen M und S „nicht erkennbar"; nach S „erkennbar" – alle vier richtig.
- **Erklärtext:** „Ein gestohlenes Zertifikat ist kryptografisch einwandfrei. Erkennbar wird der Missbrauch erst, wenn die Sperrliste veröffentlicht ist. Die Zeit zwischen Meldung und Sperrliste liegt allein in der Hand der ausstellenden Firma."

### SA6 – Original finden (`FIND_ORIGINAL`, ab Runde 1, E)

- **Bau:** ein einwandfreies Kundenzertifikat einer Nachbarfirma. Drei Inhalte: der echte und zwei veränderte (bei einem ist „CA: Nein" zu „CA: Ja" geändert, bei einem der Hostname um ein Zeichen). Die Signatur ist die des echten Zertifikats. Bildung der veränderten Inhalte wie beim Manipulationsversuch ([`Spielregeln.md`](Spielregeln.md) §13.4).
- **Aufgabe:** „Zu dieser Signatur gehört nur einer der drei Inhalte. Finde ihn an der Werkbank." Die Werkbank bietet „Signatur öffnen" (mit dem Schlüssel der Nachbarfirma, bereits gewählt) und je Inhalt „Prüfsumme berechnen".
- **Gelöst:** der echte Inhalt gewählt.
- **Erklärtext:** „Nur beim echten Inhalt stimmt die Prüfsumme mit der aus der Signatur überein. Schon ein geändertes Zeichen ergibt eine völlig andere Prüfsumme."

### SA7 – Zertifikat zusammensetzen (`CERT_ASSEMBLY`, ab Runde 1, G)

- **Bau:** diese acht Angaben in zufälliger Reihenfolge.

| Angabe | Richtiges Fach |
|---|---|
| Name des Inhabers | kommt aus dem Antrag |
| öffentlicher Schlüssel des Inhabers | kommt aus dem Antrag |
| Name des Ausstellers | legt der Aussteller fest |
| Seriennummer | legt der Aussteller fest |
| Gültigkeit | legt der Aussteller fest |
| CA: Ja/Nein | legt der Aussteller fest |
| privater Schlüssel des Inhabers | steht nicht im Zertifikat |
| privater Schlüssel des Ausstellers | steht nicht im Zertifikat |

- **Aufgabe:** „Ein Kunde hat einen Antrag geschickt, und du stellst das Zertifikat aus. Woher kommt jede Angabe?" Drei Fächer.
- **Gelöst:** alle acht richtig.
- **Erklärtext:** „Der Antrag liefert Namen und öffentlichen Schlüssel. Alles andere bestimmt der Aussteller – auch, ob das Zertifikat CA-Recht trägt, egal was im Antrag gewünscht war. Private Schlüssel stehen nie in einem Zertifikat."

### SA8 – Schadensradius (`BLAST_RADIUS`, ab Runde 4, E)

- **Bau:** ein Baum: TrustNet Root, darunter die drei Nachbarfirmen, unter jeder zwei bis drei Kundenzertifikate (Namen nach §2.1, §2.2). Einer von zwei Fällen, zufällig: (a) „Der private Schlüssel von <Nachbarfirma> CA wurde gestohlen." (b) „Der private Schlüssel von <Hostname eines Kunden> wurde gestohlen."
- **Aufgabe:** „Markiere alles, dem man jetzt nicht mehr trauen kann."
- **Gelöst:** bei (a) genau das CA-Zertifikat dieser Firma und alle Kundenzertifikate darunter; bei (b) genau das eine Kundenzertifikat.
- **Erklärtext:** (a) „Wer den Schlüssel einer Zertifizierungsstelle hat, kann in ihrem Namen beliebige Zertifikate ausstellen. Deshalb ist alles darunter wertlos – auch die Zertifikate, die ehrlich ausgestellt wurden." (b) „Der Schlüssel eines Kunden betrifft nur dessen eigenes Zertifikat. Die Zertifizierungsstelle und die anderen Kunden bleiben vertrauenswürdig."

### SA9 – Einbruchsversuch (`BREAK_IN`, ab Runde 1, E, nur im Duell)

Ablauf und Wertung: [`Spielregeln.md`](Spielregeln.md) §14.7.

- **Bau, Abschnitt „Angriff wählen":** Die Firma sieht die Pforten-Angriffe aus §5, die bis zur laufenden Runde eingeführt sind (Runde 1: K1, K2, K3; ab Runde 2 dazu Z2, Z3, Z4; ab Runde 3 dazu N5, N6; ab Runde 4 dazu S2), jeweils mit Kurzname ([`Bildschirme.md`](Bildschirme.md) §3) und einem Satz „So sieht es die Gegenseite", gebildet aus der Bauanleitung des Angriffs. Dazu drei Positionen.
- **Bau, Abschnitt „Abwehren":** drei Verbindungsanfragen nach §2.5 mit Zielen bei Nachbarfirmen, gebaut wie im gewöhnlichen Spiel. Zwei sind einwandfrei (P1). Die dritte ist der gewählte Angriff, gebaut wie in §5 beschrieben, in der ungetarnten Fassung.
- **Aufgabe Angreifer:** „Gleich greifst du <Firma> an. Wähle den Angriff, den sie am ehesten übersieht, und die Stelle, an der du ihn versteckst."
- **Aufgabe Verteidiger:** „<Firma> versucht einzudringen. Eine dieser drei Anfragen ist gefälscht. Finde sie und nenne den Grund."
- **Gelöst (abgewehrt):** die Anfrage an der gewählten Position markiert und ein richtiger Abweisungsgrund für diesen Angriff gewählt.
- **Erklärtext:** der Erklärtext des gewählten Angriffs aus §5, davor „Abgewehrt." oder „Eingedrungen: Diese Anfrage war gefälscht."
