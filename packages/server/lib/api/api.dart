import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dart_mappable/dart_mappable.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../application/game_service.dart';
import '../domain/game/refusal.dart';
import 'live_channel.dart';
import 'xca_download.dart';

/// Room for a file of 64 KB in Base64; nothing longer is read into memory.
const _maxBodyBytes = 128 * 1024;

/// Everything the server answers: the interface under `/api`, the XCA package
/// and, for all other paths, the client.
Handler trustnetHandler({
  required GameService service,
  required String downloadsDir,
  required Handler client,
}) {
  final routes = Router(notFoundHandler: client)
    ..get(ApiPaths.joinOptions, (Request request) {
      final options = JoinOptions(
        xcaAvailable: xcaPackage(downloadsDir) != null,
      );
      return _json(options.toJson());
    })
    ..get(ApiPaths.xcaDownload, (Request request) => xcaDownload(downloadsDir))
    ..post(ApiPaths.companies, (Request request) async {
      final body = await _read(request, FoundCompanyRequestMapper.fromJson);
      return _json(service.found(body.name).toJson());
    })
    ..post(ApiPaths.joinCompany, (Request request) async {
      final body = await _read(request, JoinCompanyRequestMapper.fromJson);
      return _json(service.join(body.joinCode).toJson());
    })
    ..get(
      ApiPaths.company,
      (Request request) => _json(service.companyView(_token(request)).toJson()),
    )
    ..post(ApiPaths.leaveCompany, (Request request) {
      service.leave(_token(request));
      return _json('{}');
    })
    ..post(ApiPaths.submitCaRequest, (Request request) async {
      final file = await _submittedFile(request);
      return _json(service.submitCaRequest(_token(request), file).toJson());
    })
    ..post(ApiPaths.confirmCaImport, (Request request) async {
      final body = await _read(request, ConfirmCaImportRequestMapper.fromJson);
      return _json(
        service.confirmCaImport(_token(request), body.fingerprint).toJson(),
      );
    })
    ..post(ApiPaths.tutorial, (Request request) async {
      final (:step, :file) = await _read(request, (json) {
        final body = TutorialSubmissionMapper.fromJson(json);
        final content = body.content;
        return (
          step: body.step,
          file: content == null ? null : base64.decode(content),
        );
      });
      return _json(
        service.submitTutorialStep(_token(request), step, file).toJson(),
      );
    })
    ..post(ApiPaths.station, (Request request) async {
      final body = await _read(request, StationRequestMapper.fromJson);
      return _json(service.useStation(_token(request), body).toJson());
    })
    ..post(ApiPaths.issueCertificate, (Request request) async {
      final (:caseId, :file) = await _read(request, (json) {
        final body = IssueCertificateRequestMapper.fromJson(json);
        return (caseId: body.caseId, file: base64.decode(body.content));
      });
      return _json(
        service.issueCertificate(_token(request), caseId, file).toJson(),
      );
    })
    ..post(ApiPaths.publishRevocationList, (Request request) async {
      final file = await _submittedFile(request);
      return _json(
        service.publishRevocationList(_token(request), file).toJson(),
      );
    })
    ..post(ApiPaths.refuseRequest, (Request request) async {
      final body = await _read(request, RefuseRequestRequestMapper.fromJson);
      return _json(
        service
            .refuseRequest(_token(request), body.caseId, body.reason)
            .toJson(),
      );
    })
    ..post(ApiPaths.gateVerdict, (Request request) async {
      final body = await _read(request, GateVerdictRequestMapper.fromJson);
      return _json(
        service
            .judgeConnection(
              _token(request),
              body.caseId,
              body.decision,
              body.reason,
            )
            .toJson(),
      );
    })
    ..post(ApiPaths.signatureCheck, (Request request) async {
      final body = await _read(request, SignatureCheckRequestMapper.fromJson);
      return _json(service.checkSignature(_token(request), body).toJson());
    })
    ..post(ApiPaths.buyHint, (Request request) async {
      final body = await _read(request, BuyHintRequestMapper.fromJson);
      return _json(
        service.buyHint(_token(request), body.caseId, body.level).toJson(),
      );
    })
    ..post(ApiPaths.sideTaskChoice, (Request request) async {
      final body = await _read(request, SideTaskChoiceRequestMapper.fromJson);
      return _json(service.chooseInSideTask(_token(request), body).toJson());
    })
    ..post(ApiPaths.submitSideTask, (Request request) async {
      final body = await _read(request, SubmitSideTaskRequestMapper.fromJson);
      return _json(
        service.submitSideTask(_token(request), body.id, body.answer).toJson(),
      );
    })
    ..post(ApiPaths.dismissSideTask, (Request request) async {
      final body = await _read(request, DismissSideTaskRequestMapper.fromJson);
      return _json(service.dismissSideTask(_token(request), body.id).toJson());
    })
    ..post(ApiPaths.sideTaskCheck, (Request request) async {
      final body = await _read(request, SideTaskCheckRequestMapper.fromJson);
      return _json(
        service.checkSideTaskSignature(_token(request), body).toJson(),
      );
    })
    ..post(ApiPaths.confirmBriefings, (Request request) async {
      final body = await _read(request, ConfirmBriefingsRequestMapper.fromJson);
      return _json(
        service.confirmBriefings(_token(request), body.round).toJson(),
      );
    })
    ..post(ApiPaths.closeBriefing, (Request request) async {
      final body = await _read(request, CloseBriefingRequestMapper.fromJson);
      return _json(
        service.closeBriefing(_token(request), body.caseId).toJson(),
      );
    })
    ..get(
      ApiPaths.settlements,
      (Request request) => _json(service.settlements(_token(request)).toJson()),
    )
    ..get(
      ApiPaths.directory,
      (Request request) =>
          _json(service.directoryView(_token(request)).toJson()),
    )
    ..get(
      ApiPaths.projection,
      (Request request) => _json(service.projectionView().toJson()),
    )
    ..post(ApiPaths.consoleLogin, (Request request) async {
      final body = await _read(request, ConsoleLoginRequestMapper.fromJson);
      return _json(service.logInToConsole(body.password).toJson());
    })
    ..get(
      ApiPaths.console,
      (Request request) => _json(service.consoleView(_token(request)).toJson()),
    )
    ..post(ApiPaths.consoleAction, (Request request) async {
      final body = await _read(request, GameActionRequestMapper.fromJson);
      return _json(
        service
            .act(
              _token(request),
              body.action,
              shownStep: body.shownStep,
              round: body.round,
            )
            .toJson(),
      );
    })
    ..post(ApiPaths.consoleAttack, (Request request) async {
      final body = await _read(request, SelectAttackRequestMapper.fromJson);
      return _json(service.selectAttack(_token(request), body.id).toJson());
    })
    ..post(ApiPaths.consoleSettings, (Request request) async {
      final body = await _read(request, GameSettingsMapper.fromJson);
      return _json(service.changeSettings(_token(request), body).toJson());
    })
    ..post(ApiPaths.consoleAddress, (Request request) async {
      final body = await _read(request, SelectAddressRequestMapper.fromJson);
      return _json(
        service.selectAddress(_token(request), body.address).toJson(),
      );
    })
    ..post(ApiPaths.consoleRefreshAddresses, (Request request) async {
      final view = await service.refreshAddresses(_token(request));
      return _json(view.toJson());
    })
    ..post(ApiPaths.consoleResetOnboarding, (Request request) async {
      final body = await _read(request, ResetOnboardingRequestMapper.fromJson);
      return _json(
        service.resetOnboarding(_token(request), body.slug).toJson(),
      );
    })
    ..post(ApiPaths.consoleHold, (Request request) async {
      final body = await _read(request, HoldCompanyRequestMapper.fromJson);
      return _json(
        service
            .holdCompany(_token(request), body.slug, held: body.held)
            .toJson(),
      );
    })
    ..get(
      ApiPaths.consoleHistory,
      (Request request) => _json(service.history(_token(request)).toJson()),
    )
    ..get(ApiPaths.live, liveChannel(service))
    // Without these, unknown paths of the interface would reach the client.
    ..all('/api', _notFound)
    ..all('/api/<rest|.*>', _notFound);

  return const Pipeline().addMiddleware(_interface).addHandler(routes.call);
}

Response _notFound(Request request) => Response.notFound('Not found');

/// Turns refusals into answers and keeps the interface out of every cache.
Handler _interface(Handler inner) => (request) async {
  Response response;
  try {
    response = await inner(request);
  } on Refusal catch (refusal) {
    response = _json(
      ApiError(refusal.code).toJson(),
      status: switch (refusal.code) {
        ApiErrorCode.unauthorized || ApiErrorCode.wrongPassword => 401,
        ApiErrorCode.actionNotPossible ||
        ApiErrorCode.notDuringRound ||
        ApiErrorCode.caseClosed => 409,
        _ => 400,
      },
    );
  }
  final segments = request.url.pathSegments;
  if (segments.firstOrNull != 'api') return response;
  return response.change(headers: {'cache-control': 'no-store'});
};

Future<List<int>> _submittedFile(Request request) => _read(
  request,
  (json) => base64.decode(SubmitFileRequestMapper.fromJson(json).content),
);

/// Reads the body as one of the interface's data types.
Future<T> _read<T>(Request request, T Function(String) decode) async {
  try {
    return decode(await _body(request));
  } on FormatException {
    throw const Refusal(ApiErrorCode.invalidRequest);
  } on MapperException {
    throw const Refusal(ApiErrorCode.invalidRequest);
    // Valid JSON of the wrong kind fails as a cast.
    // ignore: avoid_catching_errors
  } on TypeError {
    throw const Refusal(ApiErrorCode.invalidRequest);
  }
}

/// The body as text, refused as soon as it grows beyond [_maxBodyBytes].
Future<String> _body(Request request) async {
  const tooLong = Refusal(ApiErrorCode.invalidRequest);
  if ((request.contentLength ?? 0) > _maxBodyBytes) throw tooLong;
  final bytes = BytesBuilder(copy: false);
  await for (final chunk in request.read()) {
    bytes.add(chunk);
    if (bytes.length > _maxBodyBytes) throw tooLong;
  }
  return utf8.decode(bytes.takeBytes());
}

String? _token(Request request) {
  final header = request.headers[HttpHeaders.authorizationHeader];
  if (header == null || !header.startsWith('Bearer ')) return null;
  return header.substring('Bearer '.length);
}

Response _json(String body, {int status = 200}) => Response(
  status,
  body: body,
  headers: {'content-type': 'application/json; charset=utf-8'},
);
