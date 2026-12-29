// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'certificate.dart';

class CertificateDetailsMapper extends ClassMapperBase<CertificateDetails> {
  CertificateDetailsMapper._();

  static CertificateDetailsMapper? _instance;
  static CertificateDetailsMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = CertificateDetailsMapper._());
      BasicConstraintsMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'CertificateDetails';

  static String _$subject(CertificateDetails v) => v.subject;
  static const Field<CertificateDetails, String> _f$subject = Field(
    'subject',
    _$subject,
  );
  static String _$issuer(CertificateDetails v) => v.issuer;
  static const Field<CertificateDetails, String> _f$issuer = Field(
    'issuer',
    _$issuer,
  );
  static String _$serialNumber(CertificateDetails v) => v.serialNumber;
  static const Field<CertificateDetails, String> _f$serialNumber = Field(
    'serialNumber',
    _$serialNumber,
  );
  static DateTime _$validFrom(CertificateDetails v) => v.validFrom;
  static const Field<CertificateDetails, DateTime> _f$validFrom = Field(
    'validFrom',
    _$validFrom,
  );
  static DateTime _$validUntil(CertificateDetails v) => v.validUntil;
  static const Field<CertificateDetails, DateTime> _f$validUntil = Field(
    'validUntil',
    _$validUntil,
  );
  static List<String>? _$subjectAltNames(CertificateDetails v) =>
      v.subjectAltNames;
  static const Field<CertificateDetails, List<String>> _f$subjectAltNames =
      Field('subjectAltNames', _$subjectAltNames);
  static BasicConstraints? _$basicConstraints(CertificateDetails v) =>
      v.basicConstraints;
  static const Field<CertificateDetails, BasicConstraints> _f$basicConstraints =
      Field('basicConstraints', _$basicConstraints);
  static List<String>? _$keyUsage(CertificateDetails v) => v.keyUsage;
  static const Field<CertificateDetails, List<String>> _f$keyUsage = Field(
    'keyUsage',
    _$keyUsage,
  );
  static List<String>? _$extendedKeyUsage(CertificateDetails v) =>
      v.extendedKeyUsage;
  static const Field<CertificateDetails, List<String>> _f$extendedKeyUsage =
      Field('extendedKeyUsage', _$extendedKeyUsage);
  static List<String>? _$nameConstraints(CertificateDetails v) =>
      v.nameConstraints;
  static const Field<CertificateDetails, List<String>> _f$nameConstraints =
      Field('nameConstraints', _$nameConstraints);
  static String? _$subjectKeyId(CertificateDetails v) => v.subjectKeyId;
  static const Field<CertificateDetails, String> _f$subjectKeyId = Field(
    'subjectKeyId',
    _$subjectKeyId,
  );
  static String? _$authorityKeyId(CertificateDetails v) => v.authorityKeyId;
  static const Field<CertificateDetails, String> _f$authorityKeyId = Field(
    'authorityKeyId',
    _$authorityKeyId,
  );
  static String _$fingerprint(CertificateDetails v) => v.fingerprint;
  static const Field<CertificateDetails, String> _f$fingerprint = Field(
    'fingerprint',
    _$fingerprint,
  );
  static String _$pem(CertificateDetails v) => v.pem;
  static const Field<CertificateDetails, String> _f$pem = Field('pem', _$pem);

  @override
  final MappableFields<CertificateDetails> fields = const {
    #subject: _f$subject,
    #issuer: _f$issuer,
    #serialNumber: _f$serialNumber,
    #validFrom: _f$validFrom,
    #validUntil: _f$validUntil,
    #subjectAltNames: _f$subjectAltNames,
    #basicConstraints: _f$basicConstraints,
    #keyUsage: _f$keyUsage,
    #extendedKeyUsage: _f$extendedKeyUsage,
    #nameConstraints: _f$nameConstraints,
    #subjectKeyId: _f$subjectKeyId,
    #authorityKeyId: _f$authorityKeyId,
    #fingerprint: _f$fingerprint,
    #pem: _f$pem,
  };

  static CertificateDetails _instantiate(DecodingData data) {
    return CertificateDetails(
      subject: data.dec(_f$subject),
      issuer: data.dec(_f$issuer),
      serialNumber: data.dec(_f$serialNumber),
      validFrom: data.dec(_f$validFrom),
      validUntil: data.dec(_f$validUntil),
      subjectAltNames: data.dec(_f$subjectAltNames),
      basicConstraints: data.dec(_f$basicConstraints),
      keyUsage: data.dec(_f$keyUsage),
      extendedKeyUsage: data.dec(_f$extendedKeyUsage),
      nameConstraints: data.dec(_f$nameConstraints),
      subjectKeyId: data.dec(_f$subjectKeyId),
      authorityKeyId: data.dec(_f$authorityKeyId),
      fingerprint: data.dec(_f$fingerprint),
      pem: data.dec(_f$pem),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static CertificateDetails fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<CertificateDetails>(map);
  }

  static CertificateDetails fromJson(String json) {
    return ensureInitialized().decodeJson<CertificateDetails>(json);
  }
}

mixin CertificateDetailsMappable {
  String toJson() {
    return CertificateDetailsMapper.ensureInitialized()
        .encodeJson<CertificateDetails>(this as CertificateDetails);
  }

  Map<String, dynamic> toMap() {
    return CertificateDetailsMapper.ensureInitialized()
        .encodeMap<CertificateDetails>(this as CertificateDetails);
  }

  CertificateDetailsCopyWith<
    CertificateDetails,
    CertificateDetails,
    CertificateDetails
  >
  get copyWith =>
      _CertificateDetailsCopyWithImpl<CertificateDetails, CertificateDetails>(
        this as CertificateDetails,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return CertificateDetailsMapper.ensureInitialized().stringifyValue(
      this as CertificateDetails,
    );
  }

  @override
  bool operator ==(Object other) {
    return CertificateDetailsMapper.ensureInitialized().equalsValue(
      this as CertificateDetails,
      other,
    );
  }

  @override
  int get hashCode {
    return CertificateDetailsMapper.ensureInitialized().hashValue(
      this as CertificateDetails,
    );
  }
}

extension CertificateDetailsValueCopy<$R, $Out>
    on ObjectCopyWith<$R, CertificateDetails, $Out> {
  CertificateDetailsCopyWith<$R, CertificateDetails, $Out>
  get $asCertificateDetails => $base.as(
    (v, t, t2) => _CertificateDetailsCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class CertificateDetailsCopyWith<
  $R,
  $In extends CertificateDetails,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>?
  get subjectAltNames;
  BasicConstraintsCopyWith<$R, BasicConstraints, BasicConstraints>?
  get basicConstraints;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>? get keyUsage;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>?
  get extendedKeyUsage;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>?
  get nameConstraints;
  $R call({
    String? subject,
    String? issuer,
    String? serialNumber,
    DateTime? validFrom,
    DateTime? validUntil,
    List<String>? subjectAltNames,
    BasicConstraints? basicConstraints,
    List<String>? keyUsage,
    List<String>? extendedKeyUsage,
    List<String>? nameConstraints,
    String? subjectKeyId,
    String? authorityKeyId,
    String? fingerprint,
    String? pem,
  });
  CertificateDetailsCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _CertificateDetailsCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, CertificateDetails, $Out>
    implements CertificateDetailsCopyWith<$R, CertificateDetails, $Out> {
  _CertificateDetailsCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<CertificateDetails> $mapper =
      CertificateDetailsMapper.ensureInitialized();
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
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>?
  get nameConstraints => $value.nameConstraints != null
      ? ListCopyWith(
          $value.nameConstraints!,
          (v, t) => ObjectCopyWith(v, $identity, t),
          (v) => call(nameConstraints: v),
        )
      : null;
  @override
  $R call({
    String? subject,
    String? issuer,
    String? serialNumber,
    DateTime? validFrom,
    DateTime? validUntil,
    Object? subjectAltNames = $none,
    Object? basicConstraints = $none,
    Object? keyUsage = $none,
    Object? extendedKeyUsage = $none,
    Object? nameConstraints = $none,
    Object? subjectKeyId = $none,
    Object? authorityKeyId = $none,
    String? fingerprint,
    String? pem,
  }) => $apply(
    FieldCopyWithData({
      if (subject != null) #subject: subject,
      if (issuer != null) #issuer: issuer,
      if (serialNumber != null) #serialNumber: serialNumber,
      if (validFrom != null) #validFrom: validFrom,
      if (validUntil != null) #validUntil: validUntil,
      if (subjectAltNames != $none) #subjectAltNames: subjectAltNames,
      if (basicConstraints != $none) #basicConstraints: basicConstraints,
      if (keyUsage != $none) #keyUsage: keyUsage,
      if (extendedKeyUsage != $none) #extendedKeyUsage: extendedKeyUsage,
      if (nameConstraints != $none) #nameConstraints: nameConstraints,
      if (subjectKeyId != $none) #subjectKeyId: subjectKeyId,
      if (authorityKeyId != $none) #authorityKeyId: authorityKeyId,
      if (fingerprint != null) #fingerprint: fingerprint,
      if (pem != null) #pem: pem,
    }),
  );
  @override
  CertificateDetails $make(CopyWithData data) => CertificateDetails(
    subject: data.get(#subject, or: $value.subject),
    issuer: data.get(#issuer, or: $value.issuer),
    serialNumber: data.get(#serialNumber, or: $value.serialNumber),
    validFrom: data.get(#validFrom, or: $value.validFrom),
    validUntil: data.get(#validUntil, or: $value.validUntil),
    subjectAltNames: data.get(#subjectAltNames, or: $value.subjectAltNames),
    basicConstraints: data.get(#basicConstraints, or: $value.basicConstraints),
    keyUsage: data.get(#keyUsage, or: $value.keyUsage),
    extendedKeyUsage: data.get(#extendedKeyUsage, or: $value.extendedKeyUsage),
    nameConstraints: data.get(#nameConstraints, or: $value.nameConstraints),
    subjectKeyId: data.get(#subjectKeyId, or: $value.subjectKeyId),
    authorityKeyId: data.get(#authorityKeyId, or: $value.authorityKeyId),
    fingerprint: data.get(#fingerprint, or: $value.fingerprint),
    pem: data.get(#pem, or: $value.pem),
  );

  @override
  CertificateDetailsCopyWith<$R2, CertificateDetails, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _CertificateDetailsCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class BasicConstraintsMapper extends ClassMapperBase<BasicConstraints> {
  BasicConstraintsMapper._();

  static BasicConstraintsMapper? _instance;
  static BasicConstraintsMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = BasicConstraintsMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'BasicConstraints';

  static bool _$isCa(BasicConstraints v) => v.isCa;
  static const Field<BasicConstraints, bool> _f$isCa = Field('isCa', _$isCa);
  static int? _$pathLength(BasicConstraints v) => v.pathLength;
  static const Field<BasicConstraints, int> _f$pathLength = Field(
    'pathLength',
    _$pathLength,
  );

  @override
  final MappableFields<BasicConstraints> fields = const {
    #isCa: _f$isCa,
    #pathLength: _f$pathLength,
  };

  static BasicConstraints _instantiate(DecodingData data) {
    return BasicConstraints(
      isCa: data.dec(_f$isCa),
      pathLength: data.dec(_f$pathLength),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static BasicConstraints fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<BasicConstraints>(map);
  }

  static BasicConstraints fromJson(String json) {
    return ensureInitialized().decodeJson<BasicConstraints>(json);
  }
}

mixin BasicConstraintsMappable {
  String toJson() {
    return BasicConstraintsMapper.ensureInitialized()
        .encodeJson<BasicConstraints>(this as BasicConstraints);
  }

  Map<String, dynamic> toMap() {
    return BasicConstraintsMapper.ensureInitialized()
        .encodeMap<BasicConstraints>(this as BasicConstraints);
  }

  BasicConstraintsCopyWith<BasicConstraints, BasicConstraints, BasicConstraints>
  get copyWith =>
      _BasicConstraintsCopyWithImpl<BasicConstraints, BasicConstraints>(
        this as BasicConstraints,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return BasicConstraintsMapper.ensureInitialized().stringifyValue(
      this as BasicConstraints,
    );
  }

  @override
  bool operator ==(Object other) {
    return BasicConstraintsMapper.ensureInitialized().equalsValue(
      this as BasicConstraints,
      other,
    );
  }

  @override
  int get hashCode {
    return BasicConstraintsMapper.ensureInitialized().hashValue(
      this as BasicConstraints,
    );
  }
}

extension BasicConstraintsValueCopy<$R, $Out>
    on ObjectCopyWith<$R, BasicConstraints, $Out> {
  BasicConstraintsCopyWith<$R, BasicConstraints, $Out>
  get $asBasicConstraints =>
      $base.as((v, t, t2) => _BasicConstraintsCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class BasicConstraintsCopyWith<$R, $In extends BasicConstraints, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({bool? isCa, int? pathLength});
  BasicConstraintsCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _BasicConstraintsCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, BasicConstraints, $Out>
    implements BasicConstraintsCopyWith<$R, BasicConstraints, $Out> {
  _BasicConstraintsCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<BasicConstraints> $mapper =
      BasicConstraintsMapper.ensureInitialized();
  @override
  $R call({bool? isCa, Object? pathLength = $none}) => $apply(
    FieldCopyWithData({
      if (isCa != null) #isCa: isCa,
      if (pathLength != $none) #pathLength: pathLength,
    }),
  );
  @override
  BasicConstraints $make(CopyWithData data) => BasicConstraints(
    isCa: data.get(#isCa, or: $value.isCa),
    pathLength: data.get(#pathLength, or: $value.pathLength),
  );

  @override
  BasicConstraintsCopyWith<$R2, BasicConstraints, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _BasicConstraintsCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

