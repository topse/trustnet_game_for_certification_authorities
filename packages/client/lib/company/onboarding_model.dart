import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../files/upload_check.dart';
import '../server/api_client.dart';
import 'company_model.dart';

/// The state of the onboarding step that lives in this browser only: what was
/// entered and why the last request failed.
class OnboardingModel extends ChangeNotifier {
  OnboardingModel(this.company);

  final CompanyModel company;

  final _api = di<TrustNetApi>();

  final pasted = TextEditingController();

  bool _disposed = false;

  /// Why the last CSR was not accepted.
  ApiException? get submitFailure => _submitFailure;
  ApiException? _submitFailure;

  /// The last file was too large to be sent.
  bool get fileTooLarge => _fileTooLarge;
  bool _fileTooLarge = false;

  /// Why the import was not confirmed.
  ApiException? get confirmFailure => _confirmFailure;
  ApiException? _confirmFailure;

  /// Another CSR is to be submitted although one is signed.
  bool get replacing => _replacing;
  bool _replacing = false;

  /// The fingerprint of the certificate whose import was ticked.
  String? _ticked;

  /// The fingerprint of the certificate last downloaded or ticked.
  String? _taken;

  /// Where the focus goes once a CSR is signed.
  final downloadFocus = FocusNode();

  /// Another certificate has taken the place of the one downloaded or ticked.
  bool replaced(CertificateDetails certificate) =>
      _taken != null && _taken != certificate.fingerprint;

  void downloaded(CertificateDetails certificate) {
    _taken = certificate.fingerprint;
    notifyListeners();
  }

  /// The tick counts for one certificate: a new one has to be imported again.
  bool imported(CertificateDetails certificate) =>
      _ticked == certificate.fingerprint;

  void tickImported(CertificateDetails certificate, {required bool value}) {
    _ticked = value ? certificate.fingerprint : null;
    if (value) _taken = certificate.fingerprint;
    _confirmFailure = null;
    notifyListeners();
  }

  void replace() {
    _replacing = true;
    notifyListeners();
  }

  Future<void> submit(List<int> bytes) async {
    if (company.busy) return;
    final problem = checkUpload(bytes, expected: isDerCsr);
    _fileTooLarge = problem == UploadProblem.tooLarge;
    // The server would refuse these for the same reason, had it seen them.
    _submitFailure = switch (problem) {
      UploadProblem.privateKey => const RefusedException(
        ApiErrorCode.containsPrivateKey,
      ),
      UploadProblem.notExpected => const RefusedException(ApiErrorCode.notACsr),
      UploadProblem.tooLarge || null => null,
    };
    _confirmFailure = null;
    notifyListeners();
    if (problem != null) return;
    final failure = await company.send(
      (token) => _api.submitCaRequest(token, base64Encode(bytes)),
    );
    if (_disposed) return;
    _submitFailure = failure;
    if (failure == null) {
      _replacing = false;
      _ticked = _taken = null;
      pasted.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) downloadFocus.requestFocus();
      });
    }
    notifyListeners();
  }

  Future<void> confirmImport() async {
    final fingerprint = _ticked;
    if (company.busy || fingerprint == null) return;
    _confirmFailure = null;
    notifyListeners();
    final failure = await company.send((token) async {
      final view = await _api.confirmCaImport(token, fingerprint);
      // Before the view is shown, so that the notice it brings takes the focus.
      company.focusNotice();
      return view;
    });
    if (_disposed) return;
    _confirmFailure = failure;
    // Whatever was ticked, the server does not take it.
    if (failure is RefusedException) _ticked = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    pasted.dispose();
    downloadFocus.dispose();
    super.dispose();
  }
}
