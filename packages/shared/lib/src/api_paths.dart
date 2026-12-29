/// Paths of the server's interface.
///
/// Requests of a company or the console carry their token as
/// `Authorization: Bearer <token>`.
abstract final class ApiPaths {
  /// GET, open: [JoinOptions].
  static const joinOptions = '/api/join-options';

  /// POST [FoundCompanyRequest], open: [CompanySession].
  static const companies = '/api/companies';

  /// POST [JoinCompanyRequest], open: [CompanySession].
  static const joinCompany = '/api/companies/join';

  /// GET, company: [CompanyView].
  static const company = '/api/company';

  /// POST without a body, company: an empty object. The token is void
  /// afterwards.
  static const leaveCompany = '/api/company/leave';

  /// POST [SubmitFileRequest] with the CSR for the company's CA, company:
  /// [CompanyView].
  static const submitCaRequest = '/api/company/ca-request';

  /// POST [ConfirmCaImportRequest], company: [CompanyView]. Refused as not
  /// possible if this isn't the certificate signed last.
  static const confirmCaImport = '/api/company/ca-import';

  /// POST [IssueCertificateRequest], company: [CompanyView]. The verdict
  /// "issue" on a request at the counter, or the replacement for a complaint.
  static const issueCertificate = '/api/company/issue';

  /// POST [RefuseRequestRequest], company: [CompanyView]. The verdict
  /// "refuse" on a request at the counter.
  static const refuseRequest = '/api/company/refuse';

  /// POST [GateVerdictRequest], company: [CompanyView].
  static const gateVerdict = '/api/company/gate-verdict';

  /// POST [SubmitFileRequest] with a revocation list, company: [CompanyView].
  /// It replaces the one published before. Refused as not possible before
  /// round 4.
  static const publishRevocationList = '/api/company/revocation-list';

  /// POST [SignatureCheckRequest], company: [SignatureSteps].
  static const signatureCheck = '/api/company/signature-check';

  /// POST [BuyHintRequest], company: [CompanyView].
  static const buyHint = '/api/company/hint';

  /// POST [SideTaskChoiceRequest], company: [CompanyView].
  static const sideTaskChoice = '/api/company/side-task/choice';

  /// POST [SubmitSideTaskRequest], company: [CompanyView].
  static const submitSideTask = '/api/company/side-task/submit';

  /// POST [DismissSideTaskRequest], company: [CompanyView].
  static const dismissSideTask = '/api/company/side-task/dismiss';

  /// POST [SideTaskCheckRequest], company: [SideTaskCheckResult].
  static const sideTaskCheck = '/api/company/side-task/signature-check';

  /// POST [SideTaskChecksumRequest], company: [SideTaskChecksum].
  static const sideTaskChecksum = '/api/company/side-task/checksum';

  /// POST [ConfirmBriefingsRequest], company: [CompanyView].
  static const confirmBriefings = '/api/company/briefings/confirm';

  /// POST [CloseBriefingRequest], company: [CompanyView].
  static const closeBriefing = '/api/company/briefing-case/close';

  /// POST a [TutorialSubmission]; answers with a [TutorialResult].
  static const tutorial = '/api/company/tutorial';

  /// POST a [StationRequest]; answers with the [CompanyView].
  static const station = '/api/company/station';

  /// GET, company: [SettlementsView]. Refused as not possible during a round.
  static const settlements = '/api/company/settlements';

  /// GET, company: [DirectoryView].
  static const directory = '/api/directory';

  /// GET, open: [ProjectionView].
  static const projection = '/api/projection';

  /// POST [ConsoleLoginRequest], open: [ConsoleSession].
  static const consoleLogin = '/api/console/login';

  /// GET, console: [ConsoleView].
  static const console = '/api/console';

  /// POST [GameActionRequest], console: [ConsoleView].
  static const consoleAction = '/api/console/action';

  /// POST [SelectAttackRequest], console: [ConsoleView].
  static const consoleAttack = '/api/console/attack';

  /// POST [GameSettings], console: [ConsoleView]. Refused as not possible
  /// during a round.
  static const consoleSettings = '/api/console/settings';

  /// POST [SelectAddressRequest], console: [ConsoleView].
  static const consoleAddress = '/api/console/address';

  /// POST without a body, console: [ConsoleView] with the addresses the server
  /// has now.
  static const consoleRefreshAddresses = '/api/console/addresses/refresh';

  /// POST [ResetOnboardingRequest], console: [ConsoleView].
  static const consoleResetOnboarding = '/api/console/onboarding/reset';

  /// POST [HoldCompanyRequest], console: [ConsoleView].
  static const consoleHold = '/api/console/hold';

  /// GET, console: [HistoryView].
  static const consoleHistory = '/api/console/history';

  /// WebSocket, open. Every message only says that something changed; the
  /// client then fetches its view again. It therefore carries no content.
  static const live = '/api/live';

  /// GET, open: the XCA package, 404 when the server has none.
  static const xcaDownload = '/downloads/xca';
}
