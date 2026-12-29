// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'desk.dart';

class CertificatePurposeMapper extends EnumMapper<CertificatePurpose> {
  CertificatePurposeMapper._();

  static CertificatePurposeMapper? _instance;
  static CertificatePurposeMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = CertificatePurposeMapper._());
    }
    return _instance!;
  }

  static CertificatePurpose fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  CertificatePurpose decode(dynamic value) {
    switch (value) {
      case r'tlsServer':
        return CertificatePurpose.tlsServer;
      case r'tlsClient':
        return CertificatePurpose.tlsClient;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(CertificatePurpose self) {
    switch (self) {
      case CertificatePurpose.tlsServer:
        return r'tlsServer';
      case CertificatePurpose.tlsClient:
        return r'tlsClient';
    }
  }
}

extension CertificatePurposeMapperExtension on CertificatePurpose {
  String toValue() {
    CertificatePurposeMapper.ensureInitialized();
    return MapperContainer.globals.toValue<CertificatePurpose>(this) as String;
  }
}

class CaseOutcomeMapper extends EnumMapper<CaseOutcome> {
  CaseOutcomeMapper._();

  static CaseOutcomeMapper? _instance;
  static CaseOutcomeMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = CaseOutcomeMapper._());
    }
    return _instance!;
  }

  static CaseOutcome fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  CaseOutcome decode(dynamic value) {
    switch (value) {
      case r'issued':
        return CaseOutcome.issued;
      case r'refused':
        return CaseOutcome.refused;
      case r'expired':
        return CaseOutcome.expired;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(CaseOutcome self) {
    switch (self) {
      case CaseOutcome.issued:
        return r'issued';
      case CaseOutcome.refused:
        return r'refused';
      case CaseOutcome.expired:
        return r'expired';
    }
  }
}

extension CaseOutcomeMapperExtension on CaseOutcome {
  String toValue() {
    CaseOutcomeMapper.ensureInitialized();
    return MapperContainer.globals.toValue<CaseOutcome>(this) as String;
  }
}

class RefusalReasonMapper extends EnumMapper<RefusalReason> {
  RefusalReasonMapper._();

  static RefusalReasonMapper? _instance;
  static RefusalReasonMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = RefusalReasonMapper._());
    }
    return _instance!;
  }

  static RefusalReason fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  RefusalReason decode(dynamic value) {
    switch (value) {
      case r'rights':
        return RefusalReason.rights;
      case r'notOwner':
        return RefusalReason.notOwner;
      case r'letterMismatch':
        return RefusalReason.letterMismatch;
      case r'namespace':
        return RefusalReason.namespace;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(RefusalReason self) {
    switch (self) {
      case RefusalReason.rights:
        return r'rights';
      case RefusalReason.notOwner:
        return r'notOwner';
      case RefusalReason.letterMismatch:
        return r'letterMismatch';
      case RefusalReason.namespace:
        return r'namespace';
    }
  }
}

extension RefusalReasonMapperExtension on RefusalReason {
  String toValue() {
    RefusalReasonMapper.ensureInitialized();
    return MapperContainer.globals.toValue<RefusalReason>(this) as String;
  }
}

class GateOutcomeMapper extends EnumMapper<GateOutcome> {
  GateOutcomeMapper._();

  static GateOutcomeMapper? _instance;
  static GateOutcomeMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = GateOutcomeMapper._());
    }
    return _instance!;
  }

  static GateOutcome fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  GateOutcome decode(dynamic value) {
    switch (value) {
      case r'trusted':
        return GateOutcome.trusted;
      case r'rejected':
        return GateOutcome.rejected;
      case r'expired':
        return GateOutcome.expired;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(GateOutcome self) {
    switch (self) {
      case GateOutcome.trusted:
        return r'trusted';
      case GateOutcome.rejected:
        return r'rejected';
      case GateOutcome.expired:
        return r'expired';
    }
  }
}

extension GateOutcomeMapperExtension on GateOutcome {
  String toValue() {
    GateOutcomeMapper.ensureInitialized();
    return MapperContainer.globals.toValue<GateOutcome>(this) as String;
  }
}

class DecisionMapper extends EnumMapper<Decision> {
  DecisionMapper._();

  static DecisionMapper? _instance;
  static DecisionMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DecisionMapper._());
    }
    return _instance!;
  }

  static Decision fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  Decision decode(dynamic value) {
    switch (value) {
      case r'trust':
        return Decision.trust;
      case r'reject':
        return Decision.reject;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(Decision self) {
    switch (self) {
      case Decision.trust:
        return r'trust';
      case Decision.reject:
        return r'reject';
    }
  }
}

extension DecisionMapperExtension on Decision {
  String toValue() {
    DecisionMapper.ensureInitialized();
    return MapperContainer.globals.toValue<Decision>(this) as String;
  }
}

class RejectionReasonMapper extends EnumMapper<RejectionReason> {
  RejectionReasonMapper._();

  static RejectionReasonMapper? _instance;
  static RejectionReasonMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = RejectionReasonMapper._());
    }
    return _instance!;
  }

  static RejectionReason fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  RejectionReason decode(dynamic value) {
    switch (value) {
      case r'chain':
        return RejectionReason.chain;
      case r'signature':
        return RejectionReason.signature;
      case r'issuerNotCa':
        return RejectionReason.issuerNotCa;
      case r'caRight':
        return RejectionReason.caRight;
      case r'purpose':
        return RejectionReason.purpose;
      case r'targetName':
        return RejectionReason.targetName;
      case r'namespace':
        return RejectionReason.namespace;
      case r'revoked':
        return RejectionReason.revoked;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(RejectionReason self) {
    switch (self) {
      case RejectionReason.chain:
        return r'chain';
      case RejectionReason.signature:
        return r'signature';
      case RejectionReason.issuerNotCa:
        return r'issuerNotCa';
      case RejectionReason.caRight:
        return r'caRight';
      case RejectionReason.purpose:
        return r'purpose';
      case RejectionReason.targetName:
        return r'targetName';
      case RejectionReason.namespace:
        return r'namespace';
      case RejectionReason.revoked:
        return r'revoked';
    }
  }
}

extension RejectionReasonMapperExtension on RejectionReason {
  String toValue() {
    RejectionReasonMapper.ensureInitialized();
    return MapperContainer.globals.toValue<RejectionReason>(this) as String;
  }
}

class KeyOriginMapper extends EnumMapper<KeyOrigin> {
  KeyOriginMapper._();

  static KeyOriginMapper? _instance;
  static KeyOriginMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = KeyOriginMapper._());
    }
    return _instance!;
  }

  static KeyOrigin fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  KeyOrigin decode(dynamic value) {
    switch (value) {
      case r'directory':
        return KeyOrigin.directory;
      case r'sentAlong':
        return KeyOrigin.sentAlong;
      case r'itself':
        return KeyOrigin.itself;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(KeyOrigin self) {
    switch (self) {
      case KeyOrigin.directory:
        return r'directory';
      case KeyOrigin.sentAlong:
        return r'sentAlong';
      case KeyOrigin.itself:
        return r'itself';
    }
  }
}

extension KeyOriginMapperExtension on KeyOrigin {
  String toValue() {
    KeyOriginMapper.ensureInitialized();
    return MapperContainer.globals.toValue<KeyOrigin>(this) as String;
  }
}

class DeskViewMapper extends ClassMapperBase<DeskView> {
  DeskViewMapper._();

  static DeskViewMapper? _instance;
  static DeskViewMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DeskViewMapper._());
      CounterSlotMapper.ensureInitialized();
      UrgentNoticeMapper.ensureInitialized();
      ComplaintCaseMapper.ensureInitialized();
      GateSlotMapper.ensureInitialized();
      RefusalReasonMapper.ensureInitialized();
      RejectionReasonMapper.ensureInitialized();
      SideTaskViewMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'DeskView';

  static List<CounterSlot> _$counter(DeskView v) => v.counter;
  static const Field<DeskView, List<CounterSlot>> _f$counter = Field(
    'counter',
    _$counter,
  );
  static UrgentNotice? _$notice(DeskView v) => v.notice;
  static const Field<DeskView, UrgentNotice> _f$notice = Field(
    'notice',
    _$notice,
  );
  static List<ComplaintCase> _$complaints(DeskView v) => v.complaints;
  static const Field<DeskView, List<ComplaintCase>> _f$complaints = Field(
    'complaints',
    _$complaints,
  );
  static List<GateSlot> _$gate(DeskView v) => v.gate;
  static const Field<DeskView, List<GateSlot>> _f$gate = Field('gate', _$gate);
  static List<RefusalReason> _$refusalReasons(DeskView v) => v.refusalReasons;
  static const Field<DeskView, List<RefusalReason>> _f$refusalReasons = Field(
    'refusalReasons',
    _$refusalReasons,
  );
  static List<RejectionReason> _$rejectionReasons(DeskView v) =>
      v.rejectionReasons;
  static const Field<DeskView, List<RejectionReason>> _f$rejectionReasons =
      Field('rejectionReasons', _$rejectionReasons);
  static bool _$checksByHand(DeskView v) => v.checksByHand;
  static const Field<DeskView, bool> _f$checksByHand = Field(
    'checksByHand',
    _$checksByHand,
  );
  static SideTaskView? _$sideTask(DeskView v) => v.sideTask;
  static const Field<DeskView, SideTaskView> _f$sideTask = Field(
    'sideTask',
    _$sideTask,
    opt: true,
  );

  @override
  final MappableFields<DeskView> fields = const {
    #counter: _f$counter,
    #notice: _f$notice,
    #complaints: _f$complaints,
    #gate: _f$gate,
    #refusalReasons: _f$refusalReasons,
    #rejectionReasons: _f$rejectionReasons,
    #checksByHand: _f$checksByHand,
    #sideTask: _f$sideTask,
  };

  static DeskView _instantiate(DecodingData data) {
    return DeskView(
      counter: data.dec(_f$counter),
      notice: data.dec(_f$notice),
      complaints: data.dec(_f$complaints),
      gate: data.dec(_f$gate),
      refusalReasons: data.dec(_f$refusalReasons),
      rejectionReasons: data.dec(_f$rejectionReasons),
      checksByHand: data.dec(_f$checksByHand),
      sideTask: data.dec(_f$sideTask),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static DeskView fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DeskView>(map);
  }

  static DeskView fromJson(String json) {
    return ensureInitialized().decodeJson<DeskView>(json);
  }
}

mixin DeskViewMappable {
  String toJson() {
    return DeskViewMapper.ensureInitialized().encodeJson<DeskView>(
      this as DeskView,
    );
  }

  Map<String, dynamic> toMap() {
    return DeskViewMapper.ensureInitialized().encodeMap<DeskView>(
      this as DeskView,
    );
  }

  DeskViewCopyWith<DeskView, DeskView, DeskView> get copyWith =>
      _DeskViewCopyWithImpl<DeskView, DeskView>(
        this as DeskView,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return DeskViewMapper.ensureInitialized().stringifyValue(this as DeskView);
  }

  @override
  bool operator ==(Object other) {
    return DeskViewMapper.ensureInitialized().equalsValue(
      this as DeskView,
      other,
    );
  }

  @override
  int get hashCode {
    return DeskViewMapper.ensureInitialized().hashValue(this as DeskView);
  }
}

extension DeskViewValueCopy<$R, $Out> on ObjectCopyWith<$R, DeskView, $Out> {
  DeskViewCopyWith<$R, DeskView, $Out> get $asDeskView =>
      $base.as((v, t, t2) => _DeskViewCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class DeskViewCopyWith<$R, $In extends DeskView, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    CounterSlot,
    CounterSlotCopyWith<$R, CounterSlot, CounterSlot>
  >
  get counter;
  UrgentNoticeCopyWith<$R, UrgentNotice, UrgentNotice>? get notice;
  ListCopyWith<
    $R,
    ComplaintCase,
    ComplaintCaseCopyWith<$R, ComplaintCase, ComplaintCase>
  >
  get complaints;
  ListCopyWith<$R, GateSlot, GateSlotCopyWith<$R, GateSlot, GateSlot>> get gate;
  ListCopyWith<
    $R,
    RefusalReason,
    ObjectCopyWith<$R, RefusalReason, RefusalReason>
  >
  get refusalReasons;
  ListCopyWith<
    $R,
    RejectionReason,
    ObjectCopyWith<$R, RejectionReason, RejectionReason>
  >
  get rejectionReasons;
  SideTaskViewCopyWith<$R, SideTaskView, SideTaskView>? get sideTask;
  $R call({
    List<CounterSlot>? counter,
    UrgentNotice? notice,
    List<ComplaintCase>? complaints,
    List<GateSlot>? gate,
    List<RefusalReason>? refusalReasons,
    List<RejectionReason>? rejectionReasons,
    bool? checksByHand,
    SideTaskView? sideTask,
  });
  DeskViewCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _DeskViewCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DeskView, $Out>
    implements DeskViewCopyWith<$R, DeskView, $Out> {
  _DeskViewCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DeskView> $mapper =
      DeskViewMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    CounterSlot,
    CounterSlotCopyWith<$R, CounterSlot, CounterSlot>
  >
  get counter => ListCopyWith(
    $value.counter,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(counter: v),
  );
  @override
  UrgentNoticeCopyWith<$R, UrgentNotice, UrgentNotice>? get notice =>
      $value.notice?.copyWith.$chain((v) => call(notice: v));
  @override
  ListCopyWith<
    $R,
    ComplaintCase,
    ComplaintCaseCopyWith<$R, ComplaintCase, ComplaintCase>
  >
  get complaints => ListCopyWith(
    $value.complaints,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(complaints: v),
  );
  @override
  ListCopyWith<$R, GateSlot, GateSlotCopyWith<$R, GateSlot, GateSlot>>
  get gate => ListCopyWith(
    $value.gate,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(gate: v),
  );
  @override
  ListCopyWith<
    $R,
    RefusalReason,
    ObjectCopyWith<$R, RefusalReason, RefusalReason>
  >
  get refusalReasons => ListCopyWith(
    $value.refusalReasons,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(refusalReasons: v),
  );
  @override
  ListCopyWith<
    $R,
    RejectionReason,
    ObjectCopyWith<$R, RejectionReason, RejectionReason>
  >
  get rejectionReasons => ListCopyWith(
    $value.rejectionReasons,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(rejectionReasons: v),
  );
  @override
  SideTaskViewCopyWith<$R, SideTaskView, SideTaskView>? get sideTask =>
      $value.sideTask?.copyWith.$chain((v) => call(sideTask: v));
  @override
  $R call({
    List<CounterSlot>? counter,
    Object? notice = $none,
    List<ComplaintCase>? complaints,
    List<GateSlot>? gate,
    List<RefusalReason>? refusalReasons,
    List<RejectionReason>? rejectionReasons,
    bool? checksByHand,
    Object? sideTask = $none,
  }) => $apply(
    FieldCopyWithData({
      if (counter != null) #counter: counter,
      if (notice != $none) #notice: notice,
      if (complaints != null) #complaints: complaints,
      if (gate != null) #gate: gate,
      if (refusalReasons != null) #refusalReasons: refusalReasons,
      if (rejectionReasons != null) #rejectionReasons: rejectionReasons,
      if (checksByHand != null) #checksByHand: checksByHand,
      if (sideTask != $none) #sideTask: sideTask,
    }),
  );
  @override
  DeskView $make(CopyWithData data) => DeskView(
    counter: data.get(#counter, or: $value.counter),
    notice: data.get(#notice, or: $value.notice),
    complaints: data.get(#complaints, or: $value.complaints),
    gate: data.get(#gate, or: $value.gate),
    refusalReasons: data.get(#refusalReasons, or: $value.refusalReasons),
    rejectionReasons: data.get(#rejectionReasons, or: $value.rejectionReasons),
    checksByHand: data.get(#checksByHand, or: $value.checksByHand),
    sideTask: data.get(#sideTask, or: $value.sideTask),
  );

  @override
  DeskViewCopyWith<$R2, DeskView, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DeskViewCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class CounterSlotMapper extends ClassMapperBase<CounterSlot> {
  CounterSlotMapper._();

  static CounterSlotMapper? _instance;
  static CounterSlotMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = CounterSlotMapper._());
      RequestCaseMapper.ensureInitialized();
      JudgedBriefingMapper.ensureInitialized();
      ClosedCaseMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'CounterSlot';

  static RequestCase? _$request(CounterSlot v) => v.request;
  static const Field<CounterSlot, RequestCase> _f$request = Field(
    'request',
    _$request,
    opt: true,
  );
  static JudgedBriefing? _$briefing(CounterSlot v) => v.briefing;
  static const Field<CounterSlot, JudgedBriefing> _f$briefing = Field(
    'briefing',
    _$briefing,
    opt: true,
  );
  static ClosedCase? _$lastClosed(CounterSlot v) => v.lastClosed;
  static const Field<CounterSlot, ClosedCase> _f$lastClosed = Field(
    'lastClosed',
    _$lastClosed,
    opt: true,
  );

  @override
  final MappableFields<CounterSlot> fields = const {
    #request: _f$request,
    #briefing: _f$briefing,
    #lastClosed: _f$lastClosed,
  };

  static CounterSlot _instantiate(DecodingData data) {
    return CounterSlot(
      request: data.dec(_f$request),
      briefing: data.dec(_f$briefing),
      lastClosed: data.dec(_f$lastClosed),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static CounterSlot fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<CounterSlot>(map);
  }

  static CounterSlot fromJson(String json) {
    return ensureInitialized().decodeJson<CounterSlot>(json);
  }
}

mixin CounterSlotMappable {
  String toJson() {
    return CounterSlotMapper.ensureInitialized().encodeJson<CounterSlot>(
      this as CounterSlot,
    );
  }

  Map<String, dynamic> toMap() {
    return CounterSlotMapper.ensureInitialized().encodeMap<CounterSlot>(
      this as CounterSlot,
    );
  }

  CounterSlotCopyWith<CounterSlot, CounterSlot, CounterSlot> get copyWith =>
      _CounterSlotCopyWithImpl<CounterSlot, CounterSlot>(
        this as CounterSlot,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return CounterSlotMapper.ensureInitialized().stringifyValue(
      this as CounterSlot,
    );
  }

  @override
  bool operator ==(Object other) {
    return CounterSlotMapper.ensureInitialized().equalsValue(
      this as CounterSlot,
      other,
    );
  }

  @override
  int get hashCode {
    return CounterSlotMapper.ensureInitialized().hashValue(this as CounterSlot);
  }
}

extension CounterSlotValueCopy<$R, $Out>
    on ObjectCopyWith<$R, CounterSlot, $Out> {
  CounterSlotCopyWith<$R, CounterSlot, $Out> get $asCounterSlot =>
      $base.as((v, t, t2) => _CounterSlotCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class CounterSlotCopyWith<$R, $In extends CounterSlot, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  RequestCaseCopyWith<$R, RequestCase, RequestCase>? get request;
  JudgedBriefingCopyWith<$R, JudgedBriefing, JudgedBriefing>? get briefing;
  ClosedCaseCopyWith<$R, ClosedCase, ClosedCase>? get lastClosed;
  $R call({
    RequestCase? request,
    JudgedBriefing? briefing,
    ClosedCase? lastClosed,
  });
  CounterSlotCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _CounterSlotCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, CounterSlot, $Out>
    implements CounterSlotCopyWith<$R, CounterSlot, $Out> {
  _CounterSlotCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<CounterSlot> $mapper =
      CounterSlotMapper.ensureInitialized();
  @override
  RequestCaseCopyWith<$R, RequestCase, RequestCase>? get request =>
      $value.request?.copyWith.$chain((v) => call(request: v));
  @override
  JudgedBriefingCopyWith<$R, JudgedBriefing, JudgedBriefing>? get briefing =>
      $value.briefing?.copyWith.$chain((v) => call(briefing: v));
  @override
  ClosedCaseCopyWith<$R, ClosedCase, ClosedCase>? get lastClosed =>
      $value.lastClosed?.copyWith.$chain((v) => call(lastClosed: v));
  @override
  $R call({
    Object? request = $none,
    Object? briefing = $none,
    Object? lastClosed = $none,
  }) => $apply(
    FieldCopyWithData({
      if (request != $none) #request: request,
      if (briefing != $none) #briefing: briefing,
      if (lastClosed != $none) #lastClosed: lastClosed,
    }),
  );
  @override
  CounterSlot $make(CopyWithData data) => CounterSlot(
    request: data.get(#request, or: $value.request),
    briefing: data.get(#briefing, or: $value.briefing),
    lastClosed: data.get(#lastClosed, or: $value.lastClosed),
  );

  @override
  CounterSlotCopyWith<$R2, CounterSlot, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _CounterSlotCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class RequestCaseMapper extends ClassMapperBase<RequestCase> {
  RequestCaseMapper._();

  static RequestCaseMapper? _instance;
  static RequestCaseMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = RequestCaseMapper._());
      MapperContainer.globals.useAll([DurationMapper()]);
      CustomerRequestMapper.ensureInitialized();
      HintsMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'RequestCase';

  static String _$id(RequestCase v) => v.id;
  static const Field<RequestCase, String> _f$id = Field('id', _$id);
  static CustomerRequest _$request(RequestCase v) => v.request;
  static const Field<RequestCase, CustomerRequest> _f$request = Field(
    'request',
    _$request,
  );
  static bool _$briefing(RequestCase v) => v.briefing;
  static const Field<RequestCase, bool> _f$briefing = Field(
    'briefing',
    _$briefing,
  );
  static Duration? _$remaining(RequestCase v) => v.remaining;
  static const Field<RequestCase, Duration> _f$remaining = Field(
    'remaining',
    _$remaining,
  );
  static Hints? _$hints(RequestCase v) => v.hints;
  static const Field<RequestCase, Hints> _f$hints = Field(
    'hints',
    _$hints,
    opt: true,
  );

  @override
  final MappableFields<RequestCase> fields = const {
    #id: _f$id,
    #request: _f$request,
    #briefing: _f$briefing,
    #remaining: _f$remaining,
    #hints: _f$hints,
  };

  static RequestCase _instantiate(DecodingData data) {
    return RequestCase(
      id: data.dec(_f$id),
      request: data.dec(_f$request),
      briefing: data.dec(_f$briefing),
      remaining: data.dec(_f$remaining),
      hints: data.dec(_f$hints),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static RequestCase fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<RequestCase>(map);
  }

  static RequestCase fromJson(String json) {
    return ensureInitialized().decodeJson<RequestCase>(json);
  }
}

mixin RequestCaseMappable {
  String toJson() {
    return RequestCaseMapper.ensureInitialized().encodeJson<RequestCase>(
      this as RequestCase,
    );
  }

  Map<String, dynamic> toMap() {
    return RequestCaseMapper.ensureInitialized().encodeMap<RequestCase>(
      this as RequestCase,
    );
  }

  RequestCaseCopyWith<RequestCase, RequestCase, RequestCase> get copyWith =>
      _RequestCaseCopyWithImpl<RequestCase, RequestCase>(
        this as RequestCase,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return RequestCaseMapper.ensureInitialized().stringifyValue(
      this as RequestCase,
    );
  }

  @override
  bool operator ==(Object other) {
    return RequestCaseMapper.ensureInitialized().equalsValue(
      this as RequestCase,
      other,
    );
  }

  @override
  int get hashCode {
    return RequestCaseMapper.ensureInitialized().hashValue(this as RequestCase);
  }
}

extension RequestCaseValueCopy<$R, $Out>
    on ObjectCopyWith<$R, RequestCase, $Out> {
  RequestCaseCopyWith<$R, RequestCase, $Out> get $asRequestCase =>
      $base.as((v, t, t2) => _RequestCaseCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class RequestCaseCopyWith<$R, $In extends RequestCase, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  CustomerRequestCopyWith<$R, CustomerRequest, CustomerRequest> get request;
  HintsCopyWith<$R, Hints, Hints>? get hints;
  $R call({
    String? id,
    CustomerRequest? request,
    bool? briefing,
    Duration? remaining,
    Hints? hints,
  });
  RequestCaseCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _RequestCaseCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, RequestCase, $Out>
    implements RequestCaseCopyWith<$R, RequestCase, $Out> {
  _RequestCaseCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<RequestCase> $mapper =
      RequestCaseMapper.ensureInitialized();
  @override
  CustomerRequestCopyWith<$R, CustomerRequest, CustomerRequest> get request =>
      $value.request.copyWith.$chain((v) => call(request: v));
  @override
  HintsCopyWith<$R, Hints, Hints>? get hints =>
      $value.hints?.copyWith.$chain((v) => call(hints: v));
  @override
  $R call({
    String? id,
    CustomerRequest? request,
    bool? briefing,
    Object? remaining = $none,
    Object? hints = $none,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (request != null) #request: request,
      if (briefing != null) #briefing: briefing,
      if (remaining != $none) #remaining: remaining,
      if (hints != $none) #hints: hints,
    }),
  );
  @override
  RequestCase $make(CopyWithData data) => RequestCase(
    id: data.get(#id, or: $value.id),
    request: data.get(#request, or: $value.request),
    briefing: data.get(#briefing, or: $value.briefing),
    remaining: data.get(#remaining, or: $value.remaining),
    hints: data.get(#hints, or: $value.hints),
  );

  @override
  RequestCaseCopyWith<$R2, RequestCase, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _RequestCaseCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class CustomerRequestMapper extends ClassMapperBase<CustomerRequest> {
  CustomerRequestMapper._();

  static CustomerRequestMapper? _instance;
  static CustomerRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = CustomerRequestMapper._());
      CertificatePurposeMapper.ensureInitialized();
      CustomerFileMapper.ensureInitialized();
      CsrContentMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'CustomerRequest';

  static String _$coverLetter(CustomerRequest v) => v.coverLetter;
  static const Field<CustomerRequest, String> _f$coverLetter = Field(
    'coverLetter',
    _$coverLetter,
  );
  static CertificatePurpose _$purpose(CustomerRequest v) => v.purpose;
  static const Field<CustomerRequest, CertificatePurpose> _f$purpose = Field(
    'purpose',
    _$purpose,
  );
  static CustomerFile _$customer(CustomerRequest v) => v.customer;
  static const Field<CustomerRequest, CustomerFile> _f$customer = Field(
    'customer',
    _$customer,
  );
  static String _$hostName(CustomerRequest v) => v.hostName;
  static const Field<CustomerRequest, String> _f$hostName = Field(
    'hostName',
    _$hostName,
  );
  static String _$csrPem(CustomerRequest v) => v.csrPem;
  static const Field<CustomerRequest, String> _f$csrPem = Field(
    'csrPem',
    _$csrPem,
  );
  static String _$csrFileName(CustomerRequest v) => v.csrFileName;
  static const Field<CustomerRequest, String> _f$csrFileName = Field(
    'csrFileName',
    _$csrFileName,
  );
  static CsrContent? _$csr(CustomerRequest v) => v.csr;
  static const Field<CustomerRequest, CsrContent> _f$csr = Field('csr', _$csr);

  @override
  final MappableFields<CustomerRequest> fields = const {
    #coverLetter: _f$coverLetter,
    #purpose: _f$purpose,
    #customer: _f$customer,
    #hostName: _f$hostName,
    #csrPem: _f$csrPem,
    #csrFileName: _f$csrFileName,
    #csr: _f$csr,
  };

  static CustomerRequest _instantiate(DecodingData data) {
    return CustomerRequest(
      coverLetter: data.dec(_f$coverLetter),
      purpose: data.dec(_f$purpose),
      customer: data.dec(_f$customer),
      hostName: data.dec(_f$hostName),
      csrPem: data.dec(_f$csrPem),
      csrFileName: data.dec(_f$csrFileName),
      csr: data.dec(_f$csr),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static CustomerRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<CustomerRequest>(map);
  }

  static CustomerRequest fromJson(String json) {
    return ensureInitialized().decodeJson<CustomerRequest>(json);
  }
}

mixin CustomerRequestMappable {
  String toJson() {
    return CustomerRequestMapper.ensureInitialized()
        .encodeJson<CustomerRequest>(this as CustomerRequest);
  }

  Map<String, dynamic> toMap() {
    return CustomerRequestMapper.ensureInitialized().encodeMap<CustomerRequest>(
      this as CustomerRequest,
    );
  }

  CustomerRequestCopyWith<CustomerRequest, CustomerRequest, CustomerRequest>
  get copyWith =>
      _CustomerRequestCopyWithImpl<CustomerRequest, CustomerRequest>(
        this as CustomerRequest,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return CustomerRequestMapper.ensureInitialized().stringifyValue(
      this as CustomerRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return CustomerRequestMapper.ensureInitialized().equalsValue(
      this as CustomerRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return CustomerRequestMapper.ensureInitialized().hashValue(
      this as CustomerRequest,
    );
  }
}

extension CustomerRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, CustomerRequest, $Out> {
  CustomerRequestCopyWith<$R, CustomerRequest, $Out> get $asCustomerRequest =>
      $base.as((v, t, t2) => _CustomerRequestCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class CustomerRequestCopyWith<$R, $In extends CustomerRequest, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  CustomerFileCopyWith<$R, CustomerFile, CustomerFile> get customer;
  CsrContentCopyWith<$R, CsrContent, CsrContent>? get csr;
  $R call({
    String? coverLetter,
    CertificatePurpose? purpose,
    CustomerFile? customer,
    String? hostName,
    String? csrPem,
    String? csrFileName,
    CsrContent? csr,
  });
  CustomerRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _CustomerRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, CustomerRequest, $Out>
    implements CustomerRequestCopyWith<$R, CustomerRequest, $Out> {
  _CustomerRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<CustomerRequest> $mapper =
      CustomerRequestMapper.ensureInitialized();
  @override
  CustomerFileCopyWith<$R, CustomerFile, CustomerFile> get customer =>
      $value.customer.copyWith.$chain((v) => call(customer: v));
  @override
  CsrContentCopyWith<$R, CsrContent, CsrContent>? get csr =>
      $value.csr?.copyWith.$chain((v) => call(csr: v));
  @override
  $R call({
    String? coverLetter,
    CertificatePurpose? purpose,
    CustomerFile? customer,
    String? hostName,
    String? csrPem,
    String? csrFileName,
    Object? csr = $none,
  }) => $apply(
    FieldCopyWithData({
      if (coverLetter != null) #coverLetter: coverLetter,
      if (purpose != null) #purpose: purpose,
      if (customer != null) #customer: customer,
      if (hostName != null) #hostName: hostName,
      if (csrPem != null) #csrPem: csrPem,
      if (csrFileName != null) #csrFileName: csrFileName,
      if (csr != $none) #csr: csr,
    }),
  );
  @override
  CustomerRequest $make(CopyWithData data) => CustomerRequest(
    coverLetter: data.get(#coverLetter, or: $value.coverLetter),
    purpose: data.get(#purpose, or: $value.purpose),
    customer: data.get(#customer, or: $value.customer),
    hostName: data.get(#hostName, or: $value.hostName),
    csrPem: data.get(#csrPem, or: $value.csrPem),
    csrFileName: data.get(#csrFileName, or: $value.csrFileName),
    csr: data.get(#csr, or: $value.csr),
  );

  @override
  CustomerRequestCopyWith<$R2, CustomerRequest, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _CustomerRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class CustomerFileMapper extends ClassMapperBase<CustomerFile> {
  CustomerFileMapper._();

  static CustomerFileMapper? _instance;
  static CustomerFileMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = CustomerFileMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'CustomerFile';

  static int _$number(CustomerFile v) => v.number;
  static const Field<CustomerFile, int> _f$number = Field('number', _$number);
  static String _$name(CustomerFile v) => v.name;
  static const Field<CustomerFile, String> _f$name = Field('name', _$name);
  static String _$subtree(CustomerFile v) => v.subtree;
  static const Field<CustomerFile, String> _f$subtree = Field(
    'subtree',
    _$subtree,
  );

  @override
  final MappableFields<CustomerFile> fields = const {
    #number: _f$number,
    #name: _f$name,
    #subtree: _f$subtree,
  };

  static CustomerFile _instantiate(DecodingData data) {
    return CustomerFile(
      number: data.dec(_f$number),
      name: data.dec(_f$name),
      subtree: data.dec(_f$subtree),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static CustomerFile fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<CustomerFile>(map);
  }

  static CustomerFile fromJson(String json) {
    return ensureInitialized().decodeJson<CustomerFile>(json);
  }
}

mixin CustomerFileMappable {
  String toJson() {
    return CustomerFileMapper.ensureInitialized().encodeJson<CustomerFile>(
      this as CustomerFile,
    );
  }

  Map<String, dynamic> toMap() {
    return CustomerFileMapper.ensureInitialized().encodeMap<CustomerFile>(
      this as CustomerFile,
    );
  }

  CustomerFileCopyWith<CustomerFile, CustomerFile, CustomerFile> get copyWith =>
      _CustomerFileCopyWithImpl<CustomerFile, CustomerFile>(
        this as CustomerFile,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return CustomerFileMapper.ensureInitialized().stringifyValue(
      this as CustomerFile,
    );
  }

  @override
  bool operator ==(Object other) {
    return CustomerFileMapper.ensureInitialized().equalsValue(
      this as CustomerFile,
      other,
    );
  }

  @override
  int get hashCode {
    return CustomerFileMapper.ensureInitialized().hashValue(
      this as CustomerFile,
    );
  }
}

extension CustomerFileValueCopy<$R, $Out>
    on ObjectCopyWith<$R, CustomerFile, $Out> {
  CustomerFileCopyWith<$R, CustomerFile, $Out> get $asCustomerFile =>
      $base.as((v, t, t2) => _CustomerFileCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class CustomerFileCopyWith<$R, $In extends CustomerFile, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({int? number, String? name, String? subtree});
  CustomerFileCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _CustomerFileCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, CustomerFile, $Out>
    implements CustomerFileCopyWith<$R, CustomerFile, $Out> {
  _CustomerFileCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<CustomerFile> $mapper =
      CustomerFileMapper.ensureInitialized();
  @override
  $R call({int? number, String? name, String? subtree}) => $apply(
    FieldCopyWithData({
      if (number != null) #number: number,
      if (name != null) #name: name,
      if (subtree != null) #subtree: subtree,
    }),
  );
  @override
  CustomerFile $make(CopyWithData data) => CustomerFile(
    number: data.get(#number, or: $value.number),
    name: data.get(#name, or: $value.name),
    subtree: data.get(#subtree, or: $value.subtree),
  );

  @override
  CustomerFileCopyWith<$R2, CustomerFile, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _CustomerFileCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class CsrContentMapper extends ClassMapperBase<CsrContent> {
  CsrContentMapper._();

  static CsrContentMapper? _instance;
  static CsrContentMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = CsrContentMapper._());
      BasicConstraintsMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'CsrContent';

  static String _$subject(CsrContent v) => v.subject;
  static const Field<CsrContent, String> _f$subject = Field(
    'subject',
    _$subject,
  );
  static List<String>? _$subjectAltNames(CsrContent v) => v.subjectAltNames;
  static const Field<CsrContent, List<String>> _f$subjectAltNames = Field(
    'subjectAltNames',
    _$subjectAltNames,
  );
  static BasicConstraints? _$basicConstraints(CsrContent v) =>
      v.basicConstraints;
  static const Field<CsrContent, BasicConstraints> _f$basicConstraints = Field(
    'basicConstraints',
    _$basicConstraints,
  );
  static List<String>? _$keyUsage(CsrContent v) => v.keyUsage;
  static const Field<CsrContent, List<String>> _f$keyUsage = Field(
    'keyUsage',
    _$keyUsage,
  );
  static List<String>? _$extendedKeyUsage(CsrContent v) => v.extendedKeyUsage;
  static const Field<CsrContent, List<String>> _f$extendedKeyUsage = Field(
    'extendedKeyUsage',
    _$extendedKeyUsage,
  );

  @override
  final MappableFields<CsrContent> fields = const {
    #subject: _f$subject,
    #subjectAltNames: _f$subjectAltNames,
    #basicConstraints: _f$basicConstraints,
    #keyUsage: _f$keyUsage,
    #extendedKeyUsage: _f$extendedKeyUsage,
  };

  static CsrContent _instantiate(DecodingData data) {
    return CsrContent(
      subject: data.dec(_f$subject),
      subjectAltNames: data.dec(_f$subjectAltNames),
      basicConstraints: data.dec(_f$basicConstraints),
      keyUsage: data.dec(_f$keyUsage),
      extendedKeyUsage: data.dec(_f$extendedKeyUsage),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static CsrContent fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<CsrContent>(map);
  }

  static CsrContent fromJson(String json) {
    return ensureInitialized().decodeJson<CsrContent>(json);
  }
}

mixin CsrContentMappable {
  String toJson() {
    return CsrContentMapper.ensureInitialized().encodeJson<CsrContent>(
      this as CsrContent,
    );
  }

  Map<String, dynamic> toMap() {
    return CsrContentMapper.ensureInitialized().encodeMap<CsrContent>(
      this as CsrContent,
    );
  }

  CsrContentCopyWith<CsrContent, CsrContent, CsrContent> get copyWith =>
      _CsrContentCopyWithImpl<CsrContent, CsrContent>(
        this as CsrContent,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return CsrContentMapper.ensureInitialized().stringifyValue(
      this as CsrContent,
    );
  }

  @override
  bool operator ==(Object other) {
    return CsrContentMapper.ensureInitialized().equalsValue(
      this as CsrContent,
      other,
    );
  }

  @override
  int get hashCode {
    return CsrContentMapper.ensureInitialized().hashValue(this as CsrContent);
  }
}

extension CsrContentValueCopy<$R, $Out>
    on ObjectCopyWith<$R, CsrContent, $Out> {
  CsrContentCopyWith<$R, CsrContent, $Out> get $asCsrContent =>
      $base.as((v, t, t2) => _CsrContentCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class CsrContentCopyWith<$R, $In extends CsrContent, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>?
  get subjectAltNames;
  BasicConstraintsCopyWith<$R, BasicConstraints, BasicConstraints>?
  get basicConstraints;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>? get keyUsage;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>?
  get extendedKeyUsage;
  $R call({
    String? subject,
    List<String>? subjectAltNames,
    BasicConstraints? basicConstraints,
    List<String>? keyUsage,
    List<String>? extendedKeyUsage,
  });
  CsrContentCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _CsrContentCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, CsrContent, $Out>
    implements CsrContentCopyWith<$R, CsrContent, $Out> {
  _CsrContentCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<CsrContent> $mapper =
      CsrContentMapper.ensureInitialized();
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>?
  get subjectAltNames => $value.subjectAltNames != null
      ? ListCopyWith(
          $value.subjectAltNames!,
          (v, t) => ObjectCopyWith(v, $identity, t),
          (v) => call(subjectAltNames: v),
        )
      : null;
  @override
  BasicConstraintsCopyWith<$R, BasicConstraints, BasicConstraints>?
  get basicConstraints => $value.basicConstraints?.copyWith.$chain(
    (v) => call(basicConstraints: v),
  );
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>? get keyUsage =>
      $value.keyUsage != null
      ? ListCopyWith(
          $value.keyUsage!,
          (v, t) => ObjectCopyWith(v, $identity, t),
          (v) => call(keyUsage: v),
        )
      : null;
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>?
  get extendedKeyUsage => $value.extendedKeyUsage != null
      ? ListCopyWith(
          $value.extendedKeyUsage!,
          (v, t) => ObjectCopyWith(v, $identity, t),
          (v) => call(extendedKeyUsage: v),
        )
      : null;
  @override
  $R call({
    String? subject,
    Object? subjectAltNames = $none,
    Object? basicConstraints = $none,
    Object? keyUsage = $none,
    Object? extendedKeyUsage = $none,
  }) => $apply(
    FieldCopyWithData({
      if (subject != null) #subject: subject,
      if (subjectAltNames != $none) #subjectAltNames: subjectAltNames,
      if (basicConstraints != $none) #basicConstraints: basicConstraints,
      if (keyUsage != $none) #keyUsage: keyUsage,
      if (extendedKeyUsage != $none) #extendedKeyUsage: extendedKeyUsage,
    }),
  );
  @override
  CsrContent $make(CopyWithData data) => CsrContent(
    subject: data.get(#subject, or: $value.subject),
    subjectAltNames: data.get(#subjectAltNames, or: $value.subjectAltNames),
    basicConstraints: data.get(#basicConstraints, or: $value.basicConstraints),
    keyUsage: data.get(#keyUsage, or: $value.keyUsage),
    extendedKeyUsage: data.get(#extendedKeyUsage, or: $value.extendedKeyUsage),
  );

  @override
  CsrContentCopyWith<$R2, CsrContent, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _CsrContentCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class HintsMapper extends ClassMapperBase<Hints> {
  HintsMapper._();

  static HintsMapper? _instance;
  static HintsMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = HintsMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'Hints';

  static List<String> _$texts(Hints v) => v.texts;
  static const Field<Hints, List<String>> _f$texts = Field('texts', _$texts);
  static int? _$nextPrice(Hints v) => v.nextPrice;
  static const Field<Hints, int> _f$nextPrice = Field('nextPrice', _$nextPrice);

  @override
  final MappableFields<Hints> fields = const {
    #texts: _f$texts,
    #nextPrice: _f$nextPrice,
  };

  static Hints _instantiate(DecodingData data) {
    return Hints(texts: data.dec(_f$texts), nextPrice: data.dec(_f$nextPrice));
  }

  @override
  final Function instantiate = _instantiate;

  static Hints fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<Hints>(map);
  }

  static Hints fromJson(String json) {
    return ensureInitialized().decodeJson<Hints>(json);
  }
}

mixin HintsMappable {
  String toJson() {
    return HintsMapper.ensureInitialized().encodeJson<Hints>(this as Hints);
  }

  Map<String, dynamic> toMap() {
    return HintsMapper.ensureInitialized().encodeMap<Hints>(this as Hints);
  }

  HintsCopyWith<Hints, Hints, Hints> get copyWith =>
      _HintsCopyWithImpl<Hints, Hints>(this as Hints, $identity, $identity);
  @override
  String toString() {
    return HintsMapper.ensureInitialized().stringifyValue(this as Hints);
  }

  @override
  bool operator ==(Object other) {
    return HintsMapper.ensureInitialized().equalsValue(this as Hints, other);
  }

  @override
  int get hashCode {
    return HintsMapper.ensureInitialized().hashValue(this as Hints);
  }
}

extension HintsValueCopy<$R, $Out> on ObjectCopyWith<$R, Hints, $Out> {
  HintsCopyWith<$R, Hints, $Out> get $asHints =>
      $base.as((v, t, t2) => _HintsCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class HintsCopyWith<$R, $In extends Hints, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get texts;
  $R call({List<String>? texts, int? nextPrice});
  HintsCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _HintsCopyWithImpl<$R, $Out> extends ClassCopyWithBase<$R, Hints, $Out>
    implements HintsCopyWith<$R, Hints, $Out> {
  _HintsCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<Hints> $mapper = HintsMapper.ensureInitialized();
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get texts =>
      ListCopyWith(
        $value.texts,
        (v, t) => ObjectCopyWith(v, $identity, t),
        (v) => call(texts: v),
      );
  @override
  $R call({List<String>? texts, Object? nextPrice = $none}) => $apply(
    FieldCopyWithData({
      if (texts != null) #texts: texts,
      if (nextPrice != $none) #nextPrice: nextPrice,
    }),
  );
  @override
  Hints $make(CopyWithData data) => Hints(
    texts: data.get(#texts, or: $value.texts),
    nextPrice: data.get(#nextPrice, or: $value.nextPrice),
  );

  @override
  HintsCopyWith<$R2, Hints, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _HintsCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ClosedCaseMapper extends ClassMapperBase<ClosedCase> {
  ClosedCaseMapper._();

  static ClosedCaseMapper? _instance;
  static ClosedCaseMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ClosedCaseMapper._());
      CaseOutcomeMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ClosedCase';

  static String _$id(ClosedCase v) => v.id;
  static const Field<ClosedCase, String> _f$id = Field('id', _$id);
  static String _$customerName(ClosedCase v) => v.customerName;
  static const Field<ClosedCase, String> _f$customerName = Field(
    'customerName',
    _$customerName,
  );
  static CaseOutcome _$outcome(ClosedCase v) => v.outcome;
  static const Field<ClosedCase, CaseOutcome> _f$outcome = Field(
    'outcome',
    _$outcome,
  );

  @override
  final MappableFields<ClosedCase> fields = const {
    #id: _f$id,
    #customerName: _f$customerName,
    #outcome: _f$outcome,
  };

  static ClosedCase _instantiate(DecodingData data) {
    return ClosedCase(
      id: data.dec(_f$id),
      customerName: data.dec(_f$customerName),
      outcome: data.dec(_f$outcome),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ClosedCase fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ClosedCase>(map);
  }

  static ClosedCase fromJson(String json) {
    return ensureInitialized().decodeJson<ClosedCase>(json);
  }
}

mixin ClosedCaseMappable {
  String toJson() {
    return ClosedCaseMapper.ensureInitialized().encodeJson<ClosedCase>(
      this as ClosedCase,
    );
  }

  Map<String, dynamic> toMap() {
    return ClosedCaseMapper.ensureInitialized().encodeMap<ClosedCase>(
      this as ClosedCase,
    );
  }

  ClosedCaseCopyWith<ClosedCase, ClosedCase, ClosedCase> get copyWith =>
      _ClosedCaseCopyWithImpl<ClosedCase, ClosedCase>(
        this as ClosedCase,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ClosedCaseMapper.ensureInitialized().stringifyValue(
      this as ClosedCase,
    );
  }

  @override
  bool operator ==(Object other) {
    return ClosedCaseMapper.ensureInitialized().equalsValue(
      this as ClosedCase,
      other,
    );
  }

  @override
  int get hashCode {
    return ClosedCaseMapper.ensureInitialized().hashValue(this as ClosedCase);
  }
}

extension ClosedCaseValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ClosedCase, $Out> {
  ClosedCaseCopyWith<$R, ClosedCase, $Out> get $asClosedCase =>
      $base.as((v, t, t2) => _ClosedCaseCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ClosedCaseCopyWith<$R, $In extends ClosedCase, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? id, String? customerName, CaseOutcome? outcome});
  ClosedCaseCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ClosedCaseCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ClosedCase, $Out>
    implements ClosedCaseCopyWith<$R, ClosedCase, $Out> {
  _ClosedCaseCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ClosedCase> $mapper =
      ClosedCaseMapper.ensureInitialized();
  @override
  $R call({String? id, String? customerName, CaseOutcome? outcome}) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (customerName != null) #customerName: customerName,
      if (outcome != null) #outcome: outcome,
    }),
  );
  @override
  ClosedCase $make(CopyWithData data) => ClosedCase(
    id: data.get(#id, or: $value.id),
    customerName: data.get(#customerName, or: $value.customerName),
    outcome: data.get(#outcome, or: $value.outcome),
  );

  @override
  ClosedCaseCopyWith<$R2, ClosedCase, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ClosedCaseCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class UrgentNoticeMapper extends ClassMapperBase<UrgentNotice> {
  UrgentNoticeMapper._();

  static UrgentNoticeMapper? _instance;
  static UrgentNoticeMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = UrgentNoticeMapper._());
      MapperContainer.globals.useAll([DurationMapper()]);
      CertificateDetailsMapper.ensureInitialized();
      HintsMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'UrgentNotice';

  static String _$id(UrgentNotice v) => v.id;
  static const Field<UrgentNotice, String> _f$id = Field('id', _$id);
  static String _$customerName(UrgentNotice v) => v.customerName;
  static const Field<UrgentNotice, String> _f$customerName = Field(
    'customerName',
    _$customerName,
  );
  static String _$hostName(UrgentNotice v) => v.hostName;
  static const Field<UrgentNotice, String> _f$hostName = Field(
    'hostName',
    _$hostName,
  );
  static CertificateDetails _$certificate(UrgentNotice v) => v.certificate;
  static const Field<UrgentNotice, CertificateDetails> _f$certificate = Field(
    'certificate',
    _$certificate,
  );
  static Duration _$sinceReceived(UrgentNotice v) => v.sinceReceived;
  static const Field<UrgentNotice, Duration> _f$sinceReceived = Field(
    'sinceReceived',
    _$sinceReceived,
  );
  static Duration? _$revokedAfter(UrgentNotice v) => v.revokedAfter;
  static const Field<UrgentNotice, Duration> _f$revokedAfter = Field(
    'revokedAfter',
    _$revokedAfter,
  );
  static bool _$revoked(UrgentNotice v) => v.revoked;
  static const Field<UrgentNotice, bool> _f$revoked = Field(
    'revoked',
    _$revoked,
  );
  static Hints? _$hints(UrgentNotice v) => v.hints;
  static const Field<UrgentNotice, Hints> _f$hints = Field(
    'hints',
    _$hints,
    opt: true,
  );

  @override
  final MappableFields<UrgentNotice> fields = const {
    #id: _f$id,
    #customerName: _f$customerName,
    #hostName: _f$hostName,
    #certificate: _f$certificate,
    #sinceReceived: _f$sinceReceived,
    #revokedAfter: _f$revokedAfter,
    #revoked: _f$revoked,
    #hints: _f$hints,
  };

  static UrgentNotice _instantiate(DecodingData data) {
    return UrgentNotice(
      id: data.dec(_f$id),
      customerName: data.dec(_f$customerName),
      hostName: data.dec(_f$hostName),
      certificate: data.dec(_f$certificate),
      sinceReceived: data.dec(_f$sinceReceived),
      revokedAfter: data.dec(_f$revokedAfter),
      revoked: data.dec(_f$revoked),
      hints: data.dec(_f$hints),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static UrgentNotice fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<UrgentNotice>(map);
  }

  static UrgentNotice fromJson(String json) {
    return ensureInitialized().decodeJson<UrgentNotice>(json);
  }
}

mixin UrgentNoticeMappable {
  String toJson() {
    return UrgentNoticeMapper.ensureInitialized().encodeJson<UrgentNotice>(
      this as UrgentNotice,
    );
  }

  Map<String, dynamic> toMap() {
    return UrgentNoticeMapper.ensureInitialized().encodeMap<UrgentNotice>(
      this as UrgentNotice,
    );
  }

  UrgentNoticeCopyWith<UrgentNotice, UrgentNotice, UrgentNotice> get copyWith =>
      _UrgentNoticeCopyWithImpl<UrgentNotice, UrgentNotice>(
        this as UrgentNotice,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return UrgentNoticeMapper.ensureInitialized().stringifyValue(
      this as UrgentNotice,
    );
  }

  @override
  bool operator ==(Object other) {
    return UrgentNoticeMapper.ensureInitialized().equalsValue(
      this as UrgentNotice,
      other,
    );
  }

  @override
  int get hashCode {
    return UrgentNoticeMapper.ensureInitialized().hashValue(
      this as UrgentNotice,
    );
  }
}

extension UrgentNoticeValueCopy<$R, $Out>
    on ObjectCopyWith<$R, UrgentNotice, $Out> {
  UrgentNoticeCopyWith<$R, UrgentNotice, $Out> get $asUrgentNotice =>
      $base.as((v, t, t2) => _UrgentNoticeCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class UrgentNoticeCopyWith<$R, $In extends UrgentNotice, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  get certificate;
  HintsCopyWith<$R, Hints, Hints>? get hints;
  $R call({
    String? id,
    String? customerName,
    String? hostName,
    CertificateDetails? certificate,
    Duration? sinceReceived,
    Duration? revokedAfter,
    bool? revoked,
    Hints? hints,
  });
  UrgentNoticeCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _UrgentNoticeCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, UrgentNotice, $Out>
    implements UrgentNoticeCopyWith<$R, UrgentNotice, $Out> {
  _UrgentNoticeCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<UrgentNotice> $mapper =
      UrgentNoticeMapper.ensureInitialized();
  @override
  CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  get certificate =>
      $value.certificate.copyWith.$chain((v) => call(certificate: v));
  @override
  HintsCopyWith<$R, Hints, Hints>? get hints =>
      $value.hints?.copyWith.$chain((v) => call(hints: v));
  @override
  $R call({
    String? id,
    String? customerName,
    String? hostName,
    CertificateDetails? certificate,
    Duration? sinceReceived,
    Object? revokedAfter = $none,
    bool? revoked,
    Object? hints = $none,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (customerName != null) #customerName: customerName,
      if (hostName != null) #hostName: hostName,
      if (certificate != null) #certificate: certificate,
      if (sinceReceived != null) #sinceReceived: sinceReceived,
      if (revokedAfter != $none) #revokedAfter: revokedAfter,
      if (revoked != null) #revoked: revoked,
      if (hints != $none) #hints: hints,
    }),
  );
  @override
  UrgentNotice $make(CopyWithData data) => UrgentNotice(
    id: data.get(#id, or: $value.id),
    customerName: data.get(#customerName, or: $value.customerName),
    hostName: data.get(#hostName, or: $value.hostName),
    certificate: data.get(#certificate, or: $value.certificate),
    sinceReceived: data.get(#sinceReceived, or: $value.sinceReceived),
    revokedAfter: data.get(#revokedAfter, or: $value.revokedAfter),
    revoked: data.get(#revoked, or: $value.revoked),
    hints: data.get(#hints, or: $value.hints),
  );

  @override
  UrgentNoticeCopyWith<$R2, UrgentNotice, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _UrgentNoticeCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ComplaintCaseMapper extends ClassMapperBase<ComplaintCase> {
  ComplaintCaseMapper._();

  static ComplaintCaseMapper? _instance;
  static ComplaintCaseMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ComplaintCaseMapper._());
      CustomerRequestMapper.ensureInitialized();
      CertificateDetailsMapper.ensureInitialized();
      ChainPictureMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ComplaintCase';

  static String _$id(ComplaintCase v) => v.id;
  static const Field<ComplaintCase, String> _f$id = Field('id', _$id);
  static String _$rejectedBy(ComplaintCase v) => v.rejectedBy;
  static const Field<ComplaintCase, String> _f$rejectedBy = Field(
    'rejectedBy',
    _$rejectedBy,
  );
  static CustomerRequest _$request(ComplaintCase v) => v.request;
  static const Field<ComplaintCase, CustomerRequest> _f$request = Field(
    'request',
    _$request,
  );
  static CertificateDetails _$certificate(ComplaintCase v) => v.certificate;
  static const Field<ComplaintCase, CertificateDetails> _f$certificate = Field(
    'certificate',
    _$certificate,
  );
  static List<String> _$defects(ComplaintCase v) => v.defects;
  static const Field<ComplaintCase, List<String>> _f$defects = Field(
    'defects',
    _$defects,
  );
  static ChainPicture _$chain(ComplaintCase v) => v.chain;
  static const Field<ComplaintCase, ChainPicture> _f$chain = Field(
    'chain',
    _$chain,
  );
  static List<String> _$retryDefects(ComplaintCase v) => v.retryDefects;
  static const Field<ComplaintCase, List<String>> _f$retryDefects = Field(
    'retryDefects',
    _$retryDefects,
  );
  static bool? _$revoked(ComplaintCase v) => v.revoked;
  static const Field<ComplaintCase, bool> _f$revoked = Field(
    'revoked',
    _$revoked,
  );
  static bool _$replaced(ComplaintCase v) => v.replaced;
  static const Field<ComplaintCase, bool> _f$replaced = Field(
    'replaced',
    _$replaced,
  );

  @override
  final MappableFields<ComplaintCase> fields = const {
    #id: _f$id,
    #rejectedBy: _f$rejectedBy,
    #request: _f$request,
    #certificate: _f$certificate,
    #defects: _f$defects,
    #chain: _f$chain,
    #retryDefects: _f$retryDefects,
    #revoked: _f$revoked,
    #replaced: _f$replaced,
  };

  static ComplaintCase _instantiate(DecodingData data) {
    return ComplaintCase(
      id: data.dec(_f$id),
      rejectedBy: data.dec(_f$rejectedBy),
      request: data.dec(_f$request),
      certificate: data.dec(_f$certificate),
      defects: data.dec(_f$defects),
      chain: data.dec(_f$chain),
      retryDefects: data.dec(_f$retryDefects),
      revoked: data.dec(_f$revoked),
      replaced: data.dec(_f$replaced),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ComplaintCase fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ComplaintCase>(map);
  }

  static ComplaintCase fromJson(String json) {
    return ensureInitialized().decodeJson<ComplaintCase>(json);
  }
}

mixin ComplaintCaseMappable {
  String toJson() {
    return ComplaintCaseMapper.ensureInitialized().encodeJson<ComplaintCase>(
      this as ComplaintCase,
    );
  }

  Map<String, dynamic> toMap() {
    return ComplaintCaseMapper.ensureInitialized().encodeMap<ComplaintCase>(
      this as ComplaintCase,
    );
  }

  ComplaintCaseCopyWith<ComplaintCase, ComplaintCase, ComplaintCase>
  get copyWith => _ComplaintCaseCopyWithImpl<ComplaintCase, ComplaintCase>(
    this as ComplaintCase,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return ComplaintCaseMapper.ensureInitialized().stringifyValue(
      this as ComplaintCase,
    );
  }

  @override
  bool operator ==(Object other) {
    return ComplaintCaseMapper.ensureInitialized().equalsValue(
      this as ComplaintCase,
      other,
    );
  }

  @override
  int get hashCode {
    return ComplaintCaseMapper.ensureInitialized().hashValue(
      this as ComplaintCase,
    );
  }
}

extension ComplaintCaseValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ComplaintCase, $Out> {
  ComplaintCaseCopyWith<$R, ComplaintCase, $Out> get $asComplaintCase =>
      $base.as((v, t, t2) => _ComplaintCaseCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ComplaintCaseCopyWith<$R, $In extends ComplaintCase, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  CustomerRequestCopyWith<$R, CustomerRequest, CustomerRequest> get request;
  CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  get certificate;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get defects;
  ChainPictureCopyWith<$R, ChainPicture, ChainPicture> get chain;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get retryDefects;
  $R call({
    String? id,
    String? rejectedBy,
    CustomerRequest? request,
    CertificateDetails? certificate,
    List<String>? defects,
    ChainPicture? chain,
    List<String>? retryDefects,
    bool? revoked,
    bool? replaced,
  });
  ComplaintCaseCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ComplaintCaseCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ComplaintCase, $Out>
    implements ComplaintCaseCopyWith<$R, ComplaintCase, $Out> {
  _ComplaintCaseCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ComplaintCase> $mapper =
      ComplaintCaseMapper.ensureInitialized();
  @override
  CustomerRequestCopyWith<$R, CustomerRequest, CustomerRequest> get request =>
      $value.request.copyWith.$chain((v) => call(request: v));
  @override
  CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  get certificate =>
      $value.certificate.copyWith.$chain((v) => call(certificate: v));
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get defects =>
      ListCopyWith(
        $value.defects,
        (v, t) => ObjectCopyWith(v, $identity, t),
        (v) => call(defects: v),
      );
  @override
  ChainPictureCopyWith<$R, ChainPicture, ChainPicture> get chain =>
      $value.chain.copyWith.$chain((v) => call(chain: v));
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get retryDefects => ListCopyWith(
    $value.retryDefects,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(retryDefects: v),
  );
  @override
  $R call({
    String? id,
    String? rejectedBy,
    CustomerRequest? request,
    CertificateDetails? certificate,
    List<String>? defects,
    ChainPicture? chain,
    List<String>? retryDefects,
    Object? revoked = $none,
    bool? replaced,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (rejectedBy != null) #rejectedBy: rejectedBy,
      if (request != null) #request: request,
      if (certificate != null) #certificate: certificate,
      if (defects != null) #defects: defects,
      if (chain != null) #chain: chain,
      if (retryDefects != null) #retryDefects: retryDefects,
      if (revoked != $none) #revoked: revoked,
      if (replaced != null) #replaced: replaced,
    }),
  );
  @override
  ComplaintCase $make(CopyWithData data) => ComplaintCase(
    id: data.get(#id, or: $value.id),
    rejectedBy: data.get(#rejectedBy, or: $value.rejectedBy),
    request: data.get(#request, or: $value.request),
    certificate: data.get(#certificate, or: $value.certificate),
    defects: data.get(#defects, or: $value.defects),
    chain: data.get(#chain, or: $value.chain),
    retryDefects: data.get(#retryDefects, or: $value.retryDefects),
    revoked: data.get(#revoked, or: $value.revoked),
    replaced: data.get(#replaced, or: $value.replaced),
  );

  @override
  ComplaintCaseCopyWith<$R2, ComplaintCase, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ComplaintCaseCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class GateSlotMapper extends ClassMapperBase<GateSlot> {
  GateSlotMapper._();

  static GateSlotMapper? _instance;
  static GateSlotMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = GateSlotMapper._());
      ConnectionCaseMapper.ensureInitialized();
      JudgedBriefingMapper.ensureInitialized();
      ClosedConnectionMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'GateSlot';

  static ConnectionCase? _$connection(GateSlot v) => v.connection;
  static const Field<GateSlot, ConnectionCase> _f$connection = Field(
    'connection',
    _$connection,
    opt: true,
  );
  static JudgedBriefing? _$briefing(GateSlot v) => v.briefing;
  static const Field<GateSlot, JudgedBriefing> _f$briefing = Field(
    'briefing',
    _$briefing,
    opt: true,
  );
  static ClosedConnection? _$lastClosed(GateSlot v) => v.lastClosed;
  static const Field<GateSlot, ClosedConnection> _f$lastClosed = Field(
    'lastClosed',
    _$lastClosed,
    opt: true,
  );

  @override
  final MappableFields<GateSlot> fields = const {
    #connection: _f$connection,
    #briefing: _f$briefing,
    #lastClosed: _f$lastClosed,
  };

  static GateSlot _instantiate(DecodingData data) {
    return GateSlot(
      connection: data.dec(_f$connection),
      briefing: data.dec(_f$briefing),
      lastClosed: data.dec(_f$lastClosed),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static GateSlot fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<GateSlot>(map);
  }

  static GateSlot fromJson(String json) {
    return ensureInitialized().decodeJson<GateSlot>(json);
  }
}

mixin GateSlotMappable {
  String toJson() {
    return GateSlotMapper.ensureInitialized().encodeJson<GateSlot>(
      this as GateSlot,
    );
  }

  Map<String, dynamic> toMap() {
    return GateSlotMapper.ensureInitialized().encodeMap<GateSlot>(
      this as GateSlot,
    );
  }

  GateSlotCopyWith<GateSlot, GateSlot, GateSlot> get copyWith =>
      _GateSlotCopyWithImpl<GateSlot, GateSlot>(
        this as GateSlot,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return GateSlotMapper.ensureInitialized().stringifyValue(this as GateSlot);
  }

  @override
  bool operator ==(Object other) {
    return GateSlotMapper.ensureInitialized().equalsValue(
      this as GateSlot,
      other,
    );
  }

  @override
  int get hashCode {
    return GateSlotMapper.ensureInitialized().hashValue(this as GateSlot);
  }
}

extension GateSlotValueCopy<$R, $Out> on ObjectCopyWith<$R, GateSlot, $Out> {
  GateSlotCopyWith<$R, GateSlot, $Out> get $asGateSlot =>
      $base.as((v, t, t2) => _GateSlotCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class GateSlotCopyWith<$R, $In extends GateSlot, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ConnectionCaseCopyWith<$R, ConnectionCase, ConnectionCase>? get connection;
  JudgedBriefingCopyWith<$R, JudgedBriefing, JudgedBriefing>? get briefing;
  ClosedConnectionCopyWith<$R, ClosedConnection, ClosedConnection>?
  get lastClosed;
  $R call({
    ConnectionCase? connection,
    JudgedBriefing? briefing,
    ClosedConnection? lastClosed,
  });
  GateSlotCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _GateSlotCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, GateSlot, $Out>
    implements GateSlotCopyWith<$R, GateSlot, $Out> {
  _GateSlotCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<GateSlot> $mapper =
      GateSlotMapper.ensureInitialized();
  @override
  ConnectionCaseCopyWith<$R, ConnectionCase, ConnectionCase>? get connection =>
      $value.connection?.copyWith.$chain((v) => call(connection: v));
  @override
  JudgedBriefingCopyWith<$R, JudgedBriefing, JudgedBriefing>? get briefing =>
      $value.briefing?.copyWith.$chain((v) => call(briefing: v));
  @override
  ClosedConnectionCopyWith<$R, ClosedConnection, ClosedConnection>?
  get lastClosed =>
      $value.lastClosed?.copyWith.$chain((v) => call(lastClosed: v));
  @override
  $R call({
    Object? connection = $none,
    Object? briefing = $none,
    Object? lastClosed = $none,
  }) => $apply(
    FieldCopyWithData({
      if (connection != $none) #connection: connection,
      if (briefing != $none) #briefing: briefing,
      if (lastClosed != $none) #lastClosed: lastClosed,
    }),
  );
  @override
  GateSlot $make(CopyWithData data) => GateSlot(
    connection: data.get(#connection, or: $value.connection),
    briefing: data.get(#briefing, or: $value.briefing),
    lastClosed: data.get(#lastClosed, or: $value.lastClosed),
  );

  @override
  GateSlotCopyWith<$R2, GateSlot, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _GateSlotCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ConnectionCaseMapper extends ClassMapperBase<ConnectionCase> {
  ConnectionCaseMapper._();

  static ConnectionCaseMapper? _instance;
  static ConnectionCaseMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ConnectionCaseMapper._());
      MapperContainer.globals.useAll([DurationMapper()]);
      CertificateDetailsMapper.ensureInitialized();
      SignatureCheckMapper.ensureInitialized();
      HintsMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ConnectionCase';

  static String _$id(ConnectionCase v) => v.id;
  static const Field<ConnectionCase, String> _f$id = Field('id', _$id);
  static String _$target(ConnectionCase v) => v.target;
  static const Field<ConnectionCase, String> _f$target = Field(
    'target',
    _$target,
  );
  static List<CertificateDetails> _$chain(ConnectionCase v) => v.chain;
  static const Field<ConnectionCase, List<CertificateDetails>> _f$chain = Field(
    'chain',
    _$chain,
  );
  static List<SignatureCheck> _$checks(ConnectionCase v) => v.checks;
  static const Field<ConnectionCase, List<SignatureCheck>> _f$checks = Field(
    'checks',
    _$checks,
  );
  static bool _$briefing(ConnectionCase v) => v.briefing;
  static const Field<ConnectionCase, bool> _f$briefing = Field(
    'briefing',
    _$briefing,
  );
  static Duration? _$remaining(ConnectionCase v) => v.remaining;
  static const Field<ConnectionCase, Duration> _f$remaining = Field(
    'remaining',
    _$remaining,
  );
  static Hints? _$hints(ConnectionCase v) => v.hints;
  static const Field<ConnectionCase, Hints> _f$hints = Field(
    'hints',
    _$hints,
    opt: true,
  );

  @override
  final MappableFields<ConnectionCase> fields = const {
    #id: _f$id,
    #target: _f$target,
    #chain: _f$chain,
    #checks: _f$checks,
    #briefing: _f$briefing,
    #remaining: _f$remaining,
    #hints: _f$hints,
  };

  static ConnectionCase _instantiate(DecodingData data) {
    return ConnectionCase(
      id: data.dec(_f$id),
      target: data.dec(_f$target),
      chain: data.dec(_f$chain),
      checks: data.dec(_f$checks),
      briefing: data.dec(_f$briefing),
      remaining: data.dec(_f$remaining),
      hints: data.dec(_f$hints),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ConnectionCase fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ConnectionCase>(map);
  }

  static ConnectionCase fromJson(String json) {
    return ensureInitialized().decodeJson<ConnectionCase>(json);
  }
}

mixin ConnectionCaseMappable {
  String toJson() {
    return ConnectionCaseMapper.ensureInitialized().encodeJson<ConnectionCase>(
      this as ConnectionCase,
    );
  }

  Map<String, dynamic> toMap() {
    return ConnectionCaseMapper.ensureInitialized().encodeMap<ConnectionCase>(
      this as ConnectionCase,
    );
  }

  ConnectionCaseCopyWith<ConnectionCase, ConnectionCase, ConnectionCase>
  get copyWith => _ConnectionCaseCopyWithImpl<ConnectionCase, ConnectionCase>(
    this as ConnectionCase,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return ConnectionCaseMapper.ensureInitialized().stringifyValue(
      this as ConnectionCase,
    );
  }

  @override
  bool operator ==(Object other) {
    return ConnectionCaseMapper.ensureInitialized().equalsValue(
      this as ConnectionCase,
      other,
    );
  }

  @override
  int get hashCode {
    return ConnectionCaseMapper.ensureInitialized().hashValue(
      this as ConnectionCase,
    );
  }
}

extension ConnectionCaseValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ConnectionCase, $Out> {
  ConnectionCaseCopyWith<$R, ConnectionCase, $Out> get $asConnectionCase =>
      $base.as((v, t, t2) => _ConnectionCaseCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ConnectionCaseCopyWith<$R, $In extends ConnectionCase, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    CertificateDetails,
    CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  >
  get chain;
  ListCopyWith<
    $R,
    SignatureCheck,
    SignatureCheckCopyWith<$R, SignatureCheck, SignatureCheck>
  >
  get checks;
  HintsCopyWith<$R, Hints, Hints>? get hints;
  $R call({
    String? id,
    String? target,
    List<CertificateDetails>? chain,
    List<SignatureCheck>? checks,
    bool? briefing,
    Duration? remaining,
    Hints? hints,
  });
  ConnectionCaseCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _ConnectionCaseCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ConnectionCase, $Out>
    implements ConnectionCaseCopyWith<$R, ConnectionCase, $Out> {
  _ConnectionCaseCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ConnectionCase> $mapper =
      ConnectionCaseMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    CertificateDetails,
    CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  >
  get chain => ListCopyWith(
    $value.chain,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(chain: v),
  );
  @override
  ListCopyWith<
    $R,
    SignatureCheck,
    SignatureCheckCopyWith<$R, SignatureCheck, SignatureCheck>
  >
  get checks => ListCopyWith(
    $value.checks,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(checks: v),
  );
  @override
  HintsCopyWith<$R, Hints, Hints>? get hints =>
      $value.hints?.copyWith.$chain((v) => call(hints: v));
  @override
  $R call({
    String? id,
    String? target,
    List<CertificateDetails>? chain,
    List<SignatureCheck>? checks,
    bool? briefing,
    Object? remaining = $none,
    Object? hints = $none,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (target != null) #target: target,
      if (chain != null) #chain: chain,
      if (checks != null) #checks: checks,
      if (briefing != null) #briefing: briefing,
      if (remaining != $none) #remaining: remaining,
      if (hints != $none) #hints: hints,
    }),
  );
  @override
  ConnectionCase $make(CopyWithData data) => ConnectionCase(
    id: data.get(#id, or: $value.id),
    target: data.get(#target, or: $value.target),
    chain: data.get(#chain, or: $value.chain),
    checks: data.get(#checks, or: $value.checks),
    briefing: data.get(#briefing, or: $value.briefing),
    remaining: data.get(#remaining, or: $value.remaining),
    hints: data.get(#hints, or: $value.hints),
  );

  @override
  ConnectionCaseCopyWith<$R2, ConnectionCase, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ConnectionCaseCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class SignatureCheckMapper extends ClassMapperBase<SignatureCheck> {
  SignatureCheckMapper._();

  static SignatureCheckMapper? _instance;
  static SignatureCheckMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SignatureCheckMapper._());
      KeyOriginMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'SignatureCheck';

  static String _$certificate(SignatureCheck v) => v.certificate;
  static const Field<SignatureCheck, String> _f$certificate = Field(
    'certificate',
    _$certificate,
  );
  static String _$certificateName(SignatureCheck v) => v.certificateName;
  static const Field<SignatureCheck, String> _f$certificateName = Field(
    'certificateName',
    _$certificateName,
  );
  static KeyOrigin _$keyOrigin(SignatureCheck v) => v.keyOrigin;
  static const Field<SignatureCheck, KeyOrigin> _f$keyOrigin = Field(
    'keyOrigin',
    _$keyOrigin,
  );
  static String _$keyCertificate(SignatureCheck v) => v.keyCertificate;
  static const Field<SignatureCheck, String> _f$keyCertificate = Field(
    'keyCertificate',
    _$keyCertificate,
  );
  static String _$keyName(SignatureCheck v) => v.keyName;
  static const Field<SignatureCheck, String> _f$keyName = Field(
    'keyName',
    _$keyName,
  );
  static bool _$matches(SignatureCheck v) => v.matches;
  static const Field<SignatureCheck, bool> _f$matches = Field(
    'matches',
    _$matches,
  );

  @override
  final MappableFields<SignatureCheck> fields = const {
    #certificate: _f$certificate,
    #certificateName: _f$certificateName,
    #keyOrigin: _f$keyOrigin,
    #keyCertificate: _f$keyCertificate,
    #keyName: _f$keyName,
    #matches: _f$matches,
  };

  static SignatureCheck _instantiate(DecodingData data) {
    return SignatureCheck(
      certificate: data.dec(_f$certificate),
      certificateName: data.dec(_f$certificateName),
      keyOrigin: data.dec(_f$keyOrigin),
      keyCertificate: data.dec(_f$keyCertificate),
      keyName: data.dec(_f$keyName),
      matches: data.dec(_f$matches),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static SignatureCheck fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SignatureCheck>(map);
  }

  static SignatureCheck fromJson(String json) {
    return ensureInitialized().decodeJson<SignatureCheck>(json);
  }
}

mixin SignatureCheckMappable {
  String toJson() {
    return SignatureCheckMapper.ensureInitialized().encodeJson<SignatureCheck>(
      this as SignatureCheck,
    );
  }

  Map<String, dynamic> toMap() {
    return SignatureCheckMapper.ensureInitialized().encodeMap<SignatureCheck>(
      this as SignatureCheck,
    );
  }

  SignatureCheckCopyWith<SignatureCheck, SignatureCheck, SignatureCheck>
  get copyWith => _SignatureCheckCopyWithImpl<SignatureCheck, SignatureCheck>(
    this as SignatureCheck,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return SignatureCheckMapper.ensureInitialized().stringifyValue(
      this as SignatureCheck,
    );
  }

  @override
  bool operator ==(Object other) {
    return SignatureCheckMapper.ensureInitialized().equalsValue(
      this as SignatureCheck,
      other,
    );
  }

  @override
  int get hashCode {
    return SignatureCheckMapper.ensureInitialized().hashValue(
      this as SignatureCheck,
    );
  }
}

extension SignatureCheckValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SignatureCheck, $Out> {
  SignatureCheckCopyWith<$R, SignatureCheck, $Out> get $asSignatureCheck =>
      $base.as((v, t, t2) => _SignatureCheckCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class SignatureCheckCopyWith<$R, $In extends SignatureCheck, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? certificate,
    String? certificateName,
    KeyOrigin? keyOrigin,
    String? keyCertificate,
    String? keyName,
    bool? matches,
  });
  SignatureCheckCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _SignatureCheckCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SignatureCheck, $Out>
    implements SignatureCheckCopyWith<$R, SignatureCheck, $Out> {
  _SignatureCheckCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SignatureCheck> $mapper =
      SignatureCheckMapper.ensureInitialized();
  @override
  $R call({
    String? certificate,
    String? certificateName,
    KeyOrigin? keyOrigin,
    String? keyCertificate,
    String? keyName,
    bool? matches,
  }) => $apply(
    FieldCopyWithData({
      if (certificate != null) #certificate: certificate,
      if (certificateName != null) #certificateName: certificateName,
      if (keyOrigin != null) #keyOrigin: keyOrigin,
      if (keyCertificate != null) #keyCertificate: keyCertificate,
      if (keyName != null) #keyName: keyName,
      if (matches != null) #matches: matches,
    }),
  );
  @override
  SignatureCheck $make(CopyWithData data) => SignatureCheck(
    certificate: data.get(#certificate, or: $value.certificate),
    certificateName: data.get(#certificateName, or: $value.certificateName),
    keyOrigin: data.get(#keyOrigin, or: $value.keyOrigin),
    keyCertificate: data.get(#keyCertificate, or: $value.keyCertificate),
    keyName: data.get(#keyName, or: $value.keyName),
    matches: data.get(#matches, or: $value.matches),
  );

  @override
  SignatureCheckCopyWith<$R2, SignatureCheck, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _SignatureCheckCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ClosedConnectionMapper extends ClassMapperBase<ClosedConnection> {
  ClosedConnectionMapper._();

  static ClosedConnectionMapper? _instance;
  static ClosedConnectionMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ClosedConnectionMapper._());
      GateOutcomeMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ClosedConnection';

  static String _$id(ClosedConnection v) => v.id;
  static const Field<ClosedConnection, String> _f$id = Field('id', _$id);
  static String _$target(ClosedConnection v) => v.target;
  static const Field<ClosedConnection, String> _f$target = Field(
    'target',
    _$target,
  );
  static GateOutcome _$outcome(ClosedConnection v) => v.outcome;
  static const Field<ClosedConnection, GateOutcome> _f$outcome = Field(
    'outcome',
    _$outcome,
  );

  @override
  final MappableFields<ClosedConnection> fields = const {
    #id: _f$id,
    #target: _f$target,
    #outcome: _f$outcome,
  };

  static ClosedConnection _instantiate(DecodingData data) {
    return ClosedConnection(
      id: data.dec(_f$id),
      target: data.dec(_f$target),
      outcome: data.dec(_f$outcome),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ClosedConnection fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ClosedConnection>(map);
  }

  static ClosedConnection fromJson(String json) {
    return ensureInitialized().decodeJson<ClosedConnection>(json);
  }
}

mixin ClosedConnectionMappable {
  String toJson() {
    return ClosedConnectionMapper.ensureInitialized()
        .encodeJson<ClosedConnection>(this as ClosedConnection);
  }

  Map<String, dynamic> toMap() {
    return ClosedConnectionMapper.ensureInitialized()
        .encodeMap<ClosedConnection>(this as ClosedConnection);
  }

  ClosedConnectionCopyWith<ClosedConnection, ClosedConnection, ClosedConnection>
  get copyWith =>
      _ClosedConnectionCopyWithImpl<ClosedConnection, ClosedConnection>(
        this as ClosedConnection,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ClosedConnectionMapper.ensureInitialized().stringifyValue(
      this as ClosedConnection,
    );
  }

  @override
  bool operator ==(Object other) {
    return ClosedConnectionMapper.ensureInitialized().equalsValue(
      this as ClosedConnection,
      other,
    );
  }

  @override
  int get hashCode {
    return ClosedConnectionMapper.ensureInitialized().hashValue(
      this as ClosedConnection,
    );
  }
}

extension ClosedConnectionValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ClosedConnection, $Out> {
  ClosedConnectionCopyWith<$R, ClosedConnection, $Out>
  get $asClosedConnection =>
      $base.as((v, t, t2) => _ClosedConnectionCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ClosedConnectionCopyWith<$R, $In extends ClosedConnection, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? id, String? target, GateOutcome? outcome});
  ClosedConnectionCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _ClosedConnectionCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ClosedConnection, $Out>
    implements ClosedConnectionCopyWith<$R, ClosedConnection, $Out> {
  _ClosedConnectionCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ClosedConnection> $mapper =
      ClosedConnectionMapper.ensureInitialized();
  @override
  $R call({String? id, String? target, GateOutcome? outcome}) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (target != null) #target: target,
      if (outcome != null) #outcome: outcome,
    }),
  );
  @override
  ClosedConnection $make(CopyWithData data) => ClosedConnection(
    id: data.get(#id, or: $value.id),
    target: data.get(#target, or: $value.target),
    outcome: data.get(#outcome, or: $value.outcome),
  );

  @override
  ClosedConnectionCopyWith<$R2, ClosedConnection, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ClosedConnectionCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class BuyHintRequestMapper extends ClassMapperBase<BuyHintRequest> {
  BuyHintRequestMapper._();

  static BuyHintRequestMapper? _instance;
  static BuyHintRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = BuyHintRequestMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'BuyHintRequest';

  static String _$caseId(BuyHintRequest v) => v.caseId;
  static const Field<BuyHintRequest, String> _f$caseId = Field(
    'caseId',
    _$caseId,
  );
  static int _$level(BuyHintRequest v) => v.level;
  static const Field<BuyHintRequest, int> _f$level = Field('level', _$level);

  @override
  final MappableFields<BuyHintRequest> fields = const {
    #caseId: _f$caseId,
    #level: _f$level,
  };

  static BuyHintRequest _instantiate(DecodingData data) {
    return BuyHintRequest(
      caseId: data.dec(_f$caseId),
      level: data.dec(_f$level),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static BuyHintRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<BuyHintRequest>(map);
  }

  static BuyHintRequest fromJson(String json) {
    return ensureInitialized().decodeJson<BuyHintRequest>(json);
  }
}

mixin BuyHintRequestMappable {
  String toJson() {
    return BuyHintRequestMapper.ensureInitialized().encodeJson<BuyHintRequest>(
      this as BuyHintRequest,
    );
  }

  Map<String, dynamic> toMap() {
    return BuyHintRequestMapper.ensureInitialized().encodeMap<BuyHintRequest>(
      this as BuyHintRequest,
    );
  }

  BuyHintRequestCopyWith<BuyHintRequest, BuyHintRequest, BuyHintRequest>
  get copyWith => _BuyHintRequestCopyWithImpl<BuyHintRequest, BuyHintRequest>(
    this as BuyHintRequest,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return BuyHintRequestMapper.ensureInitialized().stringifyValue(
      this as BuyHintRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return BuyHintRequestMapper.ensureInitialized().equalsValue(
      this as BuyHintRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return BuyHintRequestMapper.ensureInitialized().hashValue(
      this as BuyHintRequest,
    );
  }
}

extension BuyHintRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, BuyHintRequest, $Out> {
  BuyHintRequestCopyWith<$R, BuyHintRequest, $Out> get $asBuyHintRequest =>
      $base.as((v, t, t2) => _BuyHintRequestCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class BuyHintRequestCopyWith<$R, $In extends BuyHintRequest, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? caseId, int? level});
  BuyHintRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _BuyHintRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, BuyHintRequest, $Out>
    implements BuyHintRequestCopyWith<$R, BuyHintRequest, $Out> {
  _BuyHintRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<BuyHintRequest> $mapper =
      BuyHintRequestMapper.ensureInitialized();
  @override
  $R call({String? caseId, int? level}) => $apply(
    FieldCopyWithData({
      if (caseId != null) #caseId: caseId,
      if (level != null) #level: level,
    }),
  );
  @override
  BuyHintRequest $make(CopyWithData data) => BuyHintRequest(
    caseId: data.get(#caseId, or: $value.caseId),
    level: data.get(#level, or: $value.level),
  );

  @override
  BuyHintRequestCopyWith<$R2, BuyHintRequest, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _BuyHintRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class RefuseRequestRequestMapper extends ClassMapperBase<RefuseRequestRequest> {
  RefuseRequestRequestMapper._();

  static RefuseRequestRequestMapper? _instance;
  static RefuseRequestRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = RefuseRequestRequestMapper._());
      RefusalReasonMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'RefuseRequestRequest';

  static String _$caseId(RefuseRequestRequest v) => v.caseId;
  static const Field<RefuseRequestRequest, String> _f$caseId = Field(
    'caseId',
    _$caseId,
  );
  static RefusalReason _$reason(RefuseRequestRequest v) => v.reason;
  static const Field<RefuseRequestRequest, RefusalReason> _f$reason = Field(
    'reason',
    _$reason,
  );

  @override
  final MappableFields<RefuseRequestRequest> fields = const {
    #caseId: _f$caseId,
    #reason: _f$reason,
  };

  static RefuseRequestRequest _instantiate(DecodingData data) {
    return RefuseRequestRequest(
      caseId: data.dec(_f$caseId),
      reason: data.dec(_f$reason),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static RefuseRequestRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<RefuseRequestRequest>(map);
  }

  static RefuseRequestRequest fromJson(String json) {
    return ensureInitialized().decodeJson<RefuseRequestRequest>(json);
  }
}

mixin RefuseRequestRequestMappable {
  String toJson() {
    return RefuseRequestRequestMapper.ensureInitialized()
        .encodeJson<RefuseRequestRequest>(this as RefuseRequestRequest);
  }

  Map<String, dynamic> toMap() {
    return RefuseRequestRequestMapper.ensureInitialized()
        .encodeMap<RefuseRequestRequest>(this as RefuseRequestRequest);
  }

  RefuseRequestRequestCopyWith<
    RefuseRequestRequest,
    RefuseRequestRequest,
    RefuseRequestRequest
  >
  get copyWith =>
      _RefuseRequestRequestCopyWithImpl<
        RefuseRequestRequest,
        RefuseRequestRequest
      >(this as RefuseRequestRequest, $identity, $identity);
  @override
  String toString() {
    return RefuseRequestRequestMapper.ensureInitialized().stringifyValue(
      this as RefuseRequestRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return RefuseRequestRequestMapper.ensureInitialized().equalsValue(
      this as RefuseRequestRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return RefuseRequestRequestMapper.ensureInitialized().hashValue(
      this as RefuseRequestRequest,
    );
  }
}

extension RefuseRequestRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, RefuseRequestRequest, $Out> {
  RefuseRequestRequestCopyWith<$R, RefuseRequestRequest, $Out>
  get $asRefuseRequestRequest => $base.as(
    (v, t, t2) => _RefuseRequestRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class RefuseRequestRequestCopyWith<
  $R,
  $In extends RefuseRequestRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? caseId, RefusalReason? reason});
  RefuseRequestRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _RefuseRequestRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, RefuseRequestRequest, $Out>
    implements RefuseRequestRequestCopyWith<$R, RefuseRequestRequest, $Out> {
  _RefuseRequestRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<RefuseRequestRequest> $mapper =
      RefuseRequestRequestMapper.ensureInitialized();
  @override
  $R call({String? caseId, RefusalReason? reason}) => $apply(
    FieldCopyWithData({
      if (caseId != null) #caseId: caseId,
      if (reason != null) #reason: reason,
    }),
  );
  @override
  RefuseRequestRequest $make(CopyWithData data) => RefuseRequestRequest(
    caseId: data.get(#caseId, or: $value.caseId),
    reason: data.get(#reason, or: $value.reason),
  );

  @override
  RefuseRequestRequestCopyWith<$R2, RefuseRequestRequest, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _RefuseRequestRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class GateVerdictRequestMapper extends ClassMapperBase<GateVerdictRequest> {
  GateVerdictRequestMapper._();

  static GateVerdictRequestMapper? _instance;
  static GateVerdictRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = GateVerdictRequestMapper._());
      DecisionMapper.ensureInitialized();
      RejectionReasonMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'GateVerdictRequest';

  static String _$caseId(GateVerdictRequest v) => v.caseId;
  static const Field<GateVerdictRequest, String> _f$caseId = Field(
    'caseId',
    _$caseId,
  );
  static Decision _$decision(GateVerdictRequest v) => v.decision;
  static const Field<GateVerdictRequest, Decision> _f$decision = Field(
    'decision',
    _$decision,
  );
  static RejectionReason? _$reason(GateVerdictRequest v) => v.reason;
  static const Field<GateVerdictRequest, RejectionReason> _f$reason = Field(
    'reason',
    _$reason,
    opt: true,
  );

  @override
  final MappableFields<GateVerdictRequest> fields = const {
    #caseId: _f$caseId,
    #decision: _f$decision,
    #reason: _f$reason,
  };

  static GateVerdictRequest _instantiate(DecodingData data) {
    return GateVerdictRequest(
      caseId: data.dec(_f$caseId),
      decision: data.dec(_f$decision),
      reason: data.dec(_f$reason),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static GateVerdictRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<GateVerdictRequest>(map);
  }

  static GateVerdictRequest fromJson(String json) {
    return ensureInitialized().decodeJson<GateVerdictRequest>(json);
  }
}

mixin GateVerdictRequestMappable {
  String toJson() {
    return GateVerdictRequestMapper.ensureInitialized()
        .encodeJson<GateVerdictRequest>(this as GateVerdictRequest);
  }

  Map<String, dynamic> toMap() {
    return GateVerdictRequestMapper.ensureInitialized()
        .encodeMap<GateVerdictRequest>(this as GateVerdictRequest);
  }

  GateVerdictRequestCopyWith<
    GateVerdictRequest,
    GateVerdictRequest,
    GateVerdictRequest
  >
  get copyWith =>
      _GateVerdictRequestCopyWithImpl<GateVerdictRequest, GateVerdictRequest>(
        this as GateVerdictRequest,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return GateVerdictRequestMapper.ensureInitialized().stringifyValue(
      this as GateVerdictRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return GateVerdictRequestMapper.ensureInitialized().equalsValue(
      this as GateVerdictRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return GateVerdictRequestMapper.ensureInitialized().hashValue(
      this as GateVerdictRequest,
    );
  }
}

extension GateVerdictRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, GateVerdictRequest, $Out> {
  GateVerdictRequestCopyWith<$R, GateVerdictRequest, $Out>
  get $asGateVerdictRequest => $base.as(
    (v, t, t2) => _GateVerdictRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class GateVerdictRequestCopyWith<
  $R,
  $In extends GateVerdictRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? caseId, Decision? decision, RejectionReason? reason});
  GateVerdictRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _GateVerdictRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, GateVerdictRequest, $Out>
    implements GateVerdictRequestCopyWith<$R, GateVerdictRequest, $Out> {
  _GateVerdictRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<GateVerdictRequest> $mapper =
      GateVerdictRequestMapper.ensureInitialized();
  @override
  $R call({String? caseId, Decision? decision, Object? reason = $none}) =>
      $apply(
        FieldCopyWithData({
          if (caseId != null) #caseId: caseId,
          if (decision != null) #decision: decision,
          if (reason != $none) #reason: reason,
        }),
      );
  @override
  GateVerdictRequest $make(CopyWithData data) => GateVerdictRequest(
    caseId: data.get(#caseId, or: $value.caseId),
    decision: data.get(#decision, or: $value.decision),
    reason: data.get(#reason, or: $value.reason),
  );

  @override
  GateVerdictRequestCopyWith<$R2, GateVerdictRequest, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _GateVerdictRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class SignatureCheckRequestMapper
    extends ClassMapperBase<SignatureCheckRequest> {
  SignatureCheckRequestMapper._();

  static SignatureCheckRequestMapper? _instance;
  static SignatureCheckRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SignatureCheckRequestMapper._());
      KeyOriginMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'SignatureCheckRequest';

  static String _$caseId(SignatureCheckRequest v) => v.caseId;
  static const Field<SignatureCheckRequest, String> _f$caseId = Field(
    'caseId',
    _$caseId,
  );
  static String _$certificate(SignatureCheckRequest v) => v.certificate;
  static const Field<SignatureCheckRequest, String> _f$certificate = Field(
    'certificate',
    _$certificate,
  );
  static KeyOrigin _$keyOrigin(SignatureCheckRequest v) => v.keyOrigin;
  static const Field<SignatureCheckRequest, KeyOrigin> _f$keyOrigin = Field(
    'keyOrigin',
    _$keyOrigin,
  );
  static String _$keyCertificate(SignatureCheckRequest v) => v.keyCertificate;
  static const Field<SignatureCheckRequest, String> _f$keyCertificate = Field(
    'keyCertificate',
    _$keyCertificate,
  );
  static bool _$completed(SignatureCheckRequest v) => v.completed;
  static const Field<SignatureCheckRequest, bool> _f$completed = Field(
    'completed',
    _$completed,
  );

  @override
  final MappableFields<SignatureCheckRequest> fields = const {
    #caseId: _f$caseId,
    #certificate: _f$certificate,
    #keyOrigin: _f$keyOrigin,
    #keyCertificate: _f$keyCertificate,
    #completed: _f$completed,
  };

  static SignatureCheckRequest _instantiate(DecodingData data) {
    return SignatureCheckRequest(
      caseId: data.dec(_f$caseId),
      certificate: data.dec(_f$certificate),
      keyOrigin: data.dec(_f$keyOrigin),
      keyCertificate: data.dec(_f$keyCertificate),
      completed: data.dec(_f$completed),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static SignatureCheckRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SignatureCheckRequest>(map);
  }

  static SignatureCheckRequest fromJson(String json) {
    return ensureInitialized().decodeJson<SignatureCheckRequest>(json);
  }
}

mixin SignatureCheckRequestMappable {
  String toJson() {
    return SignatureCheckRequestMapper.ensureInitialized()
        .encodeJson<SignatureCheckRequest>(this as SignatureCheckRequest);
  }

  Map<String, dynamic> toMap() {
    return SignatureCheckRequestMapper.ensureInitialized()
        .encodeMap<SignatureCheckRequest>(this as SignatureCheckRequest);
  }

  SignatureCheckRequestCopyWith<
    SignatureCheckRequest,
    SignatureCheckRequest,
    SignatureCheckRequest
  >
  get copyWith =>
      _SignatureCheckRequestCopyWithImpl<
        SignatureCheckRequest,
        SignatureCheckRequest
      >(this as SignatureCheckRequest, $identity, $identity);
  @override
  String toString() {
    return SignatureCheckRequestMapper.ensureInitialized().stringifyValue(
      this as SignatureCheckRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return SignatureCheckRequestMapper.ensureInitialized().equalsValue(
      this as SignatureCheckRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return SignatureCheckRequestMapper.ensureInitialized().hashValue(
      this as SignatureCheckRequest,
    );
  }
}

extension SignatureCheckRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SignatureCheckRequest, $Out> {
  SignatureCheckRequestCopyWith<$R, SignatureCheckRequest, $Out>
  get $asSignatureCheckRequest => $base.as(
    (v, t, t2) => _SignatureCheckRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class SignatureCheckRequestCopyWith<
  $R,
  $In extends SignatureCheckRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? caseId,
    String? certificate,
    KeyOrigin? keyOrigin,
    String? keyCertificate,
    bool? completed,
  });
  SignatureCheckRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _SignatureCheckRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SignatureCheckRequest, $Out>
    implements SignatureCheckRequestCopyWith<$R, SignatureCheckRequest, $Out> {
  _SignatureCheckRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SignatureCheckRequest> $mapper =
      SignatureCheckRequestMapper.ensureInitialized();
  @override
  $R call({
    String? caseId,
    String? certificate,
    KeyOrigin? keyOrigin,
    String? keyCertificate,
    bool? completed,
  }) => $apply(
    FieldCopyWithData({
      if (caseId != null) #caseId: caseId,
      if (certificate != null) #certificate: certificate,
      if (keyOrigin != null) #keyOrigin: keyOrigin,
      if (keyCertificate != null) #keyCertificate: keyCertificate,
      if (completed != null) #completed: completed,
    }),
  );
  @override
  SignatureCheckRequest $make(CopyWithData data) => SignatureCheckRequest(
    caseId: data.get(#caseId, or: $value.caseId),
    certificate: data.get(#certificate, or: $value.certificate),
    keyOrigin: data.get(#keyOrigin, or: $value.keyOrigin),
    keyCertificate: data.get(#keyCertificate, or: $value.keyCertificate),
    completed: data.get(#completed, or: $value.completed),
  );

  @override
  SignatureCheckRequestCopyWith<$R2, SignatureCheckRequest, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _SignatureCheckRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class SignatureStepsMapper extends ClassMapperBase<SignatureSteps> {
  SignatureStepsMapper._();

  static SignatureStepsMapper? _instance;
  static SignatureStepsMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SignatureStepsMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'SignatureSteps';

  static bool _$available(SignatureSteps v) => v.available;
  static const Field<SignatureSteps, bool> _f$available = Field(
    'available',
    _$available,
  );
  static String _$signature(SignatureSteps v) => v.signature;
  static const Field<SignatureSteps, String> _f$signature = Field(
    'signature',
    _$signature,
  );
  static String _$digestOfContent(SignatureSteps v) => v.digestOfContent;
  static const Field<SignatureSteps, String> _f$digestOfContent = Field(
    'digestOfContent',
    _$digestOfContent,
  );
  static String? _$digestFromSignature(SignatureSteps v) =>
      v.digestFromSignature;
  static const Field<SignatureSteps, String> _f$digestFromSignature = Field(
    'digestFromSignature',
    _$digestFromSignature,
  );
  static String _$rawOpened(SignatureSteps v) => v.rawOpened;
  static const Field<SignatureSteps, String> _f$rawOpened = Field(
    'rawOpened',
    _$rawOpened,
  );
  static bool _$matches(SignatureSteps v) => v.matches;
  static const Field<SignatureSteps, bool> _f$matches = Field(
    'matches',
    _$matches,
  );

  @override
  final MappableFields<SignatureSteps> fields = const {
    #available: _f$available,
    #signature: _f$signature,
    #digestOfContent: _f$digestOfContent,
    #digestFromSignature: _f$digestFromSignature,
    #rawOpened: _f$rawOpened,
    #matches: _f$matches,
  };

  static SignatureSteps _instantiate(DecodingData data) {
    return SignatureSteps(
      available: data.dec(_f$available),
      signature: data.dec(_f$signature),
      digestOfContent: data.dec(_f$digestOfContent),
      digestFromSignature: data.dec(_f$digestFromSignature),
      rawOpened: data.dec(_f$rawOpened),
      matches: data.dec(_f$matches),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static SignatureSteps fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SignatureSteps>(map);
  }

  static SignatureSteps fromJson(String json) {
    return ensureInitialized().decodeJson<SignatureSteps>(json);
  }
}

mixin SignatureStepsMappable {
  String toJson() {
    return SignatureStepsMapper.ensureInitialized().encodeJson<SignatureSteps>(
      this as SignatureSteps,
    );
  }

  Map<String, dynamic> toMap() {
    return SignatureStepsMapper.ensureInitialized().encodeMap<SignatureSteps>(
      this as SignatureSteps,
    );
  }

  SignatureStepsCopyWith<SignatureSteps, SignatureSteps, SignatureSteps>
  get copyWith => _SignatureStepsCopyWithImpl<SignatureSteps, SignatureSteps>(
    this as SignatureSteps,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return SignatureStepsMapper.ensureInitialized().stringifyValue(
      this as SignatureSteps,
    );
  }

  @override
  bool operator ==(Object other) {
    return SignatureStepsMapper.ensureInitialized().equalsValue(
      this as SignatureSteps,
      other,
    );
  }

  @override
  int get hashCode {
    return SignatureStepsMapper.ensureInitialized().hashValue(
      this as SignatureSteps,
    );
  }
}

extension SignatureStepsValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SignatureSteps, $Out> {
  SignatureStepsCopyWith<$R, SignatureSteps, $Out> get $asSignatureSteps =>
      $base.as((v, t, t2) => _SignatureStepsCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class SignatureStepsCopyWith<$R, $In extends SignatureSteps, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    bool? available,
    String? signature,
    String? digestOfContent,
    String? digestFromSignature,
    String? rawOpened,
    bool? matches,
  });
  SignatureStepsCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _SignatureStepsCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SignatureSteps, $Out>
    implements SignatureStepsCopyWith<$R, SignatureSteps, $Out> {
  _SignatureStepsCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SignatureSteps> $mapper =
      SignatureStepsMapper.ensureInitialized();
  @override
  $R call({
    bool? available,
    String? signature,
    String? digestOfContent,
    Object? digestFromSignature = $none,
    String? rawOpened,
    bool? matches,
  }) => $apply(
    FieldCopyWithData({
      if (available != null) #available: available,
      if (signature != null) #signature: signature,
      if (digestOfContent != null) #digestOfContent: digestOfContent,
      if (digestFromSignature != $none)
        #digestFromSignature: digestFromSignature,
      if (rawOpened != null) #rawOpened: rawOpened,
      if (matches != null) #matches: matches,
    }),
  );
  @override
  SignatureSteps $make(CopyWithData data) => SignatureSteps(
    available: data.get(#available, or: $value.available),
    signature: data.get(#signature, or: $value.signature),
    digestOfContent: data.get(#digestOfContent, or: $value.digestOfContent),
    digestFromSignature: data.get(
      #digestFromSignature,
      or: $value.digestFromSignature,
    ),
    rawOpened: data.get(#rawOpened, or: $value.rawOpened),
    matches: data.get(#matches, or: $value.matches),
  );

  @override
  SignatureStepsCopyWith<$R2, SignatureSteps, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _SignatureStepsCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class IssueCertificateRequestMapper
    extends ClassMapperBase<IssueCertificateRequest> {
  IssueCertificateRequestMapper._();

  static IssueCertificateRequestMapper? _instance;
  static IssueCertificateRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(
        _instance = IssueCertificateRequestMapper._(),
      );
    }
    return _instance!;
  }

  @override
  final String id = 'IssueCertificateRequest';

  static String _$caseId(IssueCertificateRequest v) => v.caseId;
  static const Field<IssueCertificateRequest, String> _f$caseId = Field(
    'caseId',
    _$caseId,
  );
  static String _$content(IssueCertificateRequest v) => v.content;
  static const Field<IssueCertificateRequest, String> _f$content = Field(
    'content',
    _$content,
  );

  @override
  final MappableFields<IssueCertificateRequest> fields = const {
    #caseId: _f$caseId,
    #content: _f$content,
  };

  static IssueCertificateRequest _instantiate(DecodingData data) {
    return IssueCertificateRequest(
      caseId: data.dec(_f$caseId),
      content: data.dec(_f$content),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static IssueCertificateRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<IssueCertificateRequest>(map);
  }

  static IssueCertificateRequest fromJson(String json) {
    return ensureInitialized().decodeJson<IssueCertificateRequest>(json);
  }
}

mixin IssueCertificateRequestMappable {
  String toJson() {
    return IssueCertificateRequestMapper.ensureInitialized()
        .encodeJson<IssueCertificateRequest>(this as IssueCertificateRequest);
  }

  Map<String, dynamic> toMap() {
    return IssueCertificateRequestMapper.ensureInitialized()
        .encodeMap<IssueCertificateRequest>(this as IssueCertificateRequest);
  }

  IssueCertificateRequestCopyWith<
    IssueCertificateRequest,
    IssueCertificateRequest,
    IssueCertificateRequest
  >
  get copyWith =>
      _IssueCertificateRequestCopyWithImpl<
        IssueCertificateRequest,
        IssueCertificateRequest
      >(this as IssueCertificateRequest, $identity, $identity);
  @override
  String toString() {
    return IssueCertificateRequestMapper.ensureInitialized().stringifyValue(
      this as IssueCertificateRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return IssueCertificateRequestMapper.ensureInitialized().equalsValue(
      this as IssueCertificateRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return IssueCertificateRequestMapper.ensureInitialized().hashValue(
      this as IssueCertificateRequest,
    );
  }
}

extension IssueCertificateRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, IssueCertificateRequest, $Out> {
  IssueCertificateRequestCopyWith<$R, IssueCertificateRequest, $Out>
  get $asIssueCertificateRequest => $base.as(
    (v, t, t2) => _IssueCertificateRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class IssueCertificateRequestCopyWith<
  $R,
  $In extends IssueCertificateRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? caseId, String? content});
  IssueCertificateRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _IssueCertificateRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, IssueCertificateRequest, $Out>
    implements
        IssueCertificateRequestCopyWith<$R, IssueCertificateRequest, $Out> {
  _IssueCertificateRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<IssueCertificateRequest> $mapper =
      IssueCertificateRequestMapper.ensureInitialized();
  @override
  $R call({String? caseId, String? content}) => $apply(
    FieldCopyWithData({
      if (caseId != null) #caseId: caseId,
      if (content != null) #content: content,
    }),
  );
  @override
  IssueCertificateRequest $make(CopyWithData data) => IssueCertificateRequest(
    caseId: data.get(#caseId, or: $value.caseId),
    content: data.get(#content, or: $value.content),
  );

  @override
  IssueCertificateRequestCopyWith<$R2, IssueCertificateRequest, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _IssueCertificateRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

