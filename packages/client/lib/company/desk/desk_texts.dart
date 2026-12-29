import 'package:trustnet_shared/trustnet_shared.dart';

import '../../server/api_client.dart';
import '../company_texts.dart';
import '../xca_language.dart';

/// The German texts of the desk (Bildschirme.md §2.4 and §2.5).
abstract final class DeskTexts {
  static const title = 'Firmenpult';
  static const counter = 'Schalter';
  static const gate = 'Pforte';
  static String tab(String station, int open) => '$station ($open)';
  static const gateClosed = 'Die Pforte öffnet in einer späteren Version.';
  static const nextSoon = 'Nächster Vorgang kommt gleich';
  static const issuedStamp = 'Ausgestellt';
  static const expired = 'Frist abgelaufen';
  static const lastMinute = 'Letzte Minute';
  static const paused =
      'Die Runde ist pausiert. Die Fristen stehen still, und es lässt sich '
      'nichts einreichen.';
  static String delivered(String customer) =>
      '$customer: Zertifikat ist beim Kunden.';
  static String deadline(String customer) => 'Frist für $customer';
  static String lastMinuteOf(String customer) => '$lastMinute: $customer';
  static const notAccepted = 'Nicht angenommen';
  static const noAnswer = 'Keine Antwort vom Server';
  static String newRequest(String customer) => 'Neuer Antrag: $customer';

  static const kind = 'Antrag';
  static String purpose(CertificatePurpose purpose) => switch (purpose) {
    CertificatePurpose.tlsServer => 'TLS-Server',
    CertificatePurpose.tlsClient => 'TLS-Client',
  };
  static String summary(RequestCase request) =>
      '${request.customer.name} · ${purpose(request.purpose)}';
  static String folder(String customer) => '$kind · $customer';

  static const back = 'Zurück zum Pult';
  static const coverLetter = 'Anschreiben';
  static String customerFile(int number) => 'Kundenakte Nr. $number';
  static String customer(String name) => 'Kunde: $name';
  static String registeredNames(String subtree) =>
      'Registrierte Namen: $subtree und alle Namen darunter';

  static const csr = 'CSR';
  static const downloadCsr = 'CSR herunterladen';

  static const issue = 'Ausstellen';
  static const pasteLabel =
      'Oder füge den PEM-Text des Zertifikats ein (Strg+V)';

  static const signingHelp = 'So unterschreibst du in XCA';

  static List<String> signingSteps(
    String company,
    CertificatePurpose purpose,
    XcaLanguage xca,
  ) {
    final template = switch (purpose) {
      CertificatePurpose.tlsServer => '[default] TLS_server',
      CertificatePurpose.tlsClient => '[default] TLS_client',
    };
    return switch (xca) {
      XcaLanguage.german => [
        '1. Lade den CSR herunter. Reiter „Zertifikatsanträge“, dann „Import“.',
        '2. Rechtsklick auf den Antrag, dann „Unterschreiben“.',
        '3. Zum Unterschreiben eure Firmen-CA „$company CA“ wählen, Vorlage '
            '„$template“, dann „Alles übernehmen“.',
        '4. „OK“.',
        '5. Reiter „Zertifikate“, Rechtsklick auf das neue Zertifikat, '
            '„Export“ als PEM (*.crt), dann hier einreichen.',
      ],
      XcaLanguage.english => [
        '1. Lade den CSR herunter. Reiter „Certificate signing requests“, '
            'dann „Import“.',
        '2. Rechtsklick auf den Antrag, dann „Sign“.',
        '3. Zum Unterschreiben eure Firmen-CA „$company CA“ wählen, Vorlage '
            '„$template“, dann „Apply all“.',
        '4. „OK“.',
        '5. Reiter „Certificates“, Rechtsklick auf das neue Zertifikat, '
            '„Export“ als PEM (*.crt), dann hier einreichen.',
      ],
    };
  }

  static const goneIssued =
      'Für diesen Antrag wurde schon ein Zertifikat eingereicht, der Vorgang '
      'ist erledigt.';
  static const goneExpired =
      'Die Frist ist abgelaufen, der Vorgang ist geschlossen.';
  static const goneRoundOver =
      'Die Runde ist vorbei, der Vorgang ist nicht mehr offen.';
  static const gone = 'Der Vorgang ist nicht mehr offen.';
  static const notHandedIn = 'Dein eingefügter Text wurde nicht eingereicht.';
  static const goneArrived =
      'Für diesen Antrag ist ein Zertifikat angekommen, der Vorgang ist '
      'erledigt.';

  static const heldPaused =
      'Die Runde ist pausiert, deshalb wurde nichts eingereicht.';
  static const heldBusy =
      'Gerade wird noch etwas übertragen, deshalb wurde nichts eingereicht. '
      'Versuche es gleich noch einmal.';
  static const heldGone =
      'Der Vorgang ist nicht mehr offen, deshalb wurde nichts eingereicht.';

  static const fileTooLarge =
      'Die Datei ist größer als 64 KB, ein Zertifikat ist viel kleiner. '
      'Exportiere in XCA nur das Kundenzertifikat als PEM (*.crt).';

  /// The first three are the messages of the acceptance check
  /// (Spielregeln.md §6.1).
  static String failure(ApiException failure) => switch (failure) {
    RefusedException(code: ApiErrorCode.notACertificate) =>
      'Das ist nicht genau ein Zertifikat. Exportiere in XCA nur das '
          'Kundenzertifikat als PEM (*.crt).',
    RefusedException(code: ApiErrorCode.certificateKeyMismatch) =>
      'Dieses Zertifikat passt nicht zum Antrag: Der öffentliche Schlüssel ist '
          'ein anderer.',
    RefusedException(code: ApiErrorCode.containsPrivateKey) =>
      'Diese Datei enthält einen privaten Schlüssel. Der private Schlüssel '
          'verlässt deine Firma nie. Exportiere nur das Zertifikat.',
    RefusedException(code: ApiErrorCode.caseClosed) => gone,
    _ => CompanyTexts.failure(failure),
  };
}
