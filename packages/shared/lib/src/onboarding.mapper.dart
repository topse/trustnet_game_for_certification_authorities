// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'onboarding.dart';

class OnboardingStateMapper extends EnumMapper<OnboardingState> {
  OnboardingStateMapper._();

  static OnboardingStateMapper? _instance;
  static OnboardingStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = OnboardingStateMapper._());
    }
    return _instance!;
  }

  static OnboardingState fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  OnboardingState decode(dynamic value) {
    switch (value) {
      case r'open':
        return OnboardingState.open;
      case r'signed':
        return OnboardingState.signed;
      case r'completed':
        return OnboardingState.completed;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(OnboardingState self) {
    switch (self) {
      case OnboardingState.open:
        return r'open';
      case OnboardingState.signed:
        return r'signed';
      case OnboardingState.completed:
        return r'completed';
    }
  }
}

extension OnboardingStateMapperExtension on OnboardingState {
  String toValue() {
    OnboardingStateMapper.ensureInitialized();
    return MapperContainer.globals.toValue<OnboardingState>(this) as String;
  }
}

class OnboardingViewMapper extends ClassMapperBase<OnboardingView> {
  OnboardingViewMapper._();

  static OnboardingViewMapper? _instance;
  static OnboardingViewMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = OnboardingViewMapper._());
      OnboardingStateMapper.ensureInitialized();
      IssuedCaMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'OnboardingView';

  static OnboardingState _$state(OnboardingView v) => v.state;
  static const Field<OnboardingView, OnboardingState> _f$state = Field(
    'state',
    _$state,
  );
  static bool _$submissionPossible(OnboardingView v) => v.submissionPossible;
  static const Field<OnboardingView, bool> _f$submissionPossible = Field(
    'submissionPossible',
    _$submissionPossible,
  );
  static IssuedCa? _$issued(OnboardingView v) => v.issued;
  static const Field<OnboardingView, IssuedCa> _f$issued = Field(
    'issued',
    _$issued,
  );

  @override
  final MappableFields<OnboardingView> fields = const {
    #state: _f$state,
    #submissionPossible: _f$submissionPossible,
    #issued: _f$issued,
  };

  static OnboardingView _instantiate(DecodingData data) {
    return OnboardingView(
      state: data.dec(_f$state),
      submissionPossible: data.dec(_f$submissionPossible),
      issued: data.dec(_f$issued),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static OnboardingView fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<OnboardingView>(map);
  }

  static OnboardingView fromJson(String json) {
    return ensureInitialized().decodeJson<OnboardingView>(json);
  }
}

mixin OnboardingViewMappable {
  String toJson() {
    return OnboardingViewMapper.ensureInitialized().encodeJson<OnboardingView>(
      this as OnboardingView,
    );
  }

  Map<String, dynamic> toMap() {
    return OnboardingViewMapper.ensureInitialized().encodeMap<OnboardingView>(
      this as OnboardingView,
    );
  }

  OnboardingViewCopyWith<OnboardingView, OnboardingView, OnboardingView>
  get copyWith => _OnboardingViewCopyWithImpl<OnboardingView, OnboardingView>(
    this as OnboardingView,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return OnboardingViewMapper.ensureInitialized().stringifyValue(
      this as OnboardingView,
    );
  }

  @override
  bool operator ==(Object other) {
    return OnboardingViewMapper.ensureInitialized().equalsValue(
      this as OnboardingView,
      other,
    );
  }

  @override
  int get hashCode {
    return OnboardingViewMapper.ensureInitialized().hashValue(
      this as OnboardingView,
    );
  }
}

extension OnboardingViewValueCopy<$R, $Out>
    on ObjectCopyWith<$R, OnboardingView, $Out> {
  OnboardingViewCopyWith<$R, OnboardingView, $Out> get $asOnboardingView =>
      $base.as((v, t, t2) => _OnboardingViewCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class OnboardingViewCopyWith<$R, $In extends OnboardingView, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  IssuedCaCopyWith<$R, IssuedCa, IssuedCa>? get issued;
  $R call({OnboardingState? state, bool? submissionPossible, IssuedCa? issued});
  OnboardingViewCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _OnboardingViewCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, OnboardingView, $Out>
    implements OnboardingViewCopyWith<$R, OnboardingView, $Out> {
  _OnboardingViewCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<OnboardingView> $mapper =
      OnboardingViewMapper.ensureInitialized();
  @override
  IssuedCaCopyWith<$R, IssuedCa, IssuedCa>? get issued =>
      $value.issued?.copyWith.$chain((v) => call(issued: v));
  @override
  $R call({
    OnboardingState? state,
    bool? submissionPossible,
    Object? issued = $none,
  }) => $apply(
    FieldCopyWithData({
      if (state != null) #state: state,
      if (submissionPossible != null) #submissionPossible: submissionPossible,
      if (issued != $none) #issued: issued,
    }),
  );
  @override
  OnboardingView $make(CopyWithData data) => OnboardingView(
    state: data.get(#state, or: $value.state),
    submissionPossible: data.get(
      #submissionPossible,
      or: $value.submissionPossible,
    ),
    issued: data.get(#issued, or: $value.issued),
  );

  @override
  OnboardingViewCopyWith<$R2, OnboardingView, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _OnboardingViewCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class IssuedCaMapper extends ClassMapperBase<IssuedCa> {
  IssuedCaMapper._();

  static IssuedCaMapper? _instance;
  static IssuedCaMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = IssuedCaMapper._());
      CertificateDetailsMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'IssuedCa';

  static CertificateDetails _$root(IssuedCa v) => v.root;
  static const Field<IssuedCa, CertificateDetails> _f$root = Field(
    'root',
    _$root,
  );
  static CertificateDetails _$certificate(IssuedCa v) => v.certificate;
  static const Field<IssuedCa, CertificateDetails> _f$certificate = Field(
    'certificate',
    _$certificate,
  );
  static bool _$nameChanged(IssuedCa v) => v.nameChanged;
  static const Field<IssuedCa, bool> _f$nameChanged = Field(
    'nameChanged',
    _$nameChanged,
  );

  @override
  final MappableFields<IssuedCa> fields = const {
    #root: _f$root,
    #certificate: _f$certificate,
    #nameChanged: _f$nameChanged,
  };

  static IssuedCa _instantiate(DecodingData data) {
    return IssuedCa(
      root: data.dec(_f$root),
      certificate: data.dec(_f$certificate),
      nameChanged: data.dec(_f$nameChanged),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static IssuedCa fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<IssuedCa>(map);
  }

  static IssuedCa fromJson(String json) {
    return ensureInitialized().decodeJson<IssuedCa>(json);
  }
}

mixin IssuedCaMappable {
  String toJson() {
    return IssuedCaMapper.ensureInitialized().encodeJson<IssuedCa>(
      this as IssuedCa,
    );
  }

  Map<String, dynamic> toMap() {
    return IssuedCaMapper.ensureInitialized().encodeMap<IssuedCa>(
      this as IssuedCa,
    );
  }

  IssuedCaCopyWith<IssuedCa, IssuedCa, IssuedCa> get copyWith =>
      _IssuedCaCopyWithImpl<IssuedCa, IssuedCa>(
        this as IssuedCa,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return IssuedCaMapper.ensureInitialized().stringifyValue(this as IssuedCa);
  }

  @override
  bool operator ==(Object other) {
    return IssuedCaMapper.ensureInitialized().equalsValue(
      this as IssuedCa,
      other,
    );
  }

  @override
  int get hashCode {
    return IssuedCaMapper.ensureInitialized().hashValue(this as IssuedCa);
  }
}

extension IssuedCaValueCopy<$R, $Out> on ObjectCopyWith<$R, IssuedCa, $Out> {
  IssuedCaCopyWith<$R, IssuedCa, $Out> get $asIssuedCa =>
      $base.as((v, t, t2) => _IssuedCaCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class IssuedCaCopyWith<$R, $In extends IssuedCa, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  get root;
  CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  get certificate;
  $R call({
    CertificateDetails? root,
    CertificateDetails? certificate,
    bool? nameChanged,
  });
  IssuedCaCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _IssuedCaCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, IssuedCa, $Out>
    implements IssuedCaCopyWith<$R, IssuedCa, $Out> {
  _IssuedCaCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<IssuedCa> $mapper =
      IssuedCaMapper.ensureInitialized();
  @override
  CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  get root => $value.root.copyWith.$chain((v) => call(root: v));
  @override
  CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  get certificate =>
      $value.certificate.copyWith.$chain((v) => call(certificate: v));
  @override
  $R call({
    CertificateDetails? root,
    CertificateDetails? certificate,
    bool? nameChanged,
  }) => $apply(
    FieldCopyWithData({
      if (root != null) #root: root,
      if (certificate != null) #certificate: certificate,
      if (nameChanged != null) #nameChanged: nameChanged,
    }),
  );
  @override
  IssuedCa $make(CopyWithData data) => IssuedCa(
    root: data.get(#root, or: $value.root),
    certificate: data.get(#certificate, or: $value.certificate),
    nameChanged: data.get(#nameChanged, or: $value.nameChanged),
  );

  @override
  IssuedCaCopyWith<$R2, IssuedCa, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _IssuedCaCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class SubmitFileRequestMapper extends ClassMapperBase<SubmitFileRequest> {
  SubmitFileRequestMapper._();

  static SubmitFileRequestMapper? _instance;
  static SubmitFileRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SubmitFileRequestMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'SubmitFileRequest';

  static String _$content(SubmitFileRequest v) => v.content;
  static const Field<SubmitFileRequest, String> _f$content = Field(
    'content',
    _$content,
  );

  @override
  final MappableFields<SubmitFileRequest> fields = const {#content: _f$content};

  static SubmitFileRequest _instantiate(DecodingData data) {
    return SubmitFileRequest(data.dec(_f$content));
  }

  @override
  final Function instantiate = _instantiate;

  static SubmitFileRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SubmitFileRequest>(map);
  }

  static SubmitFileRequest fromJson(String json) {
    return ensureInitialized().decodeJson<SubmitFileRequest>(json);
  }
}

mixin SubmitFileRequestMappable {
  String toJson() {
    return SubmitFileRequestMapper.ensureInitialized()
        .encodeJson<SubmitFileRequest>(this as SubmitFileRequest);
  }

  Map<String, dynamic> toMap() {
    return SubmitFileRequestMapper.ensureInitialized()
        .encodeMap<SubmitFileRequest>(this as SubmitFileRequest);
  }

  SubmitFileRequestCopyWith<
    SubmitFileRequest,
    SubmitFileRequest,
    SubmitFileRequest
  >
  get copyWith =>
      _SubmitFileRequestCopyWithImpl<SubmitFileRequest, SubmitFileRequest>(
        this as SubmitFileRequest,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return SubmitFileRequestMapper.ensureInitialized().stringifyValue(
      this as SubmitFileRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return SubmitFileRequestMapper.ensureInitialized().equalsValue(
      this as SubmitFileRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return SubmitFileRequestMapper.ensureInitialized().hashValue(
      this as SubmitFileRequest,
    );
  }
}

extension SubmitFileRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SubmitFileRequest, $Out> {
  SubmitFileRequestCopyWith<$R, SubmitFileRequest, $Out>
  get $asSubmitFileRequest => $base.as(
    (v, t, t2) => _SubmitFileRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class SubmitFileRequestCopyWith<
  $R,
  $In extends SubmitFileRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? content});
  SubmitFileRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _SubmitFileRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SubmitFileRequest, $Out>
    implements SubmitFileRequestCopyWith<$R, SubmitFileRequest, $Out> {
  _SubmitFileRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SubmitFileRequest> $mapper =
      SubmitFileRequestMapper.ensureInitialized();
  @override
  $R call({String? content}) =>
      $apply(FieldCopyWithData({if (content != null) #content: content}));
  @override
  SubmitFileRequest $make(CopyWithData data) =>
      SubmitFileRequest(data.get(#content, or: $value.content));

  @override
  SubmitFileRequestCopyWith<$R2, SubmitFileRequest, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _SubmitFileRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ConfirmCaImportRequestMapper
    extends ClassMapperBase<ConfirmCaImportRequest> {
  ConfirmCaImportRequestMapper._();

  static ConfirmCaImportRequestMapper? _instance;
  static ConfirmCaImportRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ConfirmCaImportRequestMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'ConfirmCaImportRequest';

  static String _$fingerprint(ConfirmCaImportRequest v) => v.fingerprint;
  static const Field<ConfirmCaImportRequest, String> _f$fingerprint = Field(
    'fingerprint',
    _$fingerprint,
  );

  @override
  final MappableFields<ConfirmCaImportRequest> fields = const {
    #fingerprint: _f$fingerprint,
  };

  static ConfirmCaImportRequest _instantiate(DecodingData data) {
    return ConfirmCaImportRequest(data.dec(_f$fingerprint));
  }

  @override
  final Function instantiate = _instantiate;

  static ConfirmCaImportRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ConfirmCaImportRequest>(map);
  }

  static ConfirmCaImportRequest fromJson(String json) {
    return ensureInitialized().decodeJson<ConfirmCaImportRequest>(json);
  }
}

mixin ConfirmCaImportRequestMappable {
  String toJson() {
    return ConfirmCaImportRequestMapper.ensureInitialized()
        .encodeJson<ConfirmCaImportRequest>(this as ConfirmCaImportRequest);
  }

  Map<String, dynamic> toMap() {
    return ConfirmCaImportRequestMapper.ensureInitialized()
        .encodeMap<ConfirmCaImportRequest>(this as ConfirmCaImportRequest);
  }

  ConfirmCaImportRequestCopyWith<
    ConfirmCaImportRequest,
    ConfirmCaImportRequest,
    ConfirmCaImportRequest
  >
  get copyWith =>
      _ConfirmCaImportRequestCopyWithImpl<
        ConfirmCaImportRequest,
        ConfirmCaImportRequest
      >(this as ConfirmCaImportRequest, $identity, $identity);
  @override
  String toString() {
    return ConfirmCaImportRequestMapper.ensureInitialized().stringifyValue(
      this as ConfirmCaImportRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return ConfirmCaImportRequestMapper.ensureInitialized().equalsValue(
      this as ConfirmCaImportRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return ConfirmCaImportRequestMapper.ensureInitialized().hashValue(
      this as ConfirmCaImportRequest,
    );
  }
}

extension ConfirmCaImportRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ConfirmCaImportRequest, $Out> {
  ConfirmCaImportRequestCopyWith<$R, ConfirmCaImportRequest, $Out>
  get $asConfirmCaImportRequest => $base.as(
    (v, t, t2) => _ConfirmCaImportRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class ConfirmCaImportRequestCopyWith<
  $R,
  $In extends ConfirmCaImportRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? fingerprint});
  ConfirmCaImportRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _ConfirmCaImportRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ConfirmCaImportRequest, $Out>
    implements
        ConfirmCaImportRequestCopyWith<$R, ConfirmCaImportRequest, $Out> {
  _ConfirmCaImportRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ConfirmCaImportRequest> $mapper =
      ConfirmCaImportRequestMapper.ensureInitialized();
  @override
  $R call({String? fingerprint}) => $apply(
    FieldCopyWithData({if (fingerprint != null) #fingerprint: fingerprint}),
  );
  @override
  ConfirmCaImportRequest $make(CopyWithData data) =>
      ConfirmCaImportRequest(data.get(#fingerprint, or: $value.fingerprint));

  @override
  ConfirmCaImportRequestCopyWith<$R2, ConfirmCaImportRequest, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _ConfirmCaImportRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

