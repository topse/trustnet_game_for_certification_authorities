# 05 · Regelwerk – Aktionen, Ereignisse & abgeleitete UI

> Konsolidiertes Regelwerk der Lernsituation **TrustNet: Wer ist die Schattenstelle?**. Es legt fest, **welche Aktionen Spieler ausführen** und **welche Ereignisse das System einführt** – daraus folgt die UI. Das *Warum* (Narrativ, Didaktik) steht in `02_Spielkonzept.md`, die UI-Module/Datenstruktur in `Spielphasen_InGame.md`, die Technik in `01_Technisches_Konzept.md`. Reihenfolge der Ableitung: **Konzept (02) → Regelwerk (05) → UI-Module (Spielphasen) → Implementierung.**

---

## 1. Grundregeln (global)

| # | Regel |
|---|---|
| G1 | **Anonymität:** Jede Firma (auch die Root) tritt nur unter Pseudonym auf; die Zuordnung Pseudonym ↔ Team kennt nur der Server. |
| G2 | **Server-vermittelter Austausch:** Alle Artefakte (CSR, Zertifikate, CRL) laufen über den Server; kein physischer Rechnerkontakt. |
| G3 | **Vertrauensanker:** Es gibt genau eine TrustNet Root; nur Ketten, die zu ihr führen, gelten als gültig. |
| G4 | **Beweispflicht:** Eine Anklage ist nur mit bestätigten Beweisen möglich – nie per reiner Abstimmung. |
| G5 | **Entlarvungsschwelle:** Eine Firma gilt als entlarvt bei ≥ 3 bestätigten Verdachtsmeldungen (konfigurierbar). |
| G6 | **Siegbedingungen:** Klasse gewinnt bei korrekter Entlarvung vor Zeitablauf; Schattenstelle gewinnt bei N akzeptierten Schad-Zertifikaten oder Zeitablauf unter der Schwelle. |
| G7 | **Privatschlüssel:** Privatschlüssel werden nie eingereicht/weitergegeben; der Server weist sie ab. |
| G8 | **Zeitrahmen:** Jede Aufgabe hat eine sichtbare Deadline; abgelaufene Aufgaben geben reduzierte Punkte. |

Begründungen: `02_Spielkonzept.md` §1, §4, §9–§11.

---

## 2. Spieler-Aktionen je Rolle

### 2.1 Alle CA-Firmen (Grundaktionen)

| Aktion | Voraussetzung | Wirkung |
|---|---|---|
| Auftrag annehmen | offener Auftrag am Board | Auftrag wird dem Team zugeordnet, Deadline startet |
| Artefakt in XCA erstellen | – (läuft extern in XCA) | erzeugt Zertifikat/CSR/CRL zum Einreichen |
| Artefakt einreichen | angenommener Auftrag | Server verifiziert → bestätigt/abgelehnt → Punkte/Trust |
| Fremdes Zertifikat prüfen (Audit) | zugewiesenes Prüfobjekt | Befund (gültig/Defekt) als Grundlage einer Meldung |
| Verdachtsmeldung einreichen | Beweis (Zertifikat) + Defekttyp | Server adjudiziert → Beweiszähler oder Falschanklage |
| Auf Anklagetafel posten | Aufdeckungsphase | pseudonymer Diskussionsbeitrag |
| An formeller Anklage teilnehmen | Schwelle bei einer Firma erreicht | löst Reveal aus |
| **Hilfe anfordern** | laufende Aufgabe | gestufter Hinweis (siehe §4); wird gezählt |

### 2.2 Root-Team (zusätzlich)

| Aktion | Voraussetzung | Wirkung |
|---|---|---|
| Sub-CA-CSR signieren | eingehender Signier-Auftrag | Sub-CA der Firma wird in die Kette aufgenommen |
| Sub-CA widerrufen (Showdown) | korrekte Entlarvung | CRL macht alle Zertifikate der Schattenstelle ungültig |

### 2.3 Schattenstelle (abweichend; verdeckt)

| Aktion | Voraussetzung | Wirkung |
|---|---|---|
| wie Firma agieren (Tarnung) | – | korrekte Zertifikate zur Unauffälligkeit |
| **Schad-Zertifikat erstellen & einbringen** | erlaubte Defekttypen der Runde | schleust Defekt ein (Anleitung: Anhang B) |

> Die Schattenstelle hat **dieselbe** Oberfläche wie alle Firmen; nur ihr privates Briefing (Anhang A) und der Auftrag „bring Schad-Zertifikate in Umlauf" unterscheiden sich.

---

## 3. Von außen eingeführte Ereignisse (System/Server)

| Ereignis | Auslöser | Wirkung |
|---|---|---|
| NPC-Auftrag erzeugen | Auftragsfrequenz/Runde | neuer Auftrag am Board |
| Defekt injizieren (Mehrdeutigkeit) | Konfig: Anteil versehentlicher Mängel | ehrliche CA erhält gelegentlich fehlerhaftes Ausgangsmaterial → „Pech oder Muster?" |
| Einreichung verifizieren | Artefakt eingereicht | Ergebnis + Begründung, Punkte/Trust |
| Meldung adjudizieren | Verdachtsmeldung | bestätigt (Beweiszähler +1) oder verworfen (Falschanklage → Trust −) |
| Anklage freischalten | Schwelle erreicht | formelle Anklage wird möglich |
| Rundenwechsel | Lehrkraft/Zeit | neue Defekt-Konfiguration aktiv |
| **adaptive Schwierigkeit anpassen** | Hilfeanfragen + Bearbeitungszeit | nächste Aufgabe leichter/gleich/schwerer (siehe §4) |
| Hilfe bereitstellen | Hilfeanforderung | gestufter Hinweis |
| Reveal/Auflösung | formelle Anklage | Zuordnung wird gelüftet |
| Scoreboard aktualisieren | jede Wertung | Live-Rangliste/Trust |

---

## 4. Hilfe-System & adaptive Schwierigkeit

### 4.1 Gestufte Hilfen
Auf Anforderung gibt der Client je Aufgabe maximal drei Stufen:

| Stufe | Inhalt |
|---|---|
| H1 | Denkanstoß/Leitfrage („Was prüfst du zuerst an der Kette?") |
| H2 | konkreter nächster Schritt (XCA-Pfad oder Prüf-Schritt) |
| H3 | ausgearbeiteter Lösungsweg (ohne Endergebnis abzunehmen) |

Jede angeforderte Stufe wird je Team und Aufgabe gezählt.

### 4.2 Adaptionsregel (deine Idee)

```mermaid
flowchart TD
    A["Aufgabe abgeschlossen"] --> Q{"Hilfen & Zeit?"}
    Q -- "0 Hilfen, in der Zeit" --> Up["nächste Aufgabe: Niveau +1"]
    Q -- "1–2 Hilfen" --> Same["nächste Aufgabe: gleiches Niveau"]
    Q -- "≥3 Hilfen oder Zeit überschritten" --> Down["gleiches/leichteres Niveau, früher Hilfen anbieten"]
```

- **Wirkung:** Binnendifferenzierung läuft automatisch pro Team; starke Teams steigen auf, schwächere üben auf Niveau weiter.
- **Konfiguration (Lehrer-Kontrollpanel):** Schwellenwerte (Anzahl Hilfen) und „automatisch/Lehrer bestätigt"; die Lehrkraft sieht die Hilfe-Statistik je Team und kann übersteuern.
- **Bezug:** ergänzt die rundenweite Defekt-Konfiguration (`02_Spielkonzept.md` §9.1) um eine **teamindividuelle** Stufung.

---

## 5. Zustände (Kurzüberblick)

Maßgebliches Datenmodell: `Spielphasen_InGame.md` (Company, Round, Order, Submission, Report, Accusation, ScoreEvent). Ergänzend hier:

- **Order.status:** offen → angenommen → eingereicht → bestätigt | abgelehnt | abgelaufen
- **Report.bestaetigt:** offen → bestätigt | verworfen
- **Company:** rolle, trustScore, punkte, **aktuellesNiveau**, **hilfezähler**
- **Spielphase:** Briefing → Runde 1 → Runde 2 → Aufdeckung → Showdown

---

## 6. Ableitung der UI

Jede Aktion braucht ein Bedienelement, jedes Ereignis eine Anzeige. Daraus folgen die Module aus `Spielphasen_InGame.md`:

| Aktion/Ereignis | UI-Element | Modul |
|---|---|---|
| Pseudonym/Rolle/Trust-Anchor | Setup-Screen, private Rollenkarte | M0 |
| Auftrag annehmen/abschließen | Auftragsboard mit Karten + Countdown | M1 |
| Artefakt einreichen + Ergebnis | Einreichfeld (Paste/Drop) + Ergebnisanzeige | M2 |
| Hilfe anfordern | Hilfe-Button mit Stufen H1–H3 | M1/M2 |
| Verdachtsmeldung | Meldeformular (Ziel, Beweis, Defekttyp) | M3 |
| Anklagetafel/Beweiszähler | pseudonyme Tafel + Zähler je Firma | M4 |
| formelle Anklage | Anklage-Button (gesperrt bis Schwelle) | M4 |
| Reveal/Showdown | Auflösungs-Screen, Root-Widerruf-Auftrag | M5 |
| Scoreboard/Trust | Live-Rangliste | global |
| Defekt-/Adaptiv-Konfig, Reveal auslösen | Lehrer-Kontrollpanel | MK |

---

## 7. Namensraum-Schema (für Defekt 4)

Damit der Server „Namensraum verletzt" automatisch erkennt, bekommt jede Firma einen eindeutigen **Domänen-Teilbaum** per Suffix-Delegation unter einer gemeinsamen Spiel-TLD. Das bildet die realen X.509 **Name Constraints** (RFC 5280, `permittedSubtrees`/`dNSName`) ab.

- **Spiel-TLD:** `trustnet.game` – die Root ist dafür autoritativ und delegiert je Firma einen Teilbaum.
- **Zuteilung:** aus dem Firmenpseudonym wird ein Slug; erlaubter Namensraum = `*.<slug>.trustnet.game`.

| Firma | Slug | erlaubter Namensraum | gültiges Beispiel | Verletzung (Defekt 4) |
|---|---|---|---|---|
| NordCert GmbH | `nordcert` | `*.nordcert.trustnet.game` | `www.mueller.nordcert.trustnet.game` | `bank.alpentrust.trustnet.game` · `login.realbank.com` · `*.trustnet.game` |
| AlpenTrust AG | `alpentrust` | `*.alpentrust.trustnet.game` | `mail.huber.alpentrust.trustnet.game` | `shop.nordcert.trustnet.game` |

**Prüfregel (nur End-Entity-Zertifikate, nicht CA-Zertifikate):**
1. Alle DNS-Namen aus SAN sammeln, zusätzlich den CN, falls er ein Hostname ist.
2. Jeder Name muss – auf **Label-Grenze** – im Suffix der ausstellenden Firma liegen.
3. Mindestens ein Name muss vorhanden sein; trifft ein Name nicht zu → **Defekt 4**.

```python
def namensraum_ok(cert, slug):
    base = f"{slug}.trustnet.game"
    def label_ok(n):
        n = n.lower().rstrip(".")
        if n.startswith("*."):
            n = n[2:]
        return n == base or n.endswith("." + base)   # Label-Grenze schützt vor "xnordcert..."
    namen = dns_sans(cert) + ([cn] if is_hostname(cn) else [])
    return len(namen) > 0 and all(label_ok(n) for n in namen)
```

- **NPC-Aufträge** erzeugen Kundennamen automatisch **innerhalb** des Namensraums der adressierten Firma.
- **Schattenstelle** verletzt den Namensraum, indem sie für eine **fremde** Firma/Domäne oder zu breit (`*.trustnet.game`) ausstellt.
- **E-Mail-SAN** (optional) analog: `…@<slug>.trustnet.game`.
- **Optionale Erweiterung (fortgeschritten):** Die Root trägt die Beschränkung als echte `NameConstraints`-Extension in das Sub-CA-Zertifikat ein – dann ist die Verletzung bereits über die Standard-Kettenprüfung sichtbar.

---

## Anhang A · Rollen-Briefings (private In-Game-Texte)

Werden in M0 **einmalig und privat** eingeblendet:

- **Ehrliche CA:** „Du betreibst eine ehrliche Zertifizierungsstelle. Stelle Zertifikate korrekt aus, prüfe fremde Zertifikate und entlarve die Schattenstelle – nur mit Beweisen."
- **Root:** „Du bist die TrustNet Root, der Vertrauensanker. Signiere die Sub-CAs der Firmen. Bei einer bewiesenen Entlarvung widerrufst du die Sub-CA der Schattenstelle. Bleibe neutral und anonym."
- **Schattenstelle:** „Du bist die Schattenstelle. Tarne dich als normale CA und bringe Schad-Zertifikate der erlaubten Defekttypen in Umlauf, ohne aufzufliegen. Anleitung: siehe deine privaten Defekt-Hinweise." (→ Anhang B, nur die in der Runde aktiven Typen)

---

## Anhang B · Schattenstellen-Anleitung: Defekte in XCA 2.9.0 erzeugen

> **Privater In-Game-Inhalt** – nur der Schattenstelle und nur für die in der Runde **aktiven** Defekttypen angezeigt. Dient der didaktischen Demonstration realer Fehlkonfigurationen in einer Sandbox.

| Defekt | So erzeugt die Schattenstelle ihn |
|---|---|
| **1 Kette gebrochen** | Zertifikat **nicht** mit der von der Root signierten Sub-CA signieren, sondern selbstsignieren oder mit einem zweiten, nicht eingebundenen „Schatten-Root" – die Kette führt dann nicht zur TrustNet Root. |
| **2 CA:TRUE auf Blatt** | Beim Ausstellen eines normalen (Blatt-)Zertifikats im Reiter **Extensions** den Typ **„Certification Authority"** setzen (statt „End Entity") – ein Blatt-Zertifikat erhält so unzulässig das CA-Flag. |
| **3 falsche KeyUsage/EKU** | Im Reiter **Key usage / Extended key usage** den Zweck weglassen oder falsch wählen (z. B. TLS-Server-Zertifikat ohne `serverAuth`, stattdessen `codeSigning`). |
| **4 Namensraum verletzt** | Im **Subject** einen Common Name / SAN setzen, der einer **anderen** Firma/Domäne gehört und nicht zum erlaubten Namensraum der eigenen CA passt. |
| **5 Sperrung missachtet** | Für eine **bereits gesperrte** Identität (gleicher Subject) erneut ein gültiges Zertifikat ausstellen, statt die Sperrung zu respektieren. |

XCA-Grundpfade siehe `Referenzkarte.md`/`Tutorial_InGame.md`. Welche Defekttypen je Runde erlaubt sind, steuert das Lehrer-Kontrollpanel (`02_Spielkonzept.md` §9.1).
