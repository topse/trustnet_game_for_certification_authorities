import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../files/upload_check.dart';
import '../server/api_client.dart';
import 'company_model.dart';

/// The state of publishing that lives in this browser only: what was entered
/// and what became of the last file. It outlasts the page.
class RevocationModel extends ChangeNotifier {
  RevocationModel(this.company) {
    company.addListener(_follow);
    _follow();
  }

  final CompanyModel company;

  final _api = di<TrustNetApi>();

  final pasted = TextEditingController();

  String? _slug;
  PublishedRevocationList? _list;
  bool _paused = false;

  /// A list of this browser is on its way; its answer changes the own list.
  bool _sending = false;
  bool _disposed = false;

  /// Why the last list was not published.
  ApiException? get failure => _failure;
  ApiException? _failure;

  /// The last file was too large to be sent.
  bool get fileTooLarge => _fileTooLarge;
  bool _fileTooLarge = false;

  /// The last file was not sent, as something else was on its way.
  bool get held => _held;
  bool _held = false;

  /// The last list was taken.
  bool get published => _published;
  bool _published = false;

  /// What was said about the last file goes once it may be outdated.
  void _follow() {
    final view = company.feed.data?.company;
    final slug = view?.slug;
    final list = view?.revocationList;
    final paused = view?.game.round?.paused ?? false;
    final another = slug != _slug;
    final outdated =
        another || (!_sending && list != _list) || (_paused && !paused);
    _slug = slug;
    _list = list;
    _paused = paused;
    if (another) pasted.clear();
    if (outdated) reset();
  }

  void reset() {
    _failure = null;
    _fileTooLarge = _held = _published = false;
    notifyListeners();
  }

  Future<void> submit(List<int> bytes) async {
    // A revocation list is signed just as a certificate is.
    final problem = checkUpload(bytes, expected: isDerCertificate);
    _published = false;
    _held = problem != UploadProblem.privateKey && company.busy;
    _fileTooLarge = problem == UploadProblem.tooLarge;
    // The server would refuse these for the same reason, had it seen them.
    _failure = switch (problem) {
      UploadProblem.privateKey => const RefusedException(
        ApiErrorCode.containsPrivateKey,
      ),
      UploadProblem.notExpected => const RefusedException(
        ApiErrorCode.notARevocationList,
      ),
      UploadProblem.tooLarge || null => null,
    };
    notifyListeners();
    if (problem != null || _held) return;
    final slug = _slug;
    _sending = true;
    final failure = await company.send(
      (token) => _api.publishRevocationList(token, base64Encode(bytes)),
    );
    _sending = false;
    if (_disposed || slug != _slug) return;
    _failure = failure;
    _published = failure == null;
    if (_published) pasted.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    company.removeListener(_follow);
    pasted.dispose();
    super.dispose();
  }
}
