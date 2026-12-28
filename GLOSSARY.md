# Glossar

> Verbindliche Begriffe für alle Dokumente, die Oberfläche und den Code. Jeder Begriff hat genau eine Bedeutung. In Texten für Lernende steht der deutsche Begriff, im Code der englische Name aus der dritten Spalte. Kommt ein neuer Begriff hinzu, wird er zuerst hier eingetragen.

## Beteiligte

| Begriff | Bedeutung | Im Code |
|---|---|---|
| **Koordinator** | der Server in seiner Rolle als Leiter des Spiels: erzeugt Vorgänge, spielt Root, Kunden, Angreifer und Nachbarfirmen, wertet | `coordinator` |
| **Spielleitung** | die Lehrkraft; steuert Runden und moderiert die Abrechnung | `facilitator` |
| **Firma** | eine Zertifizierungsstelle im Spiel mit eigener Sub-CA und eigenem Namensraum | `Company` |
| **Schülerfirma** | Firma, die von einem Team aus Lernenden geführt wird | `Company` mit `is_npc = False` |
| **Nachbarfirma** | Firma, die der Koordinator führt | `Company` mit `is_npc = True` |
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
| **Vertrauensanker** | das Zertifikat, dem man nicht wegen einer Signatur vertraut, sondern weil es festgelegt ist; im Spiel die TrustNet Root aus dem Verzeichnis | `trust_anchor` |
| **Namensbeschränkung** | Erweiterung im CA-Zertifikat einer Firma, die ihren Namensraum festschreibt (Name Constraints) | `name_constraints` |
| **Wirksamer Mangel** | Mangel, dessen Regel in der laufenden Runde schon eingeführt ist | `effective_defects` |
| **Umlauf** | die Menge der Schülerzertifikate, die anderen Firmen an der Pforte vorgelegt werden können | `in_circulation` |
| **Übungskette** | Root, Sub-CA und Server-Zertifikat, die eine Firma im Tutorial zum Üben baut; im Spiel wertlos | – |
| **Firmen-CA** | die von der TrustNet Root signierte Sub-CA einer Firma | `CaCertificate` |
| **Namensraum** | die Namen, für die eine Firma ausstellen darf: `<kürzel>.trustnet.game` und darunter | `namespace` |
| **Kürzel** | aus dem Firmennamen gebildeter Namensbestandteil | `slug` |
| **Teilbaum** | die Namen, die einem Kunden gehören: `<kunde>.<kürzel>.trustnet.game` und darunter | `subtree` |
| **Beitrittscode** | sechsstelliger Code, mit dem weitere Geräte einer Firma beitreten | `join_code` |
| **Verzeichnis** | öffentliche Liste: Root, Firmen-CAs, Namensräume, Sperrlisten | `Directory` |

## Arbeitsplätze und Vorgänge

| Begriff | Bedeutung | Im Code |
|---|---|---|
| **Schalter** | Arbeitsplatz für Anträge, Reklamationen und Eilmeldungen; hier wird mit XCA gearbeitet | `Desk.COUNTER` |
| **Pforte** | Arbeitsplatz für Verbindungsanfragen; hier wird im Browser geprüft | `Desk.GATE` |
| **Platz** | Stelle für einen offenen Vorgang mit Frist; jeder Arbeitsplatz hat zwei | `slot` |
| **Vorgang** | Oberbegriff für alles, was eine Firma bearbeitet | `Case` |
| **Antrag** | Vorgang am Schalter: Anschreiben, Kundenakte und CSR | `CaseKind.REQUEST` |
| **Anschreiben** | der Text, in dem der Kunde sagt, was er will | `cover_letter` |
| **Kundenakte** | Kundennummer, Name und registrierte Namen eines Kunden | `customer_file` |
| **CSR** | die Antragsdatei (Certificate Signing Request) | `csr` |
| **Zweck** | wofür ein Zertifikat beantragt wird: TLS-Server oder TLS-Client | `Purpose` |
| **Verbindungsanfrage** | Vorgang an der Pforte: ein Ziel und die vorgelegte Kette | `CaseKind.CONNECTION` |
| **Ziel** | der Hostname, mit dem sich der Kunde verbinden will | `target_host` |
| **Vorgelegte Kette** | das Zertifikat der Gegenseite und alles, was sie mitschickt | `presented_chain` |
| **Reklamation** | Vorgang am Schalter: Ein eigenes Zertifikat wurde zu Recht abgewiesen und muss neu ausgestellt werden | `CaseKind.COMPLAINT` |
| **Eilmeldung** | Vorgang am Schalter: Ein Kunde meldet einen gestohlenen Schlüssel | `CaseKind.ALERT` |
| **Frist** | Zeit, nach der ein Vorgang abläuft | `deadline` |
| **Dienstanweisung** | die Regel, die eine Runde neu einführt, als Text zu Rundenbeginn | `briefing_text` |
| **Einweisungsfall** | erster Vorgang zu einer neuen Regel; sofortige Auflösung, keine Wertung | `Case.is_briefing` |
| **Hinweis** | abrufbare Hilfe in drei Stufen, kostet Punkte | `Hint` |
| **Prüfwerkzeug** | Einsehen, Signatur prüfen, Sperrliste abrufen; liefert Tatsachen, kein Urteil | `tools` |
| **Werkbank** | Ansicht, die das Signieren und das Prüfen einer Signatur in Einzelschritten mit echten Werten zeigt | `workbench` |
| **Inhalt** (eines Zertifikats) | alle Angaben des Zertifikats ohne die Signatur; darüber wird signiert | `tbs_certificate_bytes` |
| **Prüfsumme** | SHA-256-Wert des Inhalts. Nicht zu verwechseln mit dem **Fingerabdruck**, der über das ganze Zertifikat samt Signatur gebildet wird | `digest` |
| **Handgriff** | ein Einzelschritt an der Werkbank: Prüfsumme berechnen, Signatur öffnen, vergleichen | `WorkbenchAction` |
| **Prüfen von Hand** | Betriebsart von „Signatur prüfen" in Runde 1: Der Lernende führt die Handgriffe selbst aus | `manual` |
| **Kurzprüfung** | Betriebsart von „Signatur prüfen" ab Runde 2: ein Klick, Einzelschritte aufklappbar | `quick` |
| **Werkbank-Station** | Tutorialschritt an der Werkbank; A „Signieren von Hand", B „Prüfen von Hand" | `Station.SIGN` / `Station.VERIFY` |
| **Entscheidung** | Schritt einer Station mit mehreren Antworten und einer Erklärung je falscher Antwort | `StationChoice` |
| **Fehlgriff** | falsche Antwort bei einer Entscheidung | `had_miss` |
| **Manipulationsversuch** | Schritt in Station B: ein Feld im Inhalt wird geändert, die Signatur passt nicht mehr | `tamper` |
| **Beispielkette** | Kette des Koordinators für die Stationen, wenn einer Firma eigene Zertifikate fehlen | `sample_chain` |
| **Sonderauftrag** | freiwilliges Minispiel mit eindeutiger Lösung, eines je Runde; kein Vorgang | `SideTask` |
| **Art** (eines Sonderauftrags) | eine der neun Sorten, zum Beispiel „Kette legen" | `SideTaskKind` |
| **Ausprägung** | der für eine Firma gebaute Sonderauftrag mit seinen Daten und seiner Lösung | `Instance` |
| **Ziehung** | Auswahl der Art für eine Runde | `draw` |
| **Duell** | Spielweise der Sonderaufträge: ausgeloste Firmen erhalten denselben Sonderauftrag zur selben Zeit; die erste richtige Abgabe gewinnt | `SideTaskMode.DUEL`, `duel_group` |
| **Einbruchsversuch** | Sonderauftrag nur im Duell: Jede Firma wählt verdeckt einen Angriff und muss den der Gegenseite abwehren | `SideTaskKind.BREAK_IN` |
| **abgewehrt / eingedrungen** | Ergebnis der Abwehr im Einbruchsversuch | `repelled` / `breached` |
| **Grundausstattung** | die sechs Arten der ersten Version | – |
| **Ergebnissatz** | der Satz, mit dem „Signatur prüfen" endet: „… passt (nicht) zum Schlüssel von …" | `result_sentence` |
| **Mindestrunde** | die Runde, ab der eine Art von Sonderauftrag gezogen werden kann | `min_round` |
| **Kurzname** | Name eines Angriffs für Projektion und Auswahl, zum Beispiel „Fremde Root" | `short_name` |
| **Verlauf** | Ansicht im Leitstand mit den Ergebnissen jeder Firma über alle Runden | `history` |
| **Kettenbild** | Zeichnung der Kette vom vorgelegten Zertifikat bis zum Vertrauensanker mit dem Ergebnis je Signatur; nur in Auflösungen | `trace_chain` → `ChainLink` |

## Urteile und Wertung

| Begriff | Bedeutung | Im Code |
|---|---|---|
| **Urteil** | die Entscheidung einer Firma über einen Vorgang; endgültig | `Verdict` |
| **ausstellen / ablehnen** | die zwei Urteile am Schalter | `Decision.ISSUE` / `Decision.REFUSE` |
| **vertrauen / abweisen** | die zwei Urteile an der Pforte | `Decision.TRUST` / `Decision.REJECT` |
| **Ablehnungsgrund** | Grund für „ablehnen" am Schalter | `RefusalReason` |
| **Abweisungsgrund** | Grund für „abweisen" an der Pforte | `RejectionReason` |
| **Richtiges Urteil** | das Urteil, das der Koordinator für einen Vorgang als richtig kennt | `expected_decision` |
| **Mangel** | ein Verstoß gegen einen Punkt der Prüfliste; hat eine Kennung wie `KETTE` | `Defect` |
| **einwandfrei** | ohne Mangel | `defects == []` |
| **Prüfliste** | die zehn Prüfungen für ein Kundenzertifikat | `check_certificate` |
| **Verifikationskern** | der Programmteil, der die Prüfliste ausführt | `domain/pki` |
| **Annahmeprüfung** | formale Sofortprüfung beim Hochladen; ohne Wertung | `intake_check` |
| **Stille Prüfung** | Prüfung eines hochgeladenen Zertifikats durch den Koordinator, deren Ergebnis die Firma nicht sofort erfährt | – |
| **Angriff** | ein Vorgang, bei dem „ablehnen" oder „abweisen" richtig ist und der vom Koordinator absichtlich gebaut wurde | Katalogeintrag mit `is_attack` |
| **Ausstellungsfehler** | Mangel in einem Zertifikat, das eine Schülerfirma ausgestellt hat | – |
| **Katalog** | die Sammlung aller Vorgangsarten und Angriffe mit Bauanleitung und Texten | `domain/catalog` |
| **Szenario-Generator** | baut aus einem Katalogeintrag einen konkreten Vorgang | `domain/scenario` |
| **Getarnte Variante** | schwerer erkennbare Abwandlung eines Angriffs für die Stufe „schwer" | `disguised` |
| **Wertungsfall** | die benannte Kombination aus richtigem Urteil und Urteil der Firma, zum Beispiel „fehlerhaftes Zertifikat vertraut" | `ScoringCase` |
| **Wertungsereignis** | ein gespeicherter Eintrag mit Punkten und Schaden | `ScoringEvent` |
| **Punkte** | Wertung einer Firma; ergibt die Rangliste | `points` |
| **Schaden** | was ein durchgekommener Angriff oder Fehler das Netzvertrauen kostet | `damage` |
| **Netzvertrauen** | gemeinsamer Stand der Klasse, 0 bis 100 | `network_trust` |
| **Netzausfall** | das Netzvertrauen steht nach einer Abrechnung bei 0 | `network_outage` |
| **Abrechnung** | Auflösung aller Urteile am Rundenende | `settlement` |
| **Angriff der Runde** | der Angriff, der in der Abrechnung an der Projektion erklärt wird | `featured_attack` |
| **Schwierigkeit** | leicht, normal oder schwer | `Difficulty` |
| **Sperrliste** | die Liste gesperrter Seriennummern einer Firma (CRL) | `Crl` |

## Oberflächen

| Begriff | Bedeutung | Im Code |
|---|---|---|
| **Firmenansicht** | Oberfläche für Lernende | `web/company` |
| **Firmenpult** | Hauptansicht der Firmenansicht während einer Runde | `desk view` |
| **Projektion** | Oberfläche für den Beamer | `web/projection` |
| **Leitstand** | Oberfläche für die Lehrkraft | `web/console` |
| **Zertifikatsansicht** | Darstellung aller Felder eines Zertifikats | `certificate view` |

## Nicht mehr verwendete Begriffe

Diese Begriffe stammen aus dem früheren Entwurf im Ordner `archiv/` und sollen nicht mehr vorkommen: Schattenstelle, Schad-Zertifikat, Verdachtsmeldung, Anklage, Anklagetafel, Entlarvung, Pseudonym, Trust-Score, Root-Team, Auftragsboard, Defekt (dafür: Mangel), Auftrag (dafür: Vorgang oder Antrag).
