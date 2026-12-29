import 'package:trustnet_shared/trustnet_shared.dart';

/// The German texts of the certificate view (Bildschirme.md §2.11).
abstract final class CertificateTexts {
  static const title = 'Zertifikat';
  static const show = 'Einsehen';
  static const close = 'Schließen';

  static const subject = 'Inhaber (Subject)';
  static const issuer = 'Aussteller (Issuer)';
  static const serialNumber = 'Seriennummer';
  static const validity = 'Gültig von / bis';
  static const subjectAltNames = 'Alternative Namen (Subject Alternative Name)';
  static const basicConstraints = 'Basiseinschränkungen (Basic Constraints)';
  static const keyUsage = 'Schlüsselverwendung (Key Usage)';
  static const extendedKeyUsage =
      'Erweiterte Schlüsselverwendung (Extended Key Usage)';
  static const nameConstraints = 'Namensbeschränkung (Name Constraints)';
  static const keyIds =
      'Schlüsselkennung des Inhabers und des Ausstellers '
      '(Subject / Authority Key Identifier)';
  static const fingerprint = 'Fingerabdruck (SHA-256)';

  static const absent = 'nicht vorhanden';

  static const csrTitle = 'CSR';
  static const showCsr = 'CSR einsehen';
  static const requestedNames = 'Gewünschte Namen (Subject Alternative Name)';
  static const requestedBasicConstraints =
      'Gewünschte Basiseinschränkungen (Basic Constraints)';
  static const requestedKeyUsage = 'Gewünschte Schlüsselverwendung (Key Usage)';
  static const requestedExtendedKeyUsage =
      'Gewünschte erweiterte Schlüsselverwendung (Extended Key Usage)';
  static const notRequested = 'nicht beantragt';

  static String from(String time) => 'von: $time';
  static String until(String time) => 'bis: $time';
  static String subjectKeyId(String? id) => 'Inhaber: ${id ?? absent}';
  static String authorityKeyId(String? id) => 'Aussteller: ${id ?? absent}';

  static String constraints(BasicConstraints constraints) {
    final ca = 'CA: ${constraints.isCa ? 'Ja' : 'Nein'}';
    return switch (constraints.pathLength) {
      final length? => '$ca, Pfadlänge: $length',
      null => ca,
    };
  }

  /// In local time, as `28.12.2026, 14:30 Uhr`.
  static String time(DateTime time) {
    final local = time.toLocal();
    String two(int number) => '$number'.padLeft(2, '0');
    return '${two(local.day)}.${two(local.month)}.${local.year}, '
        '${two(local.hour)}:${two(local.minute)} Uhr';
  }
}
