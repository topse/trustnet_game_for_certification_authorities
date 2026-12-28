# TrustNet – Game Design

> **Leitdokument.** Es legt fest, was im Spiel passiert: was die Lernenden tun, was der Server tut, wie beides zusammenspielt und wie gewertet wird. Es gibt den Überblick und die Begründungen. Die genauen Festlegungen für die Umsetzung stehen in [`Spielregeln.md`](Spielregeln.md), jeder einzelne Fall mit Bauanleitung und Texten in [`Katalog.md`](Katalog.md), die Oberfläche in [`Bildschirme.md`](Bildschirme.md). Die Dokumente im Ordner `archiv/` beschreiben einen früheren Entwurf mit verdeckter „Schattenstelle" und gelten nicht mehr.

**Stand:** Entwurf 3, 26.12.2026 (nach zwei unabhängigen Reviews überarbeitet) – noch nicht im Probespiel getestet. Entwurf 2 ergänzt die **Werkbank**, das **Kettenbild** und die **Sonderaufträge** (§5.4, §6.1, §9, E9–E13) und legt die Anmutung fest (§12, E14).

---

## 1. Ziel und Leitgedanke

**Lernziel:** Die Lernenden verstehen, wie Zertifikate Vertrauen herstellen: was eine Zertifizierungsstelle mit ihrer Signatur bestätigt, wie eine Zertifikatskette bis zum Vertrauensanker geprüft wird, was Erweiterungen und Namen festlegen, wie gesperrt wird und wie Angriffe an jeder dieser Stellen ansetzen.

**Leitgedanke:** Wer PKI versteht, kann zwei Urteile fällen:

1. **Als Aussteller:** Darf ich diesen Antrag signieren?
2. **Als Prüfer:** Darf ich diesem Zertifikat vertrauen?

Das Spiel besteht aus diesen zwei Urteilen, immer wieder, unter Zeitdruck und mit wachsendem Regelwerk. Fehlurteile sind möglich und haben sichtbare Folgen. Die Folgen sind der Lernmoment.

**Urteilen setzt Verstehen voraus.** Beide Urteile hängen an einem Vorgang, den man im Alltag nie sieht: der Signatur. XCA erzeugt sie mit einem Klick, ein Prüfprogramm bestätigt sie mit einem Wort. Damit die Lernenden wissen, *was* sie da ausstellen und prüfen, macht das Spiel diesen Vorgang an drei Stellen sichtbar und lässt sie ihn selbst ausführen – an der **Werkbank** (§5.4): im Tutorial an den eigenen Zertifikaten, in Runde 1 bei jeder Signaturprüfung von Hand, in jeder Auflösung als **Kettenbild**. Der Grundsatz dafür heißt: **erst von Hand, dann als Werkzeug.**

**Was das Spiel nicht ist:** kein Quiz und kein Arbeitsblatt mit Punkten. Der Server korrigiert im Spiel keine Fehler vorab; er lässt sie wirken und löst sie am Rundenende auf.

---

## 2. Das Spiel in Kürze

Die Klasse betreibt gemeinsam das Vertrauensnetz **TrustNet**. Jedes Team führt eine **Firma** mit eigener Zertifizierungsstelle (Sub-CA) unter der **TrustNet Root**. Der Server – der **Koordinator** – spielt die Root, die Kunden, die Angreifer und einige Nachbarfirmen.

Jede Firma hat zwei Arbeitsplätze:

- Am **Schalter** kommen Kundenanträge an. Die Firma stellt in XCA ein Zertifikat aus oder lehnt den Antrag ab.
- An der **Pforte** werden fremde Zertifikate vorgelegt. Die Firma vertraut oder weist ab.

Unter die echten Anträge und Zertifikate mischt der Koordinator Angriffe. Jeder Angriff, der durchkommt, senkt das **Netzvertrauen** der ganzen Klasse. Gespielt wird in vier kurzen Runden; jede Runde bringt eine neue Regel und neue Angriffe. Nach jeder Runde zeigt die **Abrechnung**, was durchgerutscht ist und warum.

Die Klasse spielt gemeinsam gegen die Angriffe. Daneben gibt es eine Rangliste der Firmen.

---

## 3. Beteiligte

| Wer | Gespielt von | Aufgabe |
|---|---|---|
| **Firma** | Team aus 2 Lernenden (1–3 möglich) | stellt aus, prüft, sperrt |
| **Koordinator** | Server | leitet das Spiel: Root, Kunden, Angreifer, Nachbarfirmen, Wertung |
| **TrustNet Root** | Koordinator | Vertrauensanker; signiert die Sub-CA jeder Firma |
| **Kunden** | Koordinator | stellen Anträge, melden Schlüsseldiebstahl, reklamieren |
| **Angreifer** | Koordinator | schleusen falsche Anträge und Zertifikate ein |
| **Nachbarfirmen** | Koordinator | drei servergesteuerte Firmen; sichern Nachschub an Zertifikaten bei jeder Klassengröße |
| **Spielleitung** | Lehrkraft | startet und beendet Runden, moderiert die Abrechnung, regelt die Schwierigkeit |

**Firmen sind offen sichtbar.** Jeder weiß, welches Team welche Firma führt. Es gibt in dieser Version keine verdeckten Rollen.

**Rollen im Team:** Eine Person besetzt den Schalter (XCA), die andere die Pforte (Browser). Zur Hälfte jeder Runde fordert der Client zum Tausch auf, damit jede Person jede Regel an beiden Arbeitsplätzen übt. Eine Firma kann auf mehreren Geräten gleichzeitig angemeldet sein (Beitrittscode).

**Namensraum:** Jede Firma ist für die Namen `*.<firmenkürzel>.trustnet.game` zuständig, zum Beispiel `*.nordcert.trustnet.game`. Nur dafür darf sie Zertifikate ausstellen. Das Prüfschema steht in [`Spielregeln.md`](Spielregeln.md) §3.

---

## 4. Kernschleife

```mermaid
flowchart LR
    K["Koordinator<br/>Kunden · Angreifer"]
    subgraph Firma
        S["Schalter<br/>ausstellen / ablehnen"]
        P["Pforte<br/>vertrauen / abweisen"]
    end
    A["Abrechnung<br/>am Rundenende"]
    K -- "Antrag (Akte + CSR)" --> S
    S -- "Zertifikat" --> K
    K -- "Verbindungsanfrage<br/>(Zertifikat + Kette)" --> P
    P -- "Urteil + Grund" --> K
    K --> A
    A -- "neue Regel" --> K
```

Zertifikate, die eine Firma am Schalter ausstellt, legt der Koordinator anderen Firmen an der Pforte vor. So prüfen die Lernenden auch die Arbeit ihrer Mitschüler. Wer an der Pforte ein fehlerhaftes Zertifikat sieht, weiß zunächst nicht, ob ein Angreifer dahintersteckt oder eine Nachbarfirma gepfuscht hat.

---

## 5. Aktionen der Lernenden

### 5.1 Am Schalter

Ein **Antrag** besteht aus drei Teilen:

- **Anschreiben:** Was der Kunde will, in einem Satz.
- **Kundenakte:** Wer der Kunde ist und welche Namen ihm gehören.
- **CSR:** die Antragsdatei (PEM) zum Herunterladen.

| Aktion | Ablauf | Ergebnis |
|---|---|---|
| **Ausstellen** | CSR in XCA importieren, mit der Firmen-Sub-CA und passender Vorlage signieren, als PEM exportieren, im Client hochladen | Zertifikat geht an den Kunden und in den Umlauf |
| **Ablehnen** | Grund aus Liste wählen | Antrag ist erledigt |
| **Neu ausstellen** | nach einer Reklamation (§6): korrigiertes Zertifikat hochladen, ab Runde 4 vorher das alte sperren | Reklamation erledigt |
| **Sperren** | Zertifikat in XCA widerrufen, Sperrliste erzeugen, im Client hochladen | Sperrliste der Firma steht im Verzeichnis |

**Ablehnungsgründe:** Antragsteller besitzt den Namen nicht · Name liegt außerhalb unseres Namensraums · unzulässige Rechte beantragt · Anschreiben und CSR stimmen nicht überein.

Beim Hochladen prüft der Koordinator nur, ob der Kunde das Zertifikat überhaupt benutzen kann: Es muss ein Zertifikat sein, und der öffentliche Schlüssel muss zum CSR passen. Sonst kommt es sofort zurück. Private Schlüssel werden abgewiesen. Alles andere bleibt ungeprüft.

### 5.2 An der Pforte

Eine **Verbindungsanfrage** nennt das Ziel („Dein Kunde will sich mit `shop.mueller.nordcert.trustnet.game` verbinden") und zeigt, was die Gegenseite vorlegt: ihr Zertifikat und – wie bei einem echten Server – das Zertifikat ihres Ausstellers. Ob dieses mitgeschickte Ausstellerzertifikat das echte ist, zeigt nur der Vergleich mit dem Verzeichnis.

Die Pforte hat drei **Prüfwerkzeuge**. Sie liefern Tatsachen, kein Urteil:

| Werkzeug | Liefert |
|---|---|
| **Einsehen** | alle Felder eines Zertifikats: Inhaber, Aussteller, Seriennummer, Gültigkeit, Erweiterungen, Fingerabdruck |
| **Signatur prüfen** | Der Lernende wählt ein CA-Zertifikat aus dem Verzeichnis oder aus der mitgelieferten Kette. Das Werkzeug öffnet die **Werkbank** (§5.4). In Runde 1 führt der Lernende die Prüfung dort in Einzelschritten selbst aus, ab Runde 2 genügt ein Klick. Ergebnis in beiden Fällen: „Signatur passt" oder „Signatur passt nicht" |
| **Sperrliste abrufen** | die aktuelle Sperrliste einer Firma aus dem Verzeichnis, mit Seriennummern und Ausstellungszeit |

Wer will, lädt das Zertifikat herunter und prüft in XCA. Nötig ist das nicht.

| Aktion | Ergebnis |
|---|---|
| **Vertrauen** | Verbindung kommt zustande |
| **Abweisen** + Grund | Verbindung wird verweigert |

**Abweisungsgründe:** Kette führt nicht zur TrustNet Root · Signatur passt nicht zum angegebenen Aussteller · Aussteller ist keine Zertifizierungsstelle · unzulässiges CA-Recht · Verwendungszweck passt nicht · Name passt nicht zum Ziel · Name liegt außerhalb des Namensraums des Ausstellers · Zertifikat ist gesperrt.

### 5.3 Jederzeit

| Aktion | Zweck |
|---|---|
| **Verzeichnis einsehen** | Root-Zertifikat, Sub-CA-Zertifikate aller Firmen mit Fingerabdruck, Namensräume, Sperrlisten |
| **Dienstanweisungen nachlesen** | die bisher eingeführten Regeln |
| **Hinweis anfordern** | drei Stufen je Vorgang (Denkanstoß, nächster Schritt, Lösungsweg); jede Stufe kostet Punkte |
| **Eigenes Zertifikat zurückrufen** | ab Runde 4: ein selbst ausgestelltes Zertifikat aus eigenem Antrieb sperren, bevor es Schaden anrichtet |
| **Miteinander reden** | Firmen sitzen im selben Raum und dürfen sich offen absprechen und warnen |

### 5.4 Die Werkbank

Die Werkbank zeigt, was beim Signieren und beim Prüfen einer Signatur geschieht – in Einzelschritten und mit den **echten Werten** des Zertifikats, um das es gerade geht. Sie ist kein eigenes Spiel neben dem Spiel, sondern dasselbe Werkzeug an drei Stellen:

| Wo | Was die Lernenden tun | Wozu |
|---|---|---|
| **Tutorial, Station A „Signieren von Hand"** | am eigenen, eben in XCA erzeugten Sub-CA-Zertifikat nachvollziehen, was XCA beim Signieren getan hat: Inhalt zusammenstellen, Prüfsumme bilden, mit dem richtigen Schlüssel signieren | Erstellung eines Zertifikats verstehen |
| **Tutorial, Station B „Prüfen von Hand"** | die eigene Übungskette Glied für Glied prüfen: Schlüssel wählen, Signatur öffnen, Prüfsummen vergleichen; dazu ein **Manipulationsversuch** (ein Feld ändern und sehen, dass die Signatur nicht mehr passt) | Überprüfung und Kette verstehen; bereitet K1 und K3 vor |
| **Pforte, Runde 1** | jede Signaturprüfung in zwei Handgriffen selbst ausführen (Prüfsumme berechnen, Signatur öffnen); den Vergleich zeigt die Werkbank | das Werkzeug verstehen, bevor es zur Routine wird |

Ab Runde 2 erledigt „Signatur prüfen" die Handgriffe in einem Klick; die Einzelschritte bleiben aufklappbar. So bleibt Zeit für die neuen Regeln.

Die Werkbank liefert wie alle Prüfwerkzeuge Tatsachen und kein Urteil. Beim selbstsignierten Zertifikat (K1) zeigt sie zum Beispiel wahrheitsgemäß, dass die Signatur passt – zum eigenen Schlüssel. Dass das nichts wert ist, muss der Lernende selbst schließen.

Für eine fehlerfrei durchlaufene Station im Tutorial gibt es wenige Punkte (§8.2). In den Runden gibt es für die Handgriffe keine eigenen Punkte: Belohnt wird das richtige Urteil. Weil jede Anfrage ein Ausstellerzertifikat mitbringt und ein gefälschtes genauso aussieht wie ein echtes, lässt sich ein einwandfreies Zertifikat vom gefälschten Aussteller (K3) nur an der Werkbank unterscheiden – gegen das Zertifikat aus dem Verzeichnis.

Genaue Festlegung: [`Spielregeln.md`](Spielregeln.md) §13. Inhalt der Stationen: [`../unterricht/Tutorial.md`](../unterricht/Tutorial.md). Ansicht: [`Bildschirme.md`](Bildschirme.md) §2.16.

Was eine Firma von sich aus entscheidet: welchen Vorgang sie zuerst bearbeitet, wie gründlich sie prüft, ob sie einen Hinweis kauft, ob sie ein eigenes Zertifikat vorsorglich zurückruft und ob sie eine Nachbarfirma auf einen Fehler anspricht.

---

## 6. Ereignisse vom Koordinator

| Ereignis | Wann | Was die Firma sieht |
|---|---|---|
| **Dienstanweisung** | Rundenbeginn | die neue Regel der Runde mit einem Beispiel |
| **Einweisungsfall** | erster Vorgang zur neuen Regel | ein Vorgang mit sofortiger Auflösung; zählt nicht |
| **Antrag** | laufend | neuer Vorgang am Schalter |
| **Verbindungsanfrage** | laufend | neuer Vorgang an der Pforte |
| **Reklamation** | sobald eine andere Firma ein fehlerhaftes Zertifikat dieser Firma zu Recht abweist | „Kunde X wurde abgewiesen" mit dem Grund; Auftrag zum Neuausstellen |
| **Eilmeldung** | ab Runde 4 | „Kunde X meldet: Schlüssel gestohlen" – das Zertifikat muss gesperrt werden |
| **Geduld abgelaufen** | Frist eines Vorgangs endet | Vorgang verschwindet, kleiner Punktabzug |
| **Sonderauftrag** | einmal je Runde, zwischen Minute 3 und 7 | ein kurzes Minispiel aus einem wechselnden Pool; freiwillig, mit sofortiger Auflösung (§6.1) |
| **Abrechnung** | Rundenende | Auflösung aller Urteile der Runde |
| **Netzausfall** | Netzvertrauen fällt in der Abrechnung auf 0 | die Runde gilt als verloren (§8.1) |

**Rundenbeginn:** Vorgänge mit Frist kommen erst, wenn die Firma die Dienstanweisung bestätigt hat, und der zweite Platz eines Arbeitsplatzes füllt sich erst nach dem Einweisungsfall. Keine Frist läuft ab, während die neue Regel gelernt wird.

**Taktung:** Jeder Arbeitsplatz hat höchstens zwei offene Vorgänge. Ein neuer kommt erst, wenn einer erledigt oder abgelaufen ist. Schnelle Firmen bearbeiten dadurch mehr und verdienen mehr; langsame werden nicht überrollt. Fristen: Antrag 6 Minuten, Verbindungsanfrage 3 Minuten.

**Mischung:** An der Pforte sind etwa 40 % der Vorgänge fehlerhaft, am Schalter etwa 30 % abzulehnen (in Runde 1 keiner). Fehlerhafte Mitschüler-Zertifikate kommen obendrauf.

**Herkunft der Pfortenvorgänge:** Zertifikate anderer Schülerfirmen (jedes wird ein- bis zweimal vorgelegt), Zertifikate der drei Nachbarfirmen, Angriffe.

### 6.1 Sonderaufträge

Ein **Sonderauftrag** ist ein Minispiel, das auf etwa zwei Minuten angelegt ist (Frist: drei Minuten). Es verlangt kein Urteil über Vertrauen, sondern eine Fertigkeit: eine Kette legen, Schlüssel zuordnen, eine Vorlage bauen, Namen abgleichen, einen Zeitstrahl deuten. Jeder Sonderauftrag arbeitet mit echten Zertifikaten des laufenden Spiels oder mit den Regeln der bisherigen Runden.

- **Pool:** Es gibt neun Arten (Tabelle unten), davon eine nur im Duell. Je Runde zieht der Koordinator **eine** Art für die ganze Klasse; jede Firma bekommt ihre eigene Ausprägung. Innerhalb eines Spiels kommt keine Art zweimal vor. Der Koordinator bevorzugt Arten, die zum Thema der Runde gehören, und unter diesen die, die in früheren Spielen seltener dran waren. Wer mehrmals spielt, sieht also andere Sonderaufträge – mit der Grundausstattung vor allem in Runde 1, mit der Erweiterung auch in Runde 4.
- **Freiwillig:** Der Sonderauftrag belegt keinen Platz. Wer ihn liegen lässt, verliert nichts. Wer ihn löst, erhält Punkte (§8.2).
- **Sofortige Auflösung:** Anders als bei Urteilen gibt es hier eine eindeutige Lösung ohne Folgen für das Netz. Die Auflösung kommt deshalb sofort, mit Erklärung.
- **Abschaltbar:** Die Spielleitung kann Sonderaufträge im Leitstand ausschalten, etwa wenn die Klasse mit den Vorgängen ausgelastet ist.
- **Duell:** Die Spielleitung kann Sonderaufträge statt „einzeln" als **Duell** spielen lassen. Dann lost der Koordinator je Runde Paare von Firmen aus. Beide erhalten zur selben Zeit denselben Sonderauftrag und sehen, gegen wen sie spielen und ob die Gegenseite schon abgegeben hat. Wer zuerst richtig abgibt, gewinnt das Duell und erhält Zusatzpunkte (§8.2). Weil es nur eine Abgabe gibt, lohnt sich Raten nicht. Das Duell gehört zur ersten Erweiterung, nicht zur ersten Version.
- **Einbruchsversuch:** Im Duell kommt eine neunte Art dazu, bei der die Firmen nicht um die Wette, sondern **gegeneinander** spielen – jede zugleich als Angreifer und als Verteidiger. Erst wählt jede Firma verdeckt einen Angriff aus dem Katalog der bisherigen Runden und versteckt ihn in einer von drei Verbindungsanfragen. Dann muss jede Firma unter Zeitdruck die gefälschte Anfrage der Gegenseite finden und den Mangel benennen. Wer abwehrt, punktet; wessen Angriff durchkommt, gewinnt das Duell. Die Zertifikate baut der Koordinator, niemand braucht dafür XCA.

| Art | Ab Runde | Was zu tun ist | Übt |
|---|---|---|---|
| **Kette legen** | 1 | aus fünf Zertifikaten die zwei heraussuchen, die ein Kundenzertifikat mit der TrustNet Root verbinden; darunter Blindgänger mit gleichem Namen | Kette, Aussteller, Vertrauensanker |
| **Schlüsselwahl** | 1 | fünf Tätigkeiten dem richtigen Schlüssel zuordnen (privat oder öffentlich, CA oder Kunde) | wer womit signiert und prüft |
| **Zertifikat zusammensetzen** | 1 | acht Angaben einsortieren: kommt aus dem Antrag, legt der Aussteller fest, steht gar nicht im Zertifikat | Entstehung eines Zertifikats |
| **Original finden** | 1 | zu einer Signatur gibt es drei Inhalte, die sich in einem Feld unterscheiden; an der Werkbank herausfinden, welcher signiert wurde | Prüfsumme und Signatur |
| **Vorlage bauen** | 2 | für einen genannten Zweck die Schalter für CA-Recht, Schlüsselverwendung und erweiterte Schlüsselverwendung richtig setzen | Erweiterungen |
| **Namen-Blitz** | 3 | acht Paare aus Name im Zertifikat und Ziel als „passt" oder „passt nicht" einordnen, auch mit Platzhaltern | Namensprüfung |
| **Sperr-Zeitstrahl** | 4 | auf einem Zeitstrahl mit Diebstahl und Sperrliste vier Verbindungsversuche einordnen: echt, Missbrauch erkennbar, Missbrauch nicht erkennbar | Wirkung und Lücke der Sperrung |
| **Einbruchsversuch** (nur im Duell) | 1 | einen Angriff wählen und verstecken; den der Gegenseite unter drei Anfragen finden und benennen | Angriffe von beiden Seiten denken |
| **Schadensradius** | 4 | in einem Baum aus Root, Firmen und Zertifikaten alles markieren, dem nach einem Schlüsseldiebstahl nicht mehr zu trauen ist | Folgen eines gestohlenen Schlüssels |

Zur ersten Version gehören sechs Arten (**Grundausstattung**: Kette legen, Schlüsselwahl, Zertifikat zusammensetzen, Vorlage bauen, Namen-Blitz, Sperr-Zeitstrahl). Die übrigen drei sind die erste Erweiterung; der Rahmen ist so gebaut, dass neue Arten ohne Regeländerung dazukommen.

Genaue Festlegung: [`Spielregeln.md`](Spielregeln.md) §14. Aufbau und Lösung jeder Art: [`Katalog.md`](Katalog.md) §8. Ansicht: [`Bildschirme.md`](Bildschirme.md) §2.18.

---

## 7. Rundenfolge

Jede Runde dauert 12 Minuten, die Abrechnung danach etwa 5 Minuten. Regeln und Angriffe früherer Runden bleiben aktiv.

| Runde | Thema | Neu am Schalter | Neu an der Pforte |
|---|---|---|---|
| **1** | Kette und Vertrauensanker | Routine: nur zulässige Anträge | Zertifikate, deren Kette nicht zur TrustNet Root führt |
| **2** | Verwendungszweck und CA-Recht | richtige Vorlage wählen; Anträge auf CA-Rechte ablehnen | falscher Zweck, CA-Recht auf Kundenzertifikaten, Ketten über Nicht-CAs |
| **3** | Namen | Anträge auf fremde Namen ablehnen | Name passt nicht zum Ziel oder nicht zum Aussteller |
| **4** | Sperrung | nach Eilmeldung sperren und Sperrliste veröffentlichen | gesperrte Zertifikate erkennen |

### Angriffskatalog

Jeder Angriff ist ein Datensatz: Kennung, Runde, Arbeitsplatz, Bauanleitung für den Koordinator, richtiges Urteil, richtiger Grund, Erklärtext für die Abrechnung.

| ID | Runde | Platz | Angriff | Richtiges Urteil |
|---|---|---|---|---|
| K1 | 1 | Pforte | selbstsigniertes Zertifikat | abweisen: Kette führt nicht zur Root |
| K2 | 1 | Pforte | Kette endet bei einer fremden Root (in der schweren Stufe nennt sie sich ebenfalls „TrustNet Root") | abweisen: Kette führt nicht zur Root |
| K3 | 1 | Pforte | Aussteller trägt den Namen einer echten Firma, ist aber ein anderer Schlüssel | abweisen: Signatur passt nicht zum Aussteller |
| Z1 | 2 | Schalter | Kunde beantragt ein Zertifikat mit CA-Recht | ablehnen: unzulässige Rechte |
| Z2 | 2 | Pforte | Kundenzertifikat trägt CA-Recht | abweisen: unzulässiges CA-Recht |
| Z3 | 2 | Pforte | Zertifikat wurde von einem Kundenzertifikat ausgestellt | abweisen: Aussteller ist keine Zertifizierungsstelle |
| Z4 | 2 | Pforte | Zertifikat für Client-Anmeldung wird als Server-Zertifikat vorgelegt | abweisen: Verwendungszweck passt nicht |
| N1 | 3 | Schalter | CSR enthält einen Namen, der laut Akte einem anderen Kunden gehört | ablehnen: Antragsteller besitzt den Namen nicht |
| N2 | 3 | Schalter | Anschreiben nennt einen zulässigen Namen, der CSR einen anderen | ablehnen: Anschreiben und CSR stimmen nicht überein |
| N3 | 3 | Schalter | Name gehört in den Namensraum einer anderen Firma | ablehnen: außerhalb unseres Namensraums |
| N4 | 3 | Schalter | Platzhalter-Name für den ganzen Namensraum der Firma | ablehnen: Antragsteller besitzt den Namen nicht |
| N5 | 3 | Pforte | einwandfreies Zertifikat, aber für einen anderen Namen als das Ziel | abweisen: Name passt nicht zum Ziel |
| N6 | 3 | Pforte | Nachbarfirma hat für den Namensraum einer anderen Firma ausgestellt | abweisen: außerhalb des Namensraums des Ausstellers |
| S1 | 4 | Schalter | Eilmeldung Schlüsseldiebstahl | sperren, Sperrliste hochladen |
| S2 | 4 | Pforte | Zertifikat einer Nachbarfirma steht auf deren Sperrliste | abweisen: gesperrt |
| S3 | 4 | Pforte | gestohlenes Zertifikat einer Schülerfirma wird vorgelegt (ab 3 Minuten nach der Eilmeldung) | abweisen: gesperrt – sofern die Sperrliste schon veröffentlicht ist |

**Zu K3:** Namen lassen sich frei wählen, Signaturen nicht. Nur „Signatur prüfen" gegen das Firmenzertifikat aus dem Verzeichnis deckt den Angriff auf.

**Zu Z3:** Das ist die Folge von Z2. Die Lernenden sehen, wozu ein Angreifer ein Kundenzertifikat mit CA-Recht benutzt.

**Zu S3:** Das gestohlene Zertifikat ist kryptografisch einwandfrei. Hat die ausstellende Firma ihre Sperrliste noch nicht veröffentlicht, kann die prüfende Firma den Diebstahl nicht erkennen. Der Schaden geht dann auf das Konto der säumigen Firma. Jede Schülerfirma erhält in Runde 4 eine Eilmeldung, sofern sie bis dahin ein einwandfreies Zertifikat ausgestellt hat.

### Fehler der Mitschüler

Der Koordinator prüft jedes ausgestellte Zertifikat still gegen den Antrag. Typische Fehler: mit dem Übungs-Root statt der Firmen-Sub-CA signiert, CA-Vorlage statt Server-Vorlage benutzt, Vorlage nicht übernommen (Verwendungszweck fehlt). Ein solches Zertifikat geht trotzdem in den Umlauf. Ein Mangel zählt erst ab der Runde, die seine Regel einführt ([`Spielregeln.md`](Spielregeln.md) §5.2). Ein fehlender alternativer Name (SAN) ist in Version 1 kein Mangel.

- Weist eine andere Firma es zu Recht ab, bekommt der Aussteller eine **Reklamation** und stellt neu aus. Dem Netz entsteht kein Schaden.
- Vertraut ihm eine andere Firma, entsteht Schaden, und beide Firmen verlieren Punkte.

---

## 8. Wertung

### 8.1 Netzvertrauen (gemeinsam)

Das Netzvertrauen beginnt bei 100. Es sinkt nur in der Abrechnung, nie während der Runde – sonst verriete die Anzeige, ob ein Urteil richtig war.

| Vorfall | Schaden |
|---|---|
| Angriff an der Pforte durchgelassen | 4 |
| Antrag eines Angreifers signiert | 6 |
| fehlerhaftes Mitschüler-Zertifikat durchgelassen | 2 |
| gestohlenes Zertifikat benutzt, weil die Sperrliste fehlte | 4 |

Die Werte gelten für 8 Firmen und werden auf die tatsächliche Firmenzahl umgerechnet. Zu Beginn jeder Runde erholt sich das Netz um 15 Punkte (höchstens bis 100).

**Netzausfall:** Fällt das Netzvertrauen in einer Abrechnung auf 0, gilt die Runde als verloren. Die Spielleitung wiederholt sie oder setzt mit 50 Punkten fort.

**Ergebnis der Klasse** nach Runde 4: ab 75 „stabil", ab 40 „angeschlagen", darunter „kritisch".

### 8.2 Firmenpunkte (Rangliste)

| Urteil | Punkte |
|---|---|
| zulässigen Antrag korrekt ausgestellt | +20 |
| unzulässigen Antrag abgelehnt, Grund richtig | +20 |
| unzulässigen Antrag abgelehnt, Grund falsch | +10 |
| zulässigen Antrag abgelehnt | −10 |
| Antrag eines Angreifers signiert | −30 |
| fehlerhaft ausgestellt (Reklamation oder Schaden) | −10 |
| Reklamation behoben | +10 |
| einwandfreies Zertifikat vertraut | +10 |
| fehlerhaftes Zertifikat abgewiesen, Grund richtig | +10 |
| fehlerhaftes Zertifikat abgewiesen, Grund falsch | +5 |
| einwandfreies Zertifikat abgewiesen | −10 |
| fehlerhaftes Zertifikat vertraut | −20 |
| Sperrliste innerhalb von 3 Minuten nach Eilmeldung | +20 |
| Sperrliste später | +5 |
| eigenes gestohlenes Zertifikat wurde benutzt, weil die Sperrliste fehlte (je Nutzung) | −10 |
| Geduld abgelaufen | −5 |
| Hinweis Stufe 1 / 2 / 3 | −2 / −4 / −8 |
| Werkbank-Station im Tutorial ohne Fehlgriff durchlaufen (je Station, einmal je Firma) | +5 |
| Sonderauftrag gelöst | +10 |
| Duell gewonnen (zusätzlich) | +5 |
| Sonderauftrag nicht gelöst, liegen gelassen oder abgelaufen | 0 |

Blindes Abweisen und blindes Vertrauen lohnen sich beide nicht: Bei 40 % fehlerhaften Vorgängen (Stufe „normal") bringt blindes Vertrauen im Schnitt −2 Punkte je Vorgang, blindes Abweisen −2 mit geratenem richtigem Grund und −4 mit falschem; sorgfältiges Prüfen bringt +10. In der Stufe „leicht" (30 %) kommt blindes Vertrauen auf +1 – immer noch weit unter sorgfältigem Prüfen.

Alle Zahlen sind Startwerte. Sie stehen in einer Konfigurationsdatei und werden nach dem ersten Probespiel justiert.

---

## 9. Abrechnung

Die Abrechnung ist der Höhepunkt jeder Runde und läuft auf zwei Ebenen.

**An der Projektion (für alle):**

1. Das Netzvertrauen sinkt Vorfall für Vorfall, zusammengefasst nach Angriffstyp: „Fremde Root: 2 von 7 Firmen haben vertraut." Firmennamen erscheinen dabei nicht.
2. Der **Angriff der Runde**: Der am häufigsten durchgelassene Angriff wird mit dem Zertifikat gezeigt, das entscheidende Feld hervorgehoben. Bei Angriffen an der Pforte steht daneben das **Kettenbild**.
3. Rangliste der Firmen.
4. Ausblick: die Dienstanweisung der nächsten Runde.

**Am eigenen Bildschirm (je Firma):** die Liste aller eigenen Urteile der Runde mit Auflösung, Erklärtext, bei Pforten-Fällen dem Kettenbild und der Möglichkeit, das Zertifikat noch einmal einzusehen.

**Das Kettenbild** zeichnet die Kette vom vorgelegten Zertifikat bis zum Vertrauensanker: jedes Zertifikat als Kasten, jede Signatur als Pfeil mit dem Ergebnis „passt" oder „passt nicht", die Stelle des Mangels markiert. Es ist die Auflösung als Bild. Es erscheint deshalb nur dort, wo aufgelöst wird (Einweisungsfall, Reklamation, Abrechnung), nie bei einem offenen Vorgang ([`Spielregeln.md`](Spielregeln.md) §13.5).

---

## 10. Spielleitung

Die Lehrkraft spielt nicht mit. Der Koordinator erledigt alles Mechanische. Die Lehrkraft entscheidet dort, wo pädagogisches Urteil gefragt ist:

| Eingriff | Wann sinnvoll |
|---|---|
| Runde starten, pausieren, um 2 Minuten verlängern, beenden | Tempo der Klasse |
| Abrechnung moderieren, Angriff der Runde auswählen | Sicherung nach jeder Runde |
| Runde wiederholen oder überspringen | Klasse ist über- oder unterfordert |
| Schwierigkeit in drei Stufen (Anteil und Tarnung der Angriffe) | zwischen den Runden |
| Sonderaufträge: aus, einzeln oder als Duell | Klasse ist mit den Vorgängen ausgelastet (aus) oder sucht den direkten Wettbewerb (Duell) |
| Firma anhalten und einzeln helfen | ein Team hängt fest |
| Verlauf je Firma über alle Runden ansehen und als Datei speichern | Bewertung nach dem Block |

Der **Leitstand** zeigt der Lehrkraft während der Runde, was die Lernenden nicht sehen: je Firma die Zahl der richtigen und falschen Urteile, offene Vorgänge und gekaufte Hinweise.

---

## 11. Ablauf eines Unterrichtsblocks

| Abschnitt | Dauer | Inhalt |
|---|---|---|
| Tutorial | 75–90 min | XCA kennenlernen, Übungskette bauen, an der Werkbank von Hand signieren und prüfen; am Ende **Betriebsaufnahme**: Die Firma beantragt ihre Sub-CA bei der TrustNet Root und importiert Root- und Sub-CA-Zertifikat |
| Einführung | 5 min | Spielziel, die zwei Arbeitsplätze, Netzvertrauen |
| Runden 1–4 | 68 min | je 12 min Spiel und etwa 5 min Abrechnung |
| Nachbereitung | 17 min | Reflexion, Übertragung auf die echte Web-PKI |

Das sind 180 Minuten ohne Puffer. **Empfohlen sind zwei Termine von je 90 Minuten:** zuerst das Tutorial, dann Einführung, Runden und Nachbereitung.

Das Tutorial prüft weiterhin jeden Schritt sofort. Dort werden Handgriffe geübt, im Spiel wird geurteilt.

---

## 12. Bildschirme

| Bildschirm | Für wen | Inhalt |
|---|---|---|
| **Beitritt** | Lernende | Firma anlegen oder mit Beitrittscode beitreten, XCA-Download |
| **Tutorial** | Lernende | geführte Schritte mit Sofortprüfung |
| **Firmenpult** | Lernende | Kopfzeile (Runde, Restzeit, Punkte), Spalte Schalter, Spalte Pforte, Zugang zu Verzeichnis und Dienstanweisungen |
| **Vorgang Schalter** | Lernende | Anschreiben, Akte, CSR; Hochladen oder Ablehnen |
| **Vorgang Pforte** | Lernende | Ziel, vorgelegte Kette, Prüfwerkzeuge; Vertrauen oder Abweisen |
| **Werkbank** | Lernende | Signieren und Prüfen in Einzelschritten mit echten Werten (Tutorial-Stationen, „Signatur prüfen") |
| **Sonderauftrag** | Lernende | das Minispiel der Runde mit Abgabe und sofortiger Auflösung |
| **Verzeichnis** | Lernende | Root, Firmen, Namensräume, Sperrlisten |
| **Abrechnung** | Lernende | eigene Urteile mit Auflösung |
| **Projektion** | Klasse | während der Runde Restzeit und Zahl bearbeiteter Vorgänge; danach Abrechnung |
| **Leitstand** | Lehrkraft | Rundensteuerung, Schwierigkeit, Übersicht je Firma |

**Anmutung:** Das Spiel sieht aus wie eine Wirtschaftssimulation für Heimcomputer um 1990: ein Büro mit Fenstern, Akten, Stempeln und Fernschreiben, feste Palette, harte Kanten, keine Bilder nötig. Bedient wird es wie eine heutige Webseite. Die Vorgabe steht in [`Bildschirme.md`](Bildschirme.md) §5.

---

## 13. Zugehörige Dokumente

| Dokument | Inhalt |
|---|---|
| [`Spielregeln.md`](Spielregeln.md) | genaue Festlegungen: Zustände, Taktung, Prüfregeln, Wertungsfälle, Konfiguration |
| [`Katalog.md`](Katalog.md) | jeder Vorgangstyp und jeder Angriff mit Bauanleitung, Dienstanweisungen, Erklärtexten und Hinweisen |
| [`Bildschirme.md`](Bildschirme.md) | Aufbau und Verhalten aller Ansichten |
| [`../technik/Architektur.md`](../technik/Architektur.md) | Aufbau von Server und Client, Datenmodell, Schnittstellen |
| [`../unterricht/Tutorial.md`](../unterricht/Tutorial.md) | das XCA-Tutorial mit dem Schlussschritt „Betriebsaufnahme" |
| [`../../../GLOSSARY.md`](../../../GLOSSARY.md) | verbindliche Begriffe mit ihren Namen im Code |

---

## 14. Stapel für spätere Ausbaustufen

| Idee | Kurzbeschreibung |
|---|---|
| **Schattenstelle** | Eine Schülerfirma stellt verdeckt absichtlich fehlerhaft aus; die Klasse muss das Muster erkennen. Setzt auf der Kernschleife auf. |
| **Versuchung** | Lukrative, aber unzulässige Aufträge mit hohem Punktgewinn. |
| **Runde 5: Vertrauensentzug** | Die Root sperrt eine kompromittierte Nachbarfirma; alle ihre Zertifikate werden ungültig. |
| **Ablauf und Erneuerung** | abgelaufene Zertifikate, Verlängerungsanträge |
| **Angepasste Schwierigkeit je Firma** | Koordinator stuft Firmen automatisch hoch oder herunter |
| **Unberechtigte Reklamation** | Aussteller muss selbst beurteilen, ob eine Reklamation zu Recht kam |
| **Werkbank-Station C: Verbindungsaufbau** | Was nach dem „Vertrauen" geschieht: Die Gegenseite beweist, dass sie den privaten Schlüssel zum Zertifikat besitzt, dann wird ein Sitzungsschlüssel vereinbart. Erste Wahl für den Ausbau, weil sie zeigt, wozu ein Zertifikat benutzt wird, und die Werkbank wiederverwendet. Dazu passt ein neuer Angriff: **kopiertes Zertifikat ohne Schlüssel** (ein Zertifikat ist öffentlich – wer es nur kopiert hat, scheitert am Besitznachweis). |
| **Fälscherwerkstatt (Angriffsrunde)** | Direktes Gegeneinander in großer Form, als freiwillige fünfte Runde: Jede Firma baut in XCA ein fehlerhaftes Zertifikat, das möglichst echt aussieht, und der Koordinator legt es einer anderen Firma an der Pforte vor. Wer täuscht, punktet; wer durchschaut, auch. Der Verifikationskern stellt sicher, dass das Zertifikat wirklich einen Mangel hat. Lehrreich, weil man einen Angriff nur bauen kann, wenn man ihn verstanden hat. Nicht in Version 1: Bauen in XCA braucht mehrere Minuten, und die Runde dreht den Rahmen „Klasse gegen Angriffe" um – sie gehört deshalb ans Ende, hinter die vier Runden. |
| **Weitere Sonderaufträge** | Der Pool (§6.1) lässt sich beliebig erweitern, zum Beispiel: Vertrauensspeicher aufräumen, CSR und Anschreiben abgleichen, Fingerabdrücke vergleichen. |
| **Sonderauftrag repariert das Netz** | Jeder gelöste Sonderauftrag gibt dem Netzvertrauen einen Punkt zurück. |
| **Ton und Bilder** | kurze Signaltöne (Eilmeldung, Rundenende), ein gezeichnetes Titelbild, Firmenzeichen zum Auswählen. Ton im Klassenraum nur abschaltbar und vom Leitstand aus. |
| **Vorhersage an der Werkbank** | Vor „Signatur öffnen" tippt der Lernende, ob sie passt. Gegenmittel, falls das Probespiel zeigt, dass in Runde 1 nur durchgeklickt wird. |
| **Beweis führen** | Wer abweist, kann den Mangel an der Werkbank vorführen und erhält dafür Zusatzpunkte. |
| **Verschlüsseln mit kleinen Zahlen** | RSA zum Nachrechnen, Hash-Lawineneffekt. Das ist Vorwissen für diese Lernsituation, kein Teil davon; dafür gibt es CrypTool. Nur aufnehmen, wenn sich im Unterricht zeigt, dass das Vorwissen fehlt. |

---

## 15. Entscheidungen

| Nr. | Entscheidung | Grund |
|---|---|---|
| E1 | Keine verdeckten Rollen in Version 1 | Angriffe vom Server erreichen jede Firma verlässlich und fachlich sauber; die Schattenstelle bleibt als Ausbaustufe möglich |
| E2 | Server spielt die Root | Der Vertrauensanker muss öffentlich bekannt sein; ein Root-Team hätte kaum Spielzeit |
| E3 | Auflösung erst am Rundenende | Ein Urteil mit sofortiger Korrektur wäre Raten |
| E4 | Vier Runden zu je 12 Minuten statt einer langen Partie | Jede Runde führt genau einen Mechanismus ein; vier Auflösungen statt einer |
| E5 | Klasse spielt gemeinsam, Rangliste ist Nebenwertung | Einem Mitschüler den Fehler zu erklären, soll sich lohnen |
| E6 | Prüfen im Client mit Werkzeugen, Ausstellen und Sperren in XCA | Prüfen muss in ein bis zwei Minuten gehen; die Werkzeuge liefern Tatsachen, das Urteil bleibt beim Lernenden |
| E7 | Höchstens zwei offene Vorgänge je Arbeitsplatz | Selbstregelndes Tempo ersetzt die automatische Schwierigkeitsanpassung |
| E8 | Drei servergesteuerte Nachbarfirmen | Das Spiel funktioniert ab zwei Schülerfirmen |
| E9 | Die Signaturprüfung von Hand ist kein Minispiel, sondern Teil der Kernschleife (Werkbank) | Sie ist die Grundlage beider Urteile und muss jede Firma sicher erreichen. Sie arbeitet mit den Zertifikaten, um die es gerade geht, und wird nach Runde 1 zum Ein-Klick-Werkzeug: erst von Hand, dann als Werkzeug |
| E10 | Kettenbild nur in Auflösungen | Während der Runde nähme ein Bild mit „passt / passt nicht" an jedem Glied das Urteil ab; in der Auflösung ist es die schnellste Erklärung |
| E11 | Verschlüsselung und Verbindungsaufbau nicht in Version 1 | Das Lernziel ist Vertrauen in Zertifikate; Verschlüsselung ist Vorwissen. Der Verbindungsaufbau ist die nächste Ausbaustufe (§14) |
| E12 | Minispiele als freiwillige Sonderaufträge aus einem wechselnden Pool, eines je Runde | Abwechslung über mehrere Spiele, ohne die Kernschleife zu verdrängen: etwa zwei Minuten, kein Platz belegt, kleine Punkte in derselben Wertung. Eine Art für die ganze Klasse, damit alle über dasselbe reden können |
| E13 | Direktes Gegeneinander nur als Duell im Sonderauftrag (Wettrennen und Einbruchsversuch); die Fälscherwerkstatt bleibt auf dem Stapel | Das Duell kostet wenig (Paare auslosen, Zeiten vergleichen; der Einbruchsversuch benutzt die Angriffe, die der Koordinator ohnehin bauen kann) und berührt das gemeinsame Netzvertrauen nicht. Ein Gegeneinander in der Kernschleife würde E5 aufheben: Dann lohnte es sich, Mitschülern Fehler zu verschweigen |
| E14 | Anmutung einer Wirtschaftssimulation um 1990 statt einer modernen Oberfläche | Sie passt zum Büro-Thema und ist von einer Person vollständig umsetzbar; ein erkennbarer, durchgehaltener Stil wirkt gewollt, eine halb erreichte moderne Gestaltung unfertig. Eigene Gestaltung, kein Nachbau eines bestimmten Spiels; Bedienung und Lesbarkeit bleiben heutig |

---

## 16. Begriffe

Die verbindliche Begriffsliste steht in [`../../../GLOSSARY.md`](../../../GLOSSARY.md).
