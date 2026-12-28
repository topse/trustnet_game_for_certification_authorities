Du beginnst mit der Umsetzung von TrustNet, einem Lernspiel für eine Berufsschulklasse. Deine Aufgabe ist **Meilenstein M1 (Grundgerüst)** und nur dieser.

**Zuerst lesen:** README.md vollständig, danach die Dokumente in der Reihenfolge aus README §3. Das Spielkonzept liegt in `docs/konzept/`, `docs/konzept/archiv/` gilt nicht. Die Projektregeln in `.claude/rules/` gelten.

**Stand:** Konzept und Technik sind entschieden (Dart-Server, Flutter-Web-Client, SQLite). Das Melos-Projekt mit `packages/server`, `packages/client` und `packages/shared` ist angelegt und baut, enthält aber nur Platzhalter. Entscheidungen aus den Dokumenten rollst du nicht neu auf.

**So gehst du vor:**

1. Schau dir `git status` und den aktuellen Branch an. Liegt etwas Uncommittetes vor, frag mich, bevor du weitermachst.
2. Zerlege M1 in kleine senkrechte Scheiben, die man jeweils im Browser ausprobieren kann. Zeig mir diese Liste und die Stellen, an denen du testen willst (Seams, siehe Skill `tdd`), und warte auf mein Ja.
3. Prüfe als erste Scheibe die Risiken von Flutter Web am echten Grundgerüst (Architektur §11): Der Client lädt vom Dart-Server über HTTP ohne Internet und ohne Anfragen an fremde Server; Text lässt sich markieren und kopieren, PEM-Text einfügen, eine Datei auswählen, hineinziehen und herunterladen. Geht etwas davon nicht, sag es mir sofort, bevor du weiterbaust.
4. Setze die übrigen Scheiben testgetrieben um. Modelle: Opus für Entscheidungen, Planung und wichtige Reviews, Sonnet (Agent `implementer`) für die Umsetzung und einfache Reviews. Arbeite tokensparend, wie in `.claude/rules/core.md` unter „Agents" beschrieben. Halte Dokumente, Glossar und CHANGELOG.md im Gleichschritt.
5. Committe nur, wenn ich es sage.

**Fertig ist M1**, wenn die Spalte „Fertig, wenn" in README §6 erfüllt ist, `dart run melos run analyze` und `dart run melos run test` ohne Fehler laufen und beide Builds gelingen. Berichte mir dann kurz und ohne Fachjargon: was jetzt im Browser geht, was ich ausprobieren kann und was du nicht prüfen konntest, zum Beispiel das Verhalten auf einem Schülerrechner.

Die offenen Fragen zu XCA (README §7) kläre ich vor M3; für M1 brauchst du sie nicht.
