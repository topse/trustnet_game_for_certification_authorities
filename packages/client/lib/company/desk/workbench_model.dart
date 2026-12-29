import 'package:flutter/foundation.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../../server/api_client.dart';
import '../company_model.dart';

/// How the workbench is used (Bildschirme.md §2.16).
enum WorkbenchMode {
  /// The pupil triggers both steps; then the result goes into the case's list.
  byHand,

  /// The result is already there; the fields are filled.
  quick,
}

/// One signature check on the workbench.
class WorkbenchModel extends ChangeNotifier {
  WorkbenchModel({
    required this.company,
    required this.request,
    required this.mode,
    this.onResult,
  }) {
    load();
  }

  final CompanyModel company;

  /// What is checked; how far it is completed is set for every call.
  final SignatureCheckRequest request;
  final WorkbenchMode mode;

  /// There is a result to put into the case's list.
  final VoidCallback? onResult;

  bool _disposed = false;

  /// The values, once the server has answered.
  SignatureSteps? get steps => _steps;
  SignatureSteps? _steps;

  ApiException? get failure => _failure;
  ApiException? _failure;

  /// Why the result may not be in the case's list.
  ApiException? get recordFailure => _recordFailure;
  ApiException? _recordFailure;

  bool get digestShown => mode == WorkbenchMode.quick || _digestComputed;
  bool _digestComputed = false;

  bool get openedShown => mode == WorkbenchMode.quick || _signatureOpened;
  bool _signatureOpened = false;

  /// Both digests are there to be compared.
  bool get complete => _steps != null && digestShown && openedShown;

  Future<void> load() async {
    _failure = null;
    notifyListeners();
    try {
      _steps = await company.checkSignature(_asking(completed: false));
    } on ApiException catch (failure) {
      _failure = failure;
    }
    if (_disposed) return;
    notifyListeners();
    // There is nothing to trigger.
    if (mode == WorkbenchMode.byHand && _steps?.available == false) {
      await record();
    }
  }

  void computeDigest() {
    _digestComputed = true;
    notifyListeners();
    _recordIfComplete();
  }

  void openSignature() {
    _signatureOpened = true;
    notifyListeners();
    _recordIfComplete();
  }

  void _recordIfComplete() {
    if (mode == WorkbenchMode.byHand && complete) record();
  }

  /// Puts the result into the case's list.
  Future<void> record() async {
    onResult?.call();
    _recordFailure = null;
    notifyListeners();
    try {
      await company.checkSignature(_asking(completed: true));
    } on ApiException catch (failure) {
      _recordFailure = failure;
    }
    if (!_disposed) notifyListeners();
  }

  SignatureCheckRequest _asking({required bool completed}) =>
      request.copyWith(completed: completed);

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
