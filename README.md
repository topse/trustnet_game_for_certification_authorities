# TrustNet

**Ein Lernspiel für den Unterricht, in dem Lernende eine eigene Zertifizierungsstelle betreiben und Angriffe auf Zertifikate erkennen.** Es ist für Berufsschulklassen gedacht (Fachinformatiker Systemintegration, 3. Ausbildungsjahr).

## Beschreibung

Jedes Zweierteam führt eine Firma mit eigener Zertifizierungsstelle. Die Zertifikate entstehen nicht im Spiel, sondern im echten Werkzeug [XCA](https://hohnstaedt.de/xca/), das neben dem Browser läuft.

- Am **Schalter** gehen Kundenanträge ein. Die Firma signiert sie in XCA oder lehnt sie ab.
- An der **Pforte** werden ihr fremde Zertifikate vorgelegt. Sie prüft sie und vertraut ihnen oder weist sie ab.

Das Spiel mischt Angriffe darunter. Was durchkommt, senkt das gemeinsame Netzvertrauen der Klasse. Ob ein Urteil richtig war, zeigt erst die Abrechnung am Ende der Runde. Vier Runden führen nacheinander Zertifikatskette, Verwendungszweck, Namen und Sperrung ein. An der **Werkbank** signieren und prüfen die Lernenden mit den echten Werten ihrer Zertifikate von Hand, und je Runde gibt es einen freiwilligen **Sonderauftrag**.

Das Spiel läuft auf dem Rechner der Lehrkraft und braucht kein Internet. Die Lernenden brauchen einen Browser und XCA, das ohne Installation startet.

**Stand:** Alle vier Runden, Tutorial, Sonderaufträge und Leitstand sind spielbar und mit simulierten Firmen getestet. Ein Probespiel mit einer echten Klasse steht noch aus; Punkte, Fristen und Schaden sind deshalb Startwerte.

## Lizenz

TrustNet steht unter der [MIT-Lizenz](LICENSE.md). Wie man Fehler meldet, Vorschläge macht und Änderungen beisteuert, steht in [CONTRIBUTING.md](CONTRIBUTING.md).

## Bildschirmfotos

| | |
|---|---|
| ![Firmenpult mit zwei Anträgen am Schalter und zwei Verbindungsanfragen an der Pforte](docs/images/firmenpult.png) Das Firmenpult mit Schalter und Pforte | ![Verbindungsanfrage mit zwei vorgelegten Zertifikaten und den Werkzeugen Einsehen und Signatur prüfen](docs/images/pforte.png) Eine Verbindungsanfrage an der Pforte |
| ![Kettenbild eines gefälschten Zertifikats, dessen Signatur nicht zum Aussteller passt, mit Erklärung](docs/images/abrechnung.png) Die Abrechnung am Beamer erklärt den Angriff der Runde | ![Leitstand während der Runde mit Rundenuhr, Netzvertrauen und den Schaltflächen zum Steuern](docs/images/leitstand.png) Der Leitstand der Lehrkraft |

## Schnellstart

Ein fertiges Paket zum Herunterladen gibt es noch nicht. Den Programmordner baut man einmal unter Windows; dafür müssen [Git](https://git-scm.com/) und [Flutter](https://docs.flutter.dev/get-started/install) eingerichtet sein:

```powershell
git clone https://github.com/topse/trustnet_game_for_certification_authorities.git
cd trustnet_game_for_certification_authorities
dart pub get
dart run melos run build:package
```

Danach liegt in `dist/TrustNet` ein Ordner, der auf anderen Windows-Rechnern ohne Installation läuft:

1. Den Ordner auf den Rechner der Lehrkraft kopieren und die ZIP-Datei von XCA (portable Fassung, Version 2.9.0) in den Unterordner `downloads` legen.
2. **`TrustNet starten`** doppelklicken. Der Leitstand öffnet sich im Browser; das Kennwort steht im schwarzen Fenster.
3. „Projektion öffnen" wählen und das Fenster auf den Beamer ziehen. Die Lernenden öffnen die Adresse, die dort steht.

# Benutzerhandbuch

Dieser Teil richtet sich an Lehrkräfte. Die Lernenden führt das Spiel selbst.

## Die drei Ansichten

| Ansicht | Für wen | Wozu |
|---|---|---|
| **Firmenansicht** | jedes Team im eigenen Browser | gründen, Tutorial, Schalter und Pforte, eigene Abrechnung |
| **Projektion** | alle, am Beamer | Adresse des Spiels, Rundenuhr, Netzvertrauen, gemeinsame Abrechnung |
| **Leitstand** | die Lehrkraft | Spiel steuern, Firmen beobachten, Einstellungen |

Der Leitstand zeigt, welche Urteile falsch waren. Er gehört deshalb nicht auf den Beamer.

## Ablauf eines Spiels

1. **Lobby:** Die Teams gründen ihre Firmen. Wer dazugehört, tritt mit dem Beitrittscode der Firma bei.
2. **Tutorial** (etwa 90 Minuten): Die Teams bauen in XCA eine Übungskette, signieren und prüfen an der Werkbank von Hand und nehmen ihre Firma in Betrieb.
3. **Vier Runden** zu je 12 Minuten: Jede beginnt mit einer Dienstanweisung und endet mit der Abrechnung, durch die die Lehrkraft an der Projektion Schritt für Schritt führt.
4. **Endstand:** Ergebnis der Klasse und Rangliste der Firmen.

Gut geeignet sind zwei Termine von je 90 Minuten: erst das Tutorial, dann das Spiel. Der Spielstand bleibt dazwischen erhalten. Das Spiel funktioniert ab zwei Firmen; ab vier wiegt der einzelne Fehler weniger schwer.

## Im Leitstand eingreifen

- Eine Runde lässt sich pausieren, verlängern, vorzeitig beenden und wiederholen; die nächste Runde ist frei wählbar.
- Einzelne Firmen lassen sich anhalten, zum Beispiel für ein Gespräch.
- Einstellbar sind Schwierigkeit, Rundendauer und Sonderaufträge, auf Wunsch als Duell zwischen Firmen.
- „Verlauf" zeigt alle Ereignisse und speichert sie als Datei.

## Weiterlesen

- [Kurzanleitung](docs/Kurzanleitung.md): starten, beenden, weiterspielen, Hilfe bei Netzwerkproblemen, Spielwerte ändern. Sie liegt auch im Programmordner.
- [Lehrer-Ablaufplan](docs/konzept/unterricht/Lehrer-Ablaufplan.md): Checkliste, Zeitplan, Eingriffe, Reflexionsfragen und Bewertungsbogen
- [Referenzkarte](docs/konzept/unterricht/Referenzkarte.md): Handout für die Lernenden
- [Lernsituation](docs/konzept/unterricht/Lernsituation.md): didaktischer Rahmen

# Entwicklerteil

## Voraussetzungen

Git und Flutter mit mindestens der Dart-Version aus der [`pubspec.yaml`](pubspec.yaml). Entwickelt wird unter Windows; nur der Programmordner lässt sich ausschließlich dort bauen.

## Bauen, starten, testen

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

## Ordner

```text
README.md                     Vorstellung, Benutzerhandbuch, Entwicklerteil
GLOSSARY.md                   Begriffe und Namen im Code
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
  images/                     Bildschirmfotos für dieses Dokument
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

## Dokumente

Das Konzept ist die Vorgabe für das Spiel. Zum Einarbeiten empfiehlt sich diese Reihenfolge:

| Dokument | Inhalt |
|---|---|
| [Game Design](docs/konzept/spiel/Game_Design.md) | was gespielt wird und warum; Entscheidungen mit Begründung (§15) und zurückgestellte Ideen (§14) |
| [Glossar](GLOSSARY.md) | verbindliche Begriffe und ihre Namen im Code |
| [Spielregeln](docs/konzept/spiel/Spielregeln.md) | Zustände, Taktung, Prüfliste, Wertung, Konfiguration |
| [Architektur](docs/konzept/technik/Architektur.md) | Aufbau, Schnittstellen, Geheimhaltung, Tests, offene technische Punkte (§11) |
| [Katalog](docs/konzept/spiel/Katalog.md) | jeder Vorgang und jeder Angriff mit seinen Texten |
| [Bildschirme](docs/konzept/spiel/Bildschirme.md) | Inhalt, Verhalten und Gestaltung aller Ansichten |
| [Tutorial](docs/konzept/unterricht/Tutorial.md) | Schritte des Tutorials im Spiel |

Spätere Entscheidungen stehen in [`docs/adr/`](docs/adr/). Der Ordner [`docs/konzept/archiv/`](docs/konzept/archiv/) enthält einen verworfenen Entwurf und gilt nicht.
