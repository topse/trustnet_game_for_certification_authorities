import 'dart:convert';

import 'package:file_picker/file_picker.dart';

const rootFileName = 'TrustNet-Root.crt';

/// The file name of a company's CA certificate, from its [namespace]'s first
/// label.
String caFileName(String namespace) => '${namespace.split('.').first}-ca.crt';

/// Hands the CSV text to the browser as a file.
Future<void> downloadCsv(String fileName, String text) => FilePicker.saveFile(
  fileName: fileName,
  bytes: utf8.encode(text),
  mimeType: 'text/csv',
);

/// Hands the PEM text to the browser as a file.
Future<void> downloadPem(String fileName, String pem) => FilePicker.saveFile(
  fileName: fileName,
  bytes: utf8.encode(pem),
  mimeType: 'application/x-pem-file',
);
