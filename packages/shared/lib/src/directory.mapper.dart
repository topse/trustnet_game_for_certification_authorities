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
  static bool _$showsRevocationLists(DirectoryView v) => v.showsRevocationLists;
  static const Field<DirectoryView, bool> _f$showsRevocationLists = Field(
    'showsRevocationLists',
    _$showsRevocationLists,
  );

  @override
  final MappableFields<DirectoryView> fields = const {
    #root: _f$root,
    #companies: _f$companies,
    #showsRevocationLists: _f$showsRevocationLists,
  };

  static DirectoryView _instantiate(DecodingData data) {
    return DirectoryView(
      root: data.dec(_f$root),
      companies: data.dec(_f$companies),
      showsRevocationLists: data.dec(_f$showsRevocationLists),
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
  $R call({
    CertificateDetails? root,
    List<DirectoryEntry>? companies,
    bool? showsRevocationLists,
  });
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
  $R call({
    CertificateDetails? root,
    List<DirectoryEntry>? companies,
    bool? showsRevocationLists,
  }) => $apply(
    FieldCopyWithData({
      if (root != null) #root: root,
      if (companies != null) #companies: companies,
      if (showsRevocationLists != null)
        #showsRevocationLists: showsRevocationLists,
    }),
  );
  @override
  DirectoryView $make(CopyWithData data) => DirectoryView(
    root: data.get(#root, or: $value.root),
    companies: data.get(#companies, or: $value.companies),
    showsRevocationLists: data.get(
      #showsRevocationLists,
      or: $value.showsRevocationLists,
    ),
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
      PublishedRevocationListMapper.ensureInitialized();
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
  static PublishedRevocationList? _$revocationList(DirectoryEntry v) =>
      v.revocationList;
  static const Field<DirectoryEntry, PublishedRevocationList>
  _f$revocationList = Field('revocationList', _$revocationList);

  @override
  final MappableFields<DirectoryEntry> fields = const {
    #name: _f$name,
    #namespace: _f$namespace,
    #certificate: _f$certificate,
    #own: _f$own,
    #revocationList: _f$revocationList,
  };

  static DirectoryEntry _instantiate(DecodingData data) {
    return DirectoryEntry(
      name: data.dec(_f$name),
      namespace: data.dec(_f$namespace),
      certificate: data.dec(_f$certificate),
      own: data.dec(_f$own),
      revocationList: data.dec(_f$revocationList),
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
  PublishedRevocationListCopyWith<
    $R,
    PublishedRevocationList,
    PublishedRevocationList
  >?
  get revocationList;
  $R call({
    String? name,
    String? namespace,
    CertificateDetails? certificate,
    bool? own,
    PublishedRevocationList? revocationList,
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
  PublishedRevocationListCopyWith<
    $R,
    PublishedRevocationList,
    PublishedRevocationList
  >?
  get revocationList =>
      $value.revocationList?.copyWith.$chain((v) => call(revocationList: v));
  @override
  $R call({
    String? name,
    String? namespace,
    CertificateDetails? certificate,
    bool? own,
    Object? revocationList = $none,
  }) => $apply(
    FieldCopyWithData({
      if (name != null) #name: name,
      if (namespace != null) #namespace: namespace,
      if (certificate != null) #certificate: certificate,
      if (own != null) #own: own,
      if (revocationList != $none) #revocationList: revocationList,
    }),
  );
  @override
  DirectoryEntry $make(CopyWithData data) => DirectoryEntry(
    name: data.get(#name, or: $value.name),
    namespace: data.get(#namespace, or: $value.namespace),
    certificate: data.get(#certificate, or: $value.certificate),
    own: data.get(#own, or: $value.own),
    revocationList: data.get(#revocationList, or: $value.revocationList),
  );

  @override
  DirectoryEntryCopyWith<$R2, DirectoryEntry, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DirectoryEntryCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class PublishedRevocationListMapper
    extends ClassMapperBase<PublishedRevocationList> {
  PublishedRevocationListMapper._();

  static PublishedRevocationListMapper? _instance;
  static PublishedRevocationListMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(
        _instance = PublishedRevocationListMapper._(),
      );
    }
    return _instance!;
  }

  @override
  final String id = 'PublishedRevocationList';

  static DateTime _$publishedAt(PublishedRevocationList v) => v.publishedAt;
  static const Field<PublishedRevocationList, DateTime> _f$publishedAt = Field(
    'publishedAt',
    _$publishedAt,
  );
  static List<String> _$serialNumbers(PublishedRevocationList v) =>
      v.serialNumbers;
  static const Field<PublishedRevocationList, List<String>> _f$serialNumbers =
      Field('serialNumbers', _$serialNumbers);

  @override
  final MappableFields<PublishedRevocationList> fields = const {
    #publishedAt: _f$publishedAt,
    #serialNumbers: _f$serialNumbers,
  };

  static PublishedRevocationList _instantiate(DecodingData data) {
    return PublishedRevocationList(
      publishedAt: data.dec(_f$publishedAt),
      serialNumbers: data.dec(_f$serialNumbers),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static PublishedRevocationList fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<PublishedRevocationList>(map);
  }

  static PublishedRevocationList fromJson(String json) {
    return ensureInitialized().decodeJson<PublishedRevocationList>(json);
  }
}

mixin PublishedRevocationListMappable {
  String toJson() {
    return PublishedRevocationListMapper.ensureInitialized()
        .encodeJson<PublishedRevocationList>(this as PublishedRevocationList);
  }

  Map<String, dynamic> toMap() {
    return PublishedRevocationListMapper.ensureInitialized()
        .encodeMap<PublishedRevocationList>(this as PublishedRevocationList);
  }

  PublishedRevocationListCopyWith<
    PublishedRevocationList,
    PublishedRevocationList,
    PublishedRevocationList
  >
  get copyWith =>
      _PublishedRevocationListCopyWithImpl<
        PublishedRevocationList,
        PublishedRevocationList
      >(this as PublishedRevocationList, $identity, $identity);
  @override
  String toString() {
    return PublishedRevocationListMapper.ensureInitialized().stringifyValue(
      this as PublishedRevocationList,
    );
  }

  @override
  bool operator ==(Object other) {
    return PublishedRevocationListMapper.ensureInitialized().equalsValue(
      this as PublishedRevocationList,
      other,
    );
  }

  @override
  int get hashCode {
    return PublishedRevocationListMapper.ensureInitialized().hashValue(
      this as PublishedRevocationList,
    );
  }
}

extension PublishedRevocationListValueCopy<$R, $Out>
    on ObjectCopyWith<$R, PublishedRevocationList, $Out> {
  PublishedRevocationListCopyWith<$R, PublishedRevocationList, $Out>
  get $asPublishedRevocationList => $base.as(
    (v, t, t2) => _PublishedRevocationListCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class PublishedRevocationListCopyWith<
  $R,
  $In extends PublishedRevocationList,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get serialNumbers;
  $R call({DateTime? publishedAt, List<String>? serialNumbers});
  PublishedRevocationListCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _PublishedRevocationListCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, PublishedRevocationList, $Out>
    implements
        PublishedRevocationListCopyWith<$R, PublishedRevocationList, $Out> {
  _PublishedRevocationListCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<PublishedRevocationList> $mapper =
      PublishedRevocationListMapper.ensureInitialized();
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get serialNumbers => ListCopyWith(
    $value.serialNumbers,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(serialNumbers: v),
  );
  @override
  $R call({DateTime? publishedAt, List<String>? serialNumbers}) => $apply(
    FieldCopyWithData({
      if (publishedAt != null) #publishedAt: publishedAt,
      if (serialNumbers != null) #serialNumbers: serialNumbers,
    }),
  );
  @override
  PublishedRevocationList $make(CopyWithData data) => PublishedRevocationList(
    publishedAt: data.get(#publishedAt, or: $value.publishedAt),
    serialNumbers: data.get(#serialNumbers, or: $value.serialNumbers),
  );

  @override
  PublishedRevocationListCopyWith<$R2, PublishedRevocationList, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _PublishedRevocationListCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

