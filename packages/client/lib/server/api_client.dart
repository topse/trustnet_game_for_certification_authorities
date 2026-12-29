import 'dart:async';
import 'dart:convert';

import 'package:dart_mappable/dart_mappable.dart';
import 'package:http/http.dart' as http;
import 'package:trustnet_shared/trustnet_shared.dart';

/// Why a request did not give an answer.
sealed class ApiException implements Exception {
  const ApiException();
}

/// The server refused the request.
class RefusedException extends ApiException {
  const RefusedException(this.code);

  final ApiErrorCode code;

  @override
  String toString() => 'RefusedException(${code.name})';
}

/// No server, or nothing readable from it.
class NoConnectionException extends ApiException {
  const NoConnectionException();

  @override
  String toString() => 'NoConnectionException';
}

/// The server's interface (ApiPaths) under the page's own [origin].
class TrustNetApi {
  TrustNetApi(this._client, this.origin);

  final http.Client _client;
  final Uri origin;

  /// A request without an answer in this time counts as no connection.
  static const _timeout = Duration(seconds: 10);

  Uri get liveUri => origin.replace(
    scheme: origin.scheme == 'https' ? 'wss' : 'ws',
    path: ApiPaths.live,
  );

  Future<JoinOptions> joinOptions() =>
      _get(ApiPaths.joinOptions, JoinOptionsMapper.fromJson);

  Future<CompanySession> found(String name) => _post(
    ApiPaths.companies,
    FoundCompanyRequest(name).toJson(),
    CompanySessionMapper.fromJson,
  );

  Future<CompanySession> join(String joinCode) => _post(
    ApiPaths.joinCompany,
    JoinCompanyRequest(joinCode).toJson(),
    CompanySessionMapper.fromJson,
  );

  Future<CompanyView> company(String token) =>
      _get(ApiPaths.company, CompanyViewMapper.fromJson, token: token);

  Future<void> leave(String token) =>
      _post(ApiPaths.leaveCompany, '', (_) {}, token: token);

  /// [content] is the file in Base64.
  Future<CompanyView> submitCaRequest(String token, String content) => _post(
    ApiPaths.submitCaRequest,
    SubmitFileRequest(content).toJson(),
    CompanyViewMapper.fromJson,
    token: token,
  );

  /// [fingerprint] names the CA certificate the company has imported.
  Future<CompanyView> confirmCaImport(String token, String fingerprint) =>
      _post(
        ApiPaths.confirmCaImport,
        ConfirmCaImportRequest(fingerprint).toJson(),
        CompanyViewMapper.fromJson,
        token: token,
      );

  /// [content] is the certificate file in Base64.
  Future<CompanyView> issueCertificate(
    String token,
    String caseId,
    String content,
  ) => _post(
    ApiPaths.issueCertificate,
    IssueCertificateRequest(caseId: caseId, content: content).toJson(),
    CompanyViewMapper.fromJson,
    token: token,
  );

  Future<CompanyView> refuseRequest(
    String token,
    RefuseRequestRequest refusal,
  ) => _post(
    ApiPaths.refuseRequest,
    refusal.toJson(),
    CompanyViewMapper.fromJson,
    token: token,
  );

  /// [content] is the revocation list file in Base64.
  Future<CompanyView> publishRevocationList(String token, String content) =>
      _post(
        ApiPaths.publishRevocationList,
        SubmitFileRequest(content).toJson(),
        CompanyViewMapper.fromJson,
        token: token,
      );

  Future<CompanyView> gateVerdict(String token, GateVerdictRequest verdict) =>
      _post(
        ApiPaths.gateVerdict,
        verdict.toJson(),
        CompanyViewMapper.fromJson,
        token: token,
      );

  Future<SignatureSteps> signatureCheck(
    String token,
    SignatureCheckRequest check,
  ) => _post(
    ApiPaths.signatureCheck,
    check.toJson(),
    SignatureStepsMapper.fromJson,
    token: token,
  );

  Future<CompanyView> confirmBriefings(String token, int round) => _post(
    ApiPaths.confirmBriefings,
    ConfirmBriefingsRequest(round).toJson(),
    CompanyViewMapper.fromJson,
    token: token,
  );

  Future<CompanyView> closeBriefing(String token, String caseId) => _post(
    ApiPaths.closeBriefing,
    CloseBriefingRequest(caseId).toJson(),
    CompanyViewMapper.fromJson,
    token: token,
  );

  Future<TutorialResult> tutorial(
    String token,
    TutorialSubmission submission,
  ) => _post(
    ApiPaths.tutorial,
    submission.toJson(),
    TutorialResultMapper.fromJson,
    token: token,
  );

  Future<CompanyView> station(String token, StationRequest request) => _post(
    ApiPaths.station,
    request.toJson(),
    CompanyViewMapper.fromJson,
    token: token,
  );

  Future<SettlementsView> settlements(String token) =>
      _get(ApiPaths.settlements, SettlementsViewMapper.fromJson, token: token);

  Future<ConsoleView> selectAttack(String token, String id) => _post(
    ApiPaths.consoleAttack,
    SelectAttackRequest(id).toJson(),
    ConsoleViewMapper.fromJson,
    token: token,
  );

  Future<ConsoleView> changeSettings(String token, GameSettings settings) =>
      _post(
        ApiPaths.consoleSettings,
        settings.toJson(),
        ConsoleViewMapper.fromJson,
        token: token,
      );

  Future<ConsoleView> holdCompany(String token, HoldCompanyRequest request) =>
      _post(
        ApiPaths.consoleHold,
        request.toJson(),
        ConsoleViewMapper.fromJson,
        token: token,
      );

  Future<HistoryView> history(String token) =>
      _get(ApiPaths.consoleHistory, HistoryViewMapper.fromJson, token: token);

  Future<CompanyView> buyHint(String token, BuyHintRequest hint) => _post(
    ApiPaths.buyHint,
    hint.toJson(),
    CompanyViewMapper.fromJson,
    token: token,
  );

  Future<CompanyView> chooseSideTask(
    String token,
    SideTaskChoiceRequest choice,
  ) => _post(
    ApiPaths.sideTaskChoice,
    choice.toJson(),
    CompanyViewMapper.fromJson,
    token: token,
  );

  Future<CompanyView> submitSideTask(
    String token,
    SubmitSideTaskRequest submission,
  ) => _post(
    ApiPaths.submitSideTask,
    submission.toJson(),
    CompanyViewMapper.fromJson,
    token: token,
  );

  Future<CompanyView> dismissSideTask(String token, String id) => _post(
    ApiPaths.dismissSideTask,
    DismissSideTaskRequest(id).toJson(),
    CompanyViewMapper.fromJson,
    token: token,
  );

  Future<SideTaskCheckResult> checkSideTaskSignature(
    String token,
    SideTaskCheckRequest check,
  ) => _post(
    ApiPaths.sideTaskCheck,
    check.toJson(),
    SideTaskCheckResultMapper.fromJson,
    token: token,
  );

  Future<SideTaskChecksum> sideTaskChecksum(
    String token,
    SideTaskChecksumRequest request,
  ) => _post(
    ApiPaths.sideTaskChecksum,
    request.toJson(),
    SideTaskChecksumMapper.fromJson,
    token: token,
  );

  Future<DirectoryView> directory(String token) =>
      _get(ApiPaths.directory, DirectoryViewMapper.fromJson, token: token);

  Future<ProjectionView> projection() =>
      _get(ApiPaths.projection, ProjectionViewMapper.fromJson);

  Future<ConsoleSession> logInToConsole(String password) => _post(
    ApiPaths.consoleLogin,
    ConsoleLoginRequest(password).toJson(),
    ConsoleSessionMapper.fromJson,
  );

  Future<ConsoleView> console(String token) =>
      _get(ApiPaths.console, ConsoleViewMapper.fromJson, token: token);

  Future<ConsoleView> act(
    String token,
    GameAction action, {
    SettlementStep? shownStep,
    int? round,
  }) => _post(
    ApiPaths.consoleAction,
    GameActionRequest(action, shownStep: shownStep, round: round).toJson(),
    ConsoleViewMapper.fromJson,
    token: token,
  );

  Future<ConsoleView> selectAddress(String token, String address) => _post(
    ApiPaths.consoleAddress,
    SelectAddressRequest(address).toJson(),
    ConsoleViewMapper.fromJson,
    token: token,
  );

  Future<ConsoleView> refreshAddresses(String token) => _post(
    ApiPaths.consoleRefreshAddresses,
    '',
    ConsoleViewMapper.fromJson,
    token: token,
  );

  Future<ConsoleView> resetOnboarding(String token, String slug) => _post(
    ApiPaths.consoleResetOnboarding,
    ResetOnboardingRequest(slug).toJson(),
    ConsoleViewMapper.fromJson,
    token: token,
  );

  Future<T> _get<T>(String path, T Function(String) decode, {String? token}) =>
      _read(
        () => _client.get(origin.resolve(path), headers: _headers(token)),
        decode,
      );

  Future<T> _post<T>(
    String path,
    String body,
    T Function(String) decode, {
    String? token,
  }) => _read(
    () => _client.post(
      origin.resolve(path),
      headers: {..._headers(token), 'content-type': 'application/json'},
      body: body,
    ),
    decode,
  );

  Map<String, String> _headers(String? token) => {
    if (token != null) 'authorization': 'Bearer $token',
  };

  Future<T> _read<T>(
    Future<http.Response> Function() send,
    T Function(String) decode,
  ) async {
    final http.Response response;
    try {
      response = await send().timeout(_timeout);
    } on http.ClientException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    }
    try {
      final body = utf8.decode(response.bodyBytes);
      if (response.statusCode == 200) return decode(body);
      throw RefusedException(ApiErrorMapper.fromJson(body).code);
      // Something else answered, for example a proxy's error page.
    } on FormatException {
      throw const NoConnectionException();
    } on MapperException {
      throw const NoConnectionException();
    }
  }
}
