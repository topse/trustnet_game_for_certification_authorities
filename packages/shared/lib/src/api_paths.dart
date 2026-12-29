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

  /// GET, open: [ProjectionView].
  static const projection = '/api/projection';

  /// POST [ConsoleLoginRequest], open: [ConsoleSession].
  static const consoleLogin = '/api/console/login';

  /// GET, console: [ConsoleView].
  static const console = '/api/console';

  /// POST [GameActionRequest], console: [ConsoleView].
  static const consoleAction = '/api/console/action';

  /// POST [SelectAddressRequest], console: [ConsoleView].
  static const consoleAddress = '/api/console/address';

  /// POST without a body, console: [ConsoleView] with the addresses the server
  /// has now.
  static const consoleRefreshAddresses = '/api/console/addresses/refresh';

  /// WebSocket, open. Every message only says that something changed; the
  /// client then fetches its view again. It therefore carries no content.
  static const live = '/api/live';

  /// GET, open: the XCA package, 404 when the server has none.
  static const xcaDownload = '/downloads/xca';
}
