# TrustNet – ein Lernspiel zu Zertifizierungsstellen

> **Dieses Dokument ist der Einstieg.** Es ist so geschrieben, dass es einer KI als Arbeitsauftrag gegeben werden kann, die das Projekt ohne Vorwissen übernimmt. Es sagt, worum es geht, was feststeht, was zu tun ist und in welcher Reihenfolge die übrigen Dokumente zu lesen sind.

**Stand:** 29.12.2026 (Entwurf 3: Werkbank, Kettenbild, Sonderaufträge und Anmutung ergänzt; nach zwei unabhängigen Reviews überarbeitet). Das Spiel ist entworfen und dokumentiert. Umgesetzt sind alle elf Meilensteine: Firmen lassen sich gründen und per Code betreten, die Lehrkraft führt im Leitstand durch die Spielzustände mit Rundenuhr, und Firmenansicht und Projektion folgen live. Im Tutorial bauen sie in XCA eine Übungskette, das Spiel prüft jeden Schritt sofort, und an zwei Werkbank-Stationen signieren und prüfen sie von Hand. Firmen reichen ihren CSR ein, erhalten ihr Firmen-CA-Zertifikat von der TrustNet Root und erscheinen im Verzeichnis; der Verifikationskern prüft die vollständige Prüfliste. In der Runde gehen am Schalter Kundenanträge ein; Firmen signieren sie in XCA und reichen das Zertifikat ein, ab Runde 2 lehnen sie unzulässige Anträge mit Grund ab; der Leitstand zeigt die Mängel. An der Pforte prüfen sie Verbindungsanfragen und die Zertifikate der anderen Firmen, rechnen Signaturen an der Werkbank nach und vertrauen oder weisen ab; ein zu Recht abgewiesenes Schülerzertifikat kommt als Reklamation zum Aussteller zurück. Jede Runde beginnt mit einer Dienstanweisung und Einweisungsfällen und endet mit der Abrechnung: Punkte, Netzvertrauen und die Auflösung jedes Urteils mit Kettenbild. In Runde 4 sperren sie gestohlene und fehlerhafte Zertifikate, veröffentlichen Sperrlisten und schlagen in denen der anderen nach. Damit sind alle vier Runden in drei Schwierigkeitsstufen spielbar. Wer festhängt, kauft Hinweise; je Runde kommt ein freiwilliger Sonderauftrag dazu, den die Firmen einzeln oder als Duell gegeneinander spielen. Die Lehrkraft kann einzelne Firmen anhalten, die nächste Runde frei wählen und den Verlauf als Datei speichern. Der Spielstand übersteht einen Neustart des Servers. Für den Unterricht gibt es einen Programmordner, der ohne Installation startet, mit [Kurzanleitung](docs/Kurzanleitung.md). Der Durchlauf ist mit simulierten Firmen getestet, noch nicht mit einer echten Gruppe. Das Design ist noch nicht im Probespiel getestet.

---

## 1. Worum es geht

TrustNet ist ein Lernspiel für eine Berufsschulklasse (Fachinformatiker Systemintegration, 3. Ausbildungsjahr). Die Lernenden sollen verstehen, wie Zertifikate, Zertifizierungsstellen, Zertifikatsketten und Sperrlisten funktionieren und wie Angriffe darauf aussehen.

Die Lehrkraft startet auf ihrem Rechner einen Server; der Leitstand öffnet sich im Browser, und die Projektion zeigt am Beamer die Adresse des Spiels. Die Lernenden öffnen die Adresse im Browser. Jedes Zweierteam führt eine Firma mit eigener Zertifizierungsstelle. Zertifikate erzeugen die Lernenden im echten Werkzeug XCA, das neben dem Browser läuft; Spiel und XCA tauschen Dateien aus.

Jede Firma hat zwei Arbeitsplätze. Am **Schalter** gehen Kundenanträge ein, die sie signiert oder ablehnt. An der **Pforte** werden ihr fremde Zertifikate vorgelegt, denen sie vertraut oder die sie abweist. Der Server mischt Angriffe darunter. Was durchkommt, senkt das gemeinsame Netzvertrauen der Klasse. Gespielt wird in vier Runden von je 12 Minuten; jede Runde führt eine neue Regel ein. Ob ein Urteil richtig war, erfahren die Lernenden erst in der Abrechnung am Rundenende.

Damit die Lernenden nicht nur urteilen, sondern verstehen, was eine Signatur ist, gibt es die **Werkbank**: Dort führen sie das Signieren und das Prüfen in Einzelschritten selbst aus, mit den echten Werten ihrer Zertifikate – im Tutorial und bei jeder Signaturprüfung in Runde 1. Jede Auflösung zeigt die geprüfte Kette als **Kettenbild**. Einmal je Runde gibt es einen freiwilligen **Sonderauftrag**: ein Minispiel von etwa zwei Minuten aus einem Pool, der von Spiel zu Spiel wechselt.

---

## 2. Der Auftrag

**Setze das Spiel um**, wie es in den Dokumenten dieses Ordners beschrieben ist: Server, Firmenansicht, Projektion und Leitstand, mit Tests. Die Meilensteine stehen in §6.

Das Game Design ist entschieden. Die Aufgabe ist die Umsetzung, nicht ein neuer Entwurf.

---

## 3. Lesereihenfolge

Lies die Dokumente in dieser Reihenfolge, bevor du etwas schreibst:

| Nr. | Dokument | Inhalt | Lesen |
|---|---|---|---|
| 1 | [`docs/konzept/spiel/Game_Design.md`](docs/konzept/spiel/Game_Design.md) | Was gespielt wird und warum: Ziel, Kernschleife, Aktionen, Ereignisse, Runden, Wertung, Entscheidungen mit Begründung | ganz |
| 2 | [`GLOSSARY.md`](GLOSSARY.md) | verbindliche Begriffe und ihre Namen im Code | ganz |
| 3 | [`docs/konzept/spiel/Spielregeln.md`](docs/konzept/spiel/Spielregeln.md) | genaue Festlegungen: Zustände, Taktung, Prüfliste, Wertungsfälle, Sperrung, Konfiguration | ganz |
| 4 | [`docs/konzept/technik/Architektur.md`](docs/konzept/technik/Architektur.md) | Rahmenbedingungen, Bausteine, Datenmodell, Schnittstellen, Tests, offene technische Punkte | ganz |
| 5 | [`docs/konzept/spiel/Katalog.md`](docs/konzept/spiel/Katalog.md) | jeder Vorgang und jeder Angriff mit Bauanleitung und Texten | überfliegen; genau lesen, wenn der jeweilige Eintrag umgesetzt wird |
| 6 | [`docs/konzept/spiel/Bildschirme.md`](docs/konzept/spiel/Bildschirme.md) | Inhalt und Verhalten aller Ansichten; Anmutung (§5) | §1 und §5 ganz; den Rest überfliegen und genau lesen, wenn die jeweilige Ansicht umgesetzt wird |
| 7 | [`docs/konzept/unterricht/Tutorial.md`](docs/konzept/unterricht/Tutorial.md) | Inhalt des Tutorials im Spiel | für den Meilenstein „Tutorial" |

Nicht für die Umsetzung nötig, aber Teil des Projekts: [`docs/konzept/unterricht/Lernsituation.md`](docs/konzept/unterricht/Lernsituation.md) (didaktischer Rahmen), [`docs/konzept/unterricht/Lehrer-Ablaufplan.md`](docs/konzept/unterricht/Lehrer-Ablaufplan.md) (Durchführung, Bewertungsbogen), [`docs/konzept/unterricht/Referenzkarte.md`](docs/konzept/unterricht/Referenzkarte.md) (Handout für Lernende).

**Der Ordner [`docs/konzept/archiv/`](docs/konzept/archiv/) enthält einen früheren, verworfenen Entwurf** (Verräterspiel mit einer verdeckten „Schattenstelle"). Er gilt nicht mehr. Lies ihn nicht als Vorgabe und übernimm keine Begriffe daraus.

---

## 4. Was feststeht

Diese Entscheidungen sind getroffen und begründet (Game Design §15). Sie werden nicht neu aufgerollt, außer der Auftraggeber verlangt es.

- Keine verdeckten Rollen. Alle Angriffe kommen vom Server.
- Der Server spielt die Root, die Kunden, die Angreifer und drei Nachbarfirmen.
- Die Auflösung kommt erst am Rundenende. Während der Runde erfährt der Client nicht, ob ein Urteil richtig war.
- Vier Runden: Kette, Verwendungszweck, Namen, Sperrung.
- Die Klasse spielt gemeinsam (Netzvertrauen); die Rangliste der Firmen ist Nebenwertung.
- Ausgestellt und gesperrt wird in XCA. Geprüft wird im Browser mit Werkzeugen, die Tatsachen liefern und kein Urteil.
- Eine Werkbank an drei Stellen (Tutorial, Pforte in Runde 1, Auflösungen) statt eigener Minispiele; ab Runde 2 prüft das Werkzeug in einem Klick.
- Minispiele gibt es nur als Sonderaufträge: freiwillig, eines je Runde, sofort aufgelöst, kleine Punkte in der gemeinsamen Wertung.
- Anmutung einer Wirtschaftssimulation um 1990 (Bildschirme §5): feste Palette, harte Kanten, Akten und Stempel; eigene Gestaltung, kein Nachbau eines bestimmten Spiels.
- Technik: Server in Dart, Client in Flutter Web, SQLite; drei Pakete `server`, `client`, `shared` unter `packages/`, verwaltet mit Melos ([`docs/konzept/technik/Architektur.md`](docs/konzept/technik/Architektur.md) §1, §4); alles läuft ohne Internet.

Alle Zahlenwerte (Punkte, Schaden, Fristen, Anteile) sind **Startwerte**. Sie gehören in eine Konfigurationsdatei und werden nach einem Probespiel justiert.

---

## 5. Arbeitsweise

1. **Die Dokumente sind die Vorgabe.** Wenn etwas fehlt, unklar ist oder sich zwei Stellen widersprechen: nicht raten. Entscheide Kleinigkeiten im Sinn des Game Designs und trage die Entscheidung im passenden Dokument nach. Bei allem, was das Spielerlebnis oder den Unterricht verändert, frage den Auftraggeber.
2. **Dokumente und Code bleiben im Gleichschritt.** Weicht die Umsetzung von einem Dokument ab, wird das Dokument im selben Arbeitsschritt geändert.
3. **Begriffe aus dem Glossar verwenden** – in der Oberfläche die deutschen, im Code die englischen Namen. Neue Begriffe zuerst ins Glossar.
4. **Regeln zuerst als Tests.** Die Prüfliste, die Wertungsfälle und jeder Katalogeintrag lassen sich als Tabelle lesen; jede Zeile ist ein Testfall ([`docs/konzept/technik/Architektur.md`](docs/konzept/technik/Architektur.md) §9). Schreibe den Test vor der Umsetzung.
5. **Uhr und Zufall hereinreichen**, nie direkt aufrufen. Sonst sind Fristen und Vorgangsauswahl nicht testbar.
6. **Geheimhaltung beachten:** Was der Client während einer Runde nicht erfahren darf, steht in [`docs/konzept/technik/Architektur.md`](docs/konzept/technik/Architektur.md) §8.
7. **In senkrechten Scheiben arbeiten:** Jeder Meilenstein in §6 endet mit etwas, das man im Browser ausprobieren kann.
8. **Texte für Lernende** stehen im Katalog und in [`docs/konzept/spiel/Bildschirme.md`](docs/konzept/spiel/Bildschirme.md). Übernimm sie wörtlich; verbessere sie dort, nicht im Code.

Wenn mit Aufgabenlisten oder Tickets gearbeitet wird: Leite sie aus den Meilensteinen in §6 ab. Jede Aufgabe verweist auf den Abschnitt des Dokuments, den sie umsetzt.

### Arbeiten mit den Matt-Pocock-Skills

Sind die Skills von Matt Pocock eingerichtet (Plugin `mattpocock-skills`), benutze sie so. Sind sie es nicht, gelten die Regeln oben unverändert.

| Skill | Wofür in diesem Projekt | Wofür nicht |
|---|---|---|
| `tdd` | der Normalfall für jeden Meilenstein: Prüfliste, Wertungsfälle, Katalogeinträge und Spielablauf zuerst als Test (Regel 4) | – |
| `domain-modeling` | [`GLOSSARY.md`](GLOSSARY.md) pflegen, wenn ein neuer Begriff nötig wird; Entscheidungen der Umsetzung festhalten | nicht, um vorhandene Begriffe umzubenennen |
| `codebase-design` | Schnitt der Module nach [`docs/konzept/technik/Architektur.md`](docs/konzept/technik/Architektur.md) §4; vor allem der Verifikationskern und der Rahmen der Sonderaufträge sollen tiefe Module mit schmaler Schnittstelle sein | – |
| `prototype` | Wegwerf-Entwurf für eine Ansicht, bevor sie gebaut wird – zuerst für das Firmenpult und die Werkbank in der Anmutung aus [`docs/konzept/spiel/Bildschirme.md`](docs/konzept/spiel/Bildschirme.md) §5 | nicht, um Spielregeln auszuprobieren; die stehen fest |
| `diagnosing-bugs` | hartnäckige Fehler, etwa wenn ein echter XCA-Export anders aussieht als erwartet | – |
| `code-review` | am Ende jedes Meilensteins: Änderungen gegen die Dokumente dieses Ordners als Spezifikation prüfen | – |
| `grilling` | nur für die Fragen aus §7 und für echte Lücken, die das Spielerlebnis betreffen | **nicht** für Entwurfsfragen, die die Dokumente schon beantworten (§4). Der Auftraggeber hat das Game Design abgegeben und will dazu nicht befragt werden. |

Der Auftraggeber ist Lehrer und kein Vollzeit-Entwickler. Berichte ihm am Ende jedes Meilensteins kurz und ohne Fachjargon: was jetzt im Browser geht, was noch nicht, was er ausprobieren kann.

---

## 6. Meilensteine

Jeder Meilenstein baut auf dem vorigen auf. „Fertig, wenn" beschreibt, was danach vorgeführt werden kann.

| Nr. | Meilenstein | Inhalt | Fertig, wenn |
|---|---|---|---|
| **M1** | **Grundgerüst** | Projektaufbau nach Architektur §4; Server startet mit einem Befehl, nennt seine Adressen und öffnet den Leitstand im Browser; Projektion lässt sich vom Leitstand aus öffnen (Bildschirme §4); Firma gründen und beitreten (Spielregeln §3); Spielzustände und ihre Wechsel im Leitstand (Spielregeln §1); Live-Aktualisierung; Projektion zeigt Lobby mit Adresse und QR-Code; das eine Theme mit Palette, Schriften, Kanten und den Grundelementen Fenster, Schaltfläche, Papier (Bildschirme §5); Prüfpunkte zu Flutter Web am echten Grundgerüst (Architektur §11) | zwei Browser treten derselben Firma bei; der Leitstand schaltet durch alle Zustände, und Firmenansicht und Projektion (alle Zustände, zunächst mit Platzhaltern) folgen ohne Neuladen; der Client lädt ohne Internet über HTTP; Text lässt sich markieren, PEM-Text einfügen und eine Datei auswählen, hineinziehen und herunterladen |
| **M2** | **PKI-Kern** | Root und Nachbarfirmen erzeugen (Spielregeln §2); Betriebsaufnahme; Verzeichnis; Verifikationskern mit vollständiger Prüfliste (Spielregeln §5.2) und Tests je Prüfpunkt; Zertifikatsansicht (Bildschirme §2.11); im Leitstand je Firma „Beitrittscode anzeigen" und „Betriebsaufnahme zurücksetzen" (Bildschirme §4) | eine Firma reicht einen in XCA erzeugten CSR ein, erhält Root- und Firmen-CA-Zertifikat und erscheint im Verzeichnis |
| **M3** | **Schalter, Runde 1** | Vorgänge mit Plätzen und Fristen (Spielregeln §4); Antrag A1 erzeugen (Katalog §2, §3); Hochladen mit Annahmeprüfung; stille Prüfung; Firmenpult (Bildschirme §2.4, §2.5) | eine Firma lädt einen CSR herunter, signiert in XCA, lädt das Zertifikat hoch; eine einfache Liste im Leitstand (Vorstufe der Übersicht je Firma) zeigt die gespeicherten Mängel |
| **M4** | **Pforte, Runde 1** | Verbindungsanfragen aus drei Quellen (Spielregeln §4.4); Angriffe K1–K3; Prüfwerkzeuge „Einsehen" und „Signatur prüfen" (Bildschirme §2.9), dieses als Werkbank in den Betriebsarten „von Hand" und „Kurzprüfung" (Spielregeln §13.2, §13.3; Bildschirme §2.16; Architektur §7.1); Urteile mit Gründen; Reklamation (Spielregeln §6.3) | zwei Firmen prüfen gegenseitig ihre Zertifikate von Hand an der Werkbank; K3 liefert dort „kein lesbares Ergebnis"; ein absichtlich falsch signiertes Zertifikat führt zur Reklamation |
| **M5** | **Wertung und Abrechnung** | Wertungsereignisse, Punkte, Netzvertrauen mit Umrechnung und Erholung (Spielregeln §6, §9; Game Design §8); Rundenende; Abrechnung in Firmenansicht und Projektion (Bildschirme §2.14, §3); Dienstanweisung, Einweisungsfall und Rundenbeginn (Spielregeln §7, §4.3); Dienstanweisungen nachlesen; Endstand; Netzausfall (Spielregeln §9); Übersicht je Firma im Leitstand; Tests zur Geheimhaltung (Architektur §9); Kettenbild in allen Auflösungen (Spielregeln §13.5; Bildschirme §2.17); Konfigurationsdatei (Spielregeln §12) | **Runde 1 ist vollständig spielbar** (noch ohne Hinweise und Sonderaufträge) – ab hier ist ein erstes Probespiel mit echten Personen möglich und erwünscht, am besten mit mindestens vier Firmen: Bei zwei Firmen wird jeder Schaden vervierfacht (Spielregeln §9), ein Netzausfall ist dann wahrscheinlich |
| **M6** | **Runden 2 und 3** | Antrag A2; Angriffe Z1–Z4 und N1–N6 mit getarnten Varianten; Ablehnen am Schalter mit Gründen; „CSR einsehen"; Schwierigkeitsstufen (Spielregeln §10) | drei Runden hintereinander spielbar; jeder Katalogeintrag der Runden 1 bis 3 hat seinen Test |
| **M7** | **Runde 4** | Sperrliste hochladen und veröffentlichen; Eilmeldung; Umlauf des gestohlenen Zertifikats; S1–S3; „Sperrliste abrufen"; Reklamation mit Sperrpflicht (Spielregeln §8) | eine Firma erhält eine Eilmeldung, sperrt in XCA, veröffentlicht; eine andere Firma weist das gestohlene Zertifikat ab; jeder Katalogeintrag hat seinen Test |
| **M8** | **Tutorial** | Schritte 0.1–0.8 mit Sofortprüfung ([`docs/konzept/unterricht/Tutorial.md`](docs/konzept/unterricht/Tutorial.md)); Werkbank-Stationen A und B mit Entscheidungen, Manipulationsversuch, Beispielkette und Punkten (Spielregeln §13.4, §6.5); Fortschritt in Projektion und Leitstand | ein Team durchläuft das Tutorial von der leeren XCA-Datenbank bis zur Betriebsaufnahme und beide Stationen an den eigenen Zertifikaten |
| **M9** | **Hinweise, Sonderaufträge und Leitstand vollständig** | Sonderaufträge: Rahmen mit Ziehung, Ablauf und Wertung (Spielregeln §14; Architektur §7.1) und die sechs Arten der Grundausstattung SA1–SA5 und SA7 (Katalog §8; Bildschirme §2.18); Hinweise in drei Stufen (Katalog §7); Verlauf mit Speichern als Datei, Firma anhalten, Runde wiederholen und überspringen, neues Spiel (Bildschirme §4) | alle Eingriffe aus dem Lehrer-Ablaufplan §3.3 funktionieren; in vier Runden erscheinen vier verschiedene Sonderaufträge, in einem zweiten Spiel in Runde 1 ein anderer |
| **M10** | **Einsatzreife** | Wiederanlauf nach Neustart (Architektur §10); Durchlauftest mit simulierten Firmen; Start ohne Installation (Programmordner); Kurzanleitung für die Lehrkraft | ein vollständiges Spiel mit einer Testgruppe; die Lehrkraft startet den Server ohne Hilfe |

| **M11** | **Erweiterung der Sonderaufträge** | Sonderaufträge SA6 und SA8 (Katalog §8); Duell (Spielregeln §14.6); Einbruchsversuch SA9 (Spielregeln §14.7) | neun Arten sind ziehbar; jede hat ihre Tests; zwei Firmen spielen einen Sonderauftrag als Duell und einen Einbruchsversuch gegeneinander |

Das Tutorial steht bewusst spät: Für die Entwicklung genügt die Betriebsaufnahme aus M2, und das Spiel selbst ist der riskantere Teil.

---

## 7. Vor Beginn mit dem Auftraggeber klären

**Wenn keine Antwort zu bekommen ist**, gilt jeweils der Vorschlag der Tabelle, und zwar so: Statt echter XCA-Exporte entstehen die Testdaten zunächst mit OpenSSL; jede Stelle, die von einem ungeprüften XCA-Detail abhängt, wird im Code und in [`docs/konzept/technik/Architektur.md`](docs/konzept/technik/Architektur.md) §11 als offen gekennzeichnet. Dasselbe gilt für Rückfragen nach §5 Nr. 1: begründet entscheiden, im passenden Dokument unter „Entscheidungen" eintragen, weiterarbeiten.

| Frage | Vorschlag |
|---|---|
| **Wer prüft die XCA-Fragen?** Mehrere Punkte lassen sich nur an XCA 2.9.0 von Hand klären ([`docs/konzept/technik/Architektur.md`](docs/konzept/technik/Architektur.md) §11). Davon hängen die Klickpfade in Tutorial, Referenzkarte und Hinweisen ab und das Verhalten beim Angriff Z1. | der Auftraggeber prüft sie vor M3 und liefert dabei die echten XCA-Exporte für die Tests (Architektur §9) |

---

## 8. Was nicht zur ersten Version gehört

Diese Ideen sind bewusst zurückgestellt (Game Design §14). Baue sie nicht ein, aber verbaue sie auch nicht:

- verdeckte „Schattenstelle" (ein Team stellt absichtlich fehlerhaft aus)
- Versuchung durch lukrative, unzulässige Aufträge
- Runde 5: Vertrauensentzug für eine ganze Firma
- abgelaufene Zertifikate und Verlängerung
- automatische Anpassung der Schwierigkeit je Firma
- unberechtigte Reklamationen
- Pflicht zum alternativen Namen (SAN)
- Fälscherwerkstatt: Firmen bauen fehlerhafte Zertifikate füreinander (Angriffsrunde)
- Sonderaufträge über die neun Arten des Katalogs hinaus; gelöste Sonderaufträge, die das Netzvertrauen reparieren
- Werkbank-Station C „Verbindungsaufbau" mit dem Angriff „kopiertes Zertifikat ohne Schlüssel"
- Zusatzpunkte für einen an der Werkbank geführten Beweis
- Verschlüsselung zum Nachrechnen (dafür gibt es CrypTool)

---

## 9. Ordner und Befehle

```text
README.md                     dieses Dokument
GLOSSARY.md                   Begriffe und Namen im Code
PROMPT.md                     Startauftrag für die nächste KI-Sitzung
CHANGELOG.md                  nennenswerte Änderungen
CONTRIBUTING.md               wie man mitmacht: Issues, Pull Requests, Reviews
LICENSE.md                    MIT-Lizenz
CLAUDE.md                     Hinweise für Claude Code
.claude/rules/                Projektregeln
pubspec.yaml                  Workspace und Melos-Skripte
tool/                         Programmordner bauen
packages/
  server/                     Spielserver (Dart)
  client/                     Firmenansicht, Projektion, Leitstand (Flutter Web)
  shared/                     Datentypen der Schnittstelle – nur, was der Client sehen darf
docs/
  Kurzanleitung.md            Start und Betrieb für die Lehrkraft, liegt auch im Programmordner
  adr/                        spätere Entscheidungen mit Begründung
  agents/                     Einstellungen für die Skills
  konzept/
    spiel/
      Game_Design.md          Leitdokument: was und warum
      Spielregeln.md          genaue Festlegungen
      Katalog.md              Vorgänge, Angriffe, Texte
      Bildschirme.md          Ansichten
    technik/
      Architektur.md          Aufbau, Datenmodell, Schnittstellen, Tests
    unterricht/
      Lernsituation.md        didaktischer Rahmen (SchuCu)
      Lehrer-Ablaufplan.md    Durchführung, Reflexion, Bewertungsbogen
      Tutorial.md             Inhalt des Tutorials im Spiel
      Referenzkarte.md        Handout für Lernende
    archiv/                   verworfener früherer Entwurf – gilt nicht
```

Befehle im Projektordner; einmal zu Beginn `dart pub get`:

| Befehl | Wirkung |
|---|---|
| `dart run melos run analyze` | Code aller Pakete prüfen |
| `dart run melos run test` | Tests aller Pakete, die einen Ordner `test/` haben |
| `dart run melos run build:client` | Client bauen, ohne Abhängigkeit vom Internet beim Spielen |
| `dart run melos run build:server` | nur den Server als Programm bauen |
| `dart run melos run build:package` | unter Windows den Programmordner für Lehrkräfte bauen: `dist/TrustNet` mit Server, Client, Spielwerten und Kurzanleitung |
| `dart run build_runner build` | erzeugte Dateien neu schreiben, nach Änderungen an den Datentypen (in `packages/shared`) oder an den Datenbanktabellen (in `packages/server`) |
| `dart run melos run start` | Server mit dem gebauten Client starten, http://localhost:4211; Startoptionen dahinter nach `--`, z. B. `dart run melos run start -- --port 4212` |

Beim Start gibt der Server die Adressen des Spiels, die Adressen von Projektion und Leitstand und das Kennwort für den Leitstand aus und öffnet den Leitstand im Standardbrowser. Beendet wird er mit Strg+C. Der Spielstand bleibt in `trustnet.sqlite` erhalten, und der nächste Start setzt ihn fort ([ADR 0001](docs/adr/0001-game-state-as-journal.md)). In derselben Datei stehen Root und Nachbarfirmen samt ihren privaten Schlüsseln, unverschlüsselt; der Server erzeugt sie beim ersten Start. Wer diese Datei löscht, macht alle bisher ausgestellten Zertifikate wertlos.

| Startoption | Wirkung | Voreinstellung |
|---|---|---|
| `--port <Zahl>` | Port des Servers | 4211 |
| `--password <Kennwort>` | Kennwort für den Leitstand | bei jedem Start neu erzeugt |
| `--no-open` | den Leitstand nicht im Browser öffnen | wird geöffnet |
| `--client-dir <Ordner>` | Ordner mit dem gebauten Client | `../client/build/web` |
| `--downloads-dir <Ordner>` | Ordner mit dem XCA-Paket; angeboten wird die erste ZIP-Datei darin | `downloads` |
| `--config <Datei>` | Konfigurationsdatei mit allen Zahlenwerten; Vorlage mit Erklärungen: [`packages/server/config/trustnet.yaml`](packages/server/config/trustnet.yaml). Beim Start steht im Fenster, welche Werte gelten | `trustnet.yaml` im Arbeitsordner, sonst Voreinstellungen |
| `--data-file <Datei>` | Datei mit Spielstand, Root und Nachbarfirmen | `trustnet.sqlite` |

Relative Ordner und Dateien gelten ab dem Ordner, in dem der Server gestartet wird; mit melos ist das `packages/server`.

## 10. Mitmachen und Lizenz

Wie man Fehler meldet, Vorschläge macht und Änderungen beisteuert, steht in [CONTRIBUTING.md](CONTRIBUTING.md). TrustNet steht unter der [MIT-Lizenz](LICENSE.md).
