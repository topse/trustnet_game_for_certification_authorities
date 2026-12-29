// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'projection.dart';

class SettlementStepMapper extends EnumMapper<SettlementStep> {
  SettlementStepMapper._();

  static SettlementStepMapper? _instance;
  static SettlementStepMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SettlementStepMapper._());
    }
    return _instance!;
  }

  static SettlementStep fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  SettlementStep decode(dynamic value) {
    switch (value) {
      case r'damage':
        return SettlementStep.damage;
      case r'outage':
        return SettlementStep.outage;
      case r'attackOfRound':
        return SettlementStep.attackOfRound;
      case r'ranking':
        return SettlementStep.ranking;
      case r'outlook':
        return SettlementStep.outlook;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(SettlementStep self) {
    switch (self) {
      case SettlementStep.damage:
        return r'damage';
      case SettlementStep.outage:
        return r'outage';
      case SettlementStep.attackOfRound:
        return r'attackOfRound';
      case SettlementStep.ranking:
        return r'ranking';
      case SettlementStep.outlook:
        return r'outlook';
    }
  }
}

extension SettlementStepMapperExtension on SettlementStep {
  String toValue() {
    SettlementStepMapper.ensureInitialized();
    return MapperContainer.globals.toValue<SettlementStep>(this) as String;
  }
}

class ProjectionViewMapper extends ClassMapperBase<ProjectionView> {
  ProjectionViewMapper._();

  static ProjectionViewMapper? _instance;
  static ProjectionViewMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ProjectionViewMapper._());
      CompanySummaryMapper.ensureInitialized();
      GameStatusMapper.ensureInitialized();
      ProjectedSideTaskMapper.ensureInitialized();
      ProjectedSettlementMapper.ensureInitialized();
      FinalStandingsMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ProjectionView';

  static String _$gameAddress(ProjectionView v) => v.gameAddress;
  static const Field<ProjectionView, String> _f$gameAddress = Field(
    'gameAddress',
    _$gameAddress,
  );
  static List<CompanySummary> _$companies(ProjectionView v) => v.companies;
  static const Field<ProjectionView, List<CompanySummary>> _f$companies = Field(
    'companies',
    _$companies,
  );
  static GameStatus _$game(ProjectionView v) => v.game;
  static const Field<ProjectionView, GameStatus> _f$game = Field(
    'game',
    _$game,
  );
  static int _$trust(ProjectionView v) => v.trust;
  static const Field<ProjectionView, int> _f$trust = Field('trust', _$trust);
  static int _$handledCases(ProjectionView v) => v.handledCases;
  static const Field<ProjectionView, int> _f$handledCases = Field(
    'handledCases',
    _$handledCases,
  );
  static ProjectedSideTask? _$sideTask(ProjectionView v) => v.sideTask;
  static const Field<ProjectionView, ProjectedSideTask> _f$sideTask = Field(
    'sideTask',
    _$sideTask,
    opt: true,
  );
  static ProjectedSettlement? _$settlement(ProjectionView v) => v.settlement;
  static const Field<ProjectionView, ProjectedSettlement> _f$settlement = Field(
    'settlement',
    _$settlement,
    opt: true,
  );
  static FinalStandings? _$standings(ProjectionView v) => v.standings;
  static const Field<ProjectionView, FinalStandings> _f$standings = Field(
    'standings',
    _$standings,
    opt: true,
  );

  @override
  final MappableFields<ProjectionView> fields = const {
    #gameAddress: _f$gameAddress,
    #companies: _f$companies,
    #game: _f$game,
    #trust: _f$trust,
    #handledCases: _f$handledCases,
    #sideTask: _f$sideTask,
    #settlement: _f$settlement,
    #standings: _f$standings,
  };

  static ProjectionView _instantiate(DecodingData data) {
    return ProjectionView(
      gameAddress: data.dec(_f$gameAddress),
      companies: data.dec(_f$companies),
      game: data.dec(_f$game),
      trust: data.dec(_f$trust),
      handledCases: data.dec(_f$handledCases),
      sideTask: data.dec(_f$sideTask),
      settlement: data.dec(_f$settlement),
      standings: data.dec(_f$standings),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ProjectionView fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ProjectionView>(map);
  }

  static ProjectionView fromJson(String json) {
    return ensureInitialized().decodeJson<ProjectionView>(json);
  }
}

mixin ProjectionViewMappable {
  String toJson() {
    return ProjectionViewMapper.ensureInitialized().encodeJson<ProjectionView>(
      this as ProjectionView,
    );
  }

  Map<String, dynamic> toMap() {
    return ProjectionViewMapper.ensureInitialized().encodeMap<ProjectionView>(
      this as ProjectionView,
    );
  }

  ProjectionViewCopyWith<ProjectionView, ProjectionView, ProjectionView>
  get copyWith => _ProjectionViewCopyWithImpl<ProjectionView, ProjectionView>(
    this as ProjectionView,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return ProjectionViewMapper.ensureInitialized().stringifyValue(
      this as ProjectionView,
    );
  }

  @override
  bool operator ==(Object other) {
    return ProjectionViewMapper.ensureInitialized().equalsValue(
      this as ProjectionView,
      other,
    );
  }

  @override
  int get hashCode {
    return ProjectionViewMapper.ensureInitialized().hashValue(
      this as ProjectionView,
    );
  }
}

extension ProjectionViewValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ProjectionView, $Out> {
  ProjectionViewCopyWith<$R, ProjectionView, $Out> get $asProjectionView =>
      $base.as((v, t, t2) => _ProjectionViewCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ProjectionViewCopyWith<$R, $In extends ProjectionView, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    CompanySummary,
    CompanySummaryCopyWith<$R, CompanySummary, CompanySummary>
  >
  get companies;
  GameStatusCopyWith<$R, GameStatus, GameStatus> get game;
  ProjectedSideTaskCopyWith<$R, ProjectedSideTask, ProjectedSideTask>?
  get sideTask;
  ProjectedSettlementCopyWith<$R, ProjectedSettlement, ProjectedSettlement>?
  get settlement;
  FinalStandingsCopyWith<$R, FinalStandings, FinalStandings>? get standings;
  $R call({
    String? gameAddress,
    List<CompanySummary>? companies,
    GameStatus? game,
    int? trust,
    int? handledCases,
    ProjectedSideTask? sideTask,
    ProjectedSettlement? settlement,
    FinalStandings? standings,
  });
  ProjectionViewCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _ProjectionViewCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ProjectionView, $Out>
    implements ProjectionViewCopyWith<$R, ProjectionView, $Out> {
  _ProjectionViewCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ProjectionView> $mapper =
      ProjectionViewMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    CompanySummary,
    CompanySummaryCopyWith<$R, CompanySummary, CompanySummary>
  >
  get companies => ListCopyWith(
    $value.companies,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(companies: v),
  );
  @override
  GameStatusCopyWith<$R, GameStatus, GameStatus> get game =>
      $value.game.copyWith.$chain((v) => call(game: v));
  @override
  ProjectedSideTaskCopyWith<$R, ProjectedSideTask, ProjectedSideTask>?
  get sideTask => $value.sideTask?.copyWith.$chain((v) => call(sideTask: v));
  @override
  ProjectedSettlementCopyWith<$R, ProjectedSettlement, ProjectedSettlement>?
  get settlement =>
      $value.settlement?.copyWith.$chain((v) => call(settlement: v));
  @override
  FinalStandingsCopyWith<$R, FinalStandings, FinalStandings>? get standings =>
      $value.standings?.copyWith.$chain((v) => call(standings: v));
  @override
  $R call({
    String? gameAddress,
    List<CompanySummary>? companies,
    GameStatus? game,
    int? trust,
    int? handledCases,
    Object? sideTask = $none,
    Object? settlement = $none,
    Object? standings = $none,
  }) => $apply(
    FieldCopyWithData({
      if (gameAddress != null) #gameAddress: gameAddress,
      if (companies != null) #companies: companies,
      if (game != null) #game: game,
      if (trust != null) #trust: trust,
      if (handledCases != null) #handledCases: handledCases,
      if (sideTask != $none) #sideTask: sideTask,
      if (settlement != $none) #settlement: settlement,
      if (standings != $none) #standings: standings,
    }),
  );
  @override
  ProjectionView $make(CopyWithData data) => ProjectionView(
    gameAddress: data.get(#gameAddress, or: $value.gameAddress),
    companies: data.get(#companies, or: $value.companies),
    game: data.get(#game, or: $value.game),
    trust: data.get(#trust, or: $value.trust),
    handledCases: data.get(#handledCases, or: $value.handledCases),
    sideTask: data.get(#sideTask, or: $value.sideTask),
    settlement: data.get(#settlement, or: $value.settlement),
    standings: data.get(#standings, or: $value.standings),
  );

  @override
  ProjectionViewCopyWith<$R2, ProjectionView, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ProjectionViewCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ProjectedSideTaskMapper extends ClassMapperBase<ProjectedSideTask> {
  ProjectedSideTaskMapper._();

  static ProjectedSideTaskMapper? _instance;
  static ProjectedSideTaskMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ProjectedSideTaskMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'ProjectedSideTask';

  static String _$title(ProjectedSideTask v) => v.title;
  static const Field<ProjectedSideTask, String> _f$title = Field(
    'title',
    _$title,
  );
  static int _$solved(ProjectedSideTask v) => v.solved;
  static const Field<ProjectedSideTask, int> _f$solved = Field(
    'solved',
    _$solved,
  );

  @override
  final MappableFields<ProjectedSideTask> fields = const {
    #title: _f$title,
    #solved: _f$solved,
  };

  static ProjectedSideTask _instantiate(DecodingData data) {
    return ProjectedSideTask(
      title: data.dec(_f$title),
      solved: data.dec(_f$solved),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ProjectedSideTask fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ProjectedSideTask>(map);
  }

  static ProjectedSideTask fromJson(String json) {
    return ensureInitialized().decodeJson<ProjectedSideTask>(json);
  }
}

mixin ProjectedSideTaskMappable {
  String toJson() {
    return ProjectedSideTaskMapper.ensureInitialized()
        .encodeJson<ProjectedSideTask>(this as ProjectedSideTask);
  }

  Map<String, dynamic> toMap() {
    return ProjectedSideTaskMapper.ensureInitialized()
        .encodeMap<ProjectedSideTask>(this as ProjectedSideTask);
  }

  ProjectedSideTaskCopyWith<
    ProjectedSideTask,
    ProjectedSideTask,
    ProjectedSideTask
  >
  get copyWith =>
      _ProjectedSideTaskCopyWithImpl<ProjectedSideTask, ProjectedSideTask>(
        this as ProjectedSideTask,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ProjectedSideTaskMapper.ensureInitialized().stringifyValue(
      this as ProjectedSideTask,
    );
  }

  @override
  bool operator ==(Object other) {
    return ProjectedSideTaskMapper.ensureInitialized().equalsValue(
      this as ProjectedSideTask,
      other,
    );
  }

  @override
  int get hashCode {
    return ProjectedSideTaskMapper.ensureInitialized().hashValue(
      this as ProjectedSideTask,
    );
  }
}

extension ProjectedSideTaskValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ProjectedSideTask, $Out> {
  ProjectedSideTaskCopyWith<$R, ProjectedSideTask, $Out>
  get $asProjectedSideTask => $base.as(
    (v, t, t2) => _ProjectedSideTaskCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class ProjectedSideTaskCopyWith<
  $R,
  $In extends ProjectedSideTask,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? title, int? solved});
  ProjectedSideTaskCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _ProjectedSideTaskCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ProjectedSideTask, $Out>
    implements ProjectedSideTaskCopyWith<$R, ProjectedSideTask, $Out> {
  _ProjectedSideTaskCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ProjectedSideTask> $mapper =
      ProjectedSideTaskMapper.ensureInitialized();
  @override
  $R call({String? title, int? solved}) => $apply(
    FieldCopyWithData({
      if (title != null) #title: title,
      if (solved != null) #solved: solved,
    }),
  );
  @override
  ProjectedSideTask $make(CopyWithData data) => ProjectedSideTask(
    title: data.get(#title, or: $value.title),
    solved: data.get(#solved, or: $value.solved),
  );

  @override
  ProjectedSideTaskCopyWith<$R2, ProjectedSideTask, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ProjectedSideTaskCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ProjectedSettlementMapper extends ClassMapperBase<ProjectedSettlement> {
  ProjectedSettlementMapper._();

  static ProjectedSettlementMapper? _instance;
  static ProjectedSettlementMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ProjectedSettlementMapper._());
      SettlementStepMapper.ensureInitialized();
      IncidentMapper.ensureInitialized();
      AttackOfRoundMapper.ensureInitialized();
      RankedCompanyMapper.ensureInitialized();
      BriefingMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ProjectedSettlement';

  static SettlementStep _$step(ProjectedSettlement v) => v.step;
  static const Field<ProjectedSettlement, SettlementStep> _f$step = Field(
    'step',
    _$step,
  );
  static int _$trustBefore(ProjectedSettlement v) => v.trustBefore;
  static const Field<ProjectedSettlement, int> _f$trustBefore = Field(
    'trustBefore',
    _$trustBefore,
  );
  static int _$trustAfter(ProjectedSettlement v) => v.trustAfter;
  static const Field<ProjectedSettlement, int> _f$trustAfter = Field(
    'trustAfter',
    _$trustAfter,
  );
  static List<Incident> _$incidents(ProjectedSettlement v) => v.incidents;
  static const Field<ProjectedSettlement, List<Incident>> _f$incidents = Field(
    'incidents',
    _$incidents,
  );
  static AttackOfRound? _$attackOfRound(ProjectedSettlement v) =>
      v.attackOfRound;
  static const Field<ProjectedSettlement, AttackOfRound> _f$attackOfRound =
      Field('attackOfRound', _$attackOfRound, opt: true);
  static List<RankedCompany>? _$ranking(ProjectedSettlement v) => v.ranking;
  static const Field<ProjectedSettlement, List<RankedCompany>> _f$ranking =
      Field('ranking', _$ranking, opt: true);
  static Briefing? _$outlook(ProjectedSettlement v) => v.outlook;
  static const Field<ProjectedSettlement, Briefing> _f$outlook = Field(
    'outlook',
    _$outlook,
    opt: true,
  );

  @override
  final MappableFields<ProjectedSettlement> fields = const {
    #step: _f$step,
    #trustBefore: _f$trustBefore,
    #trustAfter: _f$trustAfter,
    #incidents: _f$incidents,
    #attackOfRound: _f$attackOfRound,
    #ranking: _f$ranking,
    #outlook: _f$outlook,
  };

  static ProjectedSettlement _instantiate(DecodingData data) {
    return ProjectedSettlement(
      step: data.dec(_f$step),
      trustBefore: data.dec(_f$trustBefore),
      trustAfter: data.dec(_f$trustAfter),
      incidents: data.dec(_f$incidents),
      attackOfRound: data.dec(_f$attackOfRound),
      ranking: data.dec(_f$ranking),
      outlook: data.dec(_f$outlook),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ProjectedSettlement fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ProjectedSettlement>(map);
  }

  static ProjectedSettlement fromJson(String json) {
    return ensureInitialized().decodeJson<ProjectedSettlement>(json);
  }
}

mixin ProjectedSettlementMappable {
  String toJson() {
    return ProjectedSettlementMapper.ensureInitialized()
        .encodeJson<ProjectedSettlement>(this as ProjectedSettlement);
  }

  Map<String, dynamic> toMap() {
    return ProjectedSettlementMapper.ensureInitialized()
        .encodeMap<ProjectedSettlement>(this as ProjectedSettlement);
  }

  ProjectedSettlementCopyWith<
    ProjectedSettlement,
    ProjectedSettlement,
    ProjectedSettlement
  >
  get copyWith =>
      _ProjectedSettlementCopyWithImpl<
        ProjectedSettlement,
        ProjectedSettlement
      >(this as ProjectedSettlement, $identity, $identity);
  @override
  String toString() {
    return ProjectedSettlementMapper.ensureInitialized().stringifyValue(
      this as ProjectedSettlement,
    );
  }

  @override
  bool operator ==(Object other) {
    return ProjectedSettlementMapper.ensureInitialized().equalsValue(
      this as ProjectedSettlement,
      other,
    );
  }

  @override
  int get hashCode {
    return ProjectedSettlementMapper.ensureInitialized().hashValue(
      this as ProjectedSettlement,
    );
  }
}

extension ProjectedSettlementValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ProjectedSettlement, $Out> {
  ProjectedSettlementCopyWith<$R, ProjectedSettlement, $Out>
  get $asProjectedSettlement => $base.as(
    (v, t, t2) => _ProjectedSettlementCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class ProjectedSettlementCopyWith<
  $R,
  $In extends ProjectedSettlement,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, Incident, IncidentCopyWith<$R, Incident, Incident>>
  get incidents;
  AttackOfRoundCopyWith<$R, AttackOfRound, AttackOfRound>? get attackOfRound;
  ListCopyWith<
    $R,
    RankedCompany,
    RankedCompanyCopyWith<$R, RankedCompany, RankedCompany>
  >?
  get ranking;
  BriefingCopyWith<$R, Briefing, Briefing>? get outlook;
  $R call({
    SettlementStep? step,
    int? trustBefore,
    int? trustAfter,
    List<Incident>? incidents,
    AttackOfRound? attackOfRound,
    List<RankedCompany>? ranking,
    Briefing? outlook,
  });
  ProjectedSettlementCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _ProjectedSettlementCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ProjectedSettlement, $Out>
    implements ProjectedSettlementCopyWith<$R, ProjectedSettlement, $Out> {
  _ProjectedSettlementCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ProjectedSettlement> $mapper =
      ProjectedSettlementMapper.ensureInitialized();
  @override
  ListCopyWith<$R, Incident, IncidentCopyWith<$R, Incident, Incident>>
  get incidents => ListCopyWith(
    $value.incidents,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(incidents: v),
  );
  @override
  AttackOfRoundCopyWith<$R, AttackOfRound, AttackOfRound>? get attackOfRound =>
      $value.attackOfRound?.copyWith.$chain((v) => call(attackOfRound: v));
  @override
  ListCopyWith<
    $R,
    RankedCompany,
    RankedCompanyCopyWith<$R, RankedCompany, RankedCompany>
  >?
  get ranking => $value.ranking != null
      ? ListCopyWith(
          $value.ranking!,
          (v, t) => v.copyWith.$chain(t),
          (v) => call(ranking: v),
        )
      : null;
  @override
  BriefingCopyWith<$R, Briefing, Briefing>? get outlook =>
      $value.outlook?.copyWith.$chain((v) => call(outlook: v));
  @override
  $R call({
    SettlementStep? step,
    int? trustBefore,
    int? trustAfter,
    List<Incident>? incidents,
    Object? attackOfRound = $none,
    Object? ranking = $none,
    Object? outlook = $none,
  }) => $apply(
    FieldCopyWithData({
      if (step != null) #step: step,
      if (trustBefore != null) #trustBefore: trustBefore,
      if (trustAfter != null) #trustAfter: trustAfter,
      if (incidents != null) #incidents: incidents,
      if (attackOfRound != $none) #attackOfRound: attackOfRound,
      if (ranking != $none) #ranking: ranking,
      if (outlook != $none) #outlook: outlook,
    }),
  );
  @override
  ProjectedSettlement $make(CopyWithData data) => ProjectedSettlement(
    step: data.get(#step, or: $value.step),
    trustBefore: data.get(#trustBefore, or: $value.trustBefore),
    trustAfter: data.get(#trustAfter, or: $value.trustAfter),
    incidents: data.get(#incidents, or: $value.incidents),
    attackOfRound: data.get(#attackOfRound, or: $value.attackOfRound),
    ranking: data.get(#ranking, or: $value.ranking),
    outlook: data.get(#outlook, or: $value.outlook),
  );

  @override
  ProjectedSettlementCopyWith<$R2, ProjectedSettlement, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _ProjectedSettlementCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class IncidentMapper extends ClassMapperBase<Incident> {
  IncidentMapper._();

  static IncidentMapper? _instance;
  static IncidentMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = IncidentMapper._());
      DeskMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'Incident';

  static String _$name(Incident v) => v.name;
  static const Field<Incident, String> _f$name = Field('name', _$name);
  static int _$deceived(Incident v) => v.deceived;
  static const Field<Incident, int> _f$deceived = Field('deceived', _$deceived);
  static int _$companyCount(Incident v) => v.companyCount;
  static const Field<Incident, int> _f$companyCount = Field(
    'companyCount',
    _$companyCount,
  );
  static Desk _$desk(Incident v) => v.desk;
  static const Field<Incident, Desk> _f$desk = Field('desk', _$desk);
  static int _$trustAfter(Incident v) => v.trustAfter;
  static const Field<Incident, int> _f$trustAfter = Field(
    'trustAfter',
    _$trustAfter,
  );

  @override
  final MappableFields<Incident> fields = const {
    #name: _f$name,
    #deceived: _f$deceived,
    #companyCount: _f$companyCount,
    #desk: _f$desk,
    #trustAfter: _f$trustAfter,
  };

  static Incident _instantiate(DecodingData data) {
    return Incident(
      name: data.dec(_f$name),
      deceived: data.dec(_f$deceived),
      companyCount: data.dec(_f$companyCount),
      desk: data.dec(_f$desk),
      trustAfter: data.dec(_f$trustAfter),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static Incident fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<Incident>(map);
  }

  static Incident fromJson(String json) {
    return ensureInitialized().decodeJson<Incident>(json);
  }
}

mixin IncidentMappable {
  String toJson() {
    return IncidentMapper.ensureInitialized().encodeJson<Incident>(
      this as Incident,
    );
  }

  Map<String, dynamic> toMap() {
    return IncidentMapper.ensureInitialized().encodeMap<Incident>(
      this as Incident,
    );
  }

  IncidentCopyWith<Incident, Incident, Incident> get copyWith =>
      _IncidentCopyWithImpl<Incident, Incident>(
        this as Incident,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return IncidentMapper.ensureInitialized().stringifyValue(this as Incident);
  }

  @override
  bool operator ==(Object other) {
    return IncidentMapper.ensureInitialized().equalsValue(
      this as Incident,
      other,
    );
  }

  @override
  int get hashCode {
    return IncidentMapper.ensureInitialized().hashValue(this as Incident);
  }
}

extension IncidentValueCopy<$R, $Out> on ObjectCopyWith<$R, Incident, $Out> {
  IncidentCopyWith<$R, Incident, $Out> get $asIncident =>
      $base.as((v, t, t2) => _IncidentCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class IncidentCopyWith<$R, $In extends Incident, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? name,
    int? deceived,
    int? companyCount,
    Desk? desk,
    int? trustAfter,
  });
  IncidentCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _IncidentCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, Incident, $Out>
    implements IncidentCopyWith<$R, Incident, $Out> {
  _IncidentCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<Incident> $mapper =
      IncidentMapper.ensureInitialized();
  @override
  $R call({
    String? name,
    int? deceived,
    int? companyCount,
    Desk? desk,
    int? trustAfter,
  }) => $apply(
    FieldCopyWithData({
      if (name != null) #name: name,
      if (deceived != null) #deceived: deceived,
      if (companyCount != null) #companyCount: companyCount,
      if (desk != null) #desk: desk,
      if (trustAfter != null) #trustAfter: trustAfter,
    }),
  );
  @override
  Incident $make(CopyWithData data) => Incident(
    name: data.get(#name, or: $value.name),
    deceived: data.get(#deceived, or: $value.deceived),
    companyCount: data.get(#companyCount, or: $value.companyCount),
    desk: data.get(#desk, or: $value.desk),
    trustAfter: data.get(#trustAfter, or: $value.trustAfter),
  );

  @override
  IncidentCopyWith<$R2, Incident, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _IncidentCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class AttackOfRoundMapper extends ClassMapperBase<AttackOfRound> {
  AttackOfRoundMapper._();

  static AttackOfRoundMapper? _instance;
  static AttackOfRoundMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = AttackOfRoundMapper._());
      CaseResolutionMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'AttackOfRound';

  static String _$name(AttackOfRound v) => v.name;
  static const Field<AttackOfRound, String> _f$name = Field('name', _$name);
  static CaseResolution _$resolution(AttackOfRound v) => v.resolution;
  static const Field<AttackOfRound, CaseResolution> _f$resolution = Field(
    'resolution',
    _$resolution,
  );

  @override
  final MappableFields<AttackOfRound> fields = const {
    #name: _f$name,
    #resolution: _f$resolution,
  };

  static AttackOfRound _instantiate(DecodingData data) {
    return AttackOfRound(
      name: data.dec(_f$name),
      resolution: data.dec(_f$resolution),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static AttackOfRound fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<AttackOfRound>(map);
  }

  static AttackOfRound fromJson(String json) {
    return ensureInitialized().decodeJson<AttackOfRound>(json);
  }
}

mixin AttackOfRoundMappable {
  String toJson() {
    return AttackOfRoundMapper.ensureInitialized().encodeJson<AttackOfRound>(
      this as AttackOfRound,
    );
  }

  Map<String, dynamic> toMap() {
    return AttackOfRoundMapper.ensureInitialized().encodeMap<AttackOfRound>(
      this as AttackOfRound,
    );
  }

  AttackOfRoundCopyWith<AttackOfRound, AttackOfRound, AttackOfRound>
  get copyWith => _AttackOfRoundCopyWithImpl<AttackOfRound, AttackOfRound>(
    this as AttackOfRound,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return AttackOfRoundMapper.ensureInitialized().stringifyValue(
      this as AttackOfRound,
    );
  }

  @override
  bool operator ==(Object other) {
    return AttackOfRoundMapper.ensureInitialized().equalsValue(
      this as AttackOfRound,
      other,
    );
  }

  @override
  int get hashCode {
    return AttackOfRoundMapper.ensureInitialized().hashValue(
      this as AttackOfRound,
    );
  }
}

extension AttackOfRoundValueCopy<$R, $Out>
    on ObjectCopyWith<$R, AttackOfRound, $Out> {
  AttackOfRoundCopyWith<$R, AttackOfRound, $Out> get $asAttackOfRound =>
      $base.as((v, t, t2) => _AttackOfRoundCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class AttackOfRoundCopyWith<$R, $In extends AttackOfRound, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  CaseResolutionCopyWith<$R, CaseResolution, CaseResolution> get resolution;
  $R call({String? name, CaseResolution? resolution});
  AttackOfRoundCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _AttackOfRoundCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, AttackOfRound, $Out>
    implements AttackOfRoundCopyWith<$R, AttackOfRound, $Out> {
  _AttackOfRoundCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<AttackOfRound> $mapper =
      AttackOfRoundMapper.ensureInitialized();
  @override
  CaseResolutionCopyWith<$R, CaseResolution, CaseResolution> get resolution =>
      $value.resolution.copyWith.$chain((v) => call(resolution: v));
  @override
  $R call({String? name, CaseResolution? resolution}) => $apply(
    FieldCopyWithData({
      if (name != null) #name: name,
      if (resolution != null) #resolution: resolution,
    }),
  );
  @override
  AttackOfRound $make(CopyWithData data) => AttackOfRound(
    name: data.get(#name, or: $value.name),
    resolution: data.get(#resolution, or: $value.resolution),
  );

  @override
  AttackOfRoundCopyWith<$R2, AttackOfRound, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _AttackOfRoundCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

