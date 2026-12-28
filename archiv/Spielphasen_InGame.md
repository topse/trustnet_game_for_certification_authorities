# Spielphasen – In-Game-Spezifikation (Implementierungsvorlage)

> Implementierungsreferenz für die Spielmodule im Client/Server – analog zu `Tutorial_InGame.md`. Die Module folgen aus dem **Aktions-/Ereigniskatalog in `05_Regelwerk.md`** (dort §6 „Ableitung der UI"). **Spielregeln** stehen in `02_Spielkonzept.md`, **Architektur und Verifikation** in `01_Technisches_Konzept.md`; hier wird nur spezifiziert, *was die Module tun und anzeigen*, nicht die Regeln neu erklärt.

## 0. Module und Phasenzuordnung

| Modul | Phase (02_Spielkonzept.md §6) | Zweck |
|---|---|---|
| M0 Begrüßung & Setup | Briefing | XCA-Download, Pseudonym, geheime Rolle, Trust-Anchor |
| M1 Auftragsboard | Runde 1 & 2 | Aufträge verteilen, Bearbeitung, Einreichung |
| M2 Einreichung & Verifikation | Runde 1 & 2 | PEM prüfen, Punkte/Trust vergeben |
| M3 Meldeformular | Runde 2 | Verdachtsmeldungen mit Beweis |
| M4 Anklagetafel | Aufdeckung | pseudonyme Diskussion, Beweiszähler, formelle Anklage |
| M5 Showdown | Reveal | Auflösung + Root-Widerruf |
| MK Lehrer-Kontrollpanel | alle | Runden, Rollen, Defekt-Konfiguration |

Die fachliche Prüfung in M2/M3/M5 nutzt **denselben** Verifikations-Kern (`domain/pki`) – kein duplizierter Code (vgl. 01_Technisches_Konzept.md §6/§7).

---

## M0 · Begrüßungsbildschirm & Setup

**Anzeige/Funktion:**
- Download-Button **„XCA 2.9.0 (ZIP)"** (statische Datei vom Server).
- Beitritt zum Spiel über die Server-URL; der Server weist ein **zufälliges Firmenpseudonym** zu (z. B. „NordCert GmbH").
- **Private** Einblendung der geheimen Rolle (genau einmal, nicht erneut abrufbar im Klartext):
  - ehrliche CA: „Du bist eine ehrliche CA. Finde die Schattenstelle anhand von Beweisen."
  - Schattenstelle: „Du bist die Schattenstelle. Schleuse Schad-Zertifikate ein, ohne aufzufliegen." + erlaubte Defekttypen der laufenden Runde.
- Anzeige des **Trust-Anchors** (TrustNet Root) und Hinweis, dass die eigene Sub-CA von der Root signiert werden muss.

**Server:** kennt als Einziger die Zuordnung Pseudonym ↔ Team ↔ Rechner ↔ Rolle.

---

## M1 · Auftragsboard

Aufträge stammen von **NPC-Kunden** (Server) und aus **Team-zu-Team-Vorgängen** (z. B. Root signiert Sub-CA; Firma prüft Zertifikat einer anderen Firma).

**Auftragsobjekt (Felder):**

| Feld | Beschreibung |
|---|---|
| `id` | eindeutige Auftrags-ID |
| `typ` | `ausstellen` · `pruefen` · `sperren` · `sub_ca_signieren` |
| `stufe` | 1–5 (Schwierigkeit, vgl. 02_Spielkonzept.md §7) |
| `payload` | z. B. einzureichender CSR oder zu prüfendes Zertifikat (PEM) |
| `deadline` | sichtbarer Zeitrahmen (Countdown) |
| `auftraggeber` | NPC oder Firmenpseudonym |
| `punkte` | Grundpunkte bei korrekter Erledigung |

**Lebenszyklus:**

```mermaid
flowchart LR
    Offen["offen"] --> Ang["angenommen"]
    Ang --> Ein["eingereicht"]
    Ein --> Ok["bestätigt ✅ (Punkte/Trust+)"]
    Ein --> Fehl["abgelehnt (Begründung)"]
    Fehl --> Ang
    Ang --> Abl["abgelaufen (reduzierte Punkte)"]
```

**Steuerung:** Auftragsfrequenz und Defektanteil je Runde aus MK (Lehrer-Kontrollpanel).

---

## M2 · Einreichung & Verifikation

**Funktion:** Team reicht ein Artefakt (PEM) zu einem Auftrag ein; der Server verifiziert über den Domänen-Kern und antwortet mit Ergebnis + Begründung.

**Eingabe:** PEM (Zertifikat/CSR/CRL) per Einfügen oder Datei-Drop (Adapter, vgl. 01_Technisches_Konzept.md §3.2).

**Ergebniszustände:** `bestätigt` · `abgelehnt (Grund)` · `privater Schlüssel – abgewiesen`.

**Prüfungen je Auftragstyp:** siehe Tabelle in 01_Technisches_Konzept.md §7 (Root, Sub-CA-Kette, Server-Zertifikat, CRL, Kettenvalidierung). Für End-Entity-Zertifikate zusätzlich die **Namensraum-Prüfung** (Defekt 4) gemäß `05_Regelwerk.md` §7. Keine eigene Prüf-Logik in diesem Modul – es ruft den Domänen-Kern.

---

## M3 · Meldeformular (Verdachtsmeldung)

**Wird in Runde 2 freigeschaltet.** Eine Firma meldet eine andere Firma mit Beweis.

**Felder:**

| Feld | Beschreibung |
|---|---|
| `ziel_firma` | gemeldetes Firmenpseudonym |
| `beweis` | angehängtes Zertifikat (PEM) der Zielfirma |
| `behaupteter_defekt` | Auswahl aus dem Defektkatalog (02_Spielkonzept.md §9) |

**Bestätigungslogik (Server):**

```mermaid
flowchart TD
    M["Meldung eingereicht"] --> V{"Zertifikat objektiv ungültig<br/>UND von ziel_firma ausgestellt?"}
    V -- ja --> B["bestätigt: Beweiszähler(ziel_firma) +1"]
    V -- nein --> F["verworfen: Falschanklage → Trust-Score(melder) −"]
```

> Der `behauptete_defekt` muss zum tatsächlich gefundenen Mangel passen, damit auch das Benennen geübt wird (Teiltreffer optional als „bestätigt, aber falsch benannt" konfigurierbar).

---

## M4 · Anklagetafel

**Funktion:** pseudonyme Diskussion + formelle Anklage.

- Beiträge erscheinen als „Firma X: …" (kein Klarname).
- Öffentlich sichtbar: je Firma der **Beweiszähler** (Anzahl bestätigter Meldungen) – nicht die Inhalte fremder Privatansichten.
- **Formelle Anklage** ist erst möglich, wenn eine Firma die **Entlarvungsschwelle** (Standard ≥ 3 bestätigte Meldungen) erreicht – Konfiguration in MK.
- Eine Abstimmung ohne erreichte Beweisschwelle ist technisch gesperrt (Schutz Unschuldiger).

---

## M5 · Showdown

```mermaid
sequenceDiagram
    participant S as Server
    participant Klasse
    participant Root as Root-Team
    Klasse->>S: formelle Anklage (Schwelle erreicht)
    S->>Klasse: Reveal – Zuordnung der angeklagten Firma
    alt korrekt entlarvt
        S->>Root: Auftrag „Sub-CA der Schattenstelle widerrufen"
        Root->>Root: in XCA widerrufen + CRL erzeugen/exportieren
        Root->>S: CRL einreichen
        S->>Klasse: Zertifikate der Schattenstelle ungültig · Klasse gewinnt
    else falsch
        S->>Klasse: Schattenstelle bleibt verdeckt · sie gewinnt bei Zeitablauf
    end
```

Siegbedingungen und Wertung: 02_Spielkonzept.md §10/§11.

---

## MK · Lehrer-Kontrollpanel

| Funktion | Optionen |
|---|---|
| Runden | starten/stoppen, Auftragsfrequenz |
| Rollenverteilung | Anzahl Schattenstellen (1–2), Root-Team festlegen |
| **Defekt-Konfiguration** | Modus *fest*/*Zufall*, aktive Defekttypen je Runde, Anzahl/Runde (Standard 2) |
| Entlarvungsschwelle | Standard 3 (erhöhbar) |
| Mehrdeutigkeit | Anteil versehentlicher Mängel bei ehrlichen CAs (für „Pech oder Muster?") |
| **Hilfe & adaptive Schwierigkeit** | Hilfe-Statistik je Team; Schwellen für Auf-/Abstufung; automatisch oder Lehrer-bestätigt (siehe `05_Regelwerk.md` §4) |
| Auflösung | Reveal auslösen |

Diese Einstellungen sind **Szenario-Konfiguration** in der Application-Schicht; der Domänen-Kern bleibt unverändert (01_Technisches_Konzept.md §6/§8).

---

## Datenmodell (Skizze)

```mermaid
classDiagram
    class Company {
      pseudonym
      rolle  // root | sub_ca | schattenstelle
      trustScore
      punkte
      namensraumSuffix  // z.B. nordcert.trustnet.game (Defekt-4-Prüfung, 05_Regelwerk.md §7)
    }
    class Round {
      nummer
      aktiveDefekte[]
      defektAnzahl
    }
    class Order {
      id
      typ
      stufe
      deadline
      status
    }
    class Submission {
      artefactPem
      ergebnis  // bestaetigt | abgelehnt
    }
    class Report {
      zielFirma
      beweisPem
      behaupteterDefekt
      bestaetigt
    }
    class Accusation {
      zielFirma
      beweiszaehler
    }
    Company "1" --> "*" Order
    Order "1" --> "*" Submission
    Company "1" --> "*" Report
    Round "1" --> "*" Order
    Accusation --> Company
```

Entitäten gehören in `domain` (rein); Persistenz/Adapter und das Kontrollpanel liegen in `infrastructure`/`interface` (vgl. 01_Technisches_Konzept.md §6).

---

## Scoring-Ereignisse (Übersicht)

| Ereignis | Punkte | Trust-Score |
|---|---|---|
| Auftrag korrekt bestätigt | + (nach Stufe) | + |
| Auftrag abgelaufen | reduziert | – |
| Verdachtsmeldung bestätigt | + | – (für Ziel) |
| Falschanklage (Meldung verworfen) | – | – (für Melder) |
| eigene Fehlausstellung entdeckt | – | – |

Hauptziel bleibt die **Entlarvung**; der Score ist Rangliste/Tiebreaker (02_Spielkonzept.md §11).
