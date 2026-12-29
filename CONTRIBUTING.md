# Mitmachen bei TrustNet

Schön, dass du mithelfen willst! TrustNet ist ein Lernspiel zu Zertifizierungsstellen für den Unterricht. Worum es geht, steht in der [README](README.md).

## Auch ohne Programmieren

- **Im Unterricht ausprobieren und berichten:** Was hat funktioniert, wo kamen die Lernenden nicht weiter, reichte die Zeit?
- **Fehler melden** oder **Verbesserungen vorschlagen**
- **Texte und Anleitungen verbessern**

Für alles davon genügt ein [Issue](https://github.com/topse/trustnet_game_for_certification_authorities/issues). Fragen kannst du dort ebenfalls stellen.

## So läuft eine Änderung ab

1. **Issue anlegen.** Jede Änderung beginnt mit einem Issue. Schau vorher nach, ob es schon eines gibt.
2. **Absprechen.** Warte bei größeren Änderungen auf eine Rückmeldung, bevor du anfängst. Das gilt besonders für Spielregeln, Wertung und Lerninhalte.
3. **Zuweisen.** Issues und Pull Requests werden nach Möglichkeit einer Person mit Namen zugewiesen. Wenn du dich nicht selbst zuweisen kannst, schreib ins Issue, dass du es übernimmst; dann wirst du zugewiesen.
4. **Umsetzen**, in einem eigenen Branch. Ohne Schreibrechte arbeitest du in einem Fork.
5. **Pull Request erstellen.** Beschreibe, was sich ändert und warum, und verknüpfe das Issue mit `Closes #<Nummer>`. Ein Pull Request behandelt nur ein Thema.
6. **Review.** Vor dem Merge muss eine andere Person den Pull Request geprüft haben. Das Review wird auf GitHub im Pull Request festgehalten: was geprüft wurde, was offen ist und am Ende die Freigabe.

## Einen Fehler melden

Hilfreich sind:

- was du getan hast, was du erwartet hast und was stattdessen passiert ist
- Spielphase und Ansicht (Firmenansicht, Projektion oder Leitstand)
- Betriebssystem, Browser und, falls beteiligt, die XCA-Version
- ein Bildschirmfoto

Issues sind öffentlich. Bitte keine Namen von Lernenden, keine Kennwörter und nicht die Datei `trustnet.sqlite` anhängen: Sie enthält den Spielstand und private Schlüssel. Eine Sicherheitslücke beschreibst du bitte nicht öffentlich im Detail; frag in einem Issue nach einem vertraulichen Weg.

## Programmieren

Du brauchst Git und Flutter mit mindestens der Dart-Version aus der [`pubspec.yaml`](pubspec.yaml). Ordner und Befehle stehen in der [README, Abschnitt 9](README.md#9-ordner-und-befehle), der Aufbau in der [Architektur](docs/konzept/technik/Architektur.md).

Vor dem Pull Request:

- [ ] `dart format .` ist gelaufen, `dart run melos run analyze` meldet nichts, und `dart run melos run test` läuft fehlerfrei durch.
- [ ] Neue Spiellogik hat Tests.
- [ ] Dokumente und [CHANGELOG](CHANGELOG.md) passen zur Änderung.

Das ist bei TrustNet besonders wichtig:

- **Keine Lösungen im Browser:** `packages/client` und `packages/shared` werden an die Lernenden ausgeliefert. Vorgänge, Prüflogik und Lösungen gehören nach `packages/server`.
- **Alles läuft ohne Internet:** Das Spiel lädt nichts nach, auch keine Schriften.
- **Sprache:** Code, Kommentare und Commit-Nachrichten sind englisch, Dokumente und Texte im Spiel deutsch. Begriffe stehen im [Glossar](GLOSSARY.md).
- **Fremde Pakete, Bilder und Schriften** brauchen eine Lizenz, die zur MIT-Lizenz passt, also kein GPL oder AGPL.

Die vollständigen Projektregeln stehen in [`.claude/rules/`](.claude/rules/). Sie gelten für Menschen und für KI-Werkzeuge.

## Umgang und Lizenz

Wir gehen freundlich und sachlich miteinander um. Kritik gilt der Sache, nicht der Person.

TrustNet steht unter der [MIT-Lizenz](LICENSE.md). Mit deinem Beitrag erklärst du dich einverstanden, dass er unter derselben Lizenz veröffentlicht wird, und bestätigst, dass du ihn dafür freigeben darfst.
