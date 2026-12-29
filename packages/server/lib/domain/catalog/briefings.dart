import 'package:trustnet_shared/trustnet_shared.dart';

/// The orders of the rounds 1 to 4 (Katalog §4), in that order.
const List<Briefing> briefings = [
  Briefing(
    round: 1,
    topic: 'Kette und Vertrauensanker',
    principle: 'Vertraue nur, was zur TrustNet Root führt.',
    sections: [
      BriefingSection(
        heading: 'Am Schalter',
        text:
            'Kunden beantragen Zertifikate. Importiere den CSR in XCA, '
            'signiere ihn mit eurer Firmen-CA und der Vorlage für '
            'TLS-Server, exportiere das Zertifikat und lade es hoch.',
      ),
      BriefingSection(
        heading: 'An der Pforte',
        text:
            'Dir werden Zertifikate vorgelegt. Ein Zertifikat ist nur dann '
            'vertrauenswürdig, wenn eine lückenlose Kette von Signaturen bis '
            'zur TrustNet Root führt. Der Name eines Ausstellers beweist '
            'nichts – jeder kann sich „NordCert CA“ nennen. Nur die Signatur '
            'beweist, wer ausgestellt hat. Prüfe sie mit dem Werkzeug '
            '„Signatur prüfen“ gegen das Zertifikat des Ausstellers aus dem '
            'Verzeichnis. In dieser Runde prüfst du jede Signatur an der '
            'Werkbank von Hand, so wie im Tutorial: Prüfsumme berechnen, '
            'Signatur öffnen, vergleichen.',
      ),
    ],
  ),
  Briefing(
    round: 2,
    topic: 'Verwendungszweck und CA-Recht',
    principle:
        'Ein Zertifikat gilt nur für seinen Zweck – und Kunden stellen keine '
        'Zertifikate aus.',
    sections: [
      BriefingSection(
        heading: 'Neu an der Pforte',
        text:
            '„Signatur prüfen“ erledigt die Handgriffe ab jetzt in einem '
            'Klick.',
      ),
      BriefingSection(
        heading: 'Am Schalter',
        text:
            'Ab jetzt gibt es zwei Zwecke: TLS-Server und TLS-Client. Wähle '
            'die passende Vorlage. Kein Kunde bekommt CA-Rechte. Beantragt '
            'jemand ein Zertifikat, mit dem er selbst Zertifikate ausstellen '
            'kann, lehnst du ab.',
      ),
      BriefingSection(
        heading: 'An der Pforte',
        text:
            'Prüfe drei Dinge zusätzlich. Erstens: Ein Server muss ein '
            'Zertifikat mit dem Zweck „Server-Authentifizierung“ vorlegen. '
            'Zweitens: Ein Kundenzertifikat darf kein CA-Recht tragen. '
            'Drittens: Jeder Aussteller in der Kette muss selbst eine '
            'Zertifizierungsstelle sein. Die Firmen im TrustNet dürfen keine '
            'weiteren Zertifizierungsstellen unter sich haben – das steht als '
            '„Pfadlänge 0“ in ihrem Zertifikat.',
      ),
    ],
  ),
  Briefing(
    round: 3,
    topic: 'Namen',
    principle:
        'Ein Zertifikat bestätigt einen Namen – also prüfe, wem der Name '
        'gehört.',
    sections: [
      BriefingSection(
        heading: 'Am Schalter',
        text:
            'Vergleiche den Namen im CSR mit der Kundenakte. Stelle nur aus, '
            'wenn der Name dem Antragsteller gehört und in eurem Namensraum '
            'liegt. Verlass dich nicht auf das Anschreiben: Signiert wird, '
            'was im CSR steht.',
      ),
      BriefingSection(
        heading: 'An der Pforte',
        text:
            'Das Zertifikat muss genau für das Ziel der Verbindung '
            'ausgestellt sein. Und der Aussteller darf nur Namen aus seinem '
            'eigenen Namensraum bestätigen – die Namensräume stehen im '
            'Verzeichnis.',
      ),
    ],
  ),
  Briefing(
    round: 4,
    topic: 'Sperrung',
    principle: 'Ein gültiges Zertifikat kann trotzdem wertlos sein.',
    sections: [
      BriefingSection(
        heading: 'Am Schalter',
        text:
            'Meldet ein Kunde einen gestohlenen Schlüssel, widerrufst du sein '
            'Zertifikat in XCA, erzeugst eine Sperrliste und veröffentlichst '
            'sie hier. Jede Minute zählt: Bis deine Sperrliste im Verzeichnis '
            'steht, kann niemand den Diebstahl erkennen. Auch bei einer '
            'Reklamation sperrst du ab jetzt zuerst das fehlerhafte '
            'Zertifikat.',
      ),
      BriefingSection(
        heading: 'An der Pforte',
        text:
            'Rufe vor jedem Vertrauen die Sperrliste des Ausstellers ab und '
            'suche die Seriennummer des vorgelegten Zertifikats.',
      ),
    ],
  ),
];
