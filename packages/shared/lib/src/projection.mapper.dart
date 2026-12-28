// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'projection.dart';

class ProjectionViewMapper extends ClassMapperBase<ProjectionView> {
  ProjectionViewMapper._();

  static ProjectionViewMapper? _instance;
  static ProjectionViewMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ProjectionViewMapper._());
      CompanySummaryMapper.ensureInitialized();
      GameStatusMapper.ensureInitialized();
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

  @override
  final MappableFields<ProjectionView> fields = const {
    #gameAddress: _f$gameAddress,
    #companies: _f$companies,
    #game: _f$game,
  };

  static ProjectionView _instantiate(DecodingData data) {
    return ProjectionView(
      gameAddress: data.dec(_f$gameAddress),
      companies: data.dec(_f$companies),
      game: data.dec(_f$game),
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
  $R call({
    String? gameAddress,
    List<CompanySummary>? companies,
    GameStatus? game,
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
  $R call({
    String? gameAddress,
    List<CompanySummary>? companies,
    GameStatus? game,
  }) => $apply(
    FieldCopyWithData({
      if (gameAddress != null) #gameAddress: gameAddress,
      if (companies != null) #companies: companies,
      if (game != null) #game: game,
    }),
  );
  @override
  ProjectionView $make(CopyWithData data) => ProjectionView(
    gameAddress: data.get(#gameAddress, or: $value.gameAddress),
    companies: data.get(#companies, or: $value.companies),
    game: data.get(#game, or: $value.game),
  );

  @override
  ProjectionViewCopyWith<$R2, ProjectionView, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ProjectionViewCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

