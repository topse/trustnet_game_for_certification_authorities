// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'directory.dart';

class DirectoryViewMapper extends ClassMapperBase<DirectoryView> {
  DirectoryViewMapper._();

  static DirectoryViewMapper? _instance;
  static DirectoryViewMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DirectoryViewMapper._());
      CertificateDetailsMapper.ensureInitialized();
      DirectoryEntryMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'DirectoryView';

  static CertificateDetails _$root(DirectoryView v) => v.root;
  static const Field<DirectoryView, CertificateDetails> _f$root = Field(
    'root',
    _$root,
  );
  static List<DirectoryEntry> _$companies(DirectoryView v) => v.companies;
  static const Field<DirectoryView, List<DirectoryEntry>> _f$companies = Field(
    'companies',
    _$companies,
  );

  @override
  final MappableFields<DirectoryView> fields = const {
    #root: _f$root,
    #companies: _f$companies,
  };

  static DirectoryView _instantiate(DecodingData data) {
    return DirectoryView(
      root: data.dec(_f$root),
      companies: data.dec(_f$companies),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static DirectoryView fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DirectoryView>(map);
  }

  static DirectoryView fromJson(String json) {
    return ensureInitialized().decodeJson<DirectoryView>(json);
  }
}

mixin DirectoryViewMappable {
  String toJson() {
    return DirectoryViewMapper.ensureInitialized().encodeJson<DirectoryView>(
      this as DirectoryView,
    );
  }

  Map<String, dynamic> toMap() {
    return DirectoryViewMapper.ensureInitialized().encodeMap<DirectoryView>(
      this as DirectoryView,
    );
  }

  DirectoryViewCopyWith<DirectoryView, DirectoryView, DirectoryView>
  get copyWith => _DirectoryViewCopyWithImpl<DirectoryView, DirectoryView>(
    this as DirectoryView,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return DirectoryViewMapper.ensureInitialized().stringifyValue(
      this as DirectoryView,
    );
  }

  @override
  bool operator ==(Object other) {
    return DirectoryViewMapper.ensureInitialized().equalsValue(
      this as DirectoryView,
      other,
    );
  }

  @override
  int get hashCode {
    return DirectoryViewMapper.ensureInitialized().hashValue(
      this as DirectoryView,
    );
  }
}

extension DirectoryViewValueCopy<$R, $Out>
    on ObjectCopyWith<$R, DirectoryView, $Out> {
  DirectoryViewCopyWith<$R, DirectoryView, $Out> get $asDirectoryView =>
      $base.as((v, t, t2) => _DirectoryViewCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class DirectoryViewCopyWith<$R, $In extends DirectoryView, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  get root;
  ListCopyWith<
    $R,
    DirectoryEntry,
    DirectoryEntryCopyWith<$R, DirectoryEntry, DirectoryEntry>
  >
  get companies;
  $R call({CertificateDetails? root, List<DirectoryEntry>? companies});
  DirectoryViewCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _DirectoryViewCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DirectoryView, $Out>
    implements DirectoryViewCopyWith<$R, DirectoryView, $Out> {
  _DirectoryViewCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DirectoryView> $mapper =
      DirectoryViewMapper.ensureInitialized();
  @override
  CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  get root => $value.root.copyWith.$chain((v) => call(root: v));
  @override
  ListCopyWith<
    $R,
    DirectoryEntry,
    DirectoryEntryCopyWith<$R, DirectoryEntry, DirectoryEntry>
  >
  get companies => ListCopyWith(
    $value.companies,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(companies: v),
  );
  @override
  $R call({CertificateDetails? root, List<DirectoryEntry>? companies}) =>
      $apply(
        FieldCopyWithData({
          if (root != null) #root: root,
          if (companies != null) #companies: companies,
        }),
      );
  @override
  DirectoryView $make(CopyWithData data) => DirectoryView(
    root: data.get(#root, or: $value.root),
    companies: data.get(#companies, or: $value.companies),
  );

  @override
  DirectoryViewCopyWith<$R2, DirectoryView, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DirectoryViewCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class DirectoryEntryMapper extends ClassMapperBase<DirectoryEntry> {
  DirectoryEntryMapper._();

  static DirectoryEntryMapper? _instance;
  static DirectoryEntryMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DirectoryEntryMapper._());
      CertificateDetailsMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'DirectoryEntry';

  static String _$name(DirectoryEntry v) => v.name;
  static const Field<DirectoryEntry, String> _f$name = Field('name', _$name);
  static String _$namespace(DirectoryEntry v) => v.namespace;
  static const Field<DirectoryEntry, String> _f$namespace = Field(
    'namespace',
    _$namespace,
  );
  static CertificateDetails _$certificate(DirectoryEntry v) => v.certificate;
  static const Field<DirectoryEntry, CertificateDetails> _f$certificate = Field(
    'certificate',
    _$certificate,
  );
  static bool _$own(DirectoryEntry v) => v.own;
  static const Field<DirectoryEntry, bool> _f$own = Field('own', _$own);

  @override
  final MappableFields<DirectoryEntry> fields = const {
    #name: _f$name,
    #namespace: _f$namespace,
    #certificate: _f$certificate,
    #own: _f$own,
  };

  static DirectoryEntry _instantiate(DecodingData data) {
    return DirectoryEntry(
      name: data.dec(_f$name),
      namespace: data.dec(_f$namespace),
      certificate: data.dec(_f$certificate),
      own: data.dec(_f$own),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static DirectoryEntry fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DirectoryEntry>(map);
  }

  static DirectoryEntry fromJson(String json) {
    return ensureInitialized().decodeJson<DirectoryEntry>(json);
  }
}

mixin DirectoryEntryMappable {
  String toJson() {
    return DirectoryEntryMapper.ensureInitialized().encodeJson<DirectoryEntry>(
      this as DirectoryEntry,
    );
  }

  Map<String, dynamic> toMap() {
    return DirectoryEntryMapper.ensureInitialized().encodeMap<DirectoryEntry>(
      this as DirectoryEntry,
    );
  }

  DirectoryEntryCopyWith<DirectoryEntry, DirectoryEntry, DirectoryEntry>
  get copyWith => _DirectoryEntryCopyWithImpl<DirectoryEntry, DirectoryEntry>(
    this as DirectoryEntry,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return DirectoryEntryMapper.ensureInitialized().stringifyValue(
      this as DirectoryEntry,
    );
  }

  @override
  bool operator ==(Object other) {
    return DirectoryEntryMapper.ensureInitialized().equalsValue(
      this as DirectoryEntry,
      other,
    );
  }

  @override
  int get hashCode {
    return DirectoryEntryMapper.ensureInitialized().hashValue(
      this as DirectoryEntry,
    );
  }
}

extension DirectoryEntryValueCopy<$R, $Out>
    on ObjectCopyWith<$R, DirectoryEntry, $Out> {
  DirectoryEntryCopyWith<$R, DirectoryEntry, $Out> get $asDirectoryEntry =>
      $base.as((v, t, t2) => _DirectoryEntryCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class DirectoryEntryCopyWith<$R, $In extends DirectoryEntry, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  get certificate;
  $R call({
    String? name,
    String? namespace,
    CertificateDetails? certificate,
    bool? own,
  });
  DirectoryEntryCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _DirectoryEntryCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DirectoryEntry, $Out>
    implements DirectoryEntryCopyWith<$R, DirectoryEntry, $Out> {
  _DirectoryEntryCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DirectoryEntry> $mapper =
      DirectoryEntryMapper.ensureInitialized();
  @override
  CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  get certificate =>
      $value.certificate.copyWith.$chain((v) => call(certificate: v));
  @override
  $R call({
    String? name,
    String? namespace,
    CertificateDetails? certificate,
    bool? own,
  }) => $apply(
    FieldCopyWithData({
      if (name != null) #name: name,
      if (namespace != null) #namespace: namespace,
      if (certificate != null) #certificate: certificate,
      if (own != null) #own: own,
    }),
  );
  @override
  DirectoryEntry $make(CopyWithData data) => DirectoryEntry(
    name: data.get(#name, or: $value.name),
    namespace: data.get(#namespace, or: $value.namespace),
    certificate: data.get(#certificate, or: $value.certificate),
    own: data.get(#own, or: $value.own),
  );

  @override
  DirectoryEntryCopyWith<$R2, DirectoryEntry, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DirectoryEntryCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

