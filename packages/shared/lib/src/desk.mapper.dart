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

class DeskViewMapper extends ClassMapperBase<DeskView> {
  DeskViewMapper._();

  static DeskViewMapper? _instance;
  static DeskViewMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DeskViewMapper._());
      CounterSlotMapper.ensureInitialized();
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

  @override
  final MappableFields<DeskView> fields = const {#counter: _f$counter};

  static DeskView _instantiate(DecodingData data) {
    return DeskView(counter: data.dec(_f$counter));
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
  $R call({List<CounterSlot>? counter});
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
  $R call({List<CounterSlot>? counter}) =>
      $apply(FieldCopyWithData({if (counter != null) #counter: counter}));
  @override
  DeskView $make(CopyWithData data) =>
      DeskView(counter: data.get(#counter, or: $value.counter));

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
  static ClosedCase? _$lastClosed(CounterSlot v) => v.lastClosed;
  static const Field<CounterSlot, ClosedCase> _f$lastClosed = Field(
    'lastClosed',
    _$lastClosed,
    opt: true,
  );

  @override
  final MappableFields<CounterSlot> fields = const {
    #request: _f$request,
    #lastClosed: _f$lastClosed,
  };

  static CounterSlot _instantiate(DecodingData data) {
    return CounterSlot(
      request: data.dec(_f$request),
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
  ClosedCaseCopyWith<$R, ClosedCase, ClosedCase>? get lastClosed;
  $R call({RequestCase? request, ClosedCase? lastClosed});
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
  ClosedCaseCopyWith<$R, ClosedCase, ClosedCase>? get lastClosed =>
      $value.lastClosed?.copyWith.$chain((v) => call(lastClosed: v));
  @override
  $R call({Object? request = $none, Object? lastClosed = $none}) => $apply(
    FieldCopyWithData({
      if (request != $none) #request: request,
      if (lastClosed != $none) #lastClosed: lastClosed,
    }),
  );
  @override
  CounterSlot $make(CopyWithData data) => CounterSlot(
    request: data.get(#request, or: $value.request),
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
      CertificatePurposeMapper.ensureInitialized();
      CustomerFileMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'RequestCase';

  static String _$id(RequestCase v) => v.id;
  static const Field<RequestCase, String> _f$id = Field('id', _$id);
  static String _$coverLetter(RequestCase v) => v.coverLetter;
  static const Field<RequestCase, String> _f$coverLetter = Field(
    'coverLetter',
    _$coverLetter,
  );
  static CertificatePurpose _$purpose(RequestCase v) => v.purpose;
  static const Field<RequestCase, CertificatePurpose> _f$purpose = Field(
    'purpose',
    _$purpose,
  );
  static CustomerFile _$customer(RequestCase v) => v.customer;
  static const Field<RequestCase, CustomerFile> _f$customer = Field(
    'customer',
    _$customer,
  );
  static String _$csrPem(RequestCase v) => v.csrPem;
  static const Field<RequestCase, String> _f$csrPem = Field('csrPem', _$csrPem);
  static String _$csrFileName(RequestCase v) => v.csrFileName;
  static const Field<RequestCase, String> _f$csrFileName = Field(
    'csrFileName',
    _$csrFileName,
  );
  static Duration _$remaining(RequestCase v) => v.remaining;
  static const Field<RequestCase, Duration> _f$remaining = Field(
    'remaining',
    _$remaining,
  );

  @override
  final MappableFields<RequestCase> fields = const {
    #id: _f$id,
    #coverLetter: _f$coverLetter,
    #purpose: _f$purpose,
    #customer: _f$customer,
    #csrPem: _f$csrPem,
    #csrFileName: _f$csrFileName,
    #remaining: _f$remaining,
  };

  static RequestCase _instantiate(DecodingData data) {
    return RequestCase(
      id: data.dec(_f$id),
      coverLetter: data.dec(_f$coverLetter),
      purpose: data.dec(_f$purpose),
      customer: data.dec(_f$customer),
      csrPem: data.dec(_f$csrPem),
      csrFileName: data.dec(_f$csrFileName),
      remaining: data.dec(_f$remaining),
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
  CustomerFileCopyWith<$R, CustomerFile, CustomerFile> get customer;
  $R call({
    String? id,
    String? coverLetter,
    CertificatePurpose? purpose,
    CustomerFile? customer,
    String? csrPem,
    String? csrFileName,
    Duration? remaining,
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
  CustomerFileCopyWith<$R, CustomerFile, CustomerFile> get customer =>
      $value.customer.copyWith.$chain((v) => call(customer: v));
  @override
  $R call({
    String? id,
    String? coverLetter,
    CertificatePurpose? purpose,
    CustomerFile? customer,
    String? csrPem,
    String? csrFileName,
    Duration? remaining,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (coverLetter != null) #coverLetter: coverLetter,
      if (purpose != null) #purpose: purpose,
      if (customer != null) #customer: customer,
      if (csrPem != null) #csrPem: csrPem,
      if (csrFileName != null) #csrFileName: csrFileName,
      if (remaining != null) #remaining: remaining,
    }),
  );
  @override
  RequestCase $make(CopyWithData data) => RequestCase(
    id: data.get(#id, or: $value.id),
    coverLetter: data.get(#coverLetter, or: $value.coverLetter),
    purpose: data.get(#purpose, or: $value.purpose),
    customer: data.get(#customer, or: $value.customer),
    csrPem: data.get(#csrPem, or: $value.csrPem),
    csrFileName: data.get(#csrFileName, or: $value.csrFileName),
    remaining: data.get(#remaining, or: $value.remaining),
  );

  @override
  RequestCaseCopyWith<$R2, RequestCase, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _RequestCaseCopyWithImpl<$R2, $Out2>($value, $cast, t);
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

