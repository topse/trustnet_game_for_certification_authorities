# Referenzkarte – TrustNet & XCA 2.9.0

*Zum Danebenlegen neben XCA und Spiel. Eine Seite, alles Wichtige.*

> Papier-Handout für Lernende. Inhaltlich abgeleitet aus [`../spiel/Spielregeln.md`](../spiel/Spielregeln.md) §5 und [`../spiel/Katalog.md`](../spiel/Katalog.md) §4; bei Änderungen dort ist die Karte nachzuziehen.

---

## Die Vertrauenskette

```mermaid
flowchart LR
    Root["TrustNet Root<br/>(Vertrauensanker, vom Spiel betrieben)"] --> Sub["Firmen-CA<br/>(eure Firma)"]
    Sub --> Host["Kundenzertifikat<br/>(Server oder Client)"]
```

**Merksätze:**

- Der **private** Schlüssel verlässt eure Firma **nie**.
- Ein Zertifikat ist **Inhalt plus Signatur**. Die Signatur ist die Prüfsumme des Inhalts, verschlossen mit dem **privaten** Schlüssel des Ausstellers.
- Prüfen heißt: Prüfsumme des Inhalts berechnen, Signatur mit dem **öffentlichen** Schlüssel des Ausstellers öffnen, vergleichen.
- Eine Signatur bestätigt: *Dieser öffentliche Schlüssel gehört zu diesem Namen.*
- Namen kann jeder eintragen. Nur die Signatur beweist, wer ausgestellt hat.
- Vertrauen läuft immer bis zur TrustNet Root – und die steht im Verzeichnis, nicht in dem, was die Gegenseite mitschickt.

---

## XCA 2.9.0 – Kurzpfade

| Aufgabe | Klickpfad |
|---|---|
| Kunden-CSR importieren | Reiter **Zertifikatsanträge → Import** → Datei wählen |
| CSR signieren | Rechtsklick auf den Antrag → **Unterschreiben** → *Unterschreiben:* **eure Firmen-CA** + Vorlage → **Alles übernehmen** → **OK** |
| Vorlage wählen | Zweck TLS-Server → **TLS_server** · Zweck TLS-Client → **TLS_client** |
| CSR ansehen | Doppelklick auf den Antrag (Name unter *Inhaber*, Wünsche unter *Erweiterungen*) |
| Zertifikat exportieren | Reiter **Zertifikate** → Rechtsklick → **Export** → **PEM (\*.crt)** |
| Zertifikat sperren | Reiter **Zertifikate** → Rechtsklick → **Sperren** |
| Sperrliste erzeugen | Rechtsklick auf **eure Firmen-CA** → **CA → CRL erstellen** → **OK** |
| Sperrliste exportieren | Reiter **Sperrlisten** → Rechtsklick → **Export** |

XCA richtet sich nach der Sprache des Betriebssystems. Steht es auf Englisch, heißen die Stellen so (umstellen: Menü **Datei → Sprache**):

| Deutsch | Englisch |
|---|---|
| Zertifikatsanträge · Zertifikate · Sperrlisten | Certificate signing requests · Certificates · Revocation lists |
| Herkunft · Inhaber · Erweiterungen | Source · Subject · Extensions |
| Unterschreiben · Alles übernehmen | Sign / Signing · Apply all |
| Sperren · CRL erstellen | Revoke · Generate CRL |

> ⚠️ Nie den **privaten** Schlüssel exportieren oder hochladen – nur Zertifikate, Anträge oder Sperrlisten.

---

## Am Schalter: Darf ich diesen Antrag signieren?

1. **Zweck** (ab Runde 2): Verlangt der Kunde CA-Recht oder will er selbst Zertifikate ausstellen? → **ablehnen**
2. **Name im CSR** (ab Runde 3) – nicht im Anschreiben:
   - Gehört er laut Kundenakte dem Antragsteller? Sonst → **ablehnen**
   - Stimmt er mit dem Anschreiben überein? Sonst → **ablehnen**
   - Liegt er im Namensraum eurer Firma? Sonst → **ablehnen**
3. Alles in Ordnung → mit der **Firmen-CA** und der **passenden Vorlage** signieren.

---

## An der Pforte: Darf ich diesem Zertifikat vertrauen?

Der Reihe nach. Trifft ein Punkt nicht zu: **abweisen** und den Grund nennen.

| Ab Runde | Frage | Werkzeug | Grund beim Abweisen |
|---|---|---|---|
| 1 | Steht der Aussteller im Verzeichnis, und führt die Kette zur TrustNet Root? | Einsehen, Verzeichnis | Kette führt nicht zur TrustNet Root |
| 1 | Passt die Signatur zum Zertifikat des Ausstellers **aus dem Verzeichnis**? | Signatur prüfen | Signatur passt nicht zum angegebenen Aussteller |
| 2 | Ist jeder Aussteller in der Kette eine CA (CA: Ja)? | Einsehen | Aussteller ist keine Zertifizierungsstelle |
| 2 | Hat das Kundenzertifikat selbst **kein** CA-Recht (CA: Nein)? | Einsehen | unzulässiges CA-Recht |
| 2 | Enthält die erweiterte Schlüsselverwendung „Server-Authentifizierung"? | Einsehen | Verwendungszweck passt nicht |
| 3 | Ist der Name im Zertifikat genau das Ziel der Verbindung? | Einsehen | Name passt nicht zum Ziel |
| 3 | Liegt der Name im Namensraum des Ausstellers? | Verzeichnis | Name liegt außerhalb des Namensraums des Ausstellers |
| 4 | Steht die Seriennummer auf der Sperrliste des Ausstellers? | Sperrliste abrufen | Zertifikat ist gesperrt |

---

## Wertung in Kürze

- Die Klasse spielt gemeinsam: Jeder Angriff, der durchkommt, senkt das **Netzvertrauen** aller.
- Ob ein Urteil richtig war, erfährst du erst in der **Abrechnung** am Rundenende.
- Alles abweisen lohnt sich nicht: Ein zu Unrecht abgewiesenes Zertifikat kostet so viel, wie ein richtiges Urteil bringt.
- Hast du bei einer anderen Firma einen Fehler entdeckt? Sag es ihr.

*(Menübezeichnungen: XCA 2.9.0.)*
