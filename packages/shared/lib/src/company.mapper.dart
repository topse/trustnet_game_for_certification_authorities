// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'company.dart';

class JoinOptionsMapper extends ClassMapperBase<JoinOptions> {
  JoinOptionsMapper._();

  static JoinOptionsMapper? _instance;
  static JoinOptionsMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = JoinOptionsMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'JoinOptions';

  static bool _$xcaAvailable(JoinOptions v) => v.xcaAvailable;
  static const Field<JoinOptions, bool> _f$xcaAvailable = Field(
    'xcaAvailable',
    _$xcaAvailable,
  );

  @override
  final MappableFields<JoinOptions> fields = const {
    #xcaAvailable: _f$xcaAvailable,
  };

  static JoinOptions _instantiate(DecodingData data) {
    return JoinOptions(xcaAvailable: data.dec(_f$xcaAvailable));
  }

  @override
  final Function instantiate = _instantiate;

  static JoinOptions fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<JoinOptions>(map);
  }

  static JoinOptions fromJson(String json) {
    return ensureInitialized().decodeJson<JoinOptions>(json);
  }
}

mixin JoinOptionsMappable {
  String toJson() {
    return JoinOptionsMapper.ensureInitialized().encodeJson<JoinOptions>(
      this as JoinOptions,
    );
  }

  Map<String, dynamic> toMap() {
    return JoinOptionsMapper.ensureInitialized().encodeMap<JoinOptions>(
      this as JoinOptions,
    );
  }

  JoinOptionsCopyWith<JoinOptions, JoinOptions, JoinOptions> get copyWith =>
      _JoinOptionsCopyWithImpl<JoinOptions, JoinOptions>(
        this as JoinOptions,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return JoinOptionsMapper.ensureInitialized().stringifyValue(
      this as JoinOptions,
    );
  }

  @override
  bool operator ==(Object other) {
    return JoinOptionsMapper.ensureInitialized().equalsValue(
      this as JoinOptions,
      other,
    );
  }

  @override
  int get hashCode {
    return JoinOptionsMapper.ensureInitialized().hashValue(this as JoinOptions);
  }
}

extension JoinOptionsValueCopy<$R, $Out>
    on ObjectCopyWith<$R, JoinOptions, $Out> {
  JoinOptionsCopyWith<$R, JoinOptions, $Out> get $asJoinOptions =>
      $base.as((v, t, t2) => _JoinOptionsCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class JoinOptionsCopyWith<$R, $In extends JoinOptions, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({bool? xcaAvailable});
  JoinOptionsCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _JoinOptionsCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, JoinOptions, $Out>
    implements JoinOptionsCopyWith<$R, JoinOptions, $Out> {
  _JoinOptionsCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<JoinOptions> $mapper =
      JoinOptionsMapper.ensureInitialized();
  @override
  $R call({bool? xcaAvailable}) => $apply(
    FieldCopyWithData({if (xcaAvailable != null) #xcaAvailable: xcaAvailable}),
  );
  @override
  JoinOptions $make(CopyWithData data) => JoinOptions(
    xcaAvailable: data.get(#xcaAvailable, or: $value.xcaAvailable),
  );

  @override
  JoinOptionsCopyWith<$R2, JoinOptions, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _JoinOptionsCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class FoundCompanyRequestMapper extends ClassMapperBase<FoundCompanyRequest> {
  FoundCompanyRequestMapper._();

  static FoundCompanyRequestMapper? _instance;
  static FoundCompanyRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = FoundCompanyRequestMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'FoundCompanyRequest';

  static String _$name(FoundCompanyRequest v) => v.name;
  static const Field<FoundCompanyRequest, String> _f$name = Field(
    'name',
    _$name,
  );

  @override
  final MappableFields<FoundCompanyRequest> fields = const {#name: _f$name};

  static FoundCompanyRequest _instantiate(DecodingData data) {
    return FoundCompanyRequest(data.dec(_f$name));
  }

  @override
  final Function instantiate = _instantiate;

  static FoundCompanyRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<FoundCompanyRequest>(map);
  }

  static FoundCompanyRequest fromJson(String json) {
    return ensureInitialized().decodeJson<FoundCompanyRequest>(json);
  }
}

mixin FoundCompanyRequestMappable {
  String toJson() {
    return FoundCompanyRequestMapper.ensureInitialized()
        .encodeJson<FoundCompanyRequest>(this as FoundCompanyRequest);
  }

  Map<String, dynamic> toMap() {
    return FoundCompanyRequestMapper.ensureInitialized()
        .encodeMap<FoundCompanyRequest>(this as FoundCompanyRequest);
  }

  FoundCompanyRequestCopyWith<
    FoundCompanyRequest,
    FoundCompanyRequest,
    FoundCompanyRequest
  >
  get copyWith =>
      _FoundCompanyRequestCopyWithImpl<
        FoundCompanyRequest,
        FoundCompanyRequest
      >(this as FoundCompanyRequest, $identity, $identity);
  @override
  String toString() {
    return FoundCompanyRequestMapper.ensureInitialized().stringifyValue(
      this as FoundCompanyRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return FoundCompanyRequestMapper.ensureInitialized().equalsValue(
      this as FoundCompanyRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return FoundCompanyRequestMapper.ensureInitialized().hashValue(
      this as FoundCompanyRequest,
    );
  }
}

extension FoundCompanyRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, FoundCompanyRequest, $Out> {
  FoundCompanyRequestCopyWith<$R, FoundCompanyRequest, $Out>
  get $asFoundCompanyRequest => $base.as(
    (v, t, t2) => _FoundCompanyRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class FoundCompanyRequestCopyWith<
  $R,
  $In extends FoundCompanyRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? name});
  FoundCompanyRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _FoundCompanyRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, FoundCompanyRequest, $Out>
    implements FoundCompanyRequestCopyWith<$R, FoundCompanyRequest, $Out> {
  _FoundCompanyRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<FoundCompanyRequest> $mapper =
      FoundCompanyRequestMapper.ensureInitialized();
  @override
  $R call({String? name}) =>
      $apply(FieldCopyWithData({if (name != null) #name: name}));
  @override
  FoundCompanyRequest $make(CopyWithData data) =>
      FoundCompanyRequest(data.get(#name, or: $value.name));

  @override
  FoundCompanyRequestCopyWith<$R2, FoundCompanyRequest, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _FoundCompanyRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class JoinCompanyRequestMapper extends ClassMapperBase<JoinCompanyRequest> {
  JoinCompanyRequestMapper._();

  static JoinCompanyRequestMapper? _instance;
  static JoinCompanyRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = JoinCompanyRequestMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'JoinCompanyRequest';

  static String _$joinCode(JoinCompanyRequest v) => v.joinCode;
  static const Field<JoinCompanyRequest, String> _f$joinCode = Field(
    'joinCode',
    _$joinCode,
  );

  @override
  final MappableFields<JoinCompanyRequest> fields = const {
    #joinCode: _f$joinCode,
  };

  static JoinCompanyRequest _instantiate(DecodingData data) {
    return JoinCompanyRequest(data.dec(_f$joinCode));
  }

  @override
  final Function instantiate = _instantiate;

  static JoinCompanyRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<JoinCompanyRequest>(map);
  }

  static JoinCompanyRequest fromJson(String json) {
    return ensureInitialized().decodeJson<JoinCompanyRequest>(json);
  }
}

mixin JoinCompanyRequestMappable {
  String toJson() {
    return JoinCompanyRequestMapper.ensureInitialized()
        .encodeJson<JoinCompanyRequest>(this as JoinCompanyRequest);
  }

  Map<String, dynamic> toMap() {
    return JoinCompanyRequestMapper.ensureInitialized()
        .encodeMap<JoinCompanyRequest>(this as JoinCompanyRequest);
  }

  JoinCompanyRequestCopyWith<
    JoinCompanyRequest,
    JoinCompanyRequest,
    JoinCompanyRequest
  >
  get copyWith =>
      _JoinCompanyRequestCopyWithImpl<JoinCompanyRequest, JoinCompanyRequest>(
        this as JoinCompanyRequest,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return JoinCompanyRequestMapper.ensureInitialized().stringifyValue(
      this as JoinCompanyRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return JoinCompanyRequestMapper.ensureInitialized().equalsValue(
      this as JoinCompanyRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return JoinCompanyRequestMapper.ensureInitialized().hashValue(
      this as JoinCompanyRequest,
    );
  }
}

extension JoinCompanyRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, JoinCompanyRequest, $Out> {
  JoinCompanyRequestCopyWith<$R, JoinCompanyRequest, $Out>
  get $asJoinCompanyRequest => $base.as(
    (v, t, t2) => _JoinCompanyRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class JoinCompanyRequestCopyWith<
  $R,
  $In extends JoinCompanyRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? joinCode});
  JoinCompanyRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _JoinCompanyRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, JoinCompanyRequest, $Out>
    implements JoinCompanyRequestCopyWith<$R, JoinCompanyRequest, $Out> {
  _JoinCompanyRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<JoinCompanyRequest> $mapper =
      JoinCompanyRequestMapper.ensureInitialized();
  @override
  $R call({String? joinCode}) =>
      $apply(FieldCopyWithData({if (joinCode != null) #joinCode: joinCode}));
  @override
  JoinCompanyRequest $make(CopyWithData data) =>
      JoinCompanyRequest(data.get(#joinCode, or: $value.joinCode));

  @override
  JoinCompanyRequestCopyWith<$R2, JoinCompanyRequest, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _JoinCompanyRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class CompanySessionMapper extends ClassMapperBase<CompanySession> {
  CompanySessionMapper._();

  static CompanySessionMapper? _instance;
  static CompanySessionMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = CompanySessionMapper._());
      CompanyViewMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'CompanySession';

  static String _$token(CompanySession v) => v.token;
  static const Field<CompanySession, String> _f$token = Field('token', _$token);
  static CompanyView _$view(CompanySession v) => v.view;
  static const Field<CompanySession, CompanyView> _f$view = Field(
    'view',
    _$view,
  );

  @override
  final MappableFields<CompanySession> fields = const {
    #token: _f$token,
    #view: _f$view,
  };

  static CompanySession _instantiate(DecodingData data) {
    return CompanySession(token: data.dec(_f$token), view: data.dec(_f$view));
  }

  @override
  final Function instantiate = _instantiate;

  static CompanySession fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<CompanySession>(map);
  }

  static CompanySession fromJson(String json) {
    return ensureInitialized().decodeJson<CompanySession>(json);
  }
}

mixin CompanySessionMappable {
  String toJson() {
    return CompanySessionMapper.ensureInitialized().encodeJson<CompanySession>(
      this as CompanySession,
    );
  }

  Map<String, dynamic> toMap() {
    return CompanySessionMapper.ensureInitialized().encodeMap<CompanySession>(
      this as CompanySession,
    );
  }

  CompanySessionCopyWith<CompanySession, CompanySession, CompanySession>
  get copyWith => _CompanySessionCopyWithImpl<CompanySession, CompanySession>(
    this as CompanySession,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return CompanySessionMapper.ensureInitialized().stringifyValue(
      this as CompanySession,
    );
  }

  @override
  bool operator ==(Object other) {
    return CompanySessionMapper.ensureInitialized().equalsValue(
      this as CompanySession,
      other,
    );
  }

  @override
  int get hashCode {
    return CompanySessionMapper.ensureInitialized().hashValue(
      this as CompanySession,
    );
  }
}

extension CompanySessionValueCopy<$R, $Out>
    on ObjectCopyWith<$R, CompanySession, $Out> {
  CompanySessionCopyWith<$R, CompanySession, $Out> get $asCompanySession =>
      $base.as((v, t, t2) => _CompanySessionCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class CompanySessionCopyWith<$R, $In extends CompanySession, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  CompanyViewCopyWith<$R, CompanyView, CompanyView> get view;
  $R call({String? token, CompanyView? view});
  CompanySessionCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _CompanySessionCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, CompanySession, $Out>
    implements CompanySessionCopyWith<$R, CompanySession, $Out> {
  _CompanySessionCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<CompanySession> $mapper =
      CompanySessionMapper.ensureInitialized();
  @override
  CompanyViewCopyWith<$R, CompanyView, CompanyView> get view =>
      $value.view.copyWith.$chain((v) => call(view: v));
  @override
  $R call({String? token, CompanyView? view}) => $apply(
    FieldCopyWithData({
      if (token != null) #token: token,
      if (view != null) #view: view,
    }),
  );
  @override
  CompanySession $make(CopyWithData data) => CompanySession(
    token: data.get(#token, or: $value.token),
    view: data.get(#view, or: $value.view),
  );

  @override
  CompanySessionCopyWith<$R2, CompanySession, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _CompanySessionCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class CompanyViewMapper extends ClassMapperBase<CompanyView> {
  CompanyViewMapper._();

  static CompanyViewMapper? _instance;
  static CompanyViewMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = CompanyViewMapper._());
      OnboardingViewMapper.ensureInitialized();
      GameStatusMapper.ensureInitialized();
      BriefingMapper.ensureInitialized();
      PublishedRevocationListMapper.ensureInitialized();
      TutorialViewMapper.ensureInitialized();
      DeskViewMapper.ensureInitialized();
      FinalStandingsMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'CompanyView';

  static String _$name(CompanyView v) => v.name;
  static const Field<CompanyView, String> _f$name = Field('name', _$name);
  static String _$slug(CompanyView v) => v.slug;
  static const Field<CompanyView, String> _f$slug = Field('slug', _$slug);
  static String _$namespace(CompanyView v) => v.namespace;
  static const Field<CompanyView, String> _f$namespace = Field(
    'namespace',
    _$namespace,
  );
  static String _$joinCode(CompanyView v) => v.joinCode;
  static const Field<CompanyView, String> _f$joinCode = Field(
    'joinCode',
    _$joinCode,
  );
  static bool _$vanishesOnLeaving(CompanyView v) => v.vanishesOnLeaving;
  static const Field<CompanyView, bool> _f$vanishesOnLeaving = Field(
    'vanishesOnLeaving',
    _$vanishesOnLeaving,
  );
  static OnboardingView _$onboarding(CompanyView v) => v.onboarding;
  static const Field<CompanyView, OnboardingView> _f$onboarding = Field(
    'onboarding',
    _$onboarding,
  );
  static GameStatus _$game(CompanyView v) => v.game;
  static const Field<CompanyView, GameStatus> _f$game = Field('game', _$game);
  static bool _$held(CompanyView v) => v.held;
  static const Field<CompanyView, bool> _f$held = Field(
    'held',
    _$held,
    opt: true,
    def: false,
  );
  static int _$points(CompanyView v) => v.points;
  static const Field<CompanyView, int> _f$points = Field('points', _$points);
  static int _$trust(CompanyView v) => v.trust;
  static const Field<CompanyView, int> _f$trust = Field('trust', _$trust);
  static List<Briefing> _$briefings(CompanyView v) => v.briefings;
  static const Field<CompanyView, List<Briefing>> _f$briefings = Field(
    'briefings',
    _$briefings,
  );
  static List<int> _$unreadBriefings(CompanyView v) => v.unreadBriefings;
  static const Field<CompanyView, List<int>> _f$unreadBriefings = Field(
    'unreadBriefings',
    _$unreadBriefings,
  );
  static bool _$canPublishRevocationList(CompanyView v) =>
      v.canPublishRevocationList;
  static const Field<CompanyView, bool> _f$canPublishRevocationList = Field(
    'canPublishRevocationList',
    _$canPublishRevocationList,
  );
  static PublishedRevocationList? _$revocationList(CompanyView v) =>
      v.revocationList;
  static const Field<CompanyView, PublishedRevocationList> _f$revocationList =
      Field('revocationList', _$revocationList, opt: true);
  static TutorialView? _$tutorial(CompanyView v) => v.tutorial;
  static const Field<CompanyView, TutorialView> _f$tutorial = Field(
    'tutorial',
    _$tutorial,
    opt: true,
  );
  static DeskView? _$desk(CompanyView v) => v.desk;
  static const Field<CompanyView, DeskView> _f$desk = Field(
    'desk',
    _$desk,
    opt: true,
  );
  static FinalStandings? _$standings(CompanyView v) => v.standings;
  static const Field<CompanyView, FinalStandings> _f$standings = Field(
    'standings',
    _$standings,
    opt: true,
  );

  @override
  final MappableFields<CompanyView> fields = const {
    #name: _f$name,
    #slug: _f$slug,
    #namespace: _f$namespace,
    #joinCode: _f$joinCode,
    #vanishesOnLeaving: _f$vanishesOnLeaving,
    #onboarding: _f$onboarding,
    #game: _f$game,
    #held: _f$held,
    #points: _f$points,
    #trust: _f$trust,
    #briefings: _f$briefings,
    #unreadBriefings: _f$unreadBriefings,
    #canPublishRevocationList: _f$canPublishRevocationList,
    #revocationList: _f$revocationList,
    #tutorial: _f$tutorial,
    #desk: _f$desk,
    #standings: _f$standings,
  };

  static CompanyView _instantiate(DecodingData data) {
    return CompanyView(
      name: data.dec(_f$name),
      slug: data.dec(_f$slug),
      namespace: data.dec(_f$namespace),
      joinCode: data.dec(_f$joinCode),
      vanishesOnLeaving: data.dec(_f$vanishesOnLeaving),
      onboarding: data.dec(_f$onboarding),
      game: data.dec(_f$game),
      held: data.dec(_f$held),
      points: data.dec(_f$points),
      trust: data.dec(_f$trust),
      briefings: data.dec(_f$briefings),
      unreadBriefings: data.dec(_f$unreadBriefings),
      canPublishRevocationList: data.dec(_f$canPublishRevocationList),
      revocationList: data.dec(_f$revocationList),
      tutorial: data.dec(_f$tutorial),
      desk: data.dec(_f$desk),
      standings: data.dec(_f$standings),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static CompanyView fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<CompanyView>(map);
  }

  static CompanyView fromJson(String json) {
    return ensureInitialized().decodeJson<CompanyView>(json);
  }
}

mixin CompanyViewMappable {
  String toJson() {
    return CompanyViewMapper.ensureInitialized().encodeJson<CompanyView>(
      this as CompanyView,
    );
  }

  Map<String, dynamic> toMap() {
    return CompanyViewMapper.ensureInitialized().encodeMap<CompanyView>(
      this as CompanyView,
    );
  }

  CompanyViewCopyWith<CompanyView, CompanyView, CompanyView> get copyWith =>
      _CompanyViewCopyWithImpl<CompanyView, CompanyView>(
        this as CompanyView,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return CompanyViewMapper.ensureInitialized().stringifyValue(
      this as CompanyView,
    );
  }

  @override
  bool operator ==(Object other) {
    return CompanyViewMapper.ensureInitialized().equalsValue(
      this as CompanyView,
      other,
    );
  }

  @override
  int get hashCode {
    return CompanyViewMapper.ensureInitialized().hashValue(this as CompanyView);
  }
}

extension CompanyViewValueCopy<$R, $Out>
    on ObjectCopyWith<$R, CompanyView, $Out> {
  CompanyViewCopyWith<$R, CompanyView, $Out> get $asCompanyView =>
      $base.as((v, t, t2) => _CompanyViewCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class CompanyViewCopyWith<$R, $In extends CompanyView, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  OnboardingViewCopyWith<$R, OnboardingView, OnboardingView> get onboarding;
  GameStatusCopyWith<$R, GameStatus, GameStatus> get game;
  ListCopyWith<$R, Briefing, BriefingCopyWith<$R, Briefing, Briefing>>
  get briefings;
  ListCopyWith<$R, int, ObjectCopyWith<$R, int, int>> get unreadBriefings;
  PublishedRevocationListCopyWith<
    $R,
    PublishedRevocationList,
    PublishedRevocationList
  >?
  get revocationList;
  TutorialViewCopyWith<$R, TutorialView, TutorialView>? get tutorial;
  DeskViewCopyWith<$R, DeskView, DeskView>? get desk;
  FinalStandingsCopyWith<$R, FinalStandings, FinalStandings>? get standings;
  $R call({
    String? name,
    String? slug,
    String? namespace,
    String? joinCode,
    bool? vanishesOnLeaving,
    OnboardingView? onboarding,
    GameStatus? game,
    bool? held,
    int? points,
    int? trust,
    List<Briefing>? briefings,
    List<int>? unreadBriefings,
    bool? canPublishRevocationList,
    PublishedRevocationList? revocationList,
    TutorialView? tutorial,
    DeskView? desk,
    FinalStandings? standings,
  });
  CompanyViewCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _CompanyViewCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, CompanyView, $Out>
    implements CompanyViewCopyWith<$R, CompanyView, $Out> {
  _CompanyViewCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<CompanyView> $mapper =
      CompanyViewMapper.ensureInitialized();
  @override
  OnboardingViewCopyWith<$R, OnboardingView, OnboardingView> get onboarding =>
      $value.onboarding.copyWith.$chain((v) => call(onboarding: v));
  @override
  GameStatusCopyWith<$R, GameStatus, GameStatus> get game =>
      $value.game.copyWith.$chain((v) => call(game: v));
  @override
  ListCopyWith<$R, Briefing, BriefingCopyWith<$R, Briefing, Briefing>>
  get briefings => ListCopyWith(
    $value.briefings,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(briefings: v),
  );
  @override
  ListCopyWith<$R, int, ObjectCopyWith<$R, int, int>> get unreadBriefings =>
      ListCopyWith(
        $value.unreadBriefings,
        (v, t) => ObjectCopyWith(v, $identity, t),
        (v) => call(unreadBriefings: v),
      );
  @override
  PublishedRevocationListCopyWith<
    $R,
    PublishedRevocationList,
    PublishedRevocationList
  >?
  get revocationList =>
      $value.revocationList?.copyWith.$chain((v) => call(revocationList: v));
  @override
  TutorialViewCopyWith<$R, TutorialView, TutorialView>? get tutorial =>
      $value.tutorial?.copyWith.$chain((v) => call(tutorial: v));
  @override
  DeskViewCopyWith<$R, DeskView, DeskView>? get desk =>
      $value.desk?.copyWith.$chain((v) => call(desk: v));
  @override
  FinalStandingsCopyWith<$R, FinalStandings, FinalStandings>? get standings =>
      $value.standings?.copyWith.$chain((v) => call(standings: v));
  @override
  $R call({
    String? name,
    String? slug,
    String? namespace,
    String? joinCode,
    bool? vanishesOnLeaving,
    OnboardingView? onboarding,
    GameStatus? game,
    bool? held,
    int? points,
    int? trust,
    List<Briefing>? briefings,
    List<int>? unreadBriefings,
    bool? canPublishRevocationList,
    Object? revocationList = $none,
    Object? tutorial = $none,
    Object? desk = $none,
    Object? standings = $none,
  }) => $apply(
    FieldCopyWithData({
      if (name != null) #name: name,
      if (slug != null) #slug: slug,
      if (namespace != null) #namespace: namespace,
      if (joinCode != null) #joinCode: joinCode,
      if (vanishesOnLeaving != null) #vanishesOnLeaving: vanishesOnLeaving,
      if (onboarding != null) #onboarding: onboarding,
      if (game != null) #game: game,
      if (held != null) #held: held,
      if (points != null) #points: points,
      if (trust != null) #trust: trust,
      if (briefings != null) #briefings: briefings,
      if (unreadBriefings != null) #unreadBriefings: unreadBriefings,
      if (canPublishRevocationList != null)
        #canPublishRevocationList: canPublishRevocationList,
      if (revocationList != $none) #revocationList: revocationList,
      if (tutorial != $none) #tutorial: tutorial,
      if (desk != $none) #desk: desk,
      if (standings != $none) #standings: standings,
    }),
  );
  @override
  CompanyView $make(CopyWithData data) => CompanyView(
    name: data.get(#name, or: $value.name),
    slug: data.get(#slug, or: $value.slug),
    namespace: data.get(#namespace, or: $value.namespace),
    joinCode: data.get(#joinCode, or: $value.joinCode),
    vanishesOnLeaving: data.get(
      #vanishesOnLeaving,
      or: $value.vanishesOnLeaving,
    ),
    onboarding: data.get(#onboarding, or: $value.onboarding),
    game: data.get(#game, or: $value.game),
    held: data.get(#held, or: $value.held),
    points: data.get(#points, or: $value.points),
    trust: data.get(#trust, or: $value.trust),
    briefings: data.get(#briefings, or: $value.briefings),
    unreadBriefings: data.get(#unreadBriefings, or: $value.unreadBriefings),
    canPublishRevocationList: data.get(
      #canPublishRevocationList,
      or: $value.canPublishRevocationList,
    ),
    revocationList: data.get(#revocationList, or: $value.revocationList),
    tutorial: data.get(#tutorial, or: $value.tutorial),
    desk: data.get(#desk, or: $value.desk),
    standings: data.get(#standings, or: $value.standings),
  );

  @override
  CompanyViewCopyWith<$R2, CompanyView, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _CompanyViewCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class CompanySummaryMapper extends ClassMapperBase<CompanySummary> {
  CompanySummaryMapper._();

  static CompanySummaryMapper? _instance;
  static CompanySummaryMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = CompanySummaryMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'CompanySummary';

  static String _$name(CompanySummary v) => v.name;
  static const Field<CompanySummary, String> _f$name = Field('name', _$name);
  static bool _$operational(CompanySummary v) => v.operational;
  static const Field<CompanySummary, bool> _f$operational = Field(
    'operational',
    _$operational,
  );
  static int _$tutorialPassed(CompanySummary v) => v.tutorialPassed;
  static const Field<CompanySummary, int> _f$tutorialPassed = Field(
    'tutorialPassed',
    _$tutorialPassed,
  );

  @override
  final MappableFields<CompanySummary> fields = const {
    #name: _f$name,
    #operational: _f$operational,
    #tutorialPassed: _f$tutorialPassed,
  };

  static CompanySummary _instantiate(DecodingData data) {
    return CompanySummary(
      name: data.dec(_f$name),
      operational: data.dec(_f$operational),
      tutorialPassed: data.dec(_f$tutorialPassed),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static CompanySummary fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<CompanySummary>(map);
  }

  static CompanySummary fromJson(String json) {
    return ensureInitialized().decodeJson<CompanySummary>(json);
  }
}

mixin CompanySummaryMappable {
  String toJson() {
    return CompanySummaryMapper.ensureInitialized().encodeJson<CompanySummary>(
      this as CompanySummary,
    );
  }

  Map<String, dynamic> toMap() {
    return CompanySummaryMapper.ensureInitialized().encodeMap<CompanySummary>(
      this as CompanySummary,
    );
  }

  CompanySummaryCopyWith<CompanySummary, CompanySummary, CompanySummary>
  get copyWith => _CompanySummaryCopyWithImpl<CompanySummary, CompanySummary>(
    this as CompanySummary,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return CompanySummaryMapper.ensureInitialized().stringifyValue(
      this as CompanySummary,
    );
  }

  @override
  bool operator ==(Object other) {
    return CompanySummaryMapper.ensureInitialized().equalsValue(
      this as CompanySummary,
      other,
    );
  }

  @override
  int get hashCode {
    return CompanySummaryMapper.ensureInitialized().hashValue(
      this as CompanySummary,
    );
  }
}

extension CompanySummaryValueCopy<$R, $Out>
    on ObjectCopyWith<$R, CompanySummary, $Out> {
  CompanySummaryCopyWith<$R, CompanySummary, $Out> get $asCompanySummary =>
      $base.as((v, t, t2) => _CompanySummaryCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class CompanySummaryCopyWith<$R, $In extends CompanySummary, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? name, bool? operational, int? tutorialPassed});
  CompanySummaryCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _CompanySummaryCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, CompanySummary, $Out>
    implements CompanySummaryCopyWith<$R, CompanySummary, $Out> {
  _CompanySummaryCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<CompanySummary> $mapper =
      CompanySummaryMapper.ensureInitialized();
  @override
  $R call({String? name, bool? operational, int? tutorialPassed}) => $apply(
    FieldCopyWithData({
      if (name != null) #name: name,
      if (operational != null) #operational: operational,
      if (tutorialPassed != null) #tutorialPassed: tutorialPassed,
    }),
  );
  @override
  CompanySummary $make(CopyWithData data) => CompanySummary(
    name: data.get(#name, or: $value.name),
    operational: data.get(#operational, or: $value.operational),
    tutorialPassed: data.get(#tutorialPassed, or: $value.tutorialPassed),
  );

  @override
  CompanySummaryCopyWith<$R2, CompanySummary, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _CompanySummaryCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

