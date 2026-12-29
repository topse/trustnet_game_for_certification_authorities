// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'tutorial.dart';

class TutorialStepMapper extends EnumMapper<TutorialStep> {
  TutorialStepMapper._();

  static TutorialStepMapper? _instance;
  static TutorialStepMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TutorialStepMapper._());
    }
    return _instance!;
  }

  static TutorialStep fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  TutorialStep decode(dynamic value) {
    switch (value) {
      case r'database':
        return TutorialStep.database;
      case r'keyPair':
        return TutorialStep.keyPair;
      case r'practiceRoot':
        return TutorialStep.practiceRoot;
      case r'subCaRequest':
        return TutorialStep.subCaRequest;
      case r'subCa':
        return TutorialStep.subCa;
      case r'serverCertificate':
        return TutorialStep.serverCertificate;
      case r'revocation':
        return TutorialStep.revocation;
      case r'onboarding':
        return TutorialStep.onboarding;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(TutorialStep self) {
    switch (self) {
      case TutorialStep.database:
        return r'database';
      case TutorialStep.keyPair:
        return r'keyPair';
      case TutorialStep.practiceRoot:
        return r'practiceRoot';
      case TutorialStep.subCaRequest:
        return r'subCaRequest';
      case TutorialStep.subCa:
        return r'subCa';
      case TutorialStep.serverCertificate:
        return r'serverCertificate';
      case TutorialStep.revocation:
        return r'revocation';
      case TutorialStep.onboarding:
        return r'onboarding';
    }
  }
}

extension TutorialStepMapperExtension on TutorialStep {
  String toValue() {
    TutorialStepMapper.ensureInitialized();
    return MapperContainer.globals.toValue<TutorialStep>(this) as String;
  }
}

class StationMapper extends EnumMapper<Station> {
  StationMapper._();

  static StationMapper? _instance;
  static StationMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = StationMapper._());
    }
    return _instance!;
  }

  static Station fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  Station decode(dynamic value) {
    switch (value) {
      case r'sign':
        return Station.sign;
      case r'verify':
        return Station.verify;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(Station self) {
    switch (self) {
      case Station.sign:
        return r'sign';
      case Station.verify:
        return r'verify';
    }
  }
}

extension StationMapperExtension on Station {
  String toValue() {
    StationMapper.ensureInitialized();
    return MapperContainer.globals.toValue<Station>(this) as String;
  }
}

class TutorialFaultMapper extends EnumMapper<TutorialFault> {
  TutorialFaultMapper._();

  static TutorialFaultMapper? _instance;
  static TutorialFaultMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TutorialFaultMapper._());
    }
    return _instance!;
  }

  static TutorialFault fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  TutorialFault decode(dynamic value) {
    switch (value) {
      case r'notAPublicKey':
        return TutorialFault.notAPublicKey;
      case r'notACertificate':
        return TutorialFault.notACertificate;
      case r'notACsr':
        return TutorialFault.notACsr;
      case r'notARevocationList':
        return TutorialFault.notARevocationList;
      case r'keyNotRsa':
        return TutorialFault.keyNotRsa;
      case r'requestSignatureInvalid':
        return TutorialFault.requestSignatureInvalid;
      case r'notSelfSigned':
        return TutorialFault.notSelfSigned;
      case r'notACa':
        return TutorialFault.notACa;
      case r'certificateSigningMissing':
        return TutorialFault.certificateSigningMissing;
      case r'sameAsRoot':
        return TutorialFault.sameAsRoot;
      case r'notFromRequest':
        return TutorialFault.notFromRequest;
      case r'wrongIssuer':
        return TutorialFault.wrongIssuer;
      case r'pathLengthExceeded':
        return TutorialFault.pathLengthExceeded;
      case r'isCa':
        return TutorialFault.isCa;
      case r'wrongPurpose':
        return TutorialFault.wrongPurpose;
      case r'outsideValidity':
        return TutorialFault.outsideValidity;
      case r'serverCertificateNotListed':
        return TutorialFault.serverCertificateNotListed;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(TutorialFault self) {
    switch (self) {
      case TutorialFault.notAPublicKey:
        return r'notAPublicKey';
      case TutorialFault.notACertificate:
        return r'notACertificate';
      case TutorialFault.notACsr:
        return r'notACsr';
      case TutorialFault.notARevocationList:
        return r'notARevocationList';
      case TutorialFault.keyNotRsa:
        return r'keyNotRsa';
      case TutorialFault.requestSignatureInvalid:
        return r'requestSignatureInvalid';
      case TutorialFault.notSelfSigned:
        return r'notSelfSigned';
      case TutorialFault.notACa:
        return r'notACa';
      case TutorialFault.certificateSigningMissing:
        return r'certificateSigningMissing';
      case TutorialFault.sameAsRoot:
        return r'sameAsRoot';
      case TutorialFault.notFromRequest:
        return r'notFromRequest';
      case TutorialFault.wrongIssuer:
        return r'wrongIssuer';
      case TutorialFault.pathLengthExceeded:
        return r'pathLengthExceeded';
      case TutorialFault.isCa:
        return r'isCa';
      case TutorialFault.wrongPurpose:
        return r'wrongPurpose';
      case TutorialFault.outsideValidity:
        return r'outsideValidity';
      case TutorialFault.serverCertificateNotListed:
        return r'serverCertificateNotListed';
    }
  }
}

extension TutorialFaultMapperExtension on TutorialFault {
  String toValue() {
    TutorialFaultMapper.ensureInitialized();
    return MapperContainer.globals.toValue<TutorialFault>(this) as String;
  }
}

class TutorialNoteMapper extends EnumMapper<TutorialNote> {
  TutorialNoteMapper._();

  static TutorialNoteMapper? _instance;
  static TutorialNoteMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TutorialNoteMapper._());
    }
    return _instance!;
  }

  static TutorialNote fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  TutorialNote decode(dynamic value) {
    switch (value) {
      case r'commonNameIsNoHostName':
        return TutorialNote.commonNameIsNoHostName;
      case r'hasFurtherName':
        return TutorialNote.hasFurtherName;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(TutorialNote self) {
    switch (self) {
      case TutorialNote.commonNameIsNoHostName:
        return r'commonNameIsNoHostName';
      case TutorialNote.hasFurtherName:
        return r'hasFurtherName';
    }
  }
}

extension TutorialNoteMapperExtension on TutorialNote {
  String toValue() {
    TutorialNoteMapper.ensureInitialized();
    return MapperContainer.globals.toValue<TutorialNote>(this) as String;
  }
}

class StationActionMapper extends EnumMapper<StationAction> {
  StationActionMapper._();

  static StationActionMapper? _instance;
  static StationActionMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = StationActionMapper._());
    }
    return _instance!;
  }

  static StationAction fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  StationAction decode(dynamic value) {
    switch (value) {
      case r'start':
        return StationAction.start;
      case r'next':
        return StationAction.next;
      case r'computeDigest':
        return StationAction.computeDigest;
      case r'openSignature':
        return StationAction.openSignature;
      case r'tamper':
        return StationAction.tamper;
      case r'restore':
        return StationAction.restore;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(StationAction self) {
    switch (self) {
      case StationAction.start:
        return r'start';
      case StationAction.next:
        return r'next';
      case StationAction.computeDigest:
        return r'computeDigest';
      case StationAction.openSignature:
        return r'openSignature';
      case StationAction.tamper:
        return r'tamper';
      case StationAction.restore:
        return r'restore';
    }
  }
}

extension StationActionMapperExtension on StationAction {
  String toValue() {
    StationActionMapper.ensureInitialized();
    return MapperContainer.globals.toValue<StationAction>(this) as String;
  }
}

class TutorialViewMapper extends ClassMapperBase<TutorialView> {
  TutorialViewMapper._();

  static TutorialViewMapper? _instance;
  static TutorialViewMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TutorialViewMapper._());
      TutorialStepMapper.ensureInitialized();
      StationViewMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'TutorialView';

  static List<TutorialStep> _$passed(TutorialView v) => v.passed;
  static const Field<TutorialView, List<TutorialStep>> _f$passed = Field(
    'passed',
    _$passed,
  );
  static List<StationView> _$stations(TutorialView v) => v.stations;
  static const Field<TutorialView, List<StationView>> _f$stations = Field(
    'stations',
    _$stations,
  );

  @override
  final MappableFields<TutorialView> fields = const {
    #passed: _f$passed,
    #stations: _f$stations,
  };

  static TutorialView _instantiate(DecodingData data) {
    return TutorialView(
      passed: data.dec(_f$passed),
      stations: data.dec(_f$stations),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static TutorialView fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<TutorialView>(map);
  }

  static TutorialView fromJson(String json) {
    return ensureInitialized().decodeJson<TutorialView>(json);
  }
}

mixin TutorialViewMappable {
  String toJson() {
    return TutorialViewMapper.ensureInitialized().encodeJson<TutorialView>(
      this as TutorialView,
    );
  }

  Map<String, dynamic> toMap() {
    return TutorialViewMapper.ensureInitialized().encodeMap<TutorialView>(
      this as TutorialView,
    );
  }

  TutorialViewCopyWith<TutorialView, TutorialView, TutorialView> get copyWith =>
      _TutorialViewCopyWithImpl<TutorialView, TutorialView>(
        this as TutorialView,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return TutorialViewMapper.ensureInitialized().stringifyValue(
      this as TutorialView,
    );
  }

  @override
  bool operator ==(Object other) {
    return TutorialViewMapper.ensureInitialized().equalsValue(
      this as TutorialView,
      other,
    );
  }

  @override
  int get hashCode {
    return TutorialViewMapper.ensureInitialized().hashValue(
      this as TutorialView,
    );
  }
}

extension TutorialViewValueCopy<$R, $Out>
    on ObjectCopyWith<$R, TutorialView, $Out> {
  TutorialViewCopyWith<$R, TutorialView, $Out> get $asTutorialView =>
      $base.as((v, t, t2) => _TutorialViewCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class TutorialViewCopyWith<$R, $In extends TutorialView, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, TutorialStep, ObjectCopyWith<$R, TutorialStep, TutorialStep>>
  get passed;
  ListCopyWith<
    $R,
    StationView,
    StationViewCopyWith<$R, StationView, StationView>
  >
  get stations;
  $R call({List<TutorialStep>? passed, List<StationView>? stations});
  TutorialViewCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _TutorialViewCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, TutorialView, $Out>
    implements TutorialViewCopyWith<$R, TutorialView, $Out> {
  _TutorialViewCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<TutorialView> $mapper =
      TutorialViewMapper.ensureInitialized();
  @override
  ListCopyWith<$R, TutorialStep, ObjectCopyWith<$R, TutorialStep, TutorialStep>>
  get passed => ListCopyWith(
    $value.passed,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(passed: v),
  );
  @override
  ListCopyWith<
    $R,
    StationView,
    StationViewCopyWith<$R, StationView, StationView>
  >
  get stations => ListCopyWith(
    $value.stations,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(stations: v),
  );
  @override
  $R call({List<TutorialStep>? passed, List<StationView>? stations}) => $apply(
    FieldCopyWithData({
      if (passed != null) #passed: passed,
      if (stations != null) #stations: stations,
    }),
  );
  @override
  TutorialView $make(CopyWithData data) => TutorialView(
    passed: data.get(#passed, or: $value.passed),
    stations: data.get(#stations, or: $value.stations),
  );

  @override
  TutorialViewCopyWith<$R2, TutorialView, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _TutorialViewCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class StationViewMapper extends ClassMapperBase<StationView> {
  StationViewMapper._();

  static StationViewMapper? _instance;
  static StationViewMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = StationViewMapper._());
      StationMapper.ensureInitialized();
      StationRunMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'StationView';

  static Station _$station(StationView v) => v.station;
  static const Field<StationView, Station> _f$station = Field(
    'station',
    _$station,
  );
  static bool _$completed(StationView v) => v.completed;
  static const Field<StationView, bool> _f$completed = Field(
    'completed',
    _$completed,
  );
  static StationRun? _$run(StationView v) => v.run;
  static const Field<StationView, StationRun> _f$run = Field(
    'run',
    _$run,
    opt: true,
  );

  @override
  final MappableFields<StationView> fields = const {
    #station: _f$station,
    #completed: _f$completed,
    #run: _f$run,
  };

  static StationView _instantiate(DecodingData data) {
    return StationView(
      station: data.dec(_f$station),
      completed: data.dec(_f$completed),
      run: data.dec(_f$run),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static StationView fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<StationView>(map);
  }

  static StationView fromJson(String json) {
    return ensureInitialized().decodeJson<StationView>(json);
  }
}

mixin StationViewMappable {
  String toJson() {
    return StationViewMapper.ensureInitialized().encodeJson<StationView>(
      this as StationView,
    );
  }

  Map<String, dynamic> toMap() {
    return StationViewMapper.ensureInitialized().encodeMap<StationView>(
      this as StationView,
    );
  }

  StationViewCopyWith<StationView, StationView, StationView> get copyWith =>
      _StationViewCopyWithImpl<StationView, StationView>(
        this as StationView,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return StationViewMapper.ensureInitialized().stringifyValue(
      this as StationView,
    );
  }

  @override
  bool operator ==(Object other) {
    return StationViewMapper.ensureInitialized().equalsValue(
      this as StationView,
      other,
    );
  }

  @override
  int get hashCode {
    return StationViewMapper.ensureInitialized().hashValue(this as StationView);
  }
}

extension StationViewValueCopy<$R, $Out>
    on ObjectCopyWith<$R, StationView, $Out> {
  StationViewCopyWith<$R, StationView, $Out> get $asStationView =>
      $base.as((v, t, t2) => _StationViewCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class StationViewCopyWith<$R, $In extends StationView, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  StationRunCopyWith<$R, StationRun, StationRun>? get run;
  $R call({Station? station, bool? completed, StationRun? run});
  StationViewCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _StationViewCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, StationView, $Out>
    implements StationViewCopyWith<$R, StationView, $Out> {
  _StationViewCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<StationView> $mapper =
      StationViewMapper.ensureInitialized();
  @override
  StationRunCopyWith<$R, StationRun, StationRun>? get run =>
      $value.run?.copyWith.$chain((v) => call(run: v));
  @override
  $R call({Station? station, bool? completed, Object? run = $none}) => $apply(
    FieldCopyWithData({
      if (station != null) #station: station,
      if (completed != null) #completed: completed,
      if (run != $none) #run: run,
    }),
  );
  @override
  StationView $make(CopyWithData data) => StationView(
    station: data.get(#station, or: $value.station),
    completed: data.get(#completed, or: $value.completed),
    run: data.get(#run, or: $value.run),
  );

  @override
  StationViewCopyWith<$R2, StationView, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _StationViewCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class StationRunMapper extends ClassMapperBase<StationRun> {
  StationRunMapper._();

  static StationRunMapper? _instance;
  static StationRunMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = StationRunMapper._());
      CertificateDetailsMapper.ensureInitialized();
      StationActionMapper.ensureInitialized();
      StationChoiceMapper.ensureInitialized();
      OpenedSignatureMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'StationRun';

  static int _$stage(StationRun v) => v.stage;
  static const Field<StationRun, int> _f$stage = Field('stage', _$stage);
  static int _$step(StationRun v) => v.step;
  static const Field<StationRun, int> _f$step = Field('step', _$step);
  static int _$stepCount(StationRun v) => v.stepCount;
  static const Field<StationRun, int> _f$stepCount = Field(
    'stepCount',
    _$stepCount,
  );
  static String _$introduction(StationRun v) => v.introduction;
  static const Field<StationRun, String> _f$introduction = Field(
    'introduction',
    _$introduction,
  );
  static CertificateDetails _$certificate(StationRun v) => v.certificate;
  static const Field<StationRun, CertificateDetails> _f$certificate = Field(
    'certificate',
    _$certificate,
  );
  static bool _$signatureShown(StationRun v) => v.signatureShown;
  static const Field<StationRun, bool> _f$signatureShown = Field(
    'signatureShown',
    _$signatureShown,
  );
  static bool _$tampered(StationRun v) => v.tampered;
  static const Field<StationRun, bool> _f$tampered = Field(
    'tampered',
    _$tampered,
  );
  static List<StationAction> _$possibleActions(StationRun v) =>
      v.possibleActions;
  static const Field<StationRun, List<StationAction>> _f$possibleActions =
      Field('possibleActions', _$possibleActions);
  static bool _$finished(StationRun v) => v.finished;
  static const Field<StationRun, bool> _f$finished = Field(
    'finished',
    _$finished,
  );
  static String? _$instruction(StationRun v) => v.instruction;
  static const Field<StationRun, String> _f$instruction = Field(
    'instruction',
    _$instruction,
    opt: true,
  );
  static String? _$remark(StationRun v) => v.remark;
  static const Field<StationRun, String> _f$remark = Field(
    'remark',
    _$remark,
    opt: true,
  );
  static StationChoice? _$choice(StationRun v) => v.choice;
  static const Field<StationRun, StationChoice> _f$choice = Field(
    'choice',
    _$choice,
    opt: true,
  );
  static bool _$contentOrigin(StationRun v) => v.contentOrigin;
  static const Field<StationRun, bool> _f$contentOrigin = Field(
    'contentOrigin',
    _$contentOrigin,
    opt: true,
    def: false,
  );
  static String? _$signature(StationRun v) => v.signature;
  static const Field<StationRun, String> _f$signature = Field(
    'signature',
    _$signature,
    opt: true,
  );
  static String? _$lock(StationRun v) => v.lock;
  static const Field<StationRun, String> _f$lock = Field(
    'lock',
    _$lock,
    opt: true,
  );
  static String? _$digestOfContent(StationRun v) => v.digestOfContent;
  static const Field<StationRun, String> _f$digestOfContent = Field(
    'digestOfContent',
    _$digestOfContent,
    opt: true,
  );
  static OpenedSignature? _$opened(StationRun v) => v.opened;
  static const Field<StationRun, OpenedSignature> _f$opened = Field(
    'opened',
    _$opened,
    opt: true,
  );
  static String? _$lesson(StationRun v) => v.lesson;
  static const Field<StationRun, String> _f$lesson = Field(
    'lesson',
    _$lesson,
    opt: true,
  );
  static int? _$pointsEarned(StationRun v) => v.pointsEarned;
  static const Field<StationRun, int> _f$pointsEarned = Field(
    'pointsEarned',
    _$pointsEarned,
    opt: true,
  );

  @override
  final MappableFields<StationRun> fields = const {
    #stage: _f$stage,
    #step: _f$step,
    #stepCount: _f$stepCount,
    #introduction: _f$introduction,
    #certificate: _f$certificate,
    #signatureShown: _f$signatureShown,
    #tampered: _f$tampered,
    #possibleActions: _f$possibleActions,
    #finished: _f$finished,
    #instruction: _f$instruction,
    #remark: _f$remark,
    #choice: _f$choice,
    #contentOrigin: _f$contentOrigin,
    #signature: _f$signature,
    #lock: _f$lock,
    #digestOfContent: _f$digestOfContent,
    #opened: _f$opened,
    #lesson: _f$lesson,
    #pointsEarned: _f$pointsEarned,
  };

  static StationRun _instantiate(DecodingData data) {
    return StationRun(
      stage: data.dec(_f$stage),
      step: data.dec(_f$step),
      stepCount: data.dec(_f$stepCount),
      introduction: data.dec(_f$introduction),
      certificate: data.dec(_f$certificate),
      signatureShown: data.dec(_f$signatureShown),
      tampered: data.dec(_f$tampered),
      possibleActions: data.dec(_f$possibleActions),
      finished: data.dec(_f$finished),
      instruction: data.dec(_f$instruction),
      remark: data.dec(_f$remark),
      choice: data.dec(_f$choice),
      contentOrigin: data.dec(_f$contentOrigin),
      signature: data.dec(_f$signature),
      lock: data.dec(_f$lock),
      digestOfContent: data.dec(_f$digestOfContent),
      opened: data.dec(_f$opened),
      lesson: data.dec(_f$lesson),
      pointsEarned: data.dec(_f$pointsEarned),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static StationRun fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<StationRun>(map);
  }

  static StationRun fromJson(String json) {
    return ensureInitialized().decodeJson<StationRun>(json);
  }
}

mixin StationRunMappable {
  String toJson() {
    return StationRunMapper.ensureInitialized().encodeJson<StationRun>(
      this as StationRun,
    );
  }

  Map<String, dynamic> toMap() {
    return StationRunMapper.ensureInitialized().encodeMap<StationRun>(
      this as StationRun,
    );
  }

  StationRunCopyWith<StationRun, StationRun, StationRun> get copyWith =>
      _StationRunCopyWithImpl<StationRun, StationRun>(
        this as StationRun,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return StationRunMapper.ensureInitialized().stringifyValue(
      this as StationRun,
    );
  }

  @override
  bool operator ==(Object other) {
    return StationRunMapper.ensureInitialized().equalsValue(
      this as StationRun,
      other,
    );
  }

  @override
  int get hashCode {
    return StationRunMapper.ensureInitialized().hashValue(this as StationRun);
  }
}

extension StationRunValueCopy<$R, $Out>
    on ObjectCopyWith<$R, StationRun, $Out> {
  StationRunCopyWith<$R, StationRun, $Out> get $asStationRun =>
      $base.as((v, t, t2) => _StationRunCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class StationRunCopyWith<$R, $In extends StationRun, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  get certificate;
  ListCopyWith<
    $R,
    StationAction,
    ObjectCopyWith<$R, StationAction, StationAction>
  >
  get possibleActions;
  StationChoiceCopyWith<$R, StationChoice, StationChoice>? get choice;
  OpenedSignatureCopyWith<$R, OpenedSignature, OpenedSignature>? get opened;
  $R call({
    int? stage,
    int? step,
    int? stepCount,
    String? introduction,
    CertificateDetails? certificate,
    bool? signatureShown,
    bool? tampered,
    List<StationAction>? possibleActions,
    bool? finished,
    String? instruction,
    String? remark,
    StationChoice? choice,
    bool? contentOrigin,
    String? signature,
    String? lock,
    String? digestOfContent,
    OpenedSignature? opened,
    String? lesson,
    int? pointsEarned,
  });
  StationRunCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _StationRunCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, StationRun, $Out>
    implements StationRunCopyWith<$R, StationRun, $Out> {
  _StationRunCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<StationRun> $mapper =
      StationRunMapper.ensureInitialized();
  @override
  CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  get certificate =>
      $value.certificate.copyWith.$chain((v) => call(certificate: v));
  @override
  ListCopyWith<
    $R,
    StationAction,
    ObjectCopyWith<$R, StationAction, StationAction>
  >
  get possibleActions => ListCopyWith(
    $value.possibleActions,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(possibleActions: v),
  );
  @override
  StationChoiceCopyWith<$R, StationChoice, StationChoice>? get choice =>
      $value.choice?.copyWith.$chain((v) => call(choice: v));
  @override
  OpenedSignatureCopyWith<$R, OpenedSignature, OpenedSignature>? get opened =>
      $value.opened?.copyWith.$chain((v) => call(opened: v));
  @override
  $R call({
    int? stage,
    int? step,
    int? stepCount,
    String? introduction,
    CertificateDetails? certificate,
    bool? signatureShown,
    bool? tampered,
    List<StationAction>? possibleActions,
    bool? finished,
    Object? instruction = $none,
    Object? remark = $none,
    Object? choice = $none,
    bool? contentOrigin,
    Object? signature = $none,
    Object? lock = $none,
    Object? digestOfContent = $none,
    Object? opened = $none,
    Object? lesson = $none,
    Object? pointsEarned = $none,
  }) => $apply(
    FieldCopyWithData({
      if (stage != null) #stage: stage,
      if (step != null) #step: step,
      if (stepCount != null) #stepCount: stepCount,
      if (introduction != null) #introduction: introduction,
      if (certificate != null) #certificate: certificate,
      if (signatureShown != null) #signatureShown: signatureShown,
      if (tampered != null) #tampered: tampered,
      if (possibleActions != null) #possibleActions: possibleActions,
      if (finished != null) #finished: finished,
      if (instruction != $none) #instruction: instruction,
      if (remark != $none) #remark: remark,
      if (choice != $none) #choice: choice,
      if (contentOrigin != null) #contentOrigin: contentOrigin,
      if (signature != $none) #signature: signature,
      if (lock != $none) #lock: lock,
      if (digestOfContent != $none) #digestOfContent: digestOfContent,
      if (opened != $none) #opened: opened,
      if (lesson != $none) #lesson: lesson,
      if (pointsEarned != $none) #pointsEarned: pointsEarned,
    }),
  );
  @override
  StationRun $make(CopyWithData data) => StationRun(
    stage: data.get(#stage, or: $value.stage),
    step: data.get(#step, or: $value.step),
    stepCount: data.get(#stepCount, or: $value.stepCount),
    introduction: data.get(#introduction, or: $value.introduction),
    certificate: data.get(#certificate, or: $value.certificate),
    signatureShown: data.get(#signatureShown, or: $value.signatureShown),
    tampered: data.get(#tampered, or: $value.tampered),
    possibleActions: data.get(#possibleActions, or: $value.possibleActions),
    finished: data.get(#finished, or: $value.finished),
    instruction: data.get(#instruction, or: $value.instruction),
    remark: data.get(#remark, or: $value.remark),
    choice: data.get(#choice, or: $value.choice),
    contentOrigin: data.get(#contentOrigin, or: $value.contentOrigin),
    signature: data.get(#signature, or: $value.signature),
    lock: data.get(#lock, or: $value.lock),
    digestOfContent: data.get(#digestOfContent, or: $value.digestOfContent),
    opened: data.get(#opened, or: $value.opened),
    lesson: data.get(#lesson, or: $value.lesson),
    pointsEarned: data.get(#pointsEarned, or: $value.pointsEarned),
  );

  @override
  StationRunCopyWith<$R2, StationRun, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _StationRunCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class StationChoiceMapper extends ClassMapperBase<StationChoice> {
  StationChoiceMapper._();

  static StationChoiceMapper? _instance;
  static StationChoiceMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = StationChoiceMapper._());
      StationMissMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'StationChoice';

  static String _$question(StationChoice v) => v.question;
  static const Field<StationChoice, String> _f$question = Field(
    'question',
    _$question,
  );
  static List<String> _$answers(StationChoice v) => v.answers;
  static const Field<StationChoice, List<String>> _f$answers = Field(
    'answers',
    _$answers,
  );
  static int? _$right(StationChoice v) => v.right;
  static const Field<StationChoice, int> _f$right = Field(
    'right',
    _$right,
    opt: true,
  );
  static StationMiss? _$miss(StationChoice v) => v.miss;
  static const Field<StationChoice, StationMiss> _f$miss = Field(
    'miss',
    _$miss,
    opt: true,
  );

  @override
  final MappableFields<StationChoice> fields = const {
    #question: _f$question,
    #answers: _f$answers,
    #right: _f$right,
    #miss: _f$miss,
  };

  static StationChoice _instantiate(DecodingData data) {
    return StationChoice(
      question: data.dec(_f$question),
      answers: data.dec(_f$answers),
      right: data.dec(_f$right),
      miss: data.dec(_f$miss),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static StationChoice fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<StationChoice>(map);
  }

  static StationChoice fromJson(String json) {
    return ensureInitialized().decodeJson<StationChoice>(json);
  }
}

mixin StationChoiceMappable {
  String toJson() {
    return StationChoiceMapper.ensureInitialized().encodeJson<StationChoice>(
      this as StationChoice,
    );
  }

  Map<String, dynamic> toMap() {
    return StationChoiceMapper.ensureInitialized().encodeMap<StationChoice>(
      this as StationChoice,
    );
  }

  StationChoiceCopyWith<StationChoice, StationChoice, StationChoice>
  get copyWith => _StationChoiceCopyWithImpl<StationChoice, StationChoice>(
    this as StationChoice,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return StationChoiceMapper.ensureInitialized().stringifyValue(
      this as StationChoice,
    );
  }

  @override
  bool operator ==(Object other) {
    return StationChoiceMapper.ensureInitialized().equalsValue(
      this as StationChoice,
      other,
    );
  }

  @override
  int get hashCode {
    return StationChoiceMapper.ensureInitialized().hashValue(
      this as StationChoice,
    );
  }
}

extension StationChoiceValueCopy<$R, $Out>
    on ObjectCopyWith<$R, StationChoice, $Out> {
  StationChoiceCopyWith<$R, StationChoice, $Out> get $asStationChoice =>
      $base.as((v, t, t2) => _StationChoiceCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class StationChoiceCopyWith<$R, $In extends StationChoice, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get answers;
  StationMissCopyWith<$R, StationMiss, StationMiss>? get miss;
  $R call({
    String? question,
    List<String>? answers,
    int? right,
    StationMiss? miss,
  });
  StationChoiceCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _StationChoiceCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, StationChoice, $Out>
    implements StationChoiceCopyWith<$R, StationChoice, $Out> {
  _StationChoiceCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<StationChoice> $mapper =
      StationChoiceMapper.ensureInitialized();
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get answers =>
      ListCopyWith(
        $value.answers,
        (v, t) => ObjectCopyWith(v, $identity, t),
        (v) => call(answers: v),
      );
  @override
  StationMissCopyWith<$R, StationMiss, StationMiss>? get miss =>
      $value.miss?.copyWith.$chain((v) => call(miss: v));
  @override
  $R call({
    String? question,
    List<String>? answers,
    Object? right = $none,
    Object? miss = $none,
  }) => $apply(
    FieldCopyWithData({
      if (question != null) #question: question,
      if (answers != null) #answers: answers,
      if (right != $none) #right: right,
      if (miss != $none) #miss: miss,
    }),
  );
  @override
  StationChoice $make(CopyWithData data) => StationChoice(
    question: data.get(#question, or: $value.question),
    answers: data.get(#answers, or: $value.answers),
    right: data.get(#right, or: $value.right),
    miss: data.get(#miss, or: $value.miss),
  );

  @override
  StationChoiceCopyWith<$R2, StationChoice, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _StationChoiceCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class StationMissMapper extends ClassMapperBase<StationMiss> {
  StationMissMapper._();

  static StationMissMapper? _instance;
  static StationMissMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = StationMissMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'StationMiss';

  static int _$answer(StationMiss v) => v.answer;
  static const Field<StationMiss, int> _f$answer = Field('answer', _$answer);
  static String _$explanation(StationMiss v) => v.explanation;
  static const Field<StationMiss, String> _f$explanation = Field(
    'explanation',
    _$explanation,
  );

  @override
  final MappableFields<StationMiss> fields = const {
    #answer: _f$answer,
    #explanation: _f$explanation,
  };

  static StationMiss _instantiate(DecodingData data) {
    return StationMiss(
      answer: data.dec(_f$answer),
      explanation: data.dec(_f$explanation),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static StationMiss fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<StationMiss>(map);
  }

  static StationMiss fromJson(String json) {
    return ensureInitialized().decodeJson<StationMiss>(json);
  }
}

mixin StationMissMappable {
  String toJson() {
    return StationMissMapper.ensureInitialized().encodeJson<StationMiss>(
      this as StationMiss,
    );
  }

  Map<String, dynamic> toMap() {
    return StationMissMapper.ensureInitialized().encodeMap<StationMiss>(
      this as StationMiss,
    );
  }

  StationMissCopyWith<StationMiss, StationMiss, StationMiss> get copyWith =>
      _StationMissCopyWithImpl<StationMiss, StationMiss>(
        this as StationMiss,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return StationMissMapper.ensureInitialized().stringifyValue(
      this as StationMiss,
    );
  }

  @override
  bool operator ==(Object other) {
    return StationMissMapper.ensureInitialized().equalsValue(
      this as StationMiss,
      other,
    );
  }

  @override
  int get hashCode {
    return StationMissMapper.ensureInitialized().hashValue(this as StationMiss);
  }
}

extension StationMissValueCopy<$R, $Out>
    on ObjectCopyWith<$R, StationMiss, $Out> {
  StationMissCopyWith<$R, StationMiss, $Out> get $asStationMiss =>
      $base.as((v, t, t2) => _StationMissCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class StationMissCopyWith<$R, $In extends StationMiss, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({int? answer, String? explanation});
  StationMissCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _StationMissCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, StationMiss, $Out>
    implements StationMissCopyWith<$R, StationMiss, $Out> {
  _StationMissCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<StationMiss> $mapper =
      StationMissMapper.ensureInitialized();
  @override
  $R call({int? answer, String? explanation}) => $apply(
    FieldCopyWithData({
      if (answer != null) #answer: answer,
      if (explanation != null) #explanation: explanation,
    }),
  );
  @override
  StationMiss $make(CopyWithData data) => StationMiss(
    answer: data.get(#answer, or: $value.answer),
    explanation: data.get(#explanation, or: $value.explanation),
  );

  @override
  StationMissCopyWith<$R2, StationMiss, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _StationMissCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class OpenedSignatureMapper extends ClassMapperBase<OpenedSignature> {
  OpenedSignatureMapper._();

  static OpenedSignatureMapper? _instance;
  static OpenedSignatureMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = OpenedSignatureMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'OpenedSignature';

  static String _$keyName(OpenedSignature v) => v.keyName;
  static const Field<OpenedSignature, String> _f$keyName = Field(
    'keyName',
    _$keyName,
  );
  static String _$raw(OpenedSignature v) => v.raw;
  static const Field<OpenedSignature, String> _f$raw = Field('raw', _$raw);
  static String? _$digest(OpenedSignature v) => v.digest;
  static const Field<OpenedSignature, String> _f$digest = Field(
    'digest',
    _$digest,
    opt: true,
  );

  @override
  final MappableFields<OpenedSignature> fields = const {
    #keyName: _f$keyName,
    #raw: _f$raw,
    #digest: _f$digest,
  };

  static OpenedSignature _instantiate(DecodingData data) {
    return OpenedSignature(
      keyName: data.dec(_f$keyName),
      raw: data.dec(_f$raw),
      digest: data.dec(_f$digest),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static OpenedSignature fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<OpenedSignature>(map);
  }

  static OpenedSignature fromJson(String json) {
    return ensureInitialized().decodeJson<OpenedSignature>(json);
  }
}

mixin OpenedSignatureMappable {
  String toJson() {
    return OpenedSignatureMapper.ensureInitialized()
        .encodeJson<OpenedSignature>(this as OpenedSignature);
  }

  Map<String, dynamic> toMap() {
    return OpenedSignatureMapper.ensureInitialized().encodeMap<OpenedSignature>(
      this as OpenedSignature,
    );
  }

  OpenedSignatureCopyWith<OpenedSignature, OpenedSignature, OpenedSignature>
  get copyWith =>
      _OpenedSignatureCopyWithImpl<OpenedSignature, OpenedSignature>(
        this as OpenedSignature,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return OpenedSignatureMapper.ensureInitialized().stringifyValue(
      this as OpenedSignature,
    );
  }

  @override
  bool operator ==(Object other) {
    return OpenedSignatureMapper.ensureInitialized().equalsValue(
      this as OpenedSignature,
      other,
    );
  }

  @override
  int get hashCode {
    return OpenedSignatureMapper.ensureInitialized().hashValue(
      this as OpenedSignature,
    );
  }
}

extension OpenedSignatureValueCopy<$R, $Out>
    on ObjectCopyWith<$R, OpenedSignature, $Out> {
  OpenedSignatureCopyWith<$R, OpenedSignature, $Out> get $asOpenedSignature =>
      $base.as((v, t, t2) => _OpenedSignatureCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class OpenedSignatureCopyWith<$R, $In extends OpenedSignature, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? keyName, String? raw, String? digest});
  OpenedSignatureCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _OpenedSignatureCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, OpenedSignature, $Out>
    implements OpenedSignatureCopyWith<$R, OpenedSignature, $Out> {
  _OpenedSignatureCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<OpenedSignature> $mapper =
      OpenedSignatureMapper.ensureInitialized();
  @override
  $R call({String? keyName, String? raw, Object? digest = $none}) => $apply(
    FieldCopyWithData({
      if (keyName != null) #keyName: keyName,
      if (raw != null) #raw: raw,
      if (digest != $none) #digest: digest,
    }),
  );
  @override
  OpenedSignature $make(CopyWithData data) => OpenedSignature(
    keyName: data.get(#keyName, or: $value.keyName),
    raw: data.get(#raw, or: $value.raw),
    digest: data.get(#digest, or: $value.digest),
  );

  @override
  OpenedSignatureCopyWith<$R2, OpenedSignature, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _OpenedSignatureCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class TutorialSubmissionMapper extends ClassMapperBase<TutorialSubmission> {
  TutorialSubmissionMapper._();

  static TutorialSubmissionMapper? _instance;
  static TutorialSubmissionMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TutorialSubmissionMapper._());
      TutorialStepMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'TutorialSubmission';

  static TutorialStep _$step(TutorialSubmission v) => v.step;
  static const Field<TutorialSubmission, TutorialStep> _f$step = Field(
    'step',
    _$step,
  );
  static String? _$content(TutorialSubmission v) => v.content;
  static const Field<TutorialSubmission, String> _f$content = Field(
    'content',
    _$content,
    opt: true,
  );

  @override
  final MappableFields<TutorialSubmission> fields = const {
    #step: _f$step,
    #content: _f$content,
  };

  static TutorialSubmission _instantiate(DecodingData data) {
    return TutorialSubmission(
      step: data.dec(_f$step),
      content: data.dec(_f$content),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static TutorialSubmission fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<TutorialSubmission>(map);
  }

  static TutorialSubmission fromJson(String json) {
    return ensureInitialized().decodeJson<TutorialSubmission>(json);
  }
}

mixin TutorialSubmissionMappable {
  String toJson() {
    return TutorialSubmissionMapper.ensureInitialized()
        .encodeJson<TutorialSubmission>(this as TutorialSubmission);
  }

  Map<String, dynamic> toMap() {
    return TutorialSubmissionMapper.ensureInitialized()
        .encodeMap<TutorialSubmission>(this as TutorialSubmission);
  }

  TutorialSubmissionCopyWith<
    TutorialSubmission,
    TutorialSubmission,
    TutorialSubmission
  >
  get copyWith =>
      _TutorialSubmissionCopyWithImpl<TutorialSubmission, TutorialSubmission>(
        this as TutorialSubmission,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return TutorialSubmissionMapper.ensureInitialized().stringifyValue(
      this as TutorialSubmission,
    );
  }

  @override
  bool operator ==(Object other) {
    return TutorialSubmissionMapper.ensureInitialized().equalsValue(
      this as TutorialSubmission,
      other,
    );
  }

  @override
  int get hashCode {
    return TutorialSubmissionMapper.ensureInitialized().hashValue(
      this as TutorialSubmission,
    );
  }
}

extension TutorialSubmissionValueCopy<$R, $Out>
    on ObjectCopyWith<$R, TutorialSubmission, $Out> {
  TutorialSubmissionCopyWith<$R, TutorialSubmission, $Out>
  get $asTutorialSubmission => $base.as(
    (v, t, t2) => _TutorialSubmissionCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class TutorialSubmissionCopyWith<
  $R,
  $In extends TutorialSubmission,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({TutorialStep? step, String? content});
  TutorialSubmissionCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _TutorialSubmissionCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, TutorialSubmission, $Out>
    implements TutorialSubmissionCopyWith<$R, TutorialSubmission, $Out> {
  _TutorialSubmissionCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<TutorialSubmission> $mapper =
      TutorialSubmissionMapper.ensureInitialized();
  @override
  $R call({TutorialStep? step, Object? content = $none}) => $apply(
    FieldCopyWithData({
      if (step != null) #step: step,
      if (content != $none) #content: content,
    }),
  );
  @override
  TutorialSubmission $make(CopyWithData data) => TutorialSubmission(
    step: data.get(#step, or: $value.step),
    content: data.get(#content, or: $value.content),
  );

  @override
  TutorialSubmissionCopyWith<$R2, TutorialSubmission, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _TutorialSubmissionCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class TutorialResultMapper extends ClassMapperBase<TutorialResult> {
  TutorialResultMapper._();

  static TutorialResultMapper? _instance;
  static TutorialResultMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TutorialResultMapper._());
      TutorialFaultMapper.ensureInitialized();
      TutorialNoteMapper.ensureInitialized();
      CompanyViewMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'TutorialResult';

  static List<TutorialFault> _$faults(TutorialResult v) => v.faults;
  static const Field<TutorialResult, List<TutorialFault>> _f$faults = Field(
    'faults',
    _$faults,
  );
  static List<TutorialNote> _$notes(TutorialResult v) => v.notes;
  static const Field<TutorialResult, List<TutorialNote>> _f$notes = Field(
    'notes',
    _$notes,
  );
  static CompanyView _$view(TutorialResult v) => v.view;
  static const Field<TutorialResult, CompanyView> _f$view = Field(
    'view',
    _$view,
  );

  @override
  final MappableFields<TutorialResult> fields = const {
    #faults: _f$faults,
    #notes: _f$notes,
    #view: _f$view,
  };

  static TutorialResult _instantiate(DecodingData data) {
    return TutorialResult(
      faults: data.dec(_f$faults),
      notes: data.dec(_f$notes),
      view: data.dec(_f$view),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static TutorialResult fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<TutorialResult>(map);
  }

  static TutorialResult fromJson(String json) {
    return ensureInitialized().decodeJson<TutorialResult>(json);
  }
}

mixin TutorialResultMappable {
  String toJson() {
    return TutorialResultMapper.ensureInitialized().encodeJson<TutorialResult>(
      this as TutorialResult,
    );
  }

  Map<String, dynamic> toMap() {
    return TutorialResultMapper.ensureInitialized().encodeMap<TutorialResult>(
      this as TutorialResult,
    );
  }

  TutorialResultCopyWith<TutorialResult, TutorialResult, TutorialResult>
  get copyWith => _TutorialResultCopyWithImpl<TutorialResult, TutorialResult>(
    this as TutorialResult,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return TutorialResultMapper.ensureInitialized().stringifyValue(
      this as TutorialResult,
    );
  }

  @override
  bool operator ==(Object other) {
    return TutorialResultMapper.ensureInitialized().equalsValue(
      this as TutorialResult,
      other,
    );
  }

  @override
  int get hashCode {
    return TutorialResultMapper.ensureInitialized().hashValue(
      this as TutorialResult,
    );
  }
}

extension TutorialResultValueCopy<$R, $Out>
    on ObjectCopyWith<$R, TutorialResult, $Out> {
  TutorialResultCopyWith<$R, TutorialResult, $Out> get $asTutorialResult =>
      $base.as((v, t, t2) => _TutorialResultCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class TutorialResultCopyWith<$R, $In extends TutorialResult, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    TutorialFault,
    ObjectCopyWith<$R, TutorialFault, TutorialFault>
  >
  get faults;
  ListCopyWith<$R, TutorialNote, ObjectCopyWith<$R, TutorialNote, TutorialNote>>
  get notes;
  CompanyViewCopyWith<$R, CompanyView, CompanyView> get view;
  $R call({
    List<TutorialFault>? faults,
    List<TutorialNote>? notes,
    CompanyView? view,
  });
  TutorialResultCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _TutorialResultCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, TutorialResult, $Out>
    implements TutorialResultCopyWith<$R, TutorialResult, $Out> {
  _TutorialResultCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<TutorialResult> $mapper =
      TutorialResultMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    TutorialFault,
    ObjectCopyWith<$R, TutorialFault, TutorialFault>
  >
  get faults => ListCopyWith(
    $value.faults,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(faults: v),
  );
  @override
  ListCopyWith<$R, TutorialNote, ObjectCopyWith<$R, TutorialNote, TutorialNote>>
  get notes => ListCopyWith(
    $value.notes,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(notes: v),
  );
  @override
  CompanyViewCopyWith<$R, CompanyView, CompanyView> get view =>
      $value.view.copyWith.$chain((v) => call(view: v));
  @override
  $R call({
    List<TutorialFault>? faults,
    List<TutorialNote>? notes,
    CompanyView? view,
  }) => $apply(
    FieldCopyWithData({
      if (faults != null) #faults: faults,
      if (notes != null) #notes: notes,
      if (view != null) #view: view,
    }),
  );
  @override
  TutorialResult $make(CopyWithData data) => TutorialResult(
    faults: data.get(#faults, or: $value.faults),
    notes: data.get(#notes, or: $value.notes),
    view: data.get(#view, or: $value.view),
  );

  @override
  TutorialResultCopyWith<$R2, TutorialResult, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _TutorialResultCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class StationRequestMapper extends ClassMapperBase<StationRequest> {
  StationRequestMapper._();

  static StationRequestMapper? _instance;
  static StationRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = StationRequestMapper._());
      StationMapper.ensureInitialized();
      StationActionMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'StationRequest';

  static Station _$station(StationRequest v) => v.station;
  static const Field<StationRequest, Station> _f$station = Field(
    'station',
    _$station,
  );
  static int _$stage(StationRequest v) => v.stage;
  static const Field<StationRequest, int> _f$stage = Field('stage', _$stage);
  static StationAction? _$action(StationRequest v) => v.action;
  static const Field<StationRequest, StationAction> _f$action = Field(
    'action',
    _$action,
    opt: true,
  );
  static int? _$answer(StationRequest v) => v.answer;
  static const Field<StationRequest, int> _f$answer = Field(
    'answer',
    _$answer,
    opt: true,
  );

  @override
  final MappableFields<StationRequest> fields = const {
    #station: _f$station,
    #stage: _f$stage,
    #action: _f$action,
    #answer: _f$answer,
  };

  static StationRequest _instantiate(DecodingData data) {
    return StationRequest(
      station: data.dec(_f$station),
      stage: data.dec(_f$stage),
      action: data.dec(_f$action),
      answer: data.dec(_f$answer),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static StationRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<StationRequest>(map);
  }

  static StationRequest fromJson(String json) {
    return ensureInitialized().decodeJson<StationRequest>(json);
  }
}

mixin StationRequestMappable {
  String toJson() {
    return StationRequestMapper.ensureInitialized().encodeJson<StationRequest>(
      this as StationRequest,
    );
  }

  Map<String, dynamic> toMap() {
    return StationRequestMapper.ensureInitialized().encodeMap<StationRequest>(
      this as StationRequest,
    );
  }

  StationRequestCopyWith<StationRequest, StationRequest, StationRequest>
  get copyWith => _StationRequestCopyWithImpl<StationRequest, StationRequest>(
    this as StationRequest,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return StationRequestMapper.ensureInitialized().stringifyValue(
      this as StationRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return StationRequestMapper.ensureInitialized().equalsValue(
      this as StationRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return StationRequestMapper.ensureInitialized().hashValue(
      this as StationRequest,
    );
  }
}

extension StationRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, StationRequest, $Out> {
  StationRequestCopyWith<$R, StationRequest, $Out> get $asStationRequest =>
      $base.as((v, t, t2) => _StationRequestCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class StationRequestCopyWith<$R, $In extends StationRequest, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({Station? station, int? stage, StationAction? action, int? answer});
  StationRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _StationRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, StationRequest, $Out>
    implements StationRequestCopyWith<$R, StationRequest, $Out> {
  _StationRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<StationRequest> $mapper =
      StationRequestMapper.ensureInitialized();
  @override
  $R call({
    Station? station,
    int? stage,
    Object? action = $none,
    Object? answer = $none,
  }) => $apply(
    FieldCopyWithData({
      if (station != null) #station: station,
      if (stage != null) #stage: stage,
      if (action != $none) #action: action,
      if (answer != $none) #answer: answer,
    }),
  );
  @override
  StationRequest $make(CopyWithData data) => StationRequest(
    station: data.get(#station, or: $value.station),
    stage: data.get(#stage, or: $value.stage),
    action: data.get(#action, or: $value.action),
    answer: data.get(#answer, or: $value.answer),
  );

  @override
  StationRequestCopyWith<$R2, StationRequest, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _StationRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

