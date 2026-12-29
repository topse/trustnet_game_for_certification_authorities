# Glossar

> Verbindliche Begriffe für alle Dokumente, die Oberfläche und den Code. Jeder Begriff hat genau eine Bedeutung. In Texten für Lernende steht der deutsche Begriff, im Code der englische Name aus der dritten Spalte. Kommt ein neuer Begriff hinzu, wird er zuerst hier eingetragen.

## Beteiligte

| Begriff | Bedeutung | Im Code |
|---|---|---|
| **Koordinator** | der Server in seiner Rolle als Leiter des Spiels: erzeugt Vorgänge, spielt Root, Kunden, Angreifer und Nachbarfirmen, wertet | `coordinator` |
| **Spielleitung** | die Lehrkraft; steuert Runden und moderiert die Abrechnung | `facilitator` |
| **Firma** | eine Zertifizierungsstelle im Spiel mit eigener Sub-CA und eigenem Namensraum | `Company` |
| **Schülerfirma** | Firma, die von einem Team aus Lernenden geführt wird | `Company` |
| **Nachbarfirma** | Firma, die der Koordinator führt | `neighbourCompanies`; ihre Schlüssel und Zertifikate in `Authorities` |
| **Kunde** | vom Koordinator gespielter Auftraggeber einer Firma; besitzt einen Teilbaum im Namensraum der Firma | `Customer` |
| **Angreifer** | vom Koordinator gespielte Gegenseite; tritt nie als Figur auf, nur durch Vorgänge | – |
| **TrustNet Root** | der Vertrauensanker; vom Koordinator betrieben | `root` |

## Aufbau des Spiels

| Begriff | Bedeutung | Im Code |
|---|---|---|
| **Spiel** | ein Durchlauf vom Beitritt bis zum Endstand | `Game` |
| **Spielzustand** | Lobby, Tutorial, Bereit, Runde, Abrechnung, Ende | `GameState` |
| **Runde** | 12 Minuten Spiel zu einem Thema; es gibt vier | `Round` |
| **Tutorial** | geführte Einführung in XCA mit Sofortprüfung, vor den Runden | `tutorial` |
| **Betriebsaufnahme** | letzter Tutorialschritt: Die TrustNet Root signiert die Sub-CA der Firma. Voraussetzung für die Teilnahme an Runden | `onboarding`; Zustand `Company.operational` |
| **Übungs-Root** | die selbstsignierte Root, die eine Firma im Tutorial baut; heißt `Übungs-Root <Firmenname>` und ist im Spiel kein Vertrauensanker | – |
| **Vertrauensanker** | das Zertifikat, dem man nicht wegen einer Signatur vertraut, sondern weil es festgelegt ist; im Spiel die TrustNet Root aus dem Verzeichnis | `trustAnchor` |
| **Namensbeschränkung** | Erweiterung im CA-Zertifikat einer Firma, die ihren Namensraum festschreibt (Name Constraints) | `nameConstraints` |
| **Wirksamer Mangel** | Mangel, dessen Regel in der laufenden Runde schon eingeführt ist | `effectiveDefects` |
| **Umlauf** | die Menge der Schülerzertifikate, die anderen Firmen an der Pforte vorgelegt werden können | `inCirculation` |
| **Übungskette** | Root, Sub-CA und Server-Zertifikat, die eine Firma im Tutorial zum Üben baut; im Spiel wertlos | – |
| **Firmen-CA** | die von der TrustNet Root signierte Sub-CA einer Firma | `Company.caCertificate` |
| **Namensraum** | die Namen, für die eine Firma ausstellen darf: `<kürzel>.trustnet.game` und darunter | `namespace` |
| **Kürzel** | aus dem Firmennamen gebildeter Namensbestandteil | `slug` |
| **Teilbaum** | die Namen, die einem Kunden gehören: `<kunde>.<kürzel>.trustnet.game` und darunter | `subtree` |
| **Beitrittscode** | sechsstelliger Code, mit dem weitere Geräte einer Firma beitreten | `joinCode` |
| **Verzeichnis** | öffentliche Liste: Root, Firmen-CAs, Namensräume, Sperrlisten | `Directory`; Stand für eine Prüfung: `DirectorySnapshot` |

## Arbeitsplätze und Vorgänge

| Begriff | Bedeutung | Im Code |
|---|---|---|
| **Schalter** | Arbeitsplatz für Anträge, Reklamationen und Eilmeldungen; hier wird mit XCA gearbeitet | `Desk.counter` |
| **Pforte** | Arbeitsplatz für Verbindungsanfragen; hier wird im Browser geprüft | `Desk.gate` |
| **Platz** | Stelle für einen offenen Vorgang mit Frist; jeder Arbeitsplatz hat zwei | `slot` |
| **Vorgang** | Oberbegriff für alles, was eine Firma bearbeitet | `Case` |
| **Antrag** | Vorgang am Schalter: Anschreiben, Kundenakte und CSR | `RequestCase` |
| **Anschreiben** | der Text, in dem der Kunde sagt, was er will | `coverLetter` |
| **Kundenakte** | Kundennummer, Name und registrierte Namen eines Kunden | `customerFile` |
| **CSR** | die Antragsdatei (Certificate Signing Request) | `csr` |
| **Zweck** | wofür ein Zertifikat beantragt wird: TLS-Server oder TLS-Client | `Purpose` |
| **Verbindungsanfrage** | Vorgang an der Pforte: ein Ziel und die vorgelegte Kette | `ConnectionCase` |
| **Ziel** | der Hostname, mit dem sich der Kunde verbinden will | `targetHost` |
| **Vorgelegte Kette** | das Zertifikat der Gegenseite und alles, was sie mitschickt | `presentedChain` |
| **Reklamation** | Vorgang am Schalter: Ein eigenes Zertifikat wurde zu Recht abgewiesen und muss neu ausgestellt werden | `ComplaintCase` |
| **Eilmeldung** | Vorgang am Schalter: Ein Kunde meldet einen gestohlenen Schlüssel | `UrgentNotice` |
| **Frist** | Zeit, nach der ein Vorgang abläuft | `deadline` |
| **Spielzeit** | Zeit, die nur weiterläuft, solange das Spiel nicht pausiert; daran hängen Rundenende, Fristen und Wartezeiten | `PlayClock` |
| **Schrittprotokoll** | der gespeicherte Spielstand: alle Schritte des laufenden Spiels in ihrer Reihenfolge | `GameJournal` |
| **Schritt** | eine Änderung des Spiels mit Zeitpunkt, Zufallsstartwert und allem, was von außen kam | `GameStep` |
| **Kontrollzahl** | zeigt beim erneuten Abspielen, ob ein Schritt noch dasselbe ergibt | `GameStep.check` |
| **Dienstanweisung** | die Regel, die eine Runde neu einführt, als Text zu Rundenbeginn | `Briefing` |
| **Einweisungsfall** | erster Vorgang zu einer neuen Regel; sofortige Auflösung, keine Wertung | `briefing` am Vorgang; danach `JudgedBriefing` |
| **Hinweis** | abrufbare Hilfe in drei Stufen, kostet Punkte | `Hint` |
| **Prüfwerkzeug** | Einsehen, Signatur prüfen, Sperrliste abrufen; liefert Tatsachen, kein Urteil | `tools` |
| **Werkbank** | Ansicht, die das Signieren und das Prüfen einer Signatur in Einzelschritten mit echten Werten zeigt | `workbench` |
| **Inhalt** (eines Zertifikats) | alle Angaben des Zertifikats ohne die Signatur; darüber wird signiert | `tbsCertificateBytes` |
| **Prüfsumme** | SHA-256-Wert des Inhalts. Nicht zu verwechseln mit dem **Fingerabdruck**, der über das ganze Zertifikat samt Signatur gebildet wird | `digest` |
| **Handgriff** | ein Einzelschritt an der Werkbank: Prüfsumme berechnen, Signatur öffnen, vergleichen | `WorkbenchAction` |
| **Prüfergebnis** | Aussage, ob die Signatur eines Zertifikats zu einem gewählten Schlüssel passt; bleibt am Vorgang stehen | `SignatureCheck` |
| **Prüfen von Hand** | Betriebsart von „Signatur prüfen" in Runde 1: Der Lernende führt die Handgriffe selbst aus | `manual` |
| **Kurzprüfung** | Betriebsart von „Signatur prüfen" ab Runde 2: ein Klick, Einzelschritte aufklappbar | `quick` |
| **Werkbank-Station** | Tutorialschritt an der Werkbank; A „Signieren von Hand", B „Prüfen von Hand" | `Station.sign` / `Station.verify` |
| **Entscheidung** | Schritt einer Station mit mehreren Antworten und einer Erklärung je falscher Antwort | `StationChoice` |
| **Fehlgriff** | falsche Antwort bei einer Entscheidung | `missed` |
| **Manipulationsversuch** | Schritt in Station B: ein Feld im Inhalt wird geändert, die Signatur passt nicht mehr | `tamper` |
| **Beispielkette** | Kette des Koordinators für die Stationen, wenn einer Firma eigene Zertifikate fehlen | `sampleChain` |
| **Sonderauftrag** | freiwilliges Minispiel mit eindeutiger Lösung, eines je Runde; kein Vorgang | `SideTask` |
| **Art** (eines Sonderauftrags) | eine der neun Sorten, zum Beispiel „Kette legen" | `SideTaskKind` |
| **Ausprägung** | der für eine Firma gebaute Sonderauftrag mit seinen Daten und seiner Lösung | `Instance` |
| **Ziehung** | Auswahl der Art für eine Runde | `draw` |
| **Duell** | Spielweise der Sonderaufträge: ausgeloste Firmen erhalten denselben Sonderauftrag zur selben Zeit; die erste richtige Abgabe gewinnt | `SideTaskMode.duel`, `SideTaskGroup` |
| **Einbruchsversuch** | Sonderauftrag nur im Duell: Jede Firma wählt verdeckt einen Angriff und muss den der Gegenseite abwehren | `SideTaskKind.breakIn` |
| **abgewehrt / eingedrungen** | Ergebnis der Abwehr im Einbruchsversuch | `repelled` / `breached` |
| **Grundausstattung** | die sechs Arten der ersten Version | – |
| **Ergebnissatz** | der Satz, mit dem „Signatur prüfen" endet: „… passt (nicht) zum Schlüssel von …" | `resultSentence` |
| **Mindestrunde** | die Runde, ab der eine Art von Sonderauftrag gezogen werden kann | `minRound` |
| **Kurzname** | Name eines Angriffs für Projektion und Auswahl, zum Beispiel „Fremde Root" | `shortName` |
| **Verlauf** | Ansicht im Leitstand mit den Ergebnissen jeder Firma über alle Runden | `history` |
| **angehaltene Firma** | Firma, deren Fristen die Spielleitung stehen lässt, um ihr zu helfen | `held` |
| **Kettenbild** | Zeichnung der Kette vom vorgelegten Zertifikat bis zum Vertrauensanker mit dem Ergebnis je Signatur; nur in Auflösungen | `traceChain` → `ChainLink` |

## Urteile und Wertung

| Begriff | Bedeutung | Im Code |
|---|---|---|
| **Urteil** | die Entscheidung einer Firma über einen Vorgang; endgültig | `Verdict` |
| **ausstellen / ablehnen** | die zwei Urteile am Schalter | `Verdict.issued` / `Verdict.refused` |
| **vertrauen / abweisen** | die zwei Urteile an der Pforte | `Verdict.trusted` / `Verdict.rejected`; in der Anfrage `Decision` |
| **Ablehnungsgrund** | Grund für „ablehnen" am Schalter | `RefusalReason` |
| **Abweisungsgrund** | Grund für „abweisen" an der Pforte | `RejectionReason` |
| **Richtiges Urteil** | das Urteil, das der Koordinator für einen Vorgang als richtig kennt | `expectedDecision` |
| **Mangel** | ein Verstoß gegen einen Punkt der Prüfliste; hat eine Kennung wie `KETTE` | `Defect` |
| **KETTE** | Mangel: keine Kette gültiger Signaturen bis zur TrustNet Root | `Defect.chain` |
| **SIGNATUR** | Mangel: der genannte Aussteller hat nicht signiert | `Defect.signature` |
| **AUSSTELLER_KEINE_CA** | Mangel: ein Aussteller in der Kette ist keine Zertifizierungsstelle | `Defect.issuerNotCa` |
| **CA_RECHT** | Mangel: Kundenzertifikat mit CA-Recht | `Defect.caRight` |
| **ZWECK** | Mangel: die geforderte erweiterte Schlüsselverwendung fehlt | `Defect.purpose` |
| **NAMENSRAUM** | Mangel: Name außerhalb des Namensraums des Ausstellers | `Defect.namespace` |
| **NAME_ZIEL** | Mangel: kein Name passt zum Ziel | `Defect.targetName` |
| **NAME_KUNDE** | Mangel: Namen gehören nicht dem Antragsteller oder weichen vom Anschreiben ab | `Defect.customerName` |
| **GESPERRT** | Mangel: Seriennummer steht auf der Sperrliste | `Defect.revoked` |
| **ZEIT** | Mangel: zeitlich nicht gültig | `Defect.time` |
| **einwandfrei** | ohne Mangel | `defects.isEmpty` |
| **Prüfliste** | die zehn Prüfungen für ein Kundenzertifikat | `checkCertificate` |
| **Verifikationskern** | der Programmteil, der die Prüfliste ausführt | `packages/server/lib/domain/pki` |
| **Annahmeprüfung** | formale Sofortprüfung beim Hochladen; ohne Wertung | `intakeCheck` |
| **Stille Prüfung** | Prüfung eines hochgeladenen Zertifikats durch den Koordinator, deren Ergebnis die Firma nicht sofort erfährt | – |
| **Angriff** | ein Vorgang, bei dem „ablehnen" oder „abweisen" richtig ist und der vom Koordinator absichtlich gebaut wurde | `Attack` |
| **Ausstellungsfehler** | Mangel in einem Zertifikat, das eine Schülerfirma ausgestellt hat | – |
| **Katalog** | die Sammlung aller Vorgangsarten und Angriffe mit Bauanleitung und Texten | `packages/server/lib/domain/catalog` |
| **Szenario-Generator** | baut aus einem Katalogeintrag einen konkreten Vorgang | `packages/server/lib/domain/scenario` |
| **Getarnte Variante** | schwerer erkennbare Abwandlung eines Angriffs für die Stufe „schwer" | `disguised` |
| **Wertungsfall** | die benannte Kombination aus richtigem Urteil und Urteil der Firma, zum Beispiel „fehlerhaftes Zertifikat vertraut" | `ScoringCase` |
| **Wertungsereignis** | ein gespeicherter Eintrag mit Punkten und Schaden | `ScoringEvent`; alle zusammen im `Scorebook` |
| **Durchlauf** | eine gespielte Runde; eine wiederholte Runde hat mehrere | `PlayedRound` |
| **Punkte** | Wertung einer Firma; ergibt die Rangliste | `points` |
| **Schaden** | was ein durchgekommener Angriff oder Fehler das Netzvertrauen kostet | `damage` |
| **Netzvertrauen** | gemeinsamer Stand der Klasse, 0 bis 100 | `NetworkTrust` |
| **Netzausfall** | das Netzvertrauen steht nach einer Abrechnung bei 0 | `outage` |
| **Abrechnung** | Auflösung aller Urteile am Rundenende | `Settlement`; ihre Schritte an der Projektion `SettlementStep` |
| **Auflösung** | das richtige Urteil zu einem Vorgang mit Erklärung, Kettenbild und hervorgehobenen Feldern | `CaseResolution` |
| **Vorfall** | alle Urteile einer Runde zum selben Angriff oder zu Ausstellungsfehlern, wie die Projektion sie zusammenfasst | `Incident` |
| **Endstand** | Klassenergebnis und Rangliste am Spielende | `FinalStandings` |
| **Angriff der Runde** | der Angriff, der in der Abrechnung an der Projektion erklärt wird | `featuredAttack` |
| **Schwierigkeit** | leicht, normal oder schwer | `Difficulty` |
| **Sperrliste** | die Liste gesperrter Seriennummern einer Firma (CRL) | `Crl` |

## Oberflächen

| Begriff | Bedeutung | Im Code |
|---|---|---|
| **Firmenansicht** | Oberfläche für Lernende | `packages/client/lib/company` |
| **Firmenpult** | Hauptansicht der Firmenansicht während einer Runde | `desk view` |
| **Projektion** | Oberfläche für den Beamer | `packages/client/lib/projection` |
| **Leitstand** | Oberfläche für die Lehrkraft | `packages/client/lib/console` |
| **Zertifikatsansicht** | Darstellung aller Felder eines Zertifikats | `certificate view` |

## Nicht mehr verwendete Begriffe

Diese Begriffe stammen aus dem früheren Entwurf im Ordner `docs/konzept/archiv/` und sollen nicht mehr vorkommen: Schattenstelle, Schad-Zertifikat, Verdachtsmeldung, Anklage, Anklagetafel, Entlarvung, Pseudonym, Trust-Score, Root-Team, Auftragsboard, Defekt (dafür: Mangel), Auftrag (dafür: Vorgang oder Antrag).
