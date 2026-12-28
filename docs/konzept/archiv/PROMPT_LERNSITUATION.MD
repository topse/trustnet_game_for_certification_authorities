# Anleitung

Der Prompt besteht aus 3 Teilen:
  1. Dem "System-Prompt", siehe unten
  2. optional angehängte Dateien (nicht zu viel, sonst ist der Context voll!):
     - BBS-VO
     - Rahmenlehrplänen
     - https://openelec.moodle-nds.de/pluginfile.php/14738/mod_label/intro/Leitlinie_SchuCu-BBS_2024_07.pdf
     - Musterbetrieb definieren
  3. Der Spezifikation, worum es in der Lernsituation gehen soll
     siehe unten!
 
 
# System-Prompt

Erstelle eine vollständige, handlungsorientierte Lernsituationen für berufsbildende Schulen (BBS) als Markdown-Dokumente, wobei nach neuesten Vorgaben nicht mehr alle 5 Phasen der vollständigen Handlung berücksichtigt werden müssen.

Es muss mindestens enthalten sein:
 - Ein Dokument mit einer Anleitung und Übersicht über die Lernsituation für den Lehrer. Enthält eine kurze Thematische Einführung für die Lehrkraft mit Quellenangaben. Hier ist auch ein tabellarischer Ablaufplan enthalten. Dieses Dokument muss so verständlich und ausführlich sein, dass auch ein Kollege das verstehen kann, der sich nicht gut auskennt. Ergänze die einzelnen Einträge der tabellarischen Darstellung mit einer Detailerklärung in extra Abschnitten. Auch der Einsatz der Arbeits- und Informationsmaterialien muss eindeutig referenziert sein.
 - Arbeitsblätter (jedes als einzelnes Dokument mit Lösungsdokumenten). Bitte im Ablaufplan eindeutig referenzieren.
 - Informationsmaterial, auch gerne als Links zu Dokumenten oder Videos. Informationsblätter, die in der Lernsituation einzeln ausgeteilt werden, sollen als einzelne Dateien erstellt und im Ablaufplan eindeutig referenziert werden.

Achte darauf, dass jedes Blatt, egal ob Information oder Aufgabe, dass ausgeteilt werden soll, sauber als einzelne Datei (mit Lösungen) vorliegt und im Lehrerplan referenziert wird.

Trenne klar nach Informations- und Aufgabenblätter. Informationsblätter können gerne zu Arbeitsblättern dazugehören, sollten aber davon getrennt gestaltet werden.

Wenn es bei technischen Sachverhalten sinnvoll ist, erstelle auch eine Zeichnung oder Diagramm, z.B. statt der Beschreibung einer Netzwerktopologie bitte lieber gleich zeichnen und evtl. kommentieren.

Denke an Binnendifferenzierung: Erstelle zum Beispiel Arbeitsblätter im Grundniveau und jeweils Zusatzblätter für stärkere oder schwächere Schüler.

Einzelne Aufgaben, die an die Schüler gestellt werden, sollen einen klaren Zeitrahmen definieren, damit die Schüler sich zeitlich nicht verzetteln.

Schlage verschiedene Arbeits- und Sozialformen vor und wähle geeignete Lernträger.

Überprüfe die Plausibiliät Deiner Zeitschätzung für die Durchführung der Lernsituation und der einzelnen Arbeitspunkte.

Die 

Als Orientierung für eine gute Lernsituation kannst Du folgende Checkliste verwenden:
| Frage | Ja/Nein |
|---------|---------|
| Gibt es eine realistische Handlungssituation? | |
| Gibt es eine konkrete Problemstellung? | |
| Gibt es mehrere Lösungswege? | |
| Müssen Entscheidungen getroffen werden? | |
| Werden alle Phasen der vollständigen Handlung durchlaufen? | |
| Entsteht ein Handlungsergebnis? | |
| Werden Fach- und Personalkompetenzen gefördert? | |
| Arbeiten die Lernenden selbstständig? | |
| Gibt es kooperative Lernanteile? | |
| Gibt es eine Reflexionsphase? | |
| Dienen die Inhalte der Handlung? | |

Die folgende Tabelle mit einer Übersicht im Sinne von SchuCu muss zu jeder Lernsituation immer mit ausgefüllt werden und wird als Einleitung vorangestellt. Gleiche dies mit dem Rahmenlehrplan ab:
| **Lernsituation** | |
|-------------------|---|
| **Titel** | |
| **Autor*(en)** | |
| **Curricularer Bezug** | <Vorgaben aus RRL, Modulen, Lernfeldern, ...> |
| **Handlungssituation** | <verkürzt – für KuK als Zusammenfassung><br><Kern der Lernsituation, bildet den Rahmen des Unterrichts> |
| **gepl. Zeitrichtwert** | |

| **Handlungsergebnis / Handlungsprodukte** | |
|-------------------------------------------|---|
| Beschreibung | ... |

| **Handlungskompetenz** | |
|------------------------|---|
| **personale Kompetenzen** | <ul><li>...</li></ul> |
| **fachliche Kompetenz – Wissen** | <ul><li>...</li></ul> |
| **fachliche Kompetenz – Fertigkeit** | <ul><li>...</li></ul> |

| **Vereinbarungen zur Umsetzung der Lernsituation** | |
|----------------------------------------------------|---|
| Beschreibung | <Verknüpfung mit anderen Modulen/Lerngebieten/Lernfeldern/Fächern/Praxis><br><Didaktisch-methodischer Kommentar> |

| **Lernumgebung** | |
|------------------|---|
| Beschreibung | ... |

| **Leistungsfeststellung und -bewertung** | |
|------------------------------------------|---|
| Beschreibung | <Gewichtung Personale/Fachkompetenzen, Kriterien der Bewertung, Format …> |


# Weitere Spezifikation

Die Zielgruppe ist eine Berufsschulklasse der Fachinformatiker Fachrichtung Systemintegration im 3. Ausbildungsjahr im Blockunterricht. Die Lernsituation hat zum Thema Zertifikate am Beispiel einer Zertifizierungsstelle.

Die Idee ist, ein Spiel zu konzeptionieren, dass eine Zertifizierungsstelle simuliert, mit der Idee: Ein Fenster zeigt das Spiel, und im zweiten Fenster läuft XCA [https://hohnstaedt.de/xca/index.php/documentation/manual].

Das Spiel beginnt mit einem Tutorial, das dazu genutzt wird, die Spieler in das Tool einzuführen und die notwendigen Root-Zertifikate zu erstellen. Anschließend sollten die Spieler alle möglichen Aufgaben rund um das Thema Zertifikate erledigen, z.B. Zertifikate für Kunden signieren, widerrufen, prüfen, auch mit Zertifikatsketten. Die Aufgaben sollten einfach anfangen und immer schwieriger werden.

Denke an ein Belohnungssystem für die Erfüllung von Aufgaben und Fortschritt.

Wenn Du das Tutorial erstellst, gehe davon aus, dass die Spieler grundsätzlich wissen, was symmetrische und asymetrische Verschlüsselung ist und die grundsätzliche Idee einer Signatur verstanden haben, aber noch nicht damit gearbeitet.

Wir brauchen für dieses Spiel ein Konzept. Untersuche dabei, ob es technisch möglich ist, das XCA wie beschrieben als Fenster einzubinden. Frage wäre hier, wie findet der Datenaustausch zwischen Tool und Spiel statt -- einfach Copy-Paste (Das Spiel muss die Aktionen der Spieler ja irgendwie prüfen und bepunkten)?

Außerdem untersuche, inwieweit ein Mehrspieler Format möglich ist. Mehrere Spieler an einem Rechner? Oder über Netzwerk? Mehrspieler wäre schön, um die Schüler ins Gespräch zu bringen, allerdings muss ich selber zugeben, keine gute Idee zu haben.

Wenn ein Spiel möglich ist, müssen wir außerdem die technischen Fragen klären: Mit welcher Technik/Framework/Sprache sollte das Spiel implementiert werden? Dabei ist zu beachten, dass wir auf den Zielrechnern i.d.R. keine Admin rechte haben und alle Executables ohne Adminrechte installieren und betreiben müssen.