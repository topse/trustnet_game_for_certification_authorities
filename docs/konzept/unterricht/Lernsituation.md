# Lernsituation – „TrustNet: Eine Zertifizierungsstelle betreiben"

> Dieses Dokument definiert die Lernsituation und beantwortet die SchuCu-Leitfragen. Das Spiel selbst ist in [`../spiel/Game_Design.md`](../spiel/Game_Design.md) beschrieben, die Durchführung in [`Lehrer-Ablaufplan.md`](Lehrer-Ablaufplan.md), das Tutorial in [`Tutorial.md`](Tutorial.md), das Handout in [`Referenzkarte.md`](Referenzkarte.md).

---

## 1. SchuCu-Übersicht

| **Lernsituation** | |
|-------------------|---|
| **Titel** | TrustNet: Eine Zertifizierungsstelle betreiben – Zertifikate ausstellen, prüfen und sperren |
| **Autor*(en)** | *(zu ergänzen)* |
| **Curricularer Bezug** | KMK-Rahmenlehrplan Fachinformatiker/-in (2020), Fachrichtung Systemintegration, **Lernfeld 11b „Betrieb und Sicherheit vernetzter Systeme gewährleisten"** (Jahrgangsstufe 12, Zeitrichtwert 77 Std.). Schwerpunkt: Absicherung vernetzter Systeme durch eine Public-Key-Infrastruktur (PKI), Zertifikate, Zertifikatsketten und Sperrlisten. *Hinweis: genaue Lernfeld-Nummerierung und Stundenzuordnung können je nach landesspezifischem Lehrplan abweichen und sind abzugleichen.* |
| **Handlungssituation** | Die Lernenden betreiben in Zweierteams je eine Firma mit eigener Zertifizierungsstelle im Vertrauensnetz „TrustNet". Am Schalter ihrer Firma gehen Kundenanträge ein, die sie in XCA signieren oder ablehnen. An der Pforte werden ihnen fremde Zertifikate vorgelegt, denen sie vertrauen oder die sie abweisen. Unter die echten Vorgänge mischen sich Angriffe: gefälschte Ketten, erschlichene Rechte, fremde Namen, gestohlene Schlüssel. Jeder Angriff, der durchkommt, schwächt das Vertrauen in das gemeinsame Netz. Die Klasse muss das Netz über vier Runden stabil halten. |
| **gepl. Zeitrichtwert** | gesamt ca. **180 min**, empfohlen als **zwei Termine von je 90 min**: Tutorial 90 min; Einführung und Spiel 73 min, Nachbereitung 17 min (siehe §4) |

| **Handlungsergebnis / Handlungsprodukte** | |
|-------------------------------------------|---|
| Beschreibung | Pro Team: eine betriebsbereite Zertifizierungsstelle in XCA (von der TrustNet Root signierte Firmen-CA), korrekt ausgestellte Kundenzertifikate, eine veröffentlichte Sperrliste. Dazu die vom Spiel protokollierten Urteile jedes Teams über Anträge und vorgelegte Zertifikate mit benannten Gründen. Klassenweit: der Stand des Netzvertrauens und die in den Abrechnungen gemeinsam ausgewerteten Angriffe. |

| **Handlungskompetenz** | |
|------------------------|---|
| **personale Kompetenzen** | <ul><li>im Team arbeitsteilig und abgestimmt arbeiten, Rollen wechseln</li><li>Entscheidungen unter Zeitdruck und Unsicherheit treffen und verantworten</li><li>ein Urteil begründen statt vermuten</li><li>andere sachlich auf Fehler hinweisen und eigene Fehler beheben</li><li>kritisch-prüfende Haltung gegenüber „echt aussehenden" Nachweisen</li></ul> |
| **fachliche Kompetenz – Wissen** | <ul><li>Aufbau und Zweck einer PKI; Rolle von Root-CA, Sub-CA und Vertrauensanker</li><li>Aufbau eines Zertifikats aus Inhalt und Signatur; wie eine Signatur entsteht und geprüft wird (Prüfsumme, privater und öffentlicher Schlüssel des Ausstellers)</li><li>Funktion einer Zertifikatskette und ihrer Prüfung</li><li>Bedeutung zentraler X.509-Erweiterungen (Basiseinschränkungen, Schlüsselverwendung, alternative Namen)</li><li>Verantwortung einer CA für die Prüfung von Namen; Namensräume</li><li>Sinn und Wirkung von Sperrung und Sperrliste</li><li>typische Angriffe und Fehlausstellungen und ihre Folgen</li></ul> |
| **fachliche Kompetenz – Fertigkeit** | <ul><li>in XCA Schlüssel, Anträge, Zertifikate und Sperrlisten erzeugen, importieren und exportieren</li><li>einen Antrag gegen Kundendaten prüfen, korrekt signieren oder begründet ablehnen</li><li>eine Signatur in Einzelschritten von Hand prüfen und das Ergebnis deuten</li><li>ein vorgelegtes Zertifikat systematisch prüfen: Kette, Signatur, Zweck, Name, Sperrstatus</li><li>einen Mangel treffend benennen</li><li>ein Zertifikat sperren und die Sperrliste veröffentlichen</li></ul> |

| **Vereinbarungen zur Umsetzung der Lernsituation** | |
|----------------------------------------------------|---|
| Beschreibung | Verknüpfung mit den gemeinsamen Informationssicherheits-Lernfeldern (Grundlagen Verschlüsselung/Signatur) und mit LF 11b (Absicherung vernetzter Systeme). Voraussetzung: symmetrische/asymmetrische Verschlüsselung und die Grundidee der Signatur sind bekannt, aber noch nicht praktisch angewendet. **Didaktisch-methodischer Kommentar:** Handlungsorientiertes Spiel. Das Tutorial übt die Handgriffe in XCA mit sofortiger Rückmeldung. An zwei Werkbank-Stationen vollziehen die Lernenden an ihren eigenen Zertifikaten nach, was beim Signieren und Prüfen geschieht; in Runde 1 prüfen sie jede Signatur mit denselben Handgriffen, danach übernimmt das Werkzeug (erst von Hand, dann als Werkzeug). Fehlt das Vorwissen zu Verschlüsselung und Signatur, lässt es sich vorab mit CrypTool auffrischen; das Spiel selbst rechnet keine Verschlüsselung vor. Das Spiel verlangt Urteile; die Rückmeldung kommt bewusst erst am Rundenende, damit Fehlurteile Folgen haben und in der Abrechnung besprochen werden können. Jede der vier Runden führt genau einen Mechanismus ein (Kette, Zweck, Name, Sperrung). Die Klasse spielt gemeinsam gegen die vom Spiel erzeugten Angriffe; die Rangliste der Firmen ist Nebenwertung. Einmal je Runde bietet das Spiel einen freiwilligen Sonderauftrag an, ein Minispiel aus einem wechselnden Pool (Kette legen, Schlüssel zuordnen, Vorlage bauen und andere); bei mehreren Spielen hintereinander wechseln die Sonderaufträge. Binnendifferenzierung entsteht durch das selbstregelnde Tempo (schnelle Teams bearbeiten mehr Vorgänge), durch die freiwilligen Sonderaufträge, durch abrufbare Hinweise in drei Stufen und durch drei Schwierigkeitsstufen, die die Lehrkraft zwischen den Runden wählt. |

| **Lernumgebung** | |
|------------------|---|
| Beschreibung | Computerraum; pro Team ein bis zwei Rechner mit XCA und Browser nebeneinander. Die Lehrkraft startet den Spiel-Server auf ihrem Rechner im Klassennetz; kein Internet erforderlich. Beamer für die Projektion (Restzeit, Abrechnung). Die Teams sitzen offen; Absprachen zwischen den Firmen sind erwünscht. Technik im Detail: [`../technik/Architektur.md`](../technik/Architektur.md). |

| **Leistungsfeststellung und -bewertung** | |
|------------------------------------------|---|
| Beschreibung | Bewertet wird die **gezeigte Kompetenz**, nicht der Rang im Spiel und nicht das Netzvertrauen der Klasse. Gewichtung etwa **60 % Fachkompetenz / 40 % personale Kompetenz**. Kriterien: Aufbau der Zertifizierungsstelle (Tutorial); Qualität der Urteile über die Runden (Anteil richtiger Urteile, treffende Gründe – entscheidend ist die Entwicklung, nicht die erste Runde); Umgang mit Reklamationen und Sperrung; Teamarbeit; Beiträge in Abrechnungen und Reflexion. Formate: Auswertung der vom Spiel protokollierten Urteile je Firma, Prozessbeobachtung anhand des Beobachtungsbogens ([`Lehrer-Ablaufplan.md`](Lehrer-Ablaufplan.md) §5), kurze schriftliche Reflexion. |

---

## 2. Qualitäts-Checkliste der Lernsituation

| Frage | Ja/Nein | Anmerkung |
|---|---|---|
| Gibt es eine realistische Handlungssituation? | **Ja** | Betrieb einer CA: Anträge prüfen, ausstellen, sperren – und als vertrauende Partei fremde Zertifikate prüfen |
| Gibt es eine konkrete Problemstellung? | **Ja** | Darf ich signieren? Darf ich vertrauen? – bei jedem Vorgang neu |
| Gibt es mehrere Lösungswege? | **Teilweise** | Reihenfolge der Bearbeitung, Prüftiefe, Einsatz von Hinweisen, Prüfung im Spiel oder in XCA; das richtige Urteil selbst ist eindeutig |
| Müssen Entscheidungen getroffen werden? | **Ja** | Jeder Vorgang endet mit einem Urteil, das nicht zurückgenommen werden kann |
| Werden alle Phasen der vollständigen Handlung durchlaufen? | **Teilweise** | Informieren (Tutorial, Dienstanweisung), Entscheiden und Ausführen (Runden), Kontrollieren und Bewerten (Abrechnung, Reflexion); Planen ist schlank |
| Entsteht ein Handlungsergebnis? | **Ja** | betriebsbereite CA, ausgestellte Zertifikate, Sperrliste, protokollierte Urteile |
| Werden Fach- und Personalkompetenzen gefördert? | **Ja** | siehe Kompetenzraster |
| Arbeiten die Lernenden selbstständig? | **Ja** | Teams handeln eigenständig; die Lehrkraft steuert Runden und moderiert Abrechnungen |
| Gibt es kooperative Lernanteile? | **Ja** | Arbeit im Team; Firmen prüfen gegenseitig ihre Zertifikate, reklamieren und warnen einander; gemeinsames Netzvertrauen |
| Gibt es eine Reflexionsphase? | **Ja** | nach jeder Runde die Abrechnung, am Ende die Nachbereitung mit Übertragung auf die Web-PKI |
| Dienen die Inhalte der Handlung? | **Ja** | Jede Regel wird in der Runde eingeführt, in der sie gebraucht wird |

---

## 3. Arbeits- und Sozialformen

| Phase | Sozialform | Lernträger |
|---|---|---|
| Tutorial | Partnerarbeit, geführt | XCA, Tutorial im Spiel mit Sofortprüfung, Werkbank-Stationen, Referenzkarte |
| Runden | Partnerarbeit mit Rollenwechsel (Schalter/Pforte); Austausch zwischen den Firmen | XCA, Firmenpult im Spiel, Referenzkarte |
| Abrechnung | Plenum | Projektion, eigene Abrechnung am Bildschirm |
| Nachbereitung | Plenum + Einzelreflexion | Reflexionsfragen, Tafelbild |

---

## 4. Zeitplan

| Block | Inhalt | Richtzeit | Begründung |
|---|---|---|---|
| **Tutorial** | XCA kennenlernen (Schritte 0.1–0.7), Werkbank-Stationen A und B, Betriebsaufnahme (0.8) | **90 min** | Erstkontakt mit XCA; bei Vorkenntnissen 40 min |
| **Einführung** | Spielziel, zwei Arbeitsplätze, Netzvertrauen | **5 min** | |
| **Spiel** | vier Runden zu je 12 min, je etwa 5 min Abrechnung | **68 min** | pro Runde rund drei Anträge und sechs Verbindungsanfragen je Team; die Abrechnung ist der Lernmoment und braucht Zeit für eine Leitfrage |
| **Nachbereitung** | Reflexion, Übertragung auf die Web-PKI | **17 min** | kürzer, weil die vier Abrechnungen einen Teil der Reflexion leisten |
| **Puffer** | | **0 min** | Die Werkbank-Stationen haben den Puffer aufgebraucht. Wird es eng: Schritt 0.7 des Tutorials vorführen statt bearbeiten lassen, oder – empfohlen – auf zwei Termine verteilen (siehe unten). |
| **Gesamt** | | **180 min** | vier Unterrichtsstunden |

Empfohlen ist die Verteilung auf zwei Termine von je 90 Minuten (Termin 1: Tutorial; Termin 2: Einführung, Spiel, Nachbereitung): Die Firmen und ihre Zertifizierungsstellen bleiben im Spiel gespeichert, solange die Lehrkraft kein neues Spiel anlegt, und die Lernenden behalten ihre XCA-Datenbank.

---

## 5. Material

| Material | Für wen | Form |
|---|---|---|
| Tutorial | Lernende | im Spiel ([`Tutorial.md`](Tutorial.md) ist die Inhaltsquelle) |
| Dienstanweisungen, Vorgänge, Hinweise, Abrechnung | Lernende | im Spiel ([`../spiel/Katalog.md`](../spiel/Katalog.md)) |
| Referenzkarte | Lernende | Papier, eine Seite ([`Referenzkarte.md`](Referenzkarte.md)) |
| Ablaufplan, Reflexionsfragen, Beobachtungsbogen | Lehrkraft | [`Lehrer-Ablaufplan.md`](Lehrer-Ablaufplan.md) |

Es gibt keine Arbeitsblätter auf Papier. Aufgaben, Hilfen und Rückmeldungen liefert das Spiel.

---

## 6. Thematische Einführung für die Lehrkraft (Kurzfassung)

Eine **Public-Key-Infrastruktur** schafft Vertrauen in öffentliche Schlüssel: Eine Zertifizierungsstelle (CA) bestätigt mit ihrer Signatur, dass ein öffentlicher Schlüssel zu einem Namen gehört. Vertrauen wird über **Zertifikatsketten** von einem Kundenzertifikat über eine oder mehrere Sub-CAs bis zu einem als vertrauenswürdig hinterlegten **Root-Zertifikat** geführt. **Erweiterungen** im Zertifikat legen fest, wofür es benutzt werden darf und ob sein Inhaber selbst Zertifikate ausstellen darf. Wird ein Schlüssel gestohlen oder ein Zertifikat fehlerhaft ausgestellt, muss es über eine **Sperrliste (CRL)** widerrufen werden. Die Sicherheit des Ganzen hängt an zwei Stellen: an der Sorgfalt der CA beim Ausstellen und an der Sorgfalt derer, die ein Zertifikat prüfen, bevor sie ihm vertrauen. Die Lernsituation lässt die Lernenden beide Seiten einnehmen.

**Quellen / weiterführend:**
- XCA – Dokumentation und Handbuch: <https://hohnstaedt.de/xca/>
- KMK-Rahmenlehrplan Fachinformatiker/-in (2020): <https://www.kmk.org/> (Dokument „Fachinformatiker")
- Grundlagen X.509/PKI: RFC 5280 (Internet X.509 Public Key Infrastructure Certificate and CRL Profile)

> *Hinweis:* XCA-Menüpfade sind vor dem Einsatz an XCA 2.9.0 zu prüfen; einzelne Bezeichnungen können abweichen.
