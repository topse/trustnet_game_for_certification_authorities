import 'dart:math';
import 'dart:typed_data';

import 'package:trustnet_shared/trustnet_shared.dart'
    show ApiErrorCode, Station, StationAction;

import '../catalog/station_texts.dart';
import '../game/refusal.dart';
import '../pki/pki.dart';
import 'station_chain.dart';

/// One way through a workbench station (Spielregeln §13.4), shared by the
/// devices of a company.
class StationRun {
  StationRun(
    this.station, {
    required this.chain,
    required int firstStage,
    required this._random,
  }) : _stage = firstStage {
    _steps = switch (station) {
      Station.sign => _signing(chain),
      Station.verify => _verifying(chain),
    };
    _enter(0);
  }

  final Station station;
  final StationChain chain;

  final Random _random;
  late final List<_Step> _steps;

  int _stage;

  /// Rises with every click and answer that was accepted.
  int get stage => _stage;

  late int _stepNumber;

  /// From 0.
  int get stepNumber => _stepNumber;
  int get stepCount => _steps.length;
  _Step get _step => _steps[_stepNumber];

  bool _finished = false;
  bool get finished => _finished;

  StationTexts get _texts => chain.texts;

  String get introduction => switch (station) {
    Station.sign => _texts.signingIntroduction,
    Station.verify => _texts.verifyingIntroduction,
  };

  String? get lesson => !finished
      ? null
      : switch (station) {
          Station.sign => StationTexts.signingLesson,
          Station.verify => StationTexts.verifyingLesson,
        };

  String? get instruction => finished ? null : _step.instruction;

  Certificate get certificate => _step.certificate;

  /// Whether the content on the workbench is not that of [certificate].
  bool _tampered = false;
  bool get tampered => _tampered;

  Uint8List? _digest;
  Uint8List? get digestOfContent => _digest;

  ({Certificate key, SignatureSteps steps})? _opened;

  /// What the key of a certificate has made of the signature.
  ({Certificate key, SignatureSteps steps})? get opened => _opened;

  bool get showsContentOrigin => !finished && _step.showsContentOrigin;

  /// Station A begins with a certificate that has no signature yet.
  late bool _signatureShown = station == Station.verify;
  bool get signatureShown => _signatureShown;

  String? get lock =>
      station == Station.sign && signatureShown ? _texts.lock : null;

  OpenQuestion? _question;

  /// The question of this step, once it was asked.
  OpenQuestion? get question => finished ? null : _question;

  String? get remark {
    final digest = _digest;
    if (digest == null || finished) return null;
    final opened = _opened;
    if (opened == null) return _step.remark;
    final fromSignature = opened.steps.digestFromSignature;
    if (fromSignature == null) return null;
    return _texts.result(
      certificate: nameOf(certificate),
      key: nameOf(opened.key),
      ownKey: opened.key == certificate,
      matches: sameBytes(digest, fromSignature),
    );
  }

  bool get _answered => _question?.answered ?? false;

  bool get _handlesDone => _step.handles.every(
    (handle) => switch (handle) {
      StationAction.computeDigest => _digest != null,
      StationAction.openSignature => _opened != null,
      // Nothing to be done before the digest of the changed content.
      _ => true,
    },
  );

  /// What can be clicked now, answers aside.
  List<StationAction> get possibleActions => [
    StationAction.start,
    if (!finished) ...[
      if (_step.question == null ? _handlesDone : _answered && _handlesDone)
        StationAction.next,
      if (_canComputeDigest) StationAction.computeDigest,
      if (_step.handles.contains(StationAction.openSignature) &&
          _opened == null)
        StationAction.openSignature,
      if (_step.handles.contains(StationAction.tamper))
        tampered ? StationAction.restore : StationAction.tamper,
    ],
  ];

  bool get _canComputeDigest =>
      _step.handles.contains(StationAction.computeDigest) &&
      _digest == null &&
      // With the wrong key there is nothing to compare it with.
      (_step.keys.isEmpty || _answered);

  /// A click meant for the state at this [stage].
  void act(StationAction action, {required int stage}) {
    if (stage != _stage || !possibleActions.contains(action)) {
      throw const Refusal(ApiErrorCode.actionNotPossible);
    }
    switch (action) {
      case StationAction.start:
        throw ArgumentError.value(action, 'action', 'makes another run');
      case StationAction.next:
        if (_stepNumber + 1 == stepCount) {
          _finished = true;
        } else {
          _enter(_stepNumber + 1);
        }
      case StationAction.computeDigest:
        _digest = tampered
            ? digestWithCaRight(certificate)
            : _digestOf(certificate);
      case StationAction.openSignature:
        _open(certificate);
      case StationAction.tamper:
        _tampered = true;
        _digest = null;
      case StationAction.restore:
        _restore();
    }
    _askIfDue();
    _stage++;
  }

  /// An answer meant for the state at this [stage]. Says whether it is right.
  bool answer(int position, {required int stage}) {
    final question = _question;
    if (stage != _stage || finished || question == null || question.answered) {
      throw const Refusal(ApiErrorCode.actionNotPossible);
    }
    if (position < 0 || position >= question.answers.length) {
      throw const Refusal(ApiErrorCode.invalidRequest);
    }
    final chosen = question._choose(position);
    if (_step.keys.isNotEmpty) _open(_step.keys[chosen]);
    if (question.answered && _step.signs) _signatureShown = true;
    _stage++;
    return question.answered;
  }

  void _restore() {
    _tampered = false;
    _digest = _digestOf(certificate);
  }

  void _open(Certificate key) =>
      _opened = (key: key, steps: signatureSteps(certificate, key));

  /// The values stay as long as the certificate does. A changed content is put
  /// back.
  void _enter(int number) {
    if (tampered) _restore();
    if (number > 0 && _steps[number].certificate != certificate) {
      _digest = null;
      _opened = null;
    }
    _stepNumber = number;
    _question = null;
    _askIfDue();
  }

  void _askIfDue() {
    final question = _step.question;
    if (question == null || _question != null) return;
    if (_step.asksLast) {
      final toTamper = _step.handles.contains(StationAction.tamper);
      if (!_handlesDone || toTamper && !tampered) return;
    }
    _question = OpenQuestion._(question, _random);
  }

  static List<_Step> _signing(StationChain chain) {
    final texts = chain.texts;
    final certificate = chain.ca;
    return [
      _Step(
        certificate,
        instruction: texts.assembleContent,
        showsContentOrigin: true,
      ),
      _Step(certificate, question: texts.keyInContent),
      _Step(
        certificate,
        instruction: texts.computeDigest,
        handles: const {StationAction.computeDigest},
        remark: texts.digestRemark,
      ),
      _Step(
        certificate,
        instruction: texts.signDigest,
        question: texts.signingKey,
        signs: true,
      ),
      _Step(certificate, question: texts.whoCanVerify),
    ];
  }

  static List<_Step> _verifying(StationChain chain) {
    final StationChain(:texts, :root, :ca, :server!) = chain;
    return [
      _Step(server, question: texts.keyForServer, keys: [ca, root, server]),
      _Step(
        server,
        instruction: texts.compareDigests,
        handles: const {StationAction.computeDigest},
      ),
      _Step(
        server,
        instruction: texts.tamper,
        handles: const {StationAction.tamper, StationAction.computeDigest},
        question: texts.neededToForge,
        asksLast: true,
      ),
      _Step(
        ca,
        instruction: texts.whoConfirmsCa,
        question: texts.keyForCa,
        keys: [root, ca, server],
        handles: const {StationAction.computeDigest},
      ),
      _Step(
        root,
        instruction: texts.openRoot,
        handles: const {
          StationAction.openSignature,
          StationAction.computeDigest,
        },
        question: texts.whyTrust,
        asksLast: true,
      ),
      _Step(server, question: texts.copiedCertificate),
    ];
  }
}

Uint8List _digestOf(Certificate certificate) =>
    signatureSteps(certificate, certificate).digestOfContent;

/// How the workbench calls a [certificate].
String nameOf(Certificate certificate) =>
    certificate.subject.commonName ?? '${certificate.subject}';

class _Step {
  const _Step(
    this.certificate, {
    this.instruction,
    this.question,
    this.asksLast = false,
    this.handles = const {},
    this.keys = const [],
    this.remark,
    this.showsContentOrigin = false,
    this.signs = false,
  });

  /// What lies on the workbench.
  final Certificate certificate;
  final String? instruction;
  final StationQuestion? question;

  /// Whether the [question] comes after the [handles], not before them.
  final bool asksLast;

  /// What has to be done by hand.
  final Set<StationAction> handles;

  /// If an answer chooses the key for the signature: whose, first that of the
  /// right answer, then those of the wrong ones.
  final List<Certificate> keys;

  /// Shown with the digest while there is nothing to compare it with.
  final String? remark;
  final bool showsContentOrigin;

  /// Whether the right answer puts the signature on the certificate.
  final bool signs;
}

/// A question that was asked, its answers in a random order.
class OpenQuestion {
  OpenQuestion._(this._question, Random random)
    : _order = List.generate(_question.wrong.length + 1, (i) => i)
        ..shuffle(random);

  final StationQuestion _question;

  /// 0 stands for the right answer, all others for the wrong one before.
  final List<int> _order;

  String get text => _question.text;

  late final List<String> answers = [
    for (final answer in _order)
      answer == 0 ? _question.right : _question.wrong[answer - 1].text,
  ];

  int? _right;

  /// The position of the right answer, once it was given.
  int? get right => _right;
  bool get answered => _right != null;

  ({int answer, String explanation})? _miss;

  /// The wrong answer given last.
  ({int answer, String explanation})? get miss => _miss;

  /// Returns 0 if the answer at this [position] is right, else which of the
  /// wrong ones it is, from 1.
  int _choose(int position) {
    final chosen = _order[position];
    if (chosen == 0) {
      _right = position;
      _miss = null;
    } else {
      _miss = (
        answer: position,
        explanation: _question.wrong[chosen - 1].explanation,
      );
    }
    return chosen;
  }
}
