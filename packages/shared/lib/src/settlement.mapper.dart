// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'settlement.dart';

class ChainOriginMapper extends EnumMapper<ChainOrigin> {
  ChainOriginMapper._();

  static ChainOriginMapper? _instance;
  static ChainOriginMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ChainOriginMapper._());
    }
    return _instance!;
  }

  static ChainOrigin fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  ChainOrigin decode(dynamic value) {
    switch (value) {
      case r'presented':
        return ChainOrigin.presented;
      case r'sentAlong':
        return ChainOrigin.sentAlong;
      case r'directory':
        return ChainOrigin.directory;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(ChainOrigin self) {
    switch (self) {
      case ChainOrigin.presented:
        return r'presented';
      case ChainOrigin.sentAlong:
        return r'sentAlong';
      case ChainOrigin.directory:
        return r'directory';
    }
  }
}

extension ChainOriginMapperExtension on ChainOrigin {
  String toValue() {
    ChainOriginMapper.ensureInitialized();
    return MapperContainer.globals.toValue<ChainOrigin>(this) as String;
  }
}

class CertificateFieldMapper extends EnumMapper<CertificateField> {
  CertificateFieldMapper._();

  static CertificateFieldMapper? _instance;
  static CertificateFieldMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = CertificateFieldMapper._());
    }
    return _instance!;
  }

  static CertificateField fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  CertificateField decode(dynamic value) {
    switch (value) {
      case r'subject':
        return CertificateField.subject;
      case r'issuer':
        return CertificateField.issuer;
      case r'serialNumber':
        return CertificateField.serialNumber;
      case r'validity':
        return CertificateField.validity;
      case r'subjectAltNames':
        return CertificateField.subjectAltNames;
      case r'basicConstraints':
        return CertificateField.basicConstraints;
      case r'keyUsage':
        return CertificateField.keyUsage;
      case r'extendedKeyUsage':
        return CertificateField.extendedKeyUsage;
      case r'fingerprint':
        return CertificateField.fingerprint;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(CertificateField self) {
    switch (self) {
      case CertificateField.subject:
        return r'subject';
      case CertificateField.issuer:
        return r'issuer';
      case CertificateField.serialNumber:
        return r'serialNumber';
      case CertificateField.validity:
        return r'validity';
      case CertificateField.subjectAltNames:
        return r'subjectAltNames';
      case CertificateField.basicConstraints:
        return r'basicConstraints';
      case CertificateField.keyUsage:
        return r'keyUsage';
      case CertificateField.extendedKeyUsage:
        return r'extendedKeyUsage';
      case CertificateField.fingerprint:
        return r'fingerprint';
    }
  }
}

extension CertificateFieldMapperExtension on CertificateField {
  String toValue() {
    CertificateFieldMapper.ensureInitialized();
    return MapperContainer.globals.toValue<CertificateField>(this) as String;
  }
}

class VerdictMapper extends EnumMapper<Verdict> {
  VerdictMapper._();

  static VerdictMapper? _instance;
  static VerdictMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = VerdictMapper._());
    }
    return _instance!;
  }

  static Verdict fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  Verdict decode(dynamic value) {
    switch (value) {
      case r'issued':
        return Verdict.issued;
      case r'refused':
        return Verdict.refused;
      case r'trusted':
        return Verdict.trusted;
      case r'rejected':
        return Verdict.rejected;
      case r'revoked':
        return Verdict.revoked;
      case r'expired':
        return Verdict.expired;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(Verdict self) {
    switch (self) {
      case Verdict.issued:
        return r'issued';
      case Verdict.refused:
        return r'refused';
      case Verdict.trusted:
        return r'trusted';
      case Verdict.rejected:
        return r'rejected';
      case Verdict.revoked:
        return r'revoked';
      case Verdict.expired:
        return r'expired';
    }
  }
}

extension VerdictMapperExtension on Verdict {
  String toValue() {
    VerdictMapper.ensureInitialized();
    return MapperContainer.globals.toValue<Verdict>(this) as String;
  }
}

class DeskMapper extends EnumMapper<Desk> {
  DeskMapper._();

  static DeskMapper? _instance;
  static DeskMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DeskMapper._());
    }
    return _instance!;
  }

  static Desk fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  Desk decode(dynamic value) {
    switch (value) {
      case r'counter':
        return Desk.counter;
      case r'gate':
        return Desk.gate;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(Desk self) {
    switch (self) {
      case Desk.counter:
        return r'counter';
      case Desk.gate:
        return r'gate';
    }
  }
}

extension DeskMapperExtension on Desk {
  String toValue() {
    DeskMapper.ensureInitialized();
    return MapperContainer.globals.toValue<Desk>(this) as String;
  }
}

class ClassResultMapper extends EnumMapper<ClassResult> {
  ClassResultMapper._();

  static ClassResultMapper? _instance;
  static ClassResultMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ClassResultMapper._());
    }
    return _instance!;
  }

  static ClassResult fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  ClassResult decode(dynamic value) {
    switch (value) {
      case r'stable':
        return ClassResult.stable;
      case r'damaged':
        return ClassResult.damaged;
      case r'critical':
        return ClassResult.critical;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(ClassResult self) {
    switch (self) {
      case ClassResult.stable:
        return r'stable';
      case ClassResult.damaged:
        return r'damaged';
      case ClassResult.critical:
        return r'critical';
    }
  }
}

extension ClassResultMapperExtension on ClassResult {
  String toValue() {
    ClassResultMapper.ensureInitialized();
    return MapperContainer.globals.toValue<ClassResult>(this) as String;
  }
}

class BriefingMapper extends ClassMapperBase<Briefing> {
  BriefingMapper._();

  static BriefingMapper? _instance;
  static BriefingMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = BriefingMapper._());
      BriefingSectionMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'Briefing';

  static int _$round(Briefing v) => v.round;
  static const Field<Briefing, int> _f$round = Field('round', _$round);
  static String _$topic(Briefing v) => v.topic;
  static const Field<Briefing, String> _f$topic = Field('topic', _$topic);
  static String _$principle(Briefing v) => v.principle;
  static const Field<Briefing, String> _f$principle = Field(
    'principle',
    _$principle,
  );
  static List<BriefingSection> _$sections(Briefing v) => v.sections;
  static const Field<Briefing, List<BriefingSection>> _f$sections = Field(
    'sections',
    _$sections,
  );

  @override
  final MappableFields<Briefing> fields = const {
    #round: _f$round,
    #topic: _f$topic,
    #principle: _f$principle,
    #sections: _f$sections,
  };

  static Briefing _instantiate(DecodingData data) {
    return Briefing(
      round: data.dec(_f$round),
      topic: data.dec(_f$topic),
      principle: data.dec(_f$principle),
      sections: data.dec(_f$sections),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static Briefing fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<Briefing>(map);
  }

  static Briefing fromJson(String json) {
    return ensureInitialized().decodeJson<Briefing>(json);
  }
}

mixin BriefingMappable {
  String toJson() {
    return BriefingMapper.ensureInitialized().encodeJson<Briefing>(
      this as Briefing,
    );
  }

  Map<String, dynamic> toMap() {
    return BriefingMapper.ensureInitialized().encodeMap<Briefing>(
      this as Briefing,
    );
  }

  BriefingCopyWith<Briefing, Briefing, Briefing> get copyWith =>
      _BriefingCopyWithImpl<Briefing, Briefing>(
        this as Briefing,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return BriefingMapper.ensureInitialized().stringifyValue(this as Briefing);
  }

  @override
  bool operator ==(Object other) {
    return BriefingMapper.ensureInitialized().equalsValue(
      this as Briefing,
      other,
    );
  }

  @override
  int get hashCode {
    return BriefingMapper.ensureInitialized().hashValue(this as Briefing);
  }
}

extension BriefingValueCopy<$R, $Out> on ObjectCopyWith<$R, Briefing, $Out> {
  BriefingCopyWith<$R, Briefing, $Out> get $asBriefing =>
      $base.as((v, t, t2) => _BriefingCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class BriefingCopyWith<$R, $In extends Briefing, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    BriefingSection,
    BriefingSectionCopyWith<$R, BriefingSection, BriefingSection>
  >
  get sections;
  $R call({
    int? round,
    String? topic,
    String? principle,
    List<BriefingSection>? sections,
  });
  BriefingCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _BriefingCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, Briefing, $Out>
    implements BriefingCopyWith<$R, Briefing, $Out> {
  _BriefingCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<Briefing> $mapper =
      BriefingMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    BriefingSection,
    BriefingSectionCopyWith<$R, BriefingSection, BriefingSection>
  >
  get sections => ListCopyWith(
    $value.sections,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(sections: v),
  );
  @override
  $R call({
    int? round,
    String? topic,
    String? principle,
    List<BriefingSection>? sections,
  }) => $apply(
    FieldCopyWithData({
      if (round != null) #round: round,
      if (topic != null) #topic: topic,
      if (principle != null) #principle: principle,
      if (sections != null) #sections: sections,
    }),
  );
  @override
  Briefing $make(CopyWithData data) => Briefing(
    round: data.get(#round, or: $value.round),
    topic: data.get(#topic, or: $value.topic),
    principle: data.get(#principle, or: $value.principle),
    sections: data.get(#sections, or: $value.sections),
  );

  @override
  BriefingCopyWith<$R2, Briefing, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _BriefingCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class BriefingSectionMapper extends ClassMapperBase<BriefingSection> {
  BriefingSectionMapper._();

  static BriefingSectionMapper? _instance;
  static BriefingSectionMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = BriefingSectionMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'BriefingSection';

  static String _$heading(BriefingSection v) => v.heading;
  static const Field<BriefingSection, String> _f$heading = Field(
    'heading',
    _$heading,
  );
  static String _$text(BriefingSection v) => v.text;
  static const Field<BriefingSection, String> _f$text = Field('text', _$text);

  @override
  final MappableFields<BriefingSection> fields = const {
    #heading: _f$heading,
    #text: _f$text,
  };

  static BriefingSection _instantiate(DecodingData data) {
    return BriefingSection(
      heading: data.dec(_f$heading),
      text: data.dec(_f$text),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static BriefingSection fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<BriefingSection>(map);
  }

  static BriefingSection fromJson(String json) {
    return ensureInitialized().decodeJson<BriefingSection>(json);
  }
}

mixin BriefingSectionMappable {
  String toJson() {
    return BriefingSectionMapper.ensureInitialized()
        .encodeJson<BriefingSection>(this as BriefingSection);
  }

  Map<String, dynamic> toMap() {
    return BriefingSectionMapper.ensureInitialized().encodeMap<BriefingSection>(
      this as BriefingSection,
    );
  }

  BriefingSectionCopyWith<BriefingSection, BriefingSection, BriefingSection>
  get copyWith =>
      _BriefingSectionCopyWithImpl<BriefingSection, BriefingSection>(
        this as BriefingSection,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return BriefingSectionMapper.ensureInitialized().stringifyValue(
      this as BriefingSection,
    );
  }

  @override
  bool operator ==(Object other) {
    return BriefingSectionMapper.ensureInitialized().equalsValue(
      this as BriefingSection,
      other,
    );
  }

  @override
  int get hashCode {
    return BriefingSectionMapper.ensureInitialized().hashValue(
      this as BriefingSection,
    );
  }
}

extension BriefingSectionValueCopy<$R, $Out>
    on ObjectCopyWith<$R, BriefingSection, $Out> {
  BriefingSectionCopyWith<$R, BriefingSection, $Out> get $asBriefingSection =>
      $base.as((v, t, t2) => _BriefingSectionCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class BriefingSectionCopyWith<$R, $In extends BriefingSection, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? heading, String? text});
  BriefingSectionCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _BriefingSectionCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, BriefingSection, $Out>
    implements BriefingSectionCopyWith<$R, BriefingSection, $Out> {
  _BriefingSectionCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<BriefingSection> $mapper =
      BriefingSectionMapper.ensureInitialized();
  @override
  $R call({String? heading, String? text}) => $apply(
    FieldCopyWithData({
      if (heading != null) #heading: heading,
      if (text != null) #text: text,
    }),
  );
  @override
  BriefingSection $make(CopyWithData data) => BriefingSection(
    heading: data.get(#heading, or: $value.heading),
    text: data.get(#text, or: $value.text),
  );

  @override
  BriefingSectionCopyWith<$R2, BriefingSection, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _BriefingSectionCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ConfirmBriefingsRequestMapper
    extends ClassMapperBase<ConfirmBriefingsRequest> {
  ConfirmBriefingsRequestMapper._();

  static ConfirmBriefingsRequestMapper? _instance;
  static ConfirmBriefingsRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(
        _instance = ConfirmBriefingsRequestMapper._(),
      );
    }
    return _instance!;
  }

  @override
  final String id = 'ConfirmBriefingsRequest';

  static int _$round(ConfirmBriefingsRequest v) => v.round;
  static const Field<ConfirmBriefingsRequest, int> _f$round = Field(
    'round',
    _$round,
  );

  @override
  final MappableFields<ConfirmBriefingsRequest> fields = const {
    #round: _f$round,
  };

  static ConfirmBriefingsRequest _instantiate(DecodingData data) {
    return ConfirmBriefingsRequest(data.dec(_f$round));
  }

  @override
  final Function instantiate = _instantiate;

  static ConfirmBriefingsRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ConfirmBriefingsRequest>(map);
  }

  static ConfirmBriefingsRequest fromJson(String json) {
    return ensureInitialized().decodeJson<ConfirmBriefingsRequest>(json);
  }
}

mixin ConfirmBriefingsRequestMappable {
  String toJson() {
    return ConfirmBriefingsRequestMapper.ensureInitialized()
        .encodeJson<ConfirmBriefingsRequest>(this as ConfirmBriefingsRequest);
  }

  Map<String, dynamic> toMap() {
    return ConfirmBriefingsRequestMapper.ensureInitialized()
        .encodeMap<ConfirmBriefingsRequest>(this as ConfirmBriefingsRequest);
  }

  ConfirmBriefingsRequestCopyWith<
    ConfirmBriefingsRequest,
    ConfirmBriefingsRequest,
    ConfirmBriefingsRequest
  >
  get copyWith =>
      _ConfirmBriefingsRequestCopyWithImpl<
        ConfirmBriefingsRequest,
        ConfirmBriefingsRequest
      >(this as ConfirmBriefingsRequest, $identity, $identity);
  @override
  String toString() {
    return ConfirmBriefingsRequestMapper.ensureInitialized().stringifyValue(
      this as ConfirmBriefingsRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return ConfirmBriefingsRequestMapper.ensureInitialized().equalsValue(
      this as ConfirmBriefingsRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return ConfirmBriefingsRequestMapper.ensureInitialized().hashValue(
      this as ConfirmBriefingsRequest,
    );
  }
}

extension ConfirmBriefingsRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ConfirmBriefingsRequest, $Out> {
  ConfirmBriefingsRequestCopyWith<$R, ConfirmBriefingsRequest, $Out>
  get $asConfirmBriefingsRequest => $base.as(
    (v, t, t2) => _ConfirmBriefingsRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class ConfirmBriefingsRequestCopyWith<
  $R,
  $In extends ConfirmBriefingsRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({int? round});
  ConfirmBriefingsRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _ConfirmBriefingsRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ConfirmBriefingsRequest, $Out>
    implements
        ConfirmBriefingsRequestCopyWith<$R, ConfirmBriefingsRequest, $Out> {
  _ConfirmBriefingsRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ConfirmBriefingsRequest> $mapper =
      ConfirmBriefingsRequestMapper.ensureInitialized();
  @override
  $R call({int? round}) =>
      $apply(FieldCopyWithData({if (round != null) #round: round}));
  @override
  ConfirmBriefingsRequest $make(CopyWithData data) =>
      ConfirmBriefingsRequest(data.get(#round, or: $value.round));

  @override
  ConfirmBriefingsRequestCopyWith<$R2, ConfirmBriefingsRequest, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _ConfirmBriefingsRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ChainPictureMapper extends ClassMapperBase<ChainPicture> {
  ChainPictureMapper._();

  static ChainPictureMapper? _instance;
  static ChainPictureMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ChainPictureMapper._());
      ChainBoxMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ChainPicture';

  static List<ChainBox> _$boxes(ChainPicture v) => v.boxes;
  static const Field<ChainPicture, List<ChainBox>> _f$boxes = Field(
    'boxes',
    _$boxes,
  );
  static String? _$missingAnchor(ChainPicture v) => v.missingAnchor;
  static const Field<ChainPicture, String> _f$missingAnchor = Field(
    'missingAnchor',
    _$missingAnchor,
  );

  @override
  final MappableFields<ChainPicture> fields = const {
    #boxes: _f$boxes,
    #missingAnchor: _f$missingAnchor,
  };

  static ChainPicture _instantiate(DecodingData data) {
    return ChainPicture(
      boxes: data.dec(_f$boxes),
      missingAnchor: data.dec(_f$missingAnchor),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ChainPicture fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ChainPicture>(map);
  }

  static ChainPicture fromJson(String json) {
    return ensureInitialized().decodeJson<ChainPicture>(json);
  }
}

mixin ChainPictureMappable {
  String toJson() {
    return ChainPictureMapper.ensureInitialized().encodeJson<ChainPicture>(
      this as ChainPicture,
    );
  }

  Map<String, dynamic> toMap() {
    return ChainPictureMapper.ensureInitialized().encodeMap<ChainPicture>(
      this as ChainPicture,
    );
  }

  ChainPictureCopyWith<ChainPicture, ChainPicture, ChainPicture> get copyWith =>
      _ChainPictureCopyWithImpl<ChainPicture, ChainPicture>(
        this as ChainPicture,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ChainPictureMapper.ensureInitialized().stringifyValue(
      this as ChainPicture,
    );
  }

  @override
  bool operator ==(Object other) {
    return ChainPictureMapper.ensureInitialized().equalsValue(
      this as ChainPicture,
      other,
    );
  }

  @override
  int get hashCode {
    return ChainPictureMapper.ensureInitialized().hashValue(
      this as ChainPicture,
    );
  }
}

extension ChainPictureValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ChainPicture, $Out> {
  ChainPictureCopyWith<$R, ChainPicture, $Out> get $asChainPicture =>
      $base.as((v, t, t2) => _ChainPictureCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ChainPictureCopyWith<$R, $In extends ChainPicture, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, ChainBox, ChainBoxCopyWith<$R, ChainBox, ChainBox>>
  get boxes;
  $R call({List<ChainBox>? boxes, String? missingAnchor});
  ChainPictureCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ChainPictureCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ChainPicture, $Out>
    implements ChainPictureCopyWith<$R, ChainPicture, $Out> {
  _ChainPictureCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ChainPicture> $mapper =
      ChainPictureMapper.ensureInitialized();
  @override
  ListCopyWith<$R, ChainBox, ChainBoxCopyWith<$R, ChainBox, ChainBox>>
  get boxes => ListCopyWith(
    $value.boxes,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(boxes: v),
  );
  @override
  $R call({List<ChainBox>? boxes, Object? missingAnchor = $none}) => $apply(
    FieldCopyWithData({
      if (boxes != null) #boxes: boxes,
      if (missingAnchor != $none) #missingAnchor: missingAnchor,
    }),
  );
  @override
  ChainPicture $make(CopyWithData data) => ChainPicture(
    boxes: data.get(#boxes, or: $value.boxes),
    missingAnchor: data.get(#missingAnchor, or: $value.missingAnchor),
  );

  @override
  ChainPictureCopyWith<$R2, ChainPicture, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ChainPictureCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ChainBoxMapper extends ClassMapperBase<ChainBox> {
  ChainBoxMapper._();

  static ChainBoxMapper? _instance;
  static ChainBoxMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ChainBoxMapper._());
      CertificateDetailsMapper.ensureInitialized();
      ChainOriginMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ChainBox';

  static CertificateDetails _$certificate(ChainBox v) => v.certificate;
  static const Field<ChainBox, CertificateDetails> _f$certificate = Field(
    'certificate',
    _$certificate,
  );
  static String _$name(ChainBox v) => v.name;
  static const Field<ChainBox, String> _f$name = Field('name', _$name);
  static ChainOrigin _$origin(ChainBox v) => v.origin;
  static const Field<ChainBox, ChainOrigin> _f$origin = Field(
    'origin',
    _$origin,
  );
  static bool? _$signatureMatches(ChainBox v) => v.signatureMatches;
  static const Field<ChainBox, bool> _f$signatureMatches = Field(
    'signatureMatches',
    _$signatureMatches,
  );
  static List<String> _$defects(ChainBox v) => v.defects;
  static const Field<ChainBox, List<String>> _f$defects = Field(
    'defects',
    _$defects,
  );

  @override
  final MappableFields<ChainBox> fields = const {
    #certificate: _f$certificate,
    #name: _f$name,
    #origin: _f$origin,
    #signatureMatches: _f$signatureMatches,
    #defects: _f$defects,
  };

  static ChainBox _instantiate(DecodingData data) {
    return ChainBox(
      certificate: data.dec(_f$certificate),
      name: data.dec(_f$name),
      origin: data.dec(_f$origin),
      signatureMatches: data.dec(_f$signatureMatches),
      defects: data.dec(_f$defects),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ChainBox fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ChainBox>(map);
  }

  static ChainBox fromJson(String json) {
    return ensureInitialized().decodeJson<ChainBox>(json);
  }
}

mixin ChainBoxMappable {
  String toJson() {
    return ChainBoxMapper.ensureInitialized().encodeJson<ChainBox>(
      this as ChainBox,
    );
  }

  Map<String, dynamic> toMap() {
    return ChainBoxMapper.ensureInitialized().encodeMap<ChainBox>(
      this as ChainBox,
    );
  }

  ChainBoxCopyWith<ChainBox, ChainBox, ChainBox> get copyWith =>
      _ChainBoxCopyWithImpl<ChainBox, ChainBox>(
        this as ChainBox,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ChainBoxMapper.ensureInitialized().stringifyValue(this as ChainBox);
  }

  @override
  bool operator ==(Object other) {
    return ChainBoxMapper.ensureInitialized().equalsValue(
      this as ChainBox,
      other,
    );
  }

  @override
  int get hashCode {
    return ChainBoxMapper.ensureInitialized().hashValue(this as ChainBox);
  }
}

extension ChainBoxValueCopy<$R, $Out> on ObjectCopyWith<$R, ChainBox, $Out> {
  ChainBoxCopyWith<$R, ChainBox, $Out> get $asChainBox =>
      $base.as((v, t, t2) => _ChainBoxCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ChainBoxCopyWith<$R, $In extends ChainBox, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  get certificate;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get defects;
  $R call({
    CertificateDetails? certificate,
    String? name,
    ChainOrigin? origin,
    bool? signatureMatches,
    List<String>? defects,
  });
  ChainBoxCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ChainBoxCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ChainBox, $Out>
    implements ChainBoxCopyWith<$R, ChainBox, $Out> {
  _ChainBoxCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ChainBox> $mapper =
      ChainBoxMapper.ensureInitialized();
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
  $R call({
    CertificateDetails? certificate,
    String? name,
    ChainOrigin? origin,
    Object? signatureMatches = $none,
    List<String>? defects,
  }) => $apply(
    FieldCopyWithData({
      if (certificate != null) #certificate: certificate,
      if (name != null) #name: name,
      if (origin != null) #origin: origin,
      if (signatureMatches != $none) #signatureMatches: signatureMatches,
      if (defects != null) #defects: defects,
    }),
  );
  @override
  ChainBox $make(CopyWithData data) => ChainBox(
    certificate: data.get(#certificate, or: $value.certificate),
    name: data.get(#name, or: $value.name),
    origin: data.get(#origin, or: $value.origin),
    signatureMatches: data.get(#signatureMatches, or: $value.signatureMatches),
    defects: data.get(#defects, or: $value.defects),
  );

  @override
  ChainBoxCopyWith<$R2, ChainBox, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ChainBoxCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class CaseResolutionMapper extends ClassMapperBase<CaseResolution> {
  CaseResolutionMapper._();

  static CaseResolutionMapper? _instance;
  static CaseResolutionMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = CaseResolutionMapper._());
      CertificateDetailsMapper.ensureInitialized();
      CertificateFieldMapper.ensureInitialized();
      ChainPictureMapper.ensureInitialized();
      CsrContentMapper.ensureInitialized();
      PublishedRevocationListMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'CaseResolution';

  static String _$rightVerdict(CaseResolution v) => v.rightVerdict;
  static const Field<CaseResolution, String> _f$rightVerdict = Field(
    'rightVerdict',
    _$rightVerdict,
  );
  static List<String> _$explanation(CaseResolution v) => v.explanation;
  static const Field<CaseResolution, List<String>> _f$explanation = Field(
    'explanation',
    _$explanation,
  );
  static CertificateDetails? _$certificate(CaseResolution v) => v.certificate;
  static const Field<CaseResolution, CertificateDetails> _f$certificate = Field(
    'certificate',
    _$certificate,
    opt: true,
  );
  static Set<CertificateField> _$highlighted(CaseResolution v) => v.highlighted;
  static const Field<CaseResolution, Set<CertificateField>> _f$highlighted =
      Field('highlighted', _$highlighted, opt: true, def: const {});
  static ChainPicture? _$chain(CaseResolution v) => v.chain;
  static const Field<CaseResolution, ChainPicture> _f$chain = Field(
    'chain',
    _$chain,
    opt: true,
  );
  static CsrContent? _$csr(CaseResolution v) => v.csr;
  static const Field<CaseResolution, CsrContent> _f$csr = Field(
    'csr',
    _$csr,
    opt: true,
  );
  static PublishedRevocationList? _$revocationList(CaseResolution v) =>
      v.revocationList;
  static const Field<CaseResolution, PublishedRevocationList>
  _f$revocationList = Field('revocationList', _$revocationList, opt: true);

  @override
  final MappableFields<CaseResolution> fields = const {
    #rightVerdict: _f$rightVerdict,
    #explanation: _f$explanation,
    #certificate: _f$certificate,
    #highlighted: _f$highlighted,
    #chain: _f$chain,
    #csr: _f$csr,
    #revocationList: _f$revocationList,
  };

  static CaseResolution _instantiate(DecodingData data) {
    return CaseResolution(
      rightVerdict: data.dec(_f$rightVerdict),
      explanation: data.dec(_f$explanation),
      certificate: data.dec(_f$certificate),
      highlighted: data.dec(_f$highlighted),
      chain: data.dec(_f$chain),
      csr: data.dec(_f$csr),
      revocationList: data.dec(_f$revocationList),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static CaseResolution fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<CaseResolution>(map);
  }

  static CaseResolution fromJson(String json) {
    return ensureInitialized().decodeJson<CaseResolution>(json);
  }
}

mixin CaseResolutionMappable {
  String toJson() {
    return CaseResolutionMapper.ensureInitialized().encodeJson<CaseResolution>(
      this as CaseResolution,
    );
  }

  Map<String, dynamic> toMap() {
    return CaseResolutionMapper.ensureInitialized().encodeMap<CaseResolution>(
      this as CaseResolution,
    );
  }

  CaseResolutionCopyWith<CaseResolution, CaseResolution, CaseResolution>
  get copyWith => _CaseResolutionCopyWithImpl<CaseResolution, CaseResolution>(
    this as CaseResolution,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return CaseResolutionMapper.ensureInitialized().stringifyValue(
      this as CaseResolution,
    );
  }

  @override
  bool operator ==(Object other) {
    return CaseResolutionMapper.ensureInitialized().equalsValue(
      this as CaseResolution,
      other,
    );
  }

  @override
  int get hashCode {
    return CaseResolutionMapper.ensureInitialized().hashValue(
      this as CaseResolution,
    );
  }
}

extension CaseResolutionValueCopy<$R, $Out>
    on ObjectCopyWith<$R, CaseResolution, $Out> {
  CaseResolutionCopyWith<$R, CaseResolution, $Out> get $asCaseResolution =>
      $base.as((v, t, t2) => _CaseResolutionCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class CaseResolutionCopyWith<$R, $In extends CaseResolution, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get explanation;
  CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>?
  get certificate;
  ChainPictureCopyWith<$R, ChainPicture, ChainPicture>? get chain;
  CsrContentCopyWith<$R, CsrContent, CsrContent>? get csr;
  PublishedRevocationListCopyWith<
    $R,
    PublishedRevocationList,
    PublishedRevocationList
  >?
  get revocationList;
  $R call({
    String? rightVerdict,
    List<String>? explanation,
    CertificateDetails? certificate,
    Set<CertificateField>? highlighted,
    ChainPicture? chain,
    CsrContent? csr,
    PublishedRevocationList? revocationList,
  });
  CaseResolutionCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _CaseResolutionCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, CaseResolution, $Out>
    implements CaseResolutionCopyWith<$R, CaseResolution, $Out> {
  _CaseResolutionCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<CaseResolution> $mapper =
      CaseResolutionMapper.ensureInitialized();
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get explanation => ListCopyWith(
    $value.explanation,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(explanation: v),
  );
  @override
  CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>?
  get certificate =>
      $value.certificate?.copyWith.$chain((v) => call(certificate: v));
  @override
  ChainPictureCopyWith<$R, ChainPicture, ChainPicture>? get chain =>
      $value.chain?.copyWith.$chain((v) => call(chain: v));
  @override
  CsrContentCopyWith<$R, CsrContent, CsrContent>? get csr =>
      $value.csr?.copyWith.$chain((v) => call(csr: v));
  @override
  PublishedRevocationListCopyWith<
    $R,
    PublishedRevocationList,
    PublishedRevocationList
  >?
  get revocationList =>
      $value.revocationList?.copyWith.$chain((v) => call(revocationList: v));
  @override
  $R call({
    String? rightVerdict,
    List<String>? explanation,
    Object? certificate = $none,
    Set<CertificateField>? highlighted,
    Object? chain = $none,
    Object? csr = $none,
    Object? revocationList = $none,
  }) => $apply(
    FieldCopyWithData({
      if (rightVerdict != null) #rightVerdict: rightVerdict,
      if (explanation != null) #explanation: explanation,
      if (certificate != $none) #certificate: certificate,
      if (highlighted != null) #highlighted: highlighted,
      if (chain != $none) #chain: chain,
      if (csr != $none) #csr: csr,
      if (revocationList != $none) #revocationList: revocationList,
    }),
  );
  @override
  CaseResolution $make(CopyWithData data) => CaseResolution(
    rightVerdict: data.get(#rightVerdict, or: $value.rightVerdict),
    explanation: data.get(#explanation, or: $value.explanation),
    certificate: data.get(#certificate, or: $value.certificate),
    highlighted: data.get(#highlighted, or: $value.highlighted),
    chain: data.get(#chain, or: $value.chain),
    csr: data.get(#csr, or: $value.csr),
    revocationList: data.get(#revocationList, or: $value.revocationList),
  );

  @override
  CaseResolutionCopyWith<$R2, CaseResolution, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _CaseResolutionCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class JudgedBriefingMapper extends ClassMapperBase<JudgedBriefing> {
  JudgedBriefingMapper._();

  static JudgedBriefingMapper? _instance;
  static JudgedBriefingMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = JudgedBriefingMapper._());
      VerdictMapper.ensureInitialized();
      RejectionReasonMapper.ensureInitialized();
      RefusalReasonMapper.ensureInitialized();
      CaseResolutionMapper.ensureInitialized();
      ChecklistItemMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'JudgedBriefing';

  static String _$id(JudgedBriefing v) => v.id;
  static const Field<JudgedBriefing, String> _f$id = Field('id', _$id);
  static String _$subject(JudgedBriefing v) => v.subject;
  static const Field<JudgedBriefing, String> _f$subject = Field(
    'subject',
    _$subject,
  );
  static Verdict _$verdict(JudgedBriefing v) => v.verdict;
  static const Field<JudgedBriefing, Verdict> _f$verdict = Field(
    'verdict',
    _$verdict,
  );
  static RejectionReason? _$reason(JudgedBriefing v) => v.reason;
  static const Field<JudgedBriefing, RejectionReason> _f$reason = Field(
    'reason',
    _$reason,
  );
  static RefusalReason? _$refusalReason(JudgedBriefing v) => v.refusalReason;
  static const Field<JudgedBriefing, RefusalReason> _f$refusalReason = Field(
    'refusalReason',
    _$refusalReason,
    opt: true,
  );
  static bool _$right(JudgedBriefing v) => v.right;
  static const Field<JudgedBriefing, bool> _f$right = Field('right', _$right);
  static CaseResolution _$resolution(JudgedBriefing v) => v.resolution;
  static const Field<JudgedBriefing, CaseResolution> _f$resolution = Field(
    'resolution',
    _$resolution,
  );
  static List<ChecklistItem> _$checklist(JudgedBriefing v) => v.checklist;
  static const Field<JudgedBriefing, List<ChecklistItem>> _f$checklist = Field(
    'checklist',
    _$checklist,
  );

  @override
  final MappableFields<JudgedBriefing> fields = const {
    #id: _f$id,
    #subject: _f$subject,
    #verdict: _f$verdict,
    #reason: _f$reason,
    #refusalReason: _f$refusalReason,
    #right: _f$right,
    #resolution: _f$resolution,
    #checklist: _f$checklist,
  };

  static JudgedBriefing _instantiate(DecodingData data) {
    return JudgedBriefing(
      id: data.dec(_f$id),
      subject: data.dec(_f$subject),
      verdict: data.dec(_f$verdict),
      reason: data.dec(_f$reason),
      refusalReason: data.dec(_f$refusalReason),
      right: data.dec(_f$right),
      resolution: data.dec(_f$resolution),
      checklist: data.dec(_f$checklist),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static JudgedBriefing fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<JudgedBriefing>(map);
  }

  static JudgedBriefing fromJson(String json) {
    return ensureInitialized().decodeJson<JudgedBriefing>(json);
  }
}

mixin JudgedBriefingMappable {
  String toJson() {
    return JudgedBriefingMapper.ensureInitialized().encodeJson<JudgedBriefing>(
      this as JudgedBriefing,
    );
  }

  Map<String, dynamic> toMap() {
    return JudgedBriefingMapper.ensureInitialized().encodeMap<JudgedBriefing>(
      this as JudgedBriefing,
    );
  }

  JudgedBriefingCopyWith<JudgedBriefing, JudgedBriefing, JudgedBriefing>
  get copyWith => _JudgedBriefingCopyWithImpl<JudgedBriefing, JudgedBriefing>(
    this as JudgedBriefing,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return JudgedBriefingMapper.ensureInitialized().stringifyValue(
      this as JudgedBriefing,
    );
  }

  @override
  bool operator ==(Object other) {
    return JudgedBriefingMapper.ensureInitialized().equalsValue(
      this as JudgedBriefing,
      other,
    );
  }

  @override
  int get hashCode {
    return JudgedBriefingMapper.ensureInitialized().hashValue(
      this as JudgedBriefing,
    );
  }
}

extension JudgedBriefingValueCopy<$R, $Out>
    on ObjectCopyWith<$R, JudgedBriefing, $Out> {
  JudgedBriefingCopyWith<$R, JudgedBriefing, $Out> get $asJudgedBriefing =>
      $base.as((v, t, t2) => _JudgedBriefingCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class JudgedBriefingCopyWith<$R, $In extends JudgedBriefing, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  CaseResolutionCopyWith<$R, CaseResolution, CaseResolution> get resolution;
  ListCopyWith<
    $R,
    ChecklistItem,
    ChecklistItemCopyWith<$R, ChecklistItem, ChecklistItem>
  >
  get checklist;
  $R call({
    String? id,
    String? subject,
    Verdict? verdict,
    RejectionReason? reason,
    RefusalReason? refusalReason,
    bool? right,
    CaseResolution? resolution,
    List<ChecklistItem>? checklist,
  });
  JudgedBriefingCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _JudgedBriefingCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, JudgedBriefing, $Out>
    implements JudgedBriefingCopyWith<$R, JudgedBriefing, $Out> {
  _JudgedBriefingCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<JudgedBriefing> $mapper =
      JudgedBriefingMapper.ensureInitialized();
  @override
  CaseResolutionCopyWith<$R, CaseResolution, CaseResolution> get resolution =>
      $value.resolution.copyWith.$chain((v) => call(resolution: v));
  @override
  ListCopyWith<
    $R,
    ChecklistItem,
    ChecklistItemCopyWith<$R, ChecklistItem, ChecklistItem>
  >
  get checklist => ListCopyWith(
    $value.checklist,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(checklist: v),
  );
  @override
  $R call({
    String? id,
    String? subject,
    Verdict? verdict,
    Object? reason = $none,
    Object? refusalReason = $none,
    bool? right,
    CaseResolution? resolution,
    List<ChecklistItem>? checklist,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (subject != null) #subject: subject,
      if (verdict != null) #verdict: verdict,
      if (reason != $none) #reason: reason,
      if (refusalReason != $none) #refusalReason: refusalReason,
      if (right != null) #right: right,
      if (resolution != null) #resolution: resolution,
      if (checklist != null) #checklist: checklist,
    }),
  );
  @override
  JudgedBriefing $make(CopyWithData data) => JudgedBriefing(
    id: data.get(#id, or: $value.id),
    subject: data.get(#subject, or: $value.subject),
    verdict: data.get(#verdict, or: $value.verdict),
    reason: data.get(#reason, or: $value.reason),
    refusalReason: data.get(#refusalReason, or: $value.refusalReason),
    right: data.get(#right, or: $value.right),
    resolution: data.get(#resolution, or: $value.resolution),
    checklist: data.get(#checklist, or: $value.checklist),
  );

  @override
  JudgedBriefingCopyWith<$R2, JudgedBriefing, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _JudgedBriefingCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ChecklistItemMapper extends ClassMapperBase<ChecklistItem> {
  ChecklistItemMapper._();

  static ChecklistItemMapper? _instance;
  static ChecklistItemMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ChecklistItemMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'ChecklistItem';

  static String _$text(ChecklistItem v) => v.text;
  static const Field<ChecklistItem, String> _f$text = Field('text', _$text);
  static bool _$passed(ChecklistItem v) => v.passed;
  static const Field<ChecklistItem, bool> _f$passed = Field('passed', _$passed);

  @override
  final MappableFields<ChecklistItem> fields = const {
    #text: _f$text,
    #passed: _f$passed,
  };

  static ChecklistItem _instantiate(DecodingData data) {
    return ChecklistItem(text: data.dec(_f$text), passed: data.dec(_f$passed));
  }

  @override
  final Function instantiate = _instantiate;

  static ChecklistItem fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ChecklistItem>(map);
  }

  static ChecklistItem fromJson(String json) {
    return ensureInitialized().decodeJson<ChecklistItem>(json);
  }
}

mixin ChecklistItemMappable {
  String toJson() {
    return ChecklistItemMapper.ensureInitialized().encodeJson<ChecklistItem>(
      this as ChecklistItem,
    );
  }

  Map<String, dynamic> toMap() {
    return ChecklistItemMapper.ensureInitialized().encodeMap<ChecklistItem>(
      this as ChecklistItem,
    );
  }

  ChecklistItemCopyWith<ChecklistItem, ChecklistItem, ChecklistItem>
  get copyWith => _ChecklistItemCopyWithImpl<ChecklistItem, ChecklistItem>(
    this as ChecklistItem,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return ChecklistItemMapper.ensureInitialized().stringifyValue(
      this as ChecklistItem,
    );
  }

  @override
  bool operator ==(Object other) {
    return ChecklistItemMapper.ensureInitialized().equalsValue(
      this as ChecklistItem,
      other,
    );
  }

  @override
  int get hashCode {
    return ChecklistItemMapper.ensureInitialized().hashValue(
      this as ChecklistItem,
    );
  }
}

extension ChecklistItemValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ChecklistItem, $Out> {
  ChecklistItemCopyWith<$R, ChecklistItem, $Out> get $asChecklistItem =>
      $base.as((v, t, t2) => _ChecklistItemCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ChecklistItemCopyWith<$R, $In extends ChecklistItem, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? text, bool? passed});
  ChecklistItemCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ChecklistItemCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ChecklistItem, $Out>
    implements ChecklistItemCopyWith<$R, ChecklistItem, $Out> {
  _ChecklistItemCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ChecklistItem> $mapper =
      ChecklistItemMapper.ensureInitialized();
  @override
  $R call({String? text, bool? passed}) => $apply(
    FieldCopyWithData({
      if (text != null) #text: text,
      if (passed != null) #passed: passed,
    }),
  );
  @override
  ChecklistItem $make(CopyWithData data) => ChecklistItem(
    text: data.get(#text, or: $value.text),
    passed: data.get(#passed, or: $value.passed),
  );

  @override
  ChecklistItemCopyWith<$R2, ChecklistItem, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ChecklistItemCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class CloseBriefingRequestMapper extends ClassMapperBase<CloseBriefingRequest> {
  CloseBriefingRequestMapper._();

  static CloseBriefingRequestMapper? _instance;
  static CloseBriefingRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = CloseBriefingRequestMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'CloseBriefingRequest';

  static String _$caseId(CloseBriefingRequest v) => v.caseId;
  static const Field<CloseBriefingRequest, String> _f$caseId = Field(
    'caseId',
    _$caseId,
  );

  @override
  final MappableFields<CloseBriefingRequest> fields = const {
    #caseId: _f$caseId,
  };

  static CloseBriefingRequest _instantiate(DecodingData data) {
    return CloseBriefingRequest(data.dec(_f$caseId));
  }

  @override
  final Function instantiate = _instantiate;

  static CloseBriefingRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<CloseBriefingRequest>(map);
  }

  static CloseBriefingRequest fromJson(String json) {
    return ensureInitialized().decodeJson<CloseBriefingRequest>(json);
  }
}

mixin CloseBriefingRequestMappable {
  String toJson() {
    return CloseBriefingRequestMapper.ensureInitialized()
        .encodeJson<CloseBriefingRequest>(this as CloseBriefingRequest);
  }

  Map<String, dynamic> toMap() {
    return CloseBriefingRequestMapper.ensureInitialized()
        .encodeMap<CloseBriefingRequest>(this as CloseBriefingRequest);
  }

  CloseBriefingRequestCopyWith<
    CloseBriefingRequest,
    CloseBriefingRequest,
    CloseBriefingRequest
  >
  get copyWith =>
      _CloseBriefingRequestCopyWithImpl<
        CloseBriefingRequest,
        CloseBriefingRequest
      >(this as CloseBriefingRequest, $identity, $identity);
  @override
  String toString() {
    return CloseBriefingRequestMapper.ensureInitialized().stringifyValue(
      this as CloseBriefingRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return CloseBriefingRequestMapper.ensureInitialized().equalsValue(
      this as CloseBriefingRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return CloseBriefingRequestMapper.ensureInitialized().hashValue(
      this as CloseBriefingRequest,
    );
  }
}

extension CloseBriefingRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, CloseBriefingRequest, $Out> {
  CloseBriefingRequestCopyWith<$R, CloseBriefingRequest, $Out>
  get $asCloseBriefingRequest => $base.as(
    (v, t, t2) => _CloseBriefingRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class CloseBriefingRequestCopyWith<
  $R,
  $In extends CloseBriefingRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? caseId});
  CloseBriefingRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _CloseBriefingRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, CloseBriefingRequest, $Out>
    implements CloseBriefingRequestCopyWith<$R, CloseBriefingRequest, $Out> {
  _CloseBriefingRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<CloseBriefingRequest> $mapper =
      CloseBriefingRequestMapper.ensureInitialized();
  @override
  $R call({String? caseId}) =>
      $apply(FieldCopyWithData({if (caseId != null) #caseId: caseId}));
  @override
  CloseBriefingRequest $make(CopyWithData data) =>
      CloseBriefingRequest(data.get(#caseId, or: $value.caseId));

  @override
  CloseBriefingRequestCopyWith<$R2, CloseBriefingRequest, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _CloseBriefingRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class RoundSettlementMapper extends ClassMapperBase<RoundSettlement> {
  RoundSettlementMapper._();

  static RoundSettlementMapper? _instance;
  static RoundSettlementMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = RoundSettlementMapper._());
      SettledCaseMapper.ensureInitialized();
      OwnCertificatesMapper.ensureInitialized();
      BoughtHintsMapper.ensureInitialized();
      SideTaskViewMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'RoundSettlement';

  static int _$round(RoundSettlement v) => v.round;
  static const Field<RoundSettlement, int> _f$round = Field('round', _$round);
  static String _$topic(RoundSettlement v) => v.topic;
  static const Field<RoundSettlement, String> _f$topic = Field(
    'topic',
    _$topic,
  );
  static int _$points(RoundSettlement v) => v.points;
  static const Field<RoundSettlement, int> _f$points = Field(
    'points',
    _$points,
  );
  static int _$total(RoundSettlement v) => v.total;
  static const Field<RoundSettlement, int> _f$total = Field('total', _$total);
  static int _$rank(RoundSettlement v) => v.rank;
  static const Field<RoundSettlement, int> _f$rank = Field('rank', _$rank);
  static int _$companyCount(RoundSettlement v) => v.companyCount;
  static const Field<RoundSettlement, int> _f$companyCount = Field(
    'companyCount',
    _$companyCount,
  );
  static int _$trustBefore(RoundSettlement v) => v.trustBefore;
  static const Field<RoundSettlement, int> _f$trustBefore = Field(
    'trustBefore',
    _$trustBefore,
  );
  static int _$trustAfter(RoundSettlement v) => v.trustAfter;
  static const Field<RoundSettlement, int> _f$trustAfter = Field(
    'trustAfter',
    _$trustAfter,
  );
  static List<SettledCase> _$cases(RoundSettlement v) => v.cases;
  static const Field<RoundSettlement, List<SettledCase>> _f$cases = Field(
    'cases',
    _$cases,
  );
  static OwnCertificates _$ownCertificates(RoundSettlement v) =>
      v.ownCertificates;
  static const Field<RoundSettlement, OwnCertificates> _f$ownCertificates =
      Field('ownCertificates', _$ownCertificates);
  static BoughtHints? _$hints(RoundSettlement v) => v.hints;
  static const Field<RoundSettlement, BoughtHints> _f$hints = Field(
    'hints',
    _$hints,
    opt: true,
  );
  static SideTaskView? _$sideTask(RoundSettlement v) => v.sideTask;
  static const Field<RoundSettlement, SideTaskView> _f$sideTask = Field(
    'sideTask',
    _$sideTask,
    opt: true,
  );

  @override
  final MappableFields<RoundSettlement> fields = const {
    #round: _f$round,
    #topic: _f$topic,
    #points: _f$points,
    #total: _f$total,
    #rank: _f$rank,
    #companyCount: _f$companyCount,
    #trustBefore: _f$trustBefore,
    #trustAfter: _f$trustAfter,
    #cases: _f$cases,
    #ownCertificates: _f$ownCertificates,
    #hints: _f$hints,
    #sideTask: _f$sideTask,
  };

  static RoundSettlement _instantiate(DecodingData data) {
    return RoundSettlement(
      round: data.dec(_f$round),
      topic: data.dec(_f$topic),
      points: data.dec(_f$points),
      total: data.dec(_f$total),
      rank: data.dec(_f$rank),
      companyCount: data.dec(_f$companyCount),
      trustBefore: data.dec(_f$trustBefore),
      trustAfter: data.dec(_f$trustAfter),
      cases: data.dec(_f$cases),
      ownCertificates: data.dec(_f$ownCertificates),
      hints: data.dec(_f$hints),
      sideTask: data.dec(_f$sideTask),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static RoundSettlement fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<RoundSettlement>(map);
  }

  static RoundSettlement fromJson(String json) {
    return ensureInitialized().decodeJson<RoundSettlement>(json);
  }
}

mixin RoundSettlementMappable {
  String toJson() {
    return RoundSettlementMapper.ensureInitialized()
        .encodeJson<RoundSettlement>(this as RoundSettlement);
  }

  Map<String, dynamic> toMap() {
    return RoundSettlementMapper.ensureInitialized().encodeMap<RoundSettlement>(
      this as RoundSettlement,
    );
  }

  RoundSettlementCopyWith<RoundSettlement, RoundSettlement, RoundSettlement>
  get copyWith =>
      _RoundSettlementCopyWithImpl<RoundSettlement, RoundSettlement>(
        this as RoundSettlement,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return RoundSettlementMapper.ensureInitialized().stringifyValue(
      this as RoundSettlement,
    );
  }

  @override
  bool operator ==(Object other) {
    return RoundSettlementMapper.ensureInitialized().equalsValue(
      this as RoundSettlement,
      other,
    );
  }

  @override
  int get hashCode {
    return RoundSettlementMapper.ensureInitialized().hashValue(
      this as RoundSettlement,
    );
  }
}

extension RoundSettlementValueCopy<$R, $Out>
    on ObjectCopyWith<$R, RoundSettlement, $Out> {
  RoundSettlementCopyWith<$R, RoundSettlement, $Out> get $asRoundSettlement =>
      $base.as((v, t, t2) => _RoundSettlementCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class RoundSettlementCopyWith<$R, $In extends RoundSettlement, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    SettledCase,
    SettledCaseCopyWith<$R, SettledCase, SettledCase>
  >
  get cases;
  OwnCertificatesCopyWith<$R, OwnCertificates, OwnCertificates>
  get ownCertificates;
  BoughtHintsCopyWith<$R, BoughtHints, BoughtHints>? get hints;
  SideTaskViewCopyWith<$R, SideTaskView, SideTaskView>? get sideTask;
  $R call({
    int? round,
    String? topic,
    int? points,
    int? total,
    int? rank,
    int? companyCount,
    int? trustBefore,
    int? trustAfter,
    List<SettledCase>? cases,
    OwnCertificates? ownCertificates,
    BoughtHints? hints,
    SideTaskView? sideTask,
  });
  RoundSettlementCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _RoundSettlementCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, RoundSettlement, $Out>
    implements RoundSettlementCopyWith<$R, RoundSettlement, $Out> {
  _RoundSettlementCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<RoundSettlement> $mapper =
      RoundSettlementMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    SettledCase,
    SettledCaseCopyWith<$R, SettledCase, SettledCase>
  >
  get cases => ListCopyWith(
    $value.cases,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(cases: v),
  );
  @override
  OwnCertificatesCopyWith<$R, OwnCertificates, OwnCertificates>
  get ownCertificates =>
      $value.ownCertificates.copyWith.$chain((v) => call(ownCertificates: v));
  @override
  BoughtHintsCopyWith<$R, BoughtHints, BoughtHints>? get hints =>
      $value.hints?.copyWith.$chain((v) => call(hints: v));
  @override
  SideTaskViewCopyWith<$R, SideTaskView, SideTaskView>? get sideTask =>
      $value.sideTask?.copyWith.$chain((v) => call(sideTask: v));
  @override
  $R call({
    int? round,
    String? topic,
    int? points,
    int? total,
    int? rank,
    int? companyCount,
    int? trustBefore,
    int? trustAfter,
    List<SettledCase>? cases,
    OwnCertificates? ownCertificates,
    Object? hints = $none,
    Object? sideTask = $none,
  }) => $apply(
    FieldCopyWithData({
      if (round != null) #round: round,
      if (topic != null) #topic: topic,
      if (points != null) #points: points,
      if (total != null) #total: total,
      if (rank != null) #rank: rank,
      if (companyCount != null) #companyCount: companyCount,
      if (trustBefore != null) #trustBefore: trustBefore,
      if (trustAfter != null) #trustAfter: trustAfter,
      if (cases != null) #cases: cases,
      if (ownCertificates != null) #ownCertificates: ownCertificates,
      if (hints != $none) #hints: hints,
      if (sideTask != $none) #sideTask: sideTask,
    }),
  );
  @override
  RoundSettlement $make(CopyWithData data) => RoundSettlement(
    round: data.get(#round, or: $value.round),
    topic: data.get(#topic, or: $value.topic),
    points: data.get(#points, or: $value.points),
    total: data.get(#total, or: $value.total),
    rank: data.get(#rank, or: $value.rank),
    companyCount: data.get(#companyCount, or: $value.companyCount),
    trustBefore: data.get(#trustBefore, or: $value.trustBefore),
    trustAfter: data.get(#trustAfter, or: $value.trustAfter),
    cases: data.get(#cases, or: $value.cases),
    ownCertificates: data.get(#ownCertificates, or: $value.ownCertificates),
    hints: data.get(#hints, or: $value.hints),
    sideTask: data.get(#sideTask, or: $value.sideTask),
  );

  @override
  RoundSettlementCopyWith<$R2, RoundSettlement, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _RoundSettlementCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class SettledCaseMapper extends ClassMapperBase<SettledCase> {
  SettledCaseMapper._();

  static SettledCaseMapper? _instance;
  static SettledCaseMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SettledCaseMapper._());
      DeskMapper.ensureInitialized();
      VerdictMapper.ensureInitialized();
      RejectionReasonMapper.ensureInitialized();
      RefusalReasonMapper.ensureInitialized();
      CaseResolutionMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'SettledCase';

  static String _$id(SettledCase v) => v.id;
  static const Field<SettledCase, String> _f$id = Field('id', _$id);
  static Desk _$desk(SettledCase v) => v.desk;
  static const Field<SettledCase, Desk> _f$desk = Field('desk', _$desk);
  static bool _$briefing(SettledCase v) => v.briefing;
  static const Field<SettledCase, bool> _f$briefing = Field(
    'briefing',
    _$briefing,
  );
  static bool _$complaint(SettledCase v) => v.complaint;
  static const Field<SettledCase, bool> _f$complaint = Field(
    'complaint',
    _$complaint,
  );
  static bool _$notice(SettledCase v) => v.notice;
  static const Field<SettledCase, bool> _f$notice = Field(
    'notice',
    _$notice,
    opt: true,
    def: false,
  );
  static String _$subject(SettledCase v) => v.subject;
  static const Field<SettledCase, String> _f$subject = Field(
    'subject',
    _$subject,
  );
  static Verdict _$verdict(SettledCase v) => v.verdict;
  static const Field<SettledCase, Verdict> _f$verdict = Field(
    'verdict',
    _$verdict,
  );
  static RejectionReason? _$reason(SettledCase v) => v.reason;
  static const Field<SettledCase, RejectionReason> _f$reason = Field(
    'reason',
    _$reason,
  );
  static RefusalReason? _$refusalReason(SettledCase v) => v.refusalReason;
  static const Field<SettledCase, RefusalReason> _f$refusalReason = Field(
    'refusalReason',
    _$refusalReason,
    opt: true,
  );
  static bool _$right(SettledCase v) => v.right;
  static const Field<SettledCase, bool> _f$right = Field('right', _$right);
  static int _$points(SettledCase v) => v.points;
  static const Field<SettledCase, int> _f$points = Field('points', _$points);
  static int _$damage(SettledCase v) => v.damage;
  static const Field<SettledCase, int> _f$damage = Field('damage', _$damage);
  static CaseResolution _$resolution(SettledCase v) => v.resolution;
  static const Field<SettledCase, CaseResolution> _f$resolution = Field(
    'resolution',
    _$resolution,
  );

  @override
  final MappableFields<SettledCase> fields = const {
    #id: _f$id,
    #desk: _f$desk,
    #briefing: _f$briefing,
    #complaint: _f$complaint,
    #notice: _f$notice,
    #subject: _f$subject,
    #verdict: _f$verdict,
    #reason: _f$reason,
    #refusalReason: _f$refusalReason,
    #right: _f$right,
    #points: _f$points,
    #damage: _f$damage,
    #resolution: _f$resolution,
  };

  static SettledCase _instantiate(DecodingData data) {
    return SettledCase(
      id: data.dec(_f$id),
      desk: data.dec(_f$desk),
      briefing: data.dec(_f$briefing),
      complaint: data.dec(_f$complaint),
      notice: data.dec(_f$notice),
      subject: data.dec(_f$subject),
      verdict: data.dec(_f$verdict),
      reason: data.dec(_f$reason),
      refusalReason: data.dec(_f$refusalReason),
      right: data.dec(_f$right),
      points: data.dec(_f$points),
      damage: data.dec(_f$damage),
      resolution: data.dec(_f$resolution),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static SettledCase fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SettledCase>(map);
  }

  static SettledCase fromJson(String json) {
    return ensureInitialized().decodeJson<SettledCase>(json);
  }
}

mixin SettledCaseMappable {
  String toJson() {
    return SettledCaseMapper.ensureInitialized().encodeJson<SettledCase>(
      this as SettledCase,
    );
  }

  Map<String, dynamic> toMap() {
    return SettledCaseMapper.ensureInitialized().encodeMap<SettledCase>(
      this as SettledCase,
    );
  }

  SettledCaseCopyWith<SettledCase, SettledCase, SettledCase> get copyWith =>
      _SettledCaseCopyWithImpl<SettledCase, SettledCase>(
        this as SettledCase,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return SettledCaseMapper.ensureInitialized().stringifyValue(
      this as SettledCase,
    );
  }

  @override
  bool operator ==(Object other) {
    return SettledCaseMapper.ensureInitialized().equalsValue(
      this as SettledCase,
      other,
    );
  }

  @override
  int get hashCode {
    return SettledCaseMapper.ensureInitialized().hashValue(this as SettledCase);
  }
}

extension SettledCaseValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SettledCase, $Out> {
  SettledCaseCopyWith<$R, SettledCase, $Out> get $asSettledCase =>
      $base.as((v, t, t2) => _SettledCaseCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class SettledCaseCopyWith<$R, $In extends SettledCase, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  CaseResolutionCopyWith<$R, CaseResolution, CaseResolution> get resolution;
  $R call({
    String? id,
    Desk? desk,
    bool? briefing,
    bool? complaint,
    bool? notice,
    String? subject,
    Verdict? verdict,
    RejectionReason? reason,
    RefusalReason? refusalReason,
    bool? right,
    int? points,
    int? damage,
    CaseResolution? resolution,
  });
  SettledCaseCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _SettledCaseCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SettledCase, $Out>
    implements SettledCaseCopyWith<$R, SettledCase, $Out> {
  _SettledCaseCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SettledCase> $mapper =
      SettledCaseMapper.ensureInitialized();
  @override
  CaseResolutionCopyWith<$R, CaseResolution, CaseResolution> get resolution =>
      $value.resolution.copyWith.$chain((v) => call(resolution: v));
  @override
  $R call({
    String? id,
    Desk? desk,
    bool? briefing,
    bool? complaint,
    bool? notice,
    String? subject,
    Verdict? verdict,
    Object? reason = $none,
    Object? refusalReason = $none,
    bool? right,
    int? points,
    int? damage,
    CaseResolution? resolution,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (desk != null) #desk: desk,
      if (briefing != null) #briefing: briefing,
      if (complaint != null) #complaint: complaint,
      if (notice != null) #notice: notice,
      if (subject != null) #subject: subject,
      if (verdict != null) #verdict: verdict,
      if (reason != $none) #reason: reason,
      if (refusalReason != $none) #refusalReason: refusalReason,
      if (right != null) #right: right,
      if (points != null) #points: points,
      if (damage != null) #damage: damage,
      if (resolution != null) #resolution: resolution,
    }),
  );
  @override
  SettledCase $make(CopyWithData data) => SettledCase(
    id: data.get(#id, or: $value.id),
    desk: data.get(#desk, or: $value.desk),
    briefing: data.get(#briefing, or: $value.briefing),
    complaint: data.get(#complaint, or: $value.complaint),
    notice: data.get(#notice, or: $value.notice),
    subject: data.get(#subject, or: $value.subject),
    verdict: data.get(#verdict, or: $value.verdict),
    reason: data.get(#reason, or: $value.reason),
    refusalReason: data.get(#refusalReason, or: $value.refusalReason),
    right: data.get(#right, or: $value.right),
    points: data.get(#points, or: $value.points),
    damage: data.get(#damage, or: $value.damage),
    resolution: data.get(#resolution, or: $value.resolution),
  );

  @override
  SettledCaseCopyWith<$R2, SettledCase, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _SettledCaseCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class OwnCertificatesMapper extends ClassMapperBase<OwnCertificates> {
  OwnCertificatesMapper._();

  static OwnCertificatesMapper? _instance;
  static OwnCertificatesMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = OwnCertificatesMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'OwnCertificates';

  static int _$trusted(OwnCertificates v) => v.trusted;
  static const Field<OwnCertificates, int> _f$trusted = Field(
    'trusted',
    _$trusted,
  );
  static int _$rejected(OwnCertificates v) => v.rejected;
  static const Field<OwnCertificates, int> _f$rejected = Field(
    'rejected',
    _$rejected,
  );

  @override
  final MappableFields<OwnCertificates> fields = const {
    #trusted: _f$trusted,
    #rejected: _f$rejected,
  };

  static OwnCertificates _instantiate(DecodingData data) {
    return OwnCertificates(
      trusted: data.dec(_f$trusted),
      rejected: data.dec(_f$rejected),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static OwnCertificates fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<OwnCertificates>(map);
  }

  static OwnCertificates fromJson(String json) {
    return ensureInitialized().decodeJson<OwnCertificates>(json);
  }
}

mixin OwnCertificatesMappable {
  String toJson() {
    return OwnCertificatesMapper.ensureInitialized()
        .encodeJson<OwnCertificates>(this as OwnCertificates);
  }

  Map<String, dynamic> toMap() {
    return OwnCertificatesMapper.ensureInitialized().encodeMap<OwnCertificates>(
      this as OwnCertificates,
    );
  }

  OwnCertificatesCopyWith<OwnCertificates, OwnCertificates, OwnCertificates>
  get copyWith =>
      _OwnCertificatesCopyWithImpl<OwnCertificates, OwnCertificates>(
        this as OwnCertificates,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return OwnCertificatesMapper.ensureInitialized().stringifyValue(
      this as OwnCertificates,
    );
  }

  @override
  bool operator ==(Object other) {
    return OwnCertificatesMapper.ensureInitialized().equalsValue(
      this as OwnCertificates,
      other,
    );
  }

  @override
  int get hashCode {
    return OwnCertificatesMapper.ensureInitialized().hashValue(
      this as OwnCertificates,
    );
  }
}

extension OwnCertificatesValueCopy<$R, $Out>
    on ObjectCopyWith<$R, OwnCertificates, $Out> {
  OwnCertificatesCopyWith<$R, OwnCertificates, $Out> get $asOwnCertificates =>
      $base.as((v, t, t2) => _OwnCertificatesCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class OwnCertificatesCopyWith<$R, $In extends OwnCertificates, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({int? trusted, int? rejected});
  OwnCertificatesCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _OwnCertificatesCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, OwnCertificates, $Out>
    implements OwnCertificatesCopyWith<$R, OwnCertificates, $Out> {
  _OwnCertificatesCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<OwnCertificates> $mapper =
      OwnCertificatesMapper.ensureInitialized();
  @override
  $R call({int? trusted, int? rejected}) => $apply(
    FieldCopyWithData({
      if (trusted != null) #trusted: trusted,
      if (rejected != null) #rejected: rejected,
    }),
  );
  @override
  OwnCertificates $make(CopyWithData data) => OwnCertificates(
    trusted: data.get(#trusted, or: $value.trusted),
    rejected: data.get(#rejected, or: $value.rejected),
  );

  @override
  OwnCertificatesCopyWith<$R2, OwnCertificates, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _OwnCertificatesCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class BoughtHintsMapper extends ClassMapperBase<BoughtHints> {
  BoughtHintsMapper._();

  static BoughtHintsMapper? _instance;
  static BoughtHintsMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = BoughtHintsMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'BoughtHints';

  static int _$count(BoughtHints v) => v.count;
  static const Field<BoughtHints, int> _f$count = Field('count', _$count);
  static int _$points(BoughtHints v) => v.points;
  static const Field<BoughtHints, int> _f$points = Field('points', _$points);

  @override
  final MappableFields<BoughtHints> fields = const {
    #count: _f$count,
    #points: _f$points,
  };

  static BoughtHints _instantiate(DecodingData data) {
    return BoughtHints(count: data.dec(_f$count), points: data.dec(_f$points));
  }

  @override
  final Function instantiate = _instantiate;

  static BoughtHints fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<BoughtHints>(map);
  }

  static BoughtHints fromJson(String json) {
    return ensureInitialized().decodeJson<BoughtHints>(json);
  }
}

mixin BoughtHintsMappable {
  String toJson() {
    return BoughtHintsMapper.ensureInitialized().encodeJson<BoughtHints>(
      this as BoughtHints,
    );
  }

  Map<String, dynamic> toMap() {
    return BoughtHintsMapper.ensureInitialized().encodeMap<BoughtHints>(
      this as BoughtHints,
    );
  }

  BoughtHintsCopyWith<BoughtHints, BoughtHints, BoughtHints> get copyWith =>
      _BoughtHintsCopyWithImpl<BoughtHints, BoughtHints>(
        this as BoughtHints,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return BoughtHintsMapper.ensureInitialized().stringifyValue(
      this as BoughtHints,
    );
  }

  @override
  bool operator ==(Object other) {
    return BoughtHintsMapper.ensureInitialized().equalsValue(
      this as BoughtHints,
      other,
    );
  }

  @override
  int get hashCode {
    return BoughtHintsMapper.ensureInitialized().hashValue(this as BoughtHints);
  }
}

extension BoughtHintsValueCopy<$R, $Out>
    on ObjectCopyWith<$R, BoughtHints, $Out> {
  BoughtHintsCopyWith<$R, BoughtHints, $Out> get $asBoughtHints =>
      $base.as((v, t, t2) => _BoughtHintsCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class BoughtHintsCopyWith<$R, $In extends BoughtHints, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({int? count, int? points});
  BoughtHintsCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _BoughtHintsCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, BoughtHints, $Out>
    implements BoughtHintsCopyWith<$R, BoughtHints, $Out> {
  _BoughtHintsCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<BoughtHints> $mapper =
      BoughtHintsMapper.ensureInitialized();
  @override
  $R call({int? count, int? points}) => $apply(
    FieldCopyWithData({
      if (count != null) #count: count,
      if (points != null) #points: points,
    }),
  );
  @override
  BoughtHints $make(CopyWithData data) => BoughtHints(
    count: data.get(#count, or: $value.count),
    points: data.get(#points, or: $value.points),
  );

  @override
  BoughtHintsCopyWith<$R2, BoughtHints, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _BoughtHintsCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class SettlementsViewMapper extends ClassMapperBase<SettlementsView> {
  SettlementsViewMapper._();

  static SettlementsViewMapper? _instance;
  static SettlementsViewMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SettlementsViewMapper._());
      RoundSettlementMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'SettlementsView';

  static List<RoundSettlement> _$rounds(SettlementsView v) => v.rounds;
  static const Field<SettlementsView, List<RoundSettlement>> _f$rounds = Field(
    'rounds',
    _$rounds,
  );

  @override
  final MappableFields<SettlementsView> fields = const {#rounds: _f$rounds};

  static SettlementsView _instantiate(DecodingData data) {
    return SettlementsView(rounds: data.dec(_f$rounds));
  }

  @override
  final Function instantiate = _instantiate;

  static SettlementsView fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SettlementsView>(map);
  }

  static SettlementsView fromJson(String json) {
    return ensureInitialized().decodeJson<SettlementsView>(json);
  }
}

mixin SettlementsViewMappable {
  String toJson() {
    return SettlementsViewMapper.ensureInitialized()
        .encodeJson<SettlementsView>(this as SettlementsView);
  }

  Map<String, dynamic> toMap() {
    return SettlementsViewMapper.ensureInitialized().encodeMap<SettlementsView>(
      this as SettlementsView,
    );
  }

  SettlementsViewCopyWith<SettlementsView, SettlementsView, SettlementsView>
  get copyWith =>
      _SettlementsViewCopyWithImpl<SettlementsView, SettlementsView>(
        this as SettlementsView,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return SettlementsViewMapper.ensureInitialized().stringifyValue(
      this as SettlementsView,
    );
  }

  @override
  bool operator ==(Object other) {
    return SettlementsViewMapper.ensureInitialized().equalsValue(
      this as SettlementsView,
      other,
    );
  }

  @override
  int get hashCode {
    return SettlementsViewMapper.ensureInitialized().hashValue(
      this as SettlementsView,
    );
  }
}

extension SettlementsViewValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SettlementsView, $Out> {
  SettlementsViewCopyWith<$R, SettlementsView, $Out> get $asSettlementsView =>
      $base.as((v, t, t2) => _SettlementsViewCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class SettlementsViewCopyWith<$R, $In extends SettlementsView, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    RoundSettlement,
    RoundSettlementCopyWith<$R, RoundSettlement, RoundSettlement>
  >
  get rounds;
  $R call({List<RoundSettlement>? rounds});
  SettlementsViewCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _SettlementsViewCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SettlementsView, $Out>
    implements SettlementsViewCopyWith<$R, SettlementsView, $Out> {
  _SettlementsViewCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SettlementsView> $mapper =
      SettlementsViewMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    RoundSettlement,
    RoundSettlementCopyWith<$R, RoundSettlement, RoundSettlement>
  >
  get rounds => ListCopyWith(
    $value.rounds,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(rounds: v),
  );
  @override
  $R call({List<RoundSettlement>? rounds}) =>
      $apply(FieldCopyWithData({if (rounds != null) #rounds: rounds}));
  @override
  SettlementsView $make(CopyWithData data) =>
      SettlementsView(rounds: data.get(#rounds, or: $value.rounds));

  @override
  SettlementsViewCopyWith<$R2, SettlementsView, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _SettlementsViewCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class RankedCompanyMapper extends ClassMapperBase<RankedCompany> {
  RankedCompanyMapper._();

  static RankedCompanyMapper? _instance;
  static RankedCompanyMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = RankedCompanyMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'RankedCompany';

  static int _$rank(RankedCompany v) => v.rank;
  static const Field<RankedCompany, int> _f$rank = Field('rank', _$rank);
  static String _$name(RankedCompany v) => v.name;
  static const Field<RankedCompany, String> _f$name = Field('name', _$name);
  static int _$points(RankedCompany v) => v.points;
  static const Field<RankedCompany, int> _f$points = Field('points', _$points);
  static int? _$previousRank(RankedCompany v) => v.previousRank;
  static const Field<RankedCompany, int> _f$previousRank = Field(
    'previousRank',
    _$previousRank,
  );

  @override
  final MappableFields<RankedCompany> fields = const {
    #rank: _f$rank,
    #name: _f$name,
    #points: _f$points,
    #previousRank: _f$previousRank,
  };

  static RankedCompany _instantiate(DecodingData data) {
    return RankedCompany(
      rank: data.dec(_f$rank),
      name: data.dec(_f$name),
      points: data.dec(_f$points),
      previousRank: data.dec(_f$previousRank),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static RankedCompany fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<RankedCompany>(map);
  }

  static RankedCompany fromJson(String json) {
    return ensureInitialized().decodeJson<RankedCompany>(json);
  }
}

mixin RankedCompanyMappable {
  String toJson() {
    return RankedCompanyMapper.ensureInitialized().encodeJson<RankedCompany>(
      this as RankedCompany,
    );
  }

  Map<String, dynamic> toMap() {
    return RankedCompanyMapper.ensureInitialized().encodeMap<RankedCompany>(
      this as RankedCompany,
    );
  }

  RankedCompanyCopyWith<RankedCompany, RankedCompany, RankedCompany>
  get copyWith => _RankedCompanyCopyWithImpl<RankedCompany, RankedCompany>(
    this as RankedCompany,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return RankedCompanyMapper.ensureInitialized().stringifyValue(
      this as RankedCompany,
    );
  }

  @override
  bool operator ==(Object other) {
    return RankedCompanyMapper.ensureInitialized().equalsValue(
      this as RankedCompany,
      other,
    );
  }

  @override
  int get hashCode {
    return RankedCompanyMapper.ensureInitialized().hashValue(
      this as RankedCompany,
    );
  }
}

extension RankedCompanyValueCopy<$R, $Out>
    on ObjectCopyWith<$R, RankedCompany, $Out> {
  RankedCompanyCopyWith<$R, RankedCompany, $Out> get $asRankedCompany =>
      $base.as((v, t, t2) => _RankedCompanyCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class RankedCompanyCopyWith<$R, $In extends RankedCompany, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({int? rank, String? name, int? points, int? previousRank});
  RankedCompanyCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _RankedCompanyCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, RankedCompany, $Out>
    implements RankedCompanyCopyWith<$R, RankedCompany, $Out> {
  _RankedCompanyCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<RankedCompany> $mapper =
      RankedCompanyMapper.ensureInitialized();
  @override
  $R call({
    int? rank,
    String? name,
    int? points,
    Object? previousRank = $none,
  }) => $apply(
    FieldCopyWithData({
      if (rank != null) #rank: rank,
      if (name != null) #name: name,
      if (points != null) #points: points,
      if (previousRank != $none) #previousRank: previousRank,
    }),
  );
  @override
  RankedCompany $make(CopyWithData data) => RankedCompany(
    rank: data.get(#rank, or: $value.rank),
    name: data.get(#name, or: $value.name),
    points: data.get(#points, or: $value.points),
    previousRank: data.get(#previousRank, or: $value.previousRank),
  );

  @override
  RankedCompanyCopyWith<$R2, RankedCompany, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _RankedCompanyCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class FinalStandingsMapper extends ClassMapperBase<FinalStandings> {
  FinalStandingsMapper._();

  static FinalStandingsMapper? _instance;
  static FinalStandingsMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = FinalStandingsMapper._());
      ClassResultMapper.ensureInitialized();
      RankedCompanyMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'FinalStandings';

  static ClassResult _$result(FinalStandings v) => v.result;
  static const Field<FinalStandings, ClassResult> _f$result = Field(
    'result',
    _$result,
  );
  static int _$trust(FinalStandings v) => v.trust;
  static const Field<FinalStandings, int> _f$trust = Field('trust', _$trust);
  static List<RankedCompany> _$ranking(FinalStandings v) => v.ranking;
  static const Field<FinalStandings, List<RankedCompany>> _f$ranking = Field(
    'ranking',
    _$ranking,
  );

  @override
  final MappableFields<FinalStandings> fields = const {
    #result: _f$result,
    #trust: _f$trust,
    #ranking: _f$ranking,
  };

  static FinalStandings _instantiate(DecodingData data) {
    return FinalStandings(
      result: data.dec(_f$result),
      trust: data.dec(_f$trust),
      ranking: data.dec(_f$ranking),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static FinalStandings fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<FinalStandings>(map);
  }

  static FinalStandings fromJson(String json) {
    return ensureInitialized().decodeJson<FinalStandings>(json);
  }
}

mixin FinalStandingsMappable {
  String toJson() {
    return FinalStandingsMapper.ensureInitialized().encodeJson<FinalStandings>(
      this as FinalStandings,
    );
  }

  Map<String, dynamic> toMap() {
    return FinalStandingsMapper.ensureInitialized().encodeMap<FinalStandings>(
      this as FinalStandings,
    );
  }

  FinalStandingsCopyWith<FinalStandings, FinalStandings, FinalStandings>
  get copyWith => _FinalStandingsCopyWithImpl<FinalStandings, FinalStandings>(
    this as FinalStandings,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return FinalStandingsMapper.ensureInitialized().stringifyValue(
      this as FinalStandings,
    );
  }

  @override
  bool operator ==(Object other) {
    return FinalStandingsMapper.ensureInitialized().equalsValue(
      this as FinalStandings,
      other,
    );
  }

  @override
  int get hashCode {
    return FinalStandingsMapper.ensureInitialized().hashValue(
      this as FinalStandings,
    );
  }
}

extension FinalStandingsValueCopy<$R, $Out>
    on ObjectCopyWith<$R, FinalStandings, $Out> {
  FinalStandingsCopyWith<$R, FinalStandings, $Out> get $asFinalStandings =>
      $base.as((v, t, t2) => _FinalStandingsCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class FinalStandingsCopyWith<$R, $In extends FinalStandings, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    RankedCompany,
    RankedCompanyCopyWith<$R, RankedCompany, RankedCompany>
  >
  get ranking;
  $R call({ClassResult? result, int? trust, List<RankedCompany>? ranking});
  FinalStandingsCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _FinalStandingsCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, FinalStandings, $Out>
    implements FinalStandingsCopyWith<$R, FinalStandings, $Out> {
  _FinalStandingsCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<FinalStandings> $mapper =
      FinalStandingsMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    RankedCompany,
    RankedCompanyCopyWith<$R, RankedCompany, RankedCompany>
  >
  get ranking => ListCopyWith(
    $value.ranking,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(ranking: v),
  );
  @override
  $R call({ClassResult? result, int? trust, List<RankedCompany>? ranking}) =>
      $apply(
        FieldCopyWithData({
          if (result != null) #result: result,
          if (trust != null) #trust: trust,
          if (ranking != null) #ranking: ranking,
        }),
      );
  @override
  FinalStandings $make(CopyWithData data) => FinalStandings(
    result: data.get(#result, or: $value.result),
    trust: data.get(#trust, or: $value.trust),
    ranking: data.get(#ranking, or: $value.ranking),
  );

  @override
  FinalStandingsCopyWith<$R2, FinalStandings, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _FinalStandingsCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

