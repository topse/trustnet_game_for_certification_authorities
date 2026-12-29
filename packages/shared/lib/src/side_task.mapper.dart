// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'side_task.dart';

class SideTaskKindMapper extends EnumMapper<SideTaskKind> {
  SideTaskKindMapper._();

  static SideTaskKindMapper? _instance;
  static SideTaskKindMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SideTaskKindMapper._());
    }
    return _instance!;
  }

  static SideTaskKind fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  SideTaskKind decode(dynamic value) {
    switch (value) {
      case r'chainPuzzle':
        return SideTaskKind.chainPuzzle;
      case r'keyMatch':
        return SideTaskKind.keyMatch;
      case r'certAssembly':
        return SideTaskKind.certAssembly;
      case r'templateBuild':
        return SideTaskKind.templateBuild;
      case r'nameBlitz':
        return SideTaskKind.nameBlitz;
      case r'revocationTimeline':
        return SideTaskKind.revocationTimeline;
      case r'findOriginal':
        return SideTaskKind.findOriginal;
      case r'blastRadius':
        return SideTaskKind.blastRadius;
      case r'breakIn':
        return SideTaskKind.breakIn;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(SideTaskKind self) {
    switch (self) {
      case SideTaskKind.chainPuzzle:
        return r'chainPuzzle';
      case SideTaskKind.keyMatch:
        return r'keyMatch';
      case SideTaskKind.certAssembly:
        return r'certAssembly';
      case SideTaskKind.templateBuild:
        return r'templateBuild';
      case SideTaskKind.nameBlitz:
        return r'nameBlitz';
      case SideTaskKind.revocationTimeline:
        return r'revocationTimeline';
      case SideTaskKind.findOriginal:
        return r'findOriginal';
      case SideTaskKind.blastRadius:
        return r'blastRadius';
      case SideTaskKind.breakIn:
        return r'breakIn';
    }
  }
}

extension SideTaskKindMapperExtension on SideTaskKind {
  String toValue() {
    SideTaskKindMapper.ensureInitialized();
    return MapperContainer.globals.toValue<SideTaskKind>(this) as String;
  }
}

class SideTaskModeMapper extends EnumMapper<SideTaskMode> {
  SideTaskModeMapper._();

  static SideTaskModeMapper? _instance;
  static SideTaskModeMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SideTaskModeMapper._());
    }
    return _instance!;
  }

  static SideTaskMode fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  SideTaskMode decode(dynamic value) {
    switch (value) {
      case r'off':
        return SideTaskMode.off;
      case r'single':
        return SideTaskMode.single;
      case r'duel':
        return SideTaskMode.duel;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(SideTaskMode self) {
    switch (self) {
      case SideTaskMode.off:
        return r'off';
      case SideTaskMode.single:
        return r'single';
      case SideTaskMode.duel:
        return r'duel';
    }
  }
}

extension SideTaskModeMapperExtension on SideTaskMode {
  String toValue() {
    SideTaskModeMapper.ensureInitialized();
    return MapperContainer.globals.toValue<SideTaskMode>(this) as String;
  }
}

class SideTaskStateMapper extends EnumMapper<SideTaskState> {
  SideTaskStateMapper._();

  static SideTaskStateMapper? _instance;
  static SideTaskStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SideTaskStateMapper._());
    }
    return _instance!;
  }

  static SideTaskState fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  SideTaskState decode(dynamic value) {
    switch (value) {
      case r'open':
        return SideTaskState.open;
      case r'solved':
        return SideTaskState.solved;
      case r'notSolved':
        return SideTaskState.notSolved;
      case r'notWorked':
        return SideTaskState.notWorked;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(SideTaskState self) {
    switch (self) {
      case SideTaskState.open:
        return r'open';
      case SideTaskState.solved:
        return r'solved';
      case SideTaskState.notSolved:
        return r'notSolved';
      case SideTaskState.notWorked:
        return r'notWorked';
    }
  }
}

extension SideTaskStateMapperExtension on SideTaskState {
  String toValue() {
    SideTaskStateMapper.ensureInitialized();
    return MapperContainer.globals.toValue<SideTaskState>(this) as String;
  }
}

class DuelOutcomeMapper extends EnumMapper<DuelOutcome> {
  DuelOutcomeMapper._();

  static DuelOutcomeMapper? _instance;
  static DuelOutcomeMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DuelOutcomeMapper._());
    }
    return _instance!;
  }

  static DuelOutcome fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  DuelOutcome decode(dynamic value) {
    switch (value) {
      case r'won':
        return DuelOutcome.won;
      case r'lost':
        return DuelOutcome.lost;
      case r'undecided':
        return DuelOutcome.undecided;
      case r'noWinner':
        return DuelOutcome.noWinner;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(DuelOutcome self) {
    switch (self) {
      case DuelOutcome.won:
        return r'won';
      case DuelOutcome.lost:
        return r'lost';
      case DuelOutcome.undecided:
        return r'undecided';
      case DuelOutcome.noWinner:
        return r'noWinner';
    }
  }
}

extension DuelOutcomeMapperExtension on DuelOutcome {
  String toValue() {
    DuelOutcomeMapper.ensureInitialized();
    return MapperContainer.globals.toValue<DuelOutcome>(this) as String;
  }
}

class TemplateGroupMapper extends EnumMapper<TemplateGroup> {
  TemplateGroupMapper._();

  static TemplateGroupMapper? _instance;
  static TemplateGroupMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TemplateGroupMapper._());
    }
    return _instance!;
  }

  static TemplateGroup fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  TemplateGroup decode(dynamic value) {
    switch (value) {
      case r'ca':
        return TemplateGroup.ca;
      case r'keyUsage':
        return TemplateGroup.keyUsage;
      case r'extendedKeyUsage':
        return TemplateGroup.extendedKeyUsage;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(TemplateGroup self) {
    switch (self) {
      case TemplateGroup.ca:
        return r'ca';
      case TemplateGroup.keyUsage:
        return r'keyUsage';
      case TemplateGroup.extendedKeyUsage:
        return r'extendedKeyUsage';
    }
  }
}

extension TemplateGroupMapperExtension on TemplateGroup {
  String toValue() {
    TemplateGroupMapper.ensureInitialized();
    return MapperContainer.globals.toValue<TemplateGroup>(this) as String;
  }
}

class SideTaskViewMapper extends ClassMapperBase<SideTaskView> {
  SideTaskViewMapper._();

  static SideTaskViewMapper? _instance;
  static SideTaskViewMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SideTaskViewMapper._());
      MapperContainer.globals.useAll([DurationMapper()]);
      SideTaskKindMapper.ensureInitialized();
      SideTaskBoardMapper.ensureInitialized();
      SideTaskStateMapper.ensureInitialized();
      SideTaskResolutionMapper.ensureInitialized();
      DuelMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'SideTaskView';

  static String _$id(SideTaskView v) => v.id;
  static const Field<SideTaskView, String> _f$id = Field('id', _$id);
  static SideTaskKind _$kind(SideTaskView v) => v.kind;
  static const Field<SideTaskView, SideTaskKind> _f$kind = Field(
    'kind',
    _$kind,
  );
  static String _$title(SideTaskView v) => v.title;
  static const Field<SideTaskView, String> _f$title = Field('title', _$title);
  static String _$task(SideTaskView v) => v.task;
  static const Field<SideTaskView, String> _f$task = Field('task', _$task);
  static int _$reward(SideTaskView v) => v.reward;
  static const Field<SideTaskView, int> _f$reward = Field('reward', _$reward);
  static SideTaskBoard _$board(SideTaskView v) => v.board;
  static const Field<SideTaskView, SideTaskBoard> _f$board = Field(
    'board',
    _$board,
  );
  static List<int?> _$answer(SideTaskView v) => v.answer;
  static const Field<SideTaskView, List<int?>> _f$answer = Field(
    'answer',
    _$answer,
  );
  static SideTaskState _$state(SideTaskView v) => v.state;
  static const Field<SideTaskView, SideTaskState> _f$state = Field(
    'state',
    _$state,
  );
  static Duration? _$remaining(SideTaskView v) => v.remaining;
  static const Field<SideTaskView, Duration> _f$remaining = Field(
    'remaining',
    _$remaining,
  );
  static SideTaskResolution? _$resolution(SideTaskView v) => v.resolution;
  static const Field<SideTaskView, SideTaskResolution> _f$resolution = Field(
    'resolution',
    _$resolution,
  );
  static Duel? _$duel(SideTaskView v) => v.duel;
  static const Field<SideTaskView, Duel> _f$duel = Field(
    'duel',
    _$duel,
    opt: true,
  );

  @override
  final MappableFields<SideTaskView> fields = const {
    #id: _f$id,
    #kind: _f$kind,
    #title: _f$title,
    #task: _f$task,
    #reward: _f$reward,
    #board: _f$board,
    #answer: _f$answer,
    #state: _f$state,
    #remaining: _f$remaining,
    #resolution: _f$resolution,
    #duel: _f$duel,
  };

  static SideTaskView _instantiate(DecodingData data) {
    return SideTaskView(
      id: data.dec(_f$id),
      kind: data.dec(_f$kind),
      title: data.dec(_f$title),
      task: data.dec(_f$task),
      reward: data.dec(_f$reward),
      board: data.dec(_f$board),
      answer: data.dec(_f$answer),
      state: data.dec(_f$state),
      remaining: data.dec(_f$remaining),
      resolution: data.dec(_f$resolution),
      duel: data.dec(_f$duel),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static SideTaskView fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SideTaskView>(map);
  }

  static SideTaskView fromJson(String json) {
    return ensureInitialized().decodeJson<SideTaskView>(json);
  }
}

mixin SideTaskViewMappable {
  String toJson() {
    return SideTaskViewMapper.ensureInitialized().encodeJson<SideTaskView>(
      this as SideTaskView,
    );
  }

  Map<String, dynamic> toMap() {
    return SideTaskViewMapper.ensureInitialized().encodeMap<SideTaskView>(
      this as SideTaskView,
    );
  }

  SideTaskViewCopyWith<SideTaskView, SideTaskView, SideTaskView> get copyWith =>
      _SideTaskViewCopyWithImpl<SideTaskView, SideTaskView>(
        this as SideTaskView,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return SideTaskViewMapper.ensureInitialized().stringifyValue(
      this as SideTaskView,
    );
  }

  @override
  bool operator ==(Object other) {
    return SideTaskViewMapper.ensureInitialized().equalsValue(
      this as SideTaskView,
      other,
    );
  }

  @override
  int get hashCode {
    return SideTaskViewMapper.ensureInitialized().hashValue(
      this as SideTaskView,
    );
  }
}

extension SideTaskViewValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SideTaskView, $Out> {
  SideTaskViewCopyWith<$R, SideTaskView, $Out> get $asSideTaskView =>
      $base.as((v, t, t2) => _SideTaskViewCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class SideTaskViewCopyWith<$R, $In extends SideTaskView, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  SideTaskBoardCopyWith<$R, SideTaskBoard, SideTaskBoard> get board;
  ListCopyWith<$R, int?, ObjectCopyWith<$R, int?, int?>?> get answer;
  SideTaskResolutionCopyWith<$R, SideTaskResolution, SideTaskResolution>?
  get resolution;
  DuelCopyWith<$R, Duel, Duel>? get duel;
  $R call({
    String? id,
    SideTaskKind? kind,
    String? title,
    String? task,
    int? reward,
    SideTaskBoard? board,
    List<int?>? answer,
    SideTaskState? state,
    Duration? remaining,
    SideTaskResolution? resolution,
    Duel? duel,
  });
  SideTaskViewCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _SideTaskViewCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SideTaskView, $Out>
    implements SideTaskViewCopyWith<$R, SideTaskView, $Out> {
  _SideTaskViewCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SideTaskView> $mapper =
      SideTaskViewMapper.ensureInitialized();
  @override
  SideTaskBoardCopyWith<$R, SideTaskBoard, SideTaskBoard> get board =>
      $value.board.copyWith.$chain((v) => call(board: v));
  @override
  ListCopyWith<$R, int?, ObjectCopyWith<$R, int?, int?>?> get answer =>
      ListCopyWith(
        $value.answer,
        (v, t) => ObjectCopyWith(v, $identity, t),
        (v) => call(answer: v),
      );
  @override
  SideTaskResolutionCopyWith<$R, SideTaskResolution, SideTaskResolution>?
  get resolution =>
      $value.resolution?.copyWith.$chain((v) => call(resolution: v));
  @override
  DuelCopyWith<$R, Duel, Duel>? get duel =>
      $value.duel?.copyWith.$chain((v) => call(duel: v));
  @override
  $R call({
    String? id,
    SideTaskKind? kind,
    String? title,
    String? task,
    int? reward,
    SideTaskBoard? board,
    List<int?>? answer,
    SideTaskState? state,
    Object? remaining = $none,
    Object? resolution = $none,
    Object? duel = $none,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (kind != null) #kind: kind,
      if (title != null) #title: title,
      if (task != null) #task: task,
      if (reward != null) #reward: reward,
      if (board != null) #board: board,
      if (answer != null) #answer: answer,
      if (state != null) #state: state,
      if (remaining != $none) #remaining: remaining,
      if (resolution != $none) #resolution: resolution,
      if (duel != $none) #duel: duel,
    }),
  );
  @override
  SideTaskView $make(CopyWithData data) => SideTaskView(
    id: data.get(#id, or: $value.id),
    kind: data.get(#kind, or: $value.kind),
    title: data.get(#title, or: $value.title),
    task: data.get(#task, or: $value.task),
    reward: data.get(#reward, or: $value.reward),
    board: data.get(#board, or: $value.board),
    answer: data.get(#answer, or: $value.answer),
    state: data.get(#state, or: $value.state),
    remaining: data.get(#remaining, or: $value.remaining),
    resolution: data.get(#resolution, or: $value.resolution),
    duel: data.get(#duel, or: $value.duel),
  );

  @override
  SideTaskViewCopyWith<$R2, SideTaskView, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _SideTaskViewCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class SideTaskBoardMapper extends ClassMapperBase<SideTaskBoard> {
  SideTaskBoardMapper._();

  static SideTaskBoardMapper? _instance;
  static SideTaskBoardMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SideTaskBoardMapper._());
      ChoiceBoardMapper.ensureInitialized();
      ChainBoardMapper.ensureInitialized();
      TemplateBoardMapper.ensureInitialized();
      NamesBoardMapper.ensureInitialized();
      TimelineBoardMapper.ensureInitialized();
      OriginalBoardMapper.ensureInitialized();
      TreeBoardMapper.ensureInitialized();
      AttackBoardMapper.ensureInitialized();
      DefenceBoardMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'SideTaskBoard';

  @override
  final MappableFields<SideTaskBoard> fields = const {};

  static SideTaskBoard _instantiate(DecodingData data) {
    throw MapperException.missingSubclass(
      'SideTaskBoard',
      'type',
      '${data.value['type']}',
    );
  }

  @override
  final Function instantiate = _instantiate;

  static SideTaskBoard fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SideTaskBoard>(map);
  }

  static SideTaskBoard fromJson(String json) {
    return ensureInitialized().decodeJson<SideTaskBoard>(json);
  }
}

mixin SideTaskBoardMappable {
  String toJson();
  Map<String, dynamic> toMap();
  SideTaskBoardCopyWith<SideTaskBoard, SideTaskBoard, SideTaskBoard>
  get copyWith;
}

abstract class SideTaskBoardCopyWith<$R, $In extends SideTaskBoard, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call();
  SideTaskBoardCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class SideTaskResolutionMapper extends ClassMapperBase<SideTaskResolution> {
  SideTaskResolutionMapper._();

  static SideTaskResolutionMapper? _instance;
  static SideTaskResolutionMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SideTaskResolutionMapper._());
      ChainPictureMapper.ensureInitialized();
      BreakInReportMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'SideTaskResolution';

  static int _$points(SideTaskResolution v) => v.points;
  static const Field<SideTaskResolution, int> _f$points = Field(
    'points',
    _$points,
  );
  static List<int?> _$solution(SideTaskResolution v) => v.solution;
  static const Field<SideTaskResolution, List<int?>> _f$solution = Field(
    'solution',
    _$solution,
  );
  static List<String?> _$notes(SideTaskResolution v) => v.notes;
  static const Field<SideTaskResolution, List<String?>> _f$notes = Field(
    'notes',
    _$notes,
  );
  static String _$explanation(SideTaskResolution v) => v.explanation;
  static const Field<SideTaskResolution, String> _f$explanation = Field(
    'explanation',
    _$explanation,
  );
  static ChainPicture? _$chain(SideTaskResolution v) => v.chain;
  static const Field<SideTaskResolution, ChainPicture> _f$chain = Field(
    'chain',
    _$chain,
    opt: true,
  );
  static BreakInReport? _$breakIn(SideTaskResolution v) => v.breakIn;
  static const Field<SideTaskResolution, BreakInReport> _f$breakIn = Field(
    'breakIn',
    _$breakIn,
    opt: true,
  );

  @override
  final MappableFields<SideTaskResolution> fields = const {
    #points: _f$points,
    #solution: _f$solution,
    #notes: _f$notes,
    #explanation: _f$explanation,
    #chain: _f$chain,
    #breakIn: _f$breakIn,
  };

  static SideTaskResolution _instantiate(DecodingData data) {
    return SideTaskResolution(
      points: data.dec(_f$points),
      solution: data.dec(_f$solution),
      notes: data.dec(_f$notes),
      explanation: data.dec(_f$explanation),
      chain: data.dec(_f$chain),
      breakIn: data.dec(_f$breakIn),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static SideTaskResolution fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SideTaskResolution>(map);
  }

  static SideTaskResolution fromJson(String json) {
    return ensureInitialized().decodeJson<SideTaskResolution>(json);
  }
}

mixin SideTaskResolutionMappable {
  String toJson() {
    return SideTaskResolutionMapper.ensureInitialized()
        .encodeJson<SideTaskResolution>(this as SideTaskResolution);
  }

  Map<String, dynamic> toMap() {
    return SideTaskResolutionMapper.ensureInitialized()
        .encodeMap<SideTaskResolution>(this as SideTaskResolution);
  }

  SideTaskResolutionCopyWith<
    SideTaskResolution,
    SideTaskResolution,
    SideTaskResolution
  >
  get copyWith =>
      _SideTaskResolutionCopyWithImpl<SideTaskResolution, SideTaskResolution>(
        this as SideTaskResolution,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return SideTaskResolutionMapper.ensureInitialized().stringifyValue(
      this as SideTaskResolution,
    );
  }

  @override
  bool operator ==(Object other) {
    return SideTaskResolutionMapper.ensureInitialized().equalsValue(
      this as SideTaskResolution,
      other,
    );
  }

  @override
  int get hashCode {
    return SideTaskResolutionMapper.ensureInitialized().hashValue(
      this as SideTaskResolution,
    );
  }
}

extension SideTaskResolutionValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SideTaskResolution, $Out> {
  SideTaskResolutionCopyWith<$R, SideTaskResolution, $Out>
  get $asSideTaskResolution => $base.as(
    (v, t, t2) => _SideTaskResolutionCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class SideTaskResolutionCopyWith<
  $R,
  $In extends SideTaskResolution,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, int?, ObjectCopyWith<$R, int?, int?>?> get solution;
  ListCopyWith<$R, String?, ObjectCopyWith<$R, String?, String?>?> get notes;
  ChainPictureCopyWith<$R, ChainPicture, ChainPicture>? get chain;
  BreakInReportCopyWith<$R, BreakInReport, BreakInReport>? get breakIn;
  $R call({
    int? points,
    List<int?>? solution,
    List<String?>? notes,
    String? explanation,
    ChainPicture? chain,
    BreakInReport? breakIn,
  });
  SideTaskResolutionCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _SideTaskResolutionCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SideTaskResolution, $Out>
    implements SideTaskResolutionCopyWith<$R, SideTaskResolution, $Out> {
  _SideTaskResolutionCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SideTaskResolution> $mapper =
      SideTaskResolutionMapper.ensureInitialized();
  @override
  ListCopyWith<$R, int?, ObjectCopyWith<$R, int?, int?>?> get solution =>
      ListCopyWith(
        $value.solution,
        (v, t) => ObjectCopyWith(v, $identity, t),
        (v) => call(solution: v),
      );
  @override
  ListCopyWith<$R, String?, ObjectCopyWith<$R, String?, String?>?> get notes =>
      ListCopyWith(
        $value.notes,
        (v, t) => ObjectCopyWith(v, $identity, t),
        (v) => call(notes: v),
      );
  @override
  ChainPictureCopyWith<$R, ChainPicture, ChainPicture>? get chain =>
      $value.chain?.copyWith.$chain((v) => call(chain: v));
  @override
  BreakInReportCopyWith<$R, BreakInReport, BreakInReport>? get breakIn =>
      $value.breakIn?.copyWith.$chain((v) => call(breakIn: v));
  @override
  $R call({
    int? points,
    List<int?>? solution,
    List<String?>? notes,
    String? explanation,
    Object? chain = $none,
    Object? breakIn = $none,
  }) => $apply(
    FieldCopyWithData({
      if (points != null) #points: points,
      if (solution != null) #solution: solution,
      if (notes != null) #notes: notes,
      if (explanation != null) #explanation: explanation,
      if (chain != $none) #chain: chain,
      if (breakIn != $none) #breakIn: breakIn,
    }),
  );
  @override
  SideTaskResolution $make(CopyWithData data) => SideTaskResolution(
    points: data.get(#points, or: $value.points),
    solution: data.get(#solution, or: $value.solution),
    notes: data.get(#notes, or: $value.notes),
    explanation: data.get(#explanation, or: $value.explanation),
    chain: data.get(#chain, or: $value.chain),
    breakIn: data.get(#breakIn, or: $value.breakIn),
  );

  @override
  SideTaskResolutionCopyWith<$R2, SideTaskResolution, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _SideTaskResolutionCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class BreakInReportMapper extends ClassMapperBase<BreakInReport> {
  BreakInReportMapper._();

  static BreakInReportMapper? _instance;
  static BreakInReportMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = BreakInReportMapper._());
      OwnAttackMapper.ensureInitialized();
      ChainPictureMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'BreakInReport';

  static OwnAttack? _$ownAttack(BreakInReport v) => v.ownAttack;
  static const Field<BreakInReport, OwnAttack> _f$ownAttack = Field(
    'ownAttack',
    _$ownAttack,
  );
  static String _$attack(BreakInReport v) => v.attack;
  static const Field<BreakInReport, String> _f$attack = Field(
    'attack',
    _$attack,
  );
  static bool? _$repelled(BreakInReport v) => v.repelled;
  static const Field<BreakInReport, bool> _f$repelled = Field(
    'repelled',
    _$repelled,
  );
  static ChainPicture _$chain(BreakInReport v) => v.chain;
  static const Field<BreakInReport, ChainPicture> _f$chain = Field(
    'chain',
    _$chain,
  );

  @override
  final MappableFields<BreakInReport> fields = const {
    #ownAttack: _f$ownAttack,
    #attack: _f$attack,
    #repelled: _f$repelled,
    #chain: _f$chain,
  };

  static BreakInReport _instantiate(DecodingData data) {
    return BreakInReport(
      ownAttack: data.dec(_f$ownAttack),
      attack: data.dec(_f$attack),
      repelled: data.dec(_f$repelled),
      chain: data.dec(_f$chain),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static BreakInReport fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<BreakInReport>(map);
  }

  static BreakInReport fromJson(String json) {
    return ensureInitialized().decodeJson<BreakInReport>(json);
  }
}

mixin BreakInReportMappable {
  String toJson() {
    return BreakInReportMapper.ensureInitialized().encodeJson<BreakInReport>(
      this as BreakInReport,
    );
  }

  Map<String, dynamic> toMap() {
    return BreakInReportMapper.ensureInitialized().encodeMap<BreakInReport>(
      this as BreakInReport,
    );
  }

  BreakInReportCopyWith<BreakInReport, BreakInReport, BreakInReport>
  get copyWith => _BreakInReportCopyWithImpl<BreakInReport, BreakInReport>(
    this as BreakInReport,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return BreakInReportMapper.ensureInitialized().stringifyValue(
      this as BreakInReport,
    );
  }

  @override
  bool operator ==(Object other) {
    return BreakInReportMapper.ensureInitialized().equalsValue(
      this as BreakInReport,
      other,
    );
  }

  @override
  int get hashCode {
    return BreakInReportMapper.ensureInitialized().hashValue(
      this as BreakInReport,
    );
  }
}

extension BreakInReportValueCopy<$R, $Out>
    on ObjectCopyWith<$R, BreakInReport, $Out> {
  BreakInReportCopyWith<$R, BreakInReport, $Out> get $asBreakInReport =>
      $base.as((v, t, t2) => _BreakInReportCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class BreakInReportCopyWith<$R, $In extends BreakInReport, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  OwnAttackCopyWith<$R, OwnAttack, OwnAttack>? get ownAttack;
  ChainPictureCopyWith<$R, ChainPicture, ChainPicture> get chain;
  $R call({
    OwnAttack? ownAttack,
    String? attack,
    bool? repelled,
    ChainPicture? chain,
  });
  BreakInReportCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _BreakInReportCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, BreakInReport, $Out>
    implements BreakInReportCopyWith<$R, BreakInReport, $Out> {
  _BreakInReportCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<BreakInReport> $mapper =
      BreakInReportMapper.ensureInitialized();
  @override
  OwnAttackCopyWith<$R, OwnAttack, OwnAttack>? get ownAttack =>
      $value.ownAttack?.copyWith.$chain((v) => call(ownAttack: v));
  @override
  ChainPictureCopyWith<$R, ChainPicture, ChainPicture> get chain =>
      $value.chain.copyWith.$chain((v) => call(chain: v));
  @override
  $R call({
    Object? ownAttack = $none,
    String? attack,
    Object? repelled = $none,
    ChainPicture? chain,
  }) => $apply(
    FieldCopyWithData({
      if (ownAttack != $none) #ownAttack: ownAttack,
      if (attack != null) #attack: attack,
      if (repelled != $none) #repelled: repelled,
      if (chain != null) #chain: chain,
    }),
  );
  @override
  BreakInReport $make(CopyWithData data) => BreakInReport(
    ownAttack: data.get(#ownAttack, or: $value.ownAttack),
    attack: data.get(#attack, or: $value.attack),
    repelled: data.get(#repelled, or: $value.repelled),
    chain: data.get(#chain, or: $value.chain),
  );

  @override
  BreakInReportCopyWith<$R2, BreakInReport, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _BreakInReportCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class OwnAttackMapper extends ClassMapperBase<OwnAttack> {
  OwnAttackMapper._();

  static OwnAttackMapper? _instance;
  static OwnAttackMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = OwnAttackMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'OwnAttack';

  static String _$target(OwnAttack v) => v.target;
  static const Field<OwnAttack, String> _f$target = Field('target', _$target);
  static String _$attack(OwnAttack v) => v.attack;
  static const Field<OwnAttack, String> _f$attack = Field('attack', _$attack);
  static bool? _$gotThrough(OwnAttack v) => v.gotThrough;
  static const Field<OwnAttack, bool> _f$gotThrough = Field(
    'gotThrough',
    _$gotThrough,
  );

  @override
  final MappableFields<OwnAttack> fields = const {
    #target: _f$target,
    #attack: _f$attack,
    #gotThrough: _f$gotThrough,
  };

  static OwnAttack _instantiate(DecodingData data) {
    return OwnAttack(
      target: data.dec(_f$target),
      attack: data.dec(_f$attack),
      gotThrough: data.dec(_f$gotThrough),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static OwnAttack fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<OwnAttack>(map);
  }

  static OwnAttack fromJson(String json) {
    return ensureInitialized().decodeJson<OwnAttack>(json);
  }
}

mixin OwnAttackMappable {
  String toJson() {
    return OwnAttackMapper.ensureInitialized().encodeJson<OwnAttack>(
      this as OwnAttack,
    );
  }

  Map<String, dynamic> toMap() {
    return OwnAttackMapper.ensureInitialized().encodeMap<OwnAttack>(
      this as OwnAttack,
    );
  }

  OwnAttackCopyWith<OwnAttack, OwnAttack, OwnAttack> get copyWith =>
      _OwnAttackCopyWithImpl<OwnAttack, OwnAttack>(
        this as OwnAttack,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return OwnAttackMapper.ensureInitialized().stringifyValue(
      this as OwnAttack,
    );
  }

  @override
  bool operator ==(Object other) {
    return OwnAttackMapper.ensureInitialized().equalsValue(
      this as OwnAttack,
      other,
    );
  }

  @override
  int get hashCode {
    return OwnAttackMapper.ensureInitialized().hashValue(this as OwnAttack);
  }
}

extension OwnAttackValueCopy<$R, $Out> on ObjectCopyWith<$R, OwnAttack, $Out> {
  OwnAttackCopyWith<$R, OwnAttack, $Out> get $asOwnAttack =>
      $base.as((v, t, t2) => _OwnAttackCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class OwnAttackCopyWith<$R, $In extends OwnAttack, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? target, String? attack, bool? gotThrough});
  OwnAttackCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _OwnAttackCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, OwnAttack, $Out>
    implements OwnAttackCopyWith<$R, OwnAttack, $Out> {
  _OwnAttackCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<OwnAttack> $mapper =
      OwnAttackMapper.ensureInitialized();
  @override
  $R call({String? target, String? attack, Object? gotThrough = $none}) =>
      $apply(
        FieldCopyWithData({
          if (target != null) #target: target,
          if (attack != null) #attack: attack,
          if (gotThrough != $none) #gotThrough: gotThrough,
        }),
      );
  @override
  OwnAttack $make(CopyWithData data) => OwnAttack(
    target: data.get(#target, or: $value.target),
    attack: data.get(#attack, or: $value.attack),
    gotThrough: data.get(#gotThrough, or: $value.gotThrough),
  );

  @override
  OwnAttackCopyWith<$R2, OwnAttack, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _OwnAttackCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class DuelMapper extends ClassMapperBase<Duel> {
  DuelMapper._();

  static DuelMapper? _instance;
  static DuelMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DuelMapper._());
      DuelOpponentMapper.ensureInitialized();
      DuelOutcomeMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'Duel';

  static List<DuelOpponent> _$opponents(Duel v) => v.opponents;
  static const Field<Duel, List<DuelOpponent>> _f$opponents = Field(
    'opponents',
    _$opponents,
  );
  static int _$bonus(Duel v) => v.bonus;
  static const Field<Duel, int> _f$bonus = Field('bonus', _$bonus);
  static DuelOutcome? _$outcome(Duel v) => v.outcome;
  static const Field<Duel, DuelOutcome> _f$outcome = Field(
    'outcome',
    _$outcome,
  );
  static String? _$winner(Duel v) => v.winner;
  static const Field<Duel, String> _f$winner = Field('winner', _$winner);

  @override
  final MappableFields<Duel> fields = const {
    #opponents: _f$opponents,
    #bonus: _f$bonus,
    #outcome: _f$outcome,
    #winner: _f$winner,
  };

  static Duel _instantiate(DecodingData data) {
    return Duel(
      opponents: data.dec(_f$opponents),
      bonus: data.dec(_f$bonus),
      outcome: data.dec(_f$outcome),
      winner: data.dec(_f$winner),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static Duel fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<Duel>(map);
  }

  static Duel fromJson(String json) {
    return ensureInitialized().decodeJson<Duel>(json);
  }
}

mixin DuelMappable {
  String toJson() {
    return DuelMapper.ensureInitialized().encodeJson<Duel>(this as Duel);
  }

  Map<String, dynamic> toMap() {
    return DuelMapper.ensureInitialized().encodeMap<Duel>(this as Duel);
  }

  DuelCopyWith<Duel, Duel, Duel> get copyWith =>
      _DuelCopyWithImpl<Duel, Duel>(this as Duel, $identity, $identity);
  @override
  String toString() {
    return DuelMapper.ensureInitialized().stringifyValue(this as Duel);
  }

  @override
  bool operator ==(Object other) {
    return DuelMapper.ensureInitialized().equalsValue(this as Duel, other);
  }

  @override
  int get hashCode {
    return DuelMapper.ensureInitialized().hashValue(this as Duel);
  }
}

extension DuelValueCopy<$R, $Out> on ObjectCopyWith<$R, Duel, $Out> {
  DuelCopyWith<$R, Duel, $Out> get $asDuel =>
      $base.as((v, t, t2) => _DuelCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class DuelCopyWith<$R, $In extends Duel, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    DuelOpponent,
    DuelOpponentCopyWith<$R, DuelOpponent, DuelOpponent>
  >
  get opponents;
  $R call({
    List<DuelOpponent>? opponents,
    int? bonus,
    DuelOutcome? outcome,
    String? winner,
  });
  DuelCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _DuelCopyWithImpl<$R, $Out> extends ClassCopyWithBase<$R, Duel, $Out>
    implements DuelCopyWith<$R, Duel, $Out> {
  _DuelCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<Duel> $mapper = DuelMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    DuelOpponent,
    DuelOpponentCopyWith<$R, DuelOpponent, DuelOpponent>
  >
  get opponents => ListCopyWith(
    $value.opponents,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(opponents: v),
  );
  @override
  $R call({
    List<DuelOpponent>? opponents,
    int? bonus,
    Object? outcome = $none,
    Object? winner = $none,
  }) => $apply(
    FieldCopyWithData({
      if (opponents != null) #opponents: opponents,
      if (bonus != null) #bonus: bonus,
      if (outcome != $none) #outcome: outcome,
      if (winner != $none) #winner: winner,
    }),
  );
  @override
  Duel $make(CopyWithData data) => Duel(
    opponents: data.get(#opponents, or: $value.opponents),
    bonus: data.get(#bonus, or: $value.bonus),
    outcome: data.get(#outcome, or: $value.outcome),
    winner: data.get(#winner, or: $value.winner),
  );

  @override
  DuelCopyWith<$R2, Duel, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _DuelCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class DuelOpponentMapper extends ClassMapperBase<DuelOpponent> {
  DuelOpponentMapper._();

  static DuelOpponentMapper? _instance;
  static DuelOpponentMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DuelOpponentMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'DuelOpponent';

  static String _$name(DuelOpponent v) => v.name;
  static const Field<DuelOpponent, String> _f$name = Field('name', _$name);
  static bool _$finished(DuelOpponent v) => v.finished;
  static const Field<DuelOpponent, bool> _f$finished = Field(
    'finished',
    _$finished,
  );

  @override
  final MappableFields<DuelOpponent> fields = const {
    #name: _f$name,
    #finished: _f$finished,
  };

  static DuelOpponent _instantiate(DecodingData data) {
    return DuelOpponent(
      name: data.dec(_f$name),
      finished: data.dec(_f$finished),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static DuelOpponent fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DuelOpponent>(map);
  }

  static DuelOpponent fromJson(String json) {
    return ensureInitialized().decodeJson<DuelOpponent>(json);
  }
}

mixin DuelOpponentMappable {
  String toJson() {
    return DuelOpponentMapper.ensureInitialized().encodeJson<DuelOpponent>(
      this as DuelOpponent,
    );
  }

  Map<String, dynamic> toMap() {
    return DuelOpponentMapper.ensureInitialized().encodeMap<DuelOpponent>(
      this as DuelOpponent,
    );
  }

  DuelOpponentCopyWith<DuelOpponent, DuelOpponent, DuelOpponent> get copyWith =>
      _DuelOpponentCopyWithImpl<DuelOpponent, DuelOpponent>(
        this as DuelOpponent,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return DuelOpponentMapper.ensureInitialized().stringifyValue(
      this as DuelOpponent,
    );
  }

  @override
  bool operator ==(Object other) {
    return DuelOpponentMapper.ensureInitialized().equalsValue(
      this as DuelOpponent,
      other,
    );
  }

  @override
  int get hashCode {
    return DuelOpponentMapper.ensureInitialized().hashValue(
      this as DuelOpponent,
    );
  }
}

extension DuelOpponentValueCopy<$R, $Out>
    on ObjectCopyWith<$R, DuelOpponent, $Out> {
  DuelOpponentCopyWith<$R, DuelOpponent, $Out> get $asDuelOpponent =>
      $base.as((v, t, t2) => _DuelOpponentCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class DuelOpponentCopyWith<$R, $In extends DuelOpponent, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? name, bool? finished});
  DuelOpponentCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _DuelOpponentCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DuelOpponent, $Out>
    implements DuelOpponentCopyWith<$R, DuelOpponent, $Out> {
  _DuelOpponentCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DuelOpponent> $mapper =
      DuelOpponentMapper.ensureInitialized();
  @override
  $R call({String? name, bool? finished}) => $apply(
    FieldCopyWithData({
      if (name != null) #name: name,
      if (finished != null) #finished: finished,
    }),
  );
  @override
  DuelOpponent $make(CopyWithData data) => DuelOpponent(
    name: data.get(#name, or: $value.name),
    finished: data.get(#finished, or: $value.finished),
  );

  @override
  DuelOpponentCopyWith<$R2, DuelOpponent, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DuelOpponentCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ChoiceBoardMapper extends SubClassMapperBase<ChoiceBoard> {
  ChoiceBoardMapper._();

  static ChoiceBoardMapper? _instance;
  static ChoiceBoardMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ChoiceBoardMapper._());
      SideTaskBoardMapper.ensureInitialized().addSubMapper(_instance!);
    }
    return _instance!;
  }

  @override
  final String id = 'ChoiceBoard';

  static List<String> _$rows(ChoiceBoard v) => v.rows;
  static const Field<ChoiceBoard, List<String>> _f$rows = Field('rows', _$rows);
  static List<String> _$options(ChoiceBoard v) => v.options;
  static const Field<ChoiceBoard, List<String>> _f$options = Field(
    'options',
    _$options,
  );

  @override
  final MappableFields<ChoiceBoard> fields = const {
    #rows: _f$rows,
    #options: _f$options,
  };

  @override
  final String discriminatorKey = 'type';
  @override
  final dynamic discriminatorValue = 'choice';
  @override
  late final ClassMapperBase superMapper =
      SideTaskBoardMapper.ensureInitialized();

  static ChoiceBoard _instantiate(DecodingData data) {
    return ChoiceBoard(rows: data.dec(_f$rows), options: data.dec(_f$options));
  }

  @override
  final Function instantiate = _instantiate;

  static ChoiceBoard fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ChoiceBoard>(map);
  }

  static ChoiceBoard fromJson(String json) {
    return ensureInitialized().decodeJson<ChoiceBoard>(json);
  }
}

mixin ChoiceBoardMappable {
  String toJson() {
    return ChoiceBoardMapper.ensureInitialized().encodeJson<ChoiceBoard>(
      this as ChoiceBoard,
    );
  }

  Map<String, dynamic> toMap() {
    return ChoiceBoardMapper.ensureInitialized().encodeMap<ChoiceBoard>(
      this as ChoiceBoard,
    );
  }

  ChoiceBoardCopyWith<ChoiceBoard, ChoiceBoard, ChoiceBoard> get copyWith =>
      _ChoiceBoardCopyWithImpl<ChoiceBoard, ChoiceBoard>(
        this as ChoiceBoard,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ChoiceBoardMapper.ensureInitialized().stringifyValue(
      this as ChoiceBoard,
    );
  }

  @override
  bool operator ==(Object other) {
    return ChoiceBoardMapper.ensureInitialized().equalsValue(
      this as ChoiceBoard,
      other,
    );
  }

  @override
  int get hashCode {
    return ChoiceBoardMapper.ensureInitialized().hashValue(this as ChoiceBoard);
  }
}

extension ChoiceBoardValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ChoiceBoard, $Out> {
  ChoiceBoardCopyWith<$R, ChoiceBoard, $Out> get $asChoiceBoard =>
      $base.as((v, t, t2) => _ChoiceBoardCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ChoiceBoardCopyWith<$R, $In extends ChoiceBoard, $Out>
    implements SideTaskBoardCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get rows;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get options;
  @override
  $R call({List<String>? rows, List<String>? options});
  ChoiceBoardCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ChoiceBoardCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ChoiceBoard, $Out>
    implements ChoiceBoardCopyWith<$R, ChoiceBoard, $Out> {
  _ChoiceBoardCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ChoiceBoard> $mapper =
      ChoiceBoardMapper.ensureInitialized();
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get rows =>
      ListCopyWith(
        $value.rows,
        (v, t) => ObjectCopyWith(v, $identity, t),
        (v) => call(rows: v),
      );
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get options =>
      ListCopyWith(
        $value.options,
        (v, t) => ObjectCopyWith(v, $identity, t),
        (v) => call(options: v),
      );
  @override
  $R call({List<String>? rows, List<String>? options}) => $apply(
    FieldCopyWithData({
      if (rows != null) #rows: rows,
      if (options != null) #options: options,
    }),
  );
  @override
  ChoiceBoard $make(CopyWithData data) => ChoiceBoard(
    rows: data.get(#rows, or: $value.rows),
    options: data.get(#options, or: $value.options),
  );

  @override
  ChoiceBoardCopyWith<$R2, ChoiceBoard, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ChoiceBoardCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ChainBoardMapper extends SubClassMapperBase<ChainBoard> {
  ChainBoardMapper._();

  static ChainBoardMapper? _instance;
  static ChainBoardMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ChainBoardMapper._());
      SideTaskBoardMapper.ensureInitialized().addSubMapper(_instance!);
      CertificateDetailsMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ChainBoard';

  static CertificateDetails _$certificate(ChainBoard v) => v.certificate;
  static const Field<ChainBoard, CertificateDetails> _f$certificate = Field(
    'certificate',
    _$certificate,
  );
  static List<CertificateDetails> _$cards(ChainBoard v) => v.cards;
  static const Field<ChainBoard, List<CertificateDetails>> _f$cards = Field(
    'cards',
    _$cards,
  );

  @override
  final MappableFields<ChainBoard> fields = const {
    #certificate: _f$certificate,
    #cards: _f$cards,
  };

  @override
  final String discriminatorKey = 'type';
  @override
  final dynamic discriminatorValue = 'chain';
  @override
  late final ClassMapperBase superMapper =
      SideTaskBoardMapper.ensureInitialized();

  static ChainBoard _instantiate(DecodingData data) {
    return ChainBoard(
      certificate: data.dec(_f$certificate),
      cards: data.dec(_f$cards),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ChainBoard fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ChainBoard>(map);
  }

  static ChainBoard fromJson(String json) {
    return ensureInitialized().decodeJson<ChainBoard>(json);
  }
}

mixin ChainBoardMappable {
  String toJson() {
    return ChainBoardMapper.ensureInitialized().encodeJson<ChainBoard>(
      this as ChainBoard,
    );
  }

  Map<String, dynamic> toMap() {
    return ChainBoardMapper.ensureInitialized().encodeMap<ChainBoard>(
      this as ChainBoard,
    );
  }

  ChainBoardCopyWith<ChainBoard, ChainBoard, ChainBoard> get copyWith =>
      _ChainBoardCopyWithImpl<ChainBoard, ChainBoard>(
        this as ChainBoard,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ChainBoardMapper.ensureInitialized().stringifyValue(
      this as ChainBoard,
    );
  }

  @override
  bool operator ==(Object other) {
    return ChainBoardMapper.ensureInitialized().equalsValue(
      this as ChainBoard,
      other,
    );
  }

  @override
  int get hashCode {
    return ChainBoardMapper.ensureInitialized().hashValue(this as ChainBoard);
  }
}

extension ChainBoardValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ChainBoard, $Out> {
  ChainBoardCopyWith<$R, ChainBoard, $Out> get $asChainBoard =>
      $base.as((v, t, t2) => _ChainBoardCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ChainBoardCopyWith<$R, $In extends ChainBoard, $Out>
    implements SideTaskBoardCopyWith<$R, $In, $Out> {
  CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  get certificate;
  ListCopyWith<
    $R,
    CertificateDetails,
    CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  >
  get cards;
  @override
  $R call({CertificateDetails? certificate, List<CertificateDetails>? cards});
  ChainBoardCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ChainBoardCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ChainBoard, $Out>
    implements ChainBoardCopyWith<$R, ChainBoard, $Out> {
  _ChainBoardCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ChainBoard> $mapper =
      ChainBoardMapper.ensureInitialized();
  @override
  CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  get certificate =>
      $value.certificate.copyWith.$chain((v) => call(certificate: v));
  @override
  ListCopyWith<
    $R,
    CertificateDetails,
    CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  >
  get cards => ListCopyWith(
    $value.cards,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(cards: v),
  );
  @override
  $R call({CertificateDetails? certificate, List<CertificateDetails>? cards}) =>
      $apply(
        FieldCopyWithData({
          if (certificate != null) #certificate: certificate,
          if (cards != null) #cards: cards,
        }),
      );
  @override
  ChainBoard $make(CopyWithData data) => ChainBoard(
    certificate: data.get(#certificate, or: $value.certificate),
    cards: data.get(#cards, or: $value.cards),
  );

  @override
  ChainBoardCopyWith<$R2, ChainBoard, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ChainBoardCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class TemplateBoardMapper extends SubClassMapperBase<TemplateBoard> {
  TemplateBoardMapper._();

  static TemplateBoardMapper? _instance;
  static TemplateBoardMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TemplateBoardMapper._());
      SideTaskBoardMapper.ensureInitialized().addSubMapper(_instance!);
      TemplateSwitchMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'TemplateBoard';

  static String _$order(TemplateBoard v) => v.order;
  static const Field<TemplateBoard, String> _f$order = Field('order', _$order);
  static List<TemplateSwitch> _$switches(TemplateBoard v) => v.switches;
  static const Field<TemplateBoard, List<TemplateSwitch>> _f$switches = Field(
    'switches',
    _$switches,
  );

  @override
  final MappableFields<TemplateBoard> fields = const {
    #order: _f$order,
    #switches: _f$switches,
  };

  @override
  final String discriminatorKey = 'type';
  @override
  final dynamic discriminatorValue = 'template';
  @override
  late final ClassMapperBase superMapper =
      SideTaskBoardMapper.ensureInitialized();

  static TemplateBoard _instantiate(DecodingData data) {
    return TemplateBoard(
      order: data.dec(_f$order),
      switches: data.dec(_f$switches),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static TemplateBoard fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<TemplateBoard>(map);
  }

  static TemplateBoard fromJson(String json) {
    return ensureInitialized().decodeJson<TemplateBoard>(json);
  }
}

mixin TemplateBoardMappable {
  String toJson() {
    return TemplateBoardMapper.ensureInitialized().encodeJson<TemplateBoard>(
      this as TemplateBoard,
    );
  }

  Map<String, dynamic> toMap() {
    return TemplateBoardMapper.ensureInitialized().encodeMap<TemplateBoard>(
      this as TemplateBoard,
    );
  }

  TemplateBoardCopyWith<TemplateBoard, TemplateBoard, TemplateBoard>
  get copyWith => _TemplateBoardCopyWithImpl<TemplateBoard, TemplateBoard>(
    this as TemplateBoard,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return TemplateBoardMapper.ensureInitialized().stringifyValue(
      this as TemplateBoard,
    );
  }

  @override
  bool operator ==(Object other) {
    return TemplateBoardMapper.ensureInitialized().equalsValue(
      this as TemplateBoard,
      other,
    );
  }

  @override
  int get hashCode {
    return TemplateBoardMapper.ensureInitialized().hashValue(
      this as TemplateBoard,
    );
  }
}

extension TemplateBoardValueCopy<$R, $Out>
    on ObjectCopyWith<$R, TemplateBoard, $Out> {
  TemplateBoardCopyWith<$R, TemplateBoard, $Out> get $asTemplateBoard =>
      $base.as((v, t, t2) => _TemplateBoardCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class TemplateBoardCopyWith<$R, $In extends TemplateBoard, $Out>
    implements SideTaskBoardCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    TemplateSwitch,
    TemplateSwitchCopyWith<$R, TemplateSwitch, TemplateSwitch>
  >
  get switches;
  @override
  $R call({String? order, List<TemplateSwitch>? switches});
  TemplateBoardCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _TemplateBoardCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, TemplateBoard, $Out>
    implements TemplateBoardCopyWith<$R, TemplateBoard, $Out> {
  _TemplateBoardCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<TemplateBoard> $mapper =
      TemplateBoardMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    TemplateSwitch,
    TemplateSwitchCopyWith<$R, TemplateSwitch, TemplateSwitch>
  >
  get switches => ListCopyWith(
    $value.switches,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(switches: v),
  );
  @override
  $R call({String? order, List<TemplateSwitch>? switches}) => $apply(
    FieldCopyWithData({
      if (order != null) #order: order,
      if (switches != null) #switches: switches,
    }),
  );
  @override
  TemplateBoard $make(CopyWithData data) => TemplateBoard(
    order: data.get(#order, or: $value.order),
    switches: data.get(#switches, or: $value.switches),
  );

  @override
  TemplateBoardCopyWith<$R2, TemplateBoard, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _TemplateBoardCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class TemplateSwitchMapper extends ClassMapperBase<TemplateSwitch> {
  TemplateSwitchMapper._();

  static TemplateSwitchMapper? _instance;
  static TemplateSwitchMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TemplateSwitchMapper._());
      TemplateGroupMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'TemplateSwitch';

  static TemplateGroup _$group(TemplateSwitch v) => v.group;
  static const Field<TemplateSwitch, TemplateGroup> _f$group = Field(
    'group',
    _$group,
  );
  static String _$label(TemplateSwitch v) => v.label;
  static const Field<TemplateSwitch, String> _f$label = Field('label', _$label);

  @override
  final MappableFields<TemplateSwitch> fields = const {
    #group: _f$group,
    #label: _f$label,
  };

  static TemplateSwitch _instantiate(DecodingData data) {
    return TemplateSwitch(group: data.dec(_f$group), label: data.dec(_f$label));
  }

  @override
  final Function instantiate = _instantiate;

  static TemplateSwitch fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<TemplateSwitch>(map);
  }

  static TemplateSwitch fromJson(String json) {
    return ensureInitialized().decodeJson<TemplateSwitch>(json);
  }
}

mixin TemplateSwitchMappable {
  String toJson() {
    return TemplateSwitchMapper.ensureInitialized().encodeJson<TemplateSwitch>(
      this as TemplateSwitch,
    );
  }

  Map<String, dynamic> toMap() {
    return TemplateSwitchMapper.ensureInitialized().encodeMap<TemplateSwitch>(
      this as TemplateSwitch,
    );
  }

  TemplateSwitchCopyWith<TemplateSwitch, TemplateSwitch, TemplateSwitch>
  get copyWith => _TemplateSwitchCopyWithImpl<TemplateSwitch, TemplateSwitch>(
    this as TemplateSwitch,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return TemplateSwitchMapper.ensureInitialized().stringifyValue(
      this as TemplateSwitch,
    );
  }

  @override
  bool operator ==(Object other) {
    return TemplateSwitchMapper.ensureInitialized().equalsValue(
      this as TemplateSwitch,
      other,
    );
  }

  @override
  int get hashCode {
    return TemplateSwitchMapper.ensureInitialized().hashValue(
      this as TemplateSwitch,
    );
  }
}

extension TemplateSwitchValueCopy<$R, $Out>
    on ObjectCopyWith<$R, TemplateSwitch, $Out> {
  TemplateSwitchCopyWith<$R, TemplateSwitch, $Out> get $asTemplateSwitch =>
      $base.as((v, t, t2) => _TemplateSwitchCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class TemplateSwitchCopyWith<$R, $In extends TemplateSwitch, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({TemplateGroup? group, String? label});
  TemplateSwitchCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _TemplateSwitchCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, TemplateSwitch, $Out>
    implements TemplateSwitchCopyWith<$R, TemplateSwitch, $Out> {
  _TemplateSwitchCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<TemplateSwitch> $mapper =
      TemplateSwitchMapper.ensureInitialized();
  @override
  $R call({TemplateGroup? group, String? label}) => $apply(
    FieldCopyWithData({
      if (group != null) #group: group,
      if (label != null) #label: label,
    }),
  );
  @override
  TemplateSwitch $make(CopyWithData data) => TemplateSwitch(
    group: data.get(#group, or: $value.group),
    label: data.get(#label, or: $value.label),
  );

  @override
  TemplateSwitchCopyWith<$R2, TemplateSwitch, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _TemplateSwitchCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class NamesBoardMapper extends SubClassMapperBase<NamesBoard> {
  NamesBoardMapper._();

  static NamesBoardMapper? _instance;
  static NamesBoardMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = NamesBoardMapper._());
      SideTaskBoardMapper.ensureInitialized().addSubMapper(_instance!);
      NamePairMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'NamesBoard';

  static List<NamePair> _$pairs(NamesBoard v) => v.pairs;
  static const Field<NamesBoard, List<NamePair>> _f$pairs = Field(
    'pairs',
    _$pairs,
  );

  @override
  final MappableFields<NamesBoard> fields = const {#pairs: _f$pairs};

  @override
  final String discriminatorKey = 'type';
  @override
  final dynamic discriminatorValue = 'names';
  @override
  late final ClassMapperBase superMapper =
      SideTaskBoardMapper.ensureInitialized();

  static NamesBoard _instantiate(DecodingData data) {
    return NamesBoard(pairs: data.dec(_f$pairs));
  }

  @override
  final Function instantiate = _instantiate;

  static NamesBoard fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<NamesBoard>(map);
  }

  static NamesBoard fromJson(String json) {
    return ensureInitialized().decodeJson<NamesBoard>(json);
  }
}

mixin NamesBoardMappable {
  String toJson() {
    return NamesBoardMapper.ensureInitialized().encodeJson<NamesBoard>(
      this as NamesBoard,
    );
  }

  Map<String, dynamic> toMap() {
    return NamesBoardMapper.ensureInitialized().encodeMap<NamesBoard>(
      this as NamesBoard,
    );
  }

  NamesBoardCopyWith<NamesBoard, NamesBoard, NamesBoard> get copyWith =>
      _NamesBoardCopyWithImpl<NamesBoard, NamesBoard>(
        this as NamesBoard,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return NamesBoardMapper.ensureInitialized().stringifyValue(
      this as NamesBoard,
    );
  }

  @override
  bool operator ==(Object other) {
    return NamesBoardMapper.ensureInitialized().equalsValue(
      this as NamesBoard,
      other,
    );
  }

  @override
  int get hashCode {
    return NamesBoardMapper.ensureInitialized().hashValue(this as NamesBoard);
  }
}

extension NamesBoardValueCopy<$R, $Out>
    on ObjectCopyWith<$R, NamesBoard, $Out> {
  NamesBoardCopyWith<$R, NamesBoard, $Out> get $asNamesBoard =>
      $base.as((v, t, t2) => _NamesBoardCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class NamesBoardCopyWith<$R, $In extends NamesBoard, $Out>
    implements SideTaskBoardCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, NamePair, NamePairCopyWith<$R, NamePair, NamePair>>
  get pairs;
  @override
  $R call({List<NamePair>? pairs});
  NamesBoardCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _NamesBoardCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, NamesBoard, $Out>
    implements NamesBoardCopyWith<$R, NamesBoard, $Out> {
  _NamesBoardCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<NamesBoard> $mapper =
      NamesBoardMapper.ensureInitialized();
  @override
  ListCopyWith<$R, NamePair, NamePairCopyWith<$R, NamePair, NamePair>>
  get pairs => ListCopyWith(
    $value.pairs,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(pairs: v),
  );
  @override
  $R call({List<NamePair>? pairs}) =>
      $apply(FieldCopyWithData({if (pairs != null) #pairs: pairs}));
  @override
  NamesBoard $make(CopyWithData data) =>
      NamesBoard(pairs: data.get(#pairs, or: $value.pairs));

  @override
  NamesBoardCopyWith<$R2, NamesBoard, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _NamesBoardCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class NamePairMapper extends ClassMapperBase<NamePair> {
  NamePairMapper._();

  static NamePairMapper? _instance;
  static NamePairMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = NamePairMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'NamePair';

  static String _$certificateName(NamePair v) => v.certificateName;
  static const Field<NamePair, String> _f$certificateName = Field(
    'certificateName',
    _$certificateName,
  );
  static String _$target(NamePair v) => v.target;
  static const Field<NamePair, String> _f$target = Field('target', _$target);

  @override
  final MappableFields<NamePair> fields = const {
    #certificateName: _f$certificateName,
    #target: _f$target,
  };

  static NamePair _instantiate(DecodingData data) {
    return NamePair(
      certificateName: data.dec(_f$certificateName),
      target: data.dec(_f$target),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static NamePair fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<NamePair>(map);
  }

  static NamePair fromJson(String json) {
    return ensureInitialized().decodeJson<NamePair>(json);
  }
}

mixin NamePairMappable {
  String toJson() {
    return NamePairMapper.ensureInitialized().encodeJson<NamePair>(
      this as NamePair,
    );
  }

  Map<String, dynamic> toMap() {
    return NamePairMapper.ensureInitialized().encodeMap<NamePair>(
      this as NamePair,
    );
  }

  NamePairCopyWith<NamePair, NamePair, NamePair> get copyWith =>
      _NamePairCopyWithImpl<NamePair, NamePair>(
        this as NamePair,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return NamePairMapper.ensureInitialized().stringifyValue(this as NamePair);
  }

  @override
  bool operator ==(Object other) {
    return NamePairMapper.ensureInitialized().equalsValue(
      this as NamePair,
      other,
    );
  }

  @override
  int get hashCode {
    return NamePairMapper.ensureInitialized().hashValue(this as NamePair);
  }
}

extension NamePairValueCopy<$R, $Out> on ObjectCopyWith<$R, NamePair, $Out> {
  NamePairCopyWith<$R, NamePair, $Out> get $asNamePair =>
      $base.as((v, t, t2) => _NamePairCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class NamePairCopyWith<$R, $In extends NamePair, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? certificateName, String? target});
  NamePairCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _NamePairCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, NamePair, $Out>
    implements NamePairCopyWith<$R, NamePair, $Out> {
  _NamePairCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<NamePair> $mapper =
      NamePairMapper.ensureInitialized();
  @override
  $R call({String? certificateName, String? target}) => $apply(
    FieldCopyWithData({
      if (certificateName != null) #certificateName: certificateName,
      if (target != null) #target: target,
    }),
  );
  @override
  NamePair $make(CopyWithData data) => NamePair(
    certificateName: data.get(#certificateName, or: $value.certificateName),
    target: data.get(#target, or: $value.target),
  );

  @override
  NamePairCopyWith<$R2, NamePair, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _NamePairCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class TimelineBoardMapper extends SubClassMapperBase<TimelineBoard> {
  TimelineBoardMapper._();

  static TimelineBoardMapper? _instance;
  static TimelineBoardMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TimelineBoardMapper._());
      SideTaskBoardMapper.ensureInitialized().addSubMapper(_instance!);
      MapperContainer.globals.useAll([DurationMapper()]);
      TimelineEventMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'TimelineBoard';

  static List<TimelineEvent> _$events(TimelineBoard v) => v.events;
  static const Field<TimelineBoard, List<TimelineEvent>> _f$events = Field(
    'events',
    _$events,
  );
  static List<Duration> _$attempts(TimelineBoard v) => v.attempts;
  static const Field<TimelineBoard, List<Duration>> _f$attempts = Field(
    'attempts',
    _$attempts,
  );
  static List<String> _$options(TimelineBoard v) => v.options;
  static const Field<TimelineBoard, List<String>> _f$options = Field(
    'options',
    _$options,
  );

  @override
  final MappableFields<TimelineBoard> fields = const {
    #events: _f$events,
    #attempts: _f$attempts,
    #options: _f$options,
  };

  @override
  final String discriminatorKey = 'type';
  @override
  final dynamic discriminatorValue = 'timeline';
  @override
  late final ClassMapperBase superMapper =
      SideTaskBoardMapper.ensureInitialized();

  static TimelineBoard _instantiate(DecodingData data) {
    return TimelineBoard(
      events: data.dec(_f$events),
      attempts: data.dec(_f$attempts),
      options: data.dec(_f$options),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static TimelineBoard fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<TimelineBoard>(map);
  }

  static TimelineBoard fromJson(String json) {
    return ensureInitialized().decodeJson<TimelineBoard>(json);
  }
}

mixin TimelineBoardMappable {
  String toJson() {
    return TimelineBoardMapper.ensureInitialized().encodeJson<TimelineBoard>(
      this as TimelineBoard,
    );
  }

  Map<String, dynamic> toMap() {
    return TimelineBoardMapper.ensureInitialized().encodeMap<TimelineBoard>(
      this as TimelineBoard,
    );
  }

  TimelineBoardCopyWith<TimelineBoard, TimelineBoard, TimelineBoard>
  get copyWith => _TimelineBoardCopyWithImpl<TimelineBoard, TimelineBoard>(
    this as TimelineBoard,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return TimelineBoardMapper.ensureInitialized().stringifyValue(
      this as TimelineBoard,
    );
  }

  @override
  bool operator ==(Object other) {
    return TimelineBoardMapper.ensureInitialized().equalsValue(
      this as TimelineBoard,
      other,
    );
  }

  @override
  int get hashCode {
    return TimelineBoardMapper.ensureInitialized().hashValue(
      this as TimelineBoard,
    );
  }
}

extension TimelineBoardValueCopy<$R, $Out>
    on ObjectCopyWith<$R, TimelineBoard, $Out> {
  TimelineBoardCopyWith<$R, TimelineBoard, $Out> get $asTimelineBoard =>
      $base.as((v, t, t2) => _TimelineBoardCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class TimelineBoardCopyWith<$R, $In extends TimelineBoard, $Out>
    implements SideTaskBoardCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    TimelineEvent,
    TimelineEventCopyWith<$R, TimelineEvent, TimelineEvent>
  >
  get events;
  ListCopyWith<$R, Duration, ObjectCopyWith<$R, Duration, Duration>>
  get attempts;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get options;
  @override
  $R call({
    List<TimelineEvent>? events,
    List<Duration>? attempts,
    List<String>? options,
  });
  TimelineBoardCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _TimelineBoardCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, TimelineBoard, $Out>
    implements TimelineBoardCopyWith<$R, TimelineBoard, $Out> {
  _TimelineBoardCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<TimelineBoard> $mapper =
      TimelineBoardMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    TimelineEvent,
    TimelineEventCopyWith<$R, TimelineEvent, TimelineEvent>
  >
  get events => ListCopyWith(
    $value.events,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(events: v),
  );
  @override
  ListCopyWith<$R, Duration, ObjectCopyWith<$R, Duration, Duration>>
  get attempts => ListCopyWith(
    $value.attempts,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(attempts: v),
  );
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get options =>
      ListCopyWith(
        $value.options,
        (v, t) => ObjectCopyWith(v, $identity, t),
        (v) => call(options: v),
      );
  @override
  $R call({
    List<TimelineEvent>? events,
    List<Duration>? attempts,
    List<String>? options,
  }) => $apply(
    FieldCopyWithData({
      if (events != null) #events: events,
      if (attempts != null) #attempts: attempts,
      if (options != null) #options: options,
    }),
  );
  @override
  TimelineBoard $make(CopyWithData data) => TimelineBoard(
    events: data.get(#events, or: $value.events),
    attempts: data.get(#attempts, or: $value.attempts),
    options: data.get(#options, or: $value.options),
  );

  @override
  TimelineBoardCopyWith<$R2, TimelineBoard, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _TimelineBoardCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class TimelineEventMapper extends ClassMapperBase<TimelineEvent> {
  TimelineEventMapper._();

  static TimelineEventMapper? _instance;
  static TimelineEventMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TimelineEventMapper._());
      MapperContainer.globals.useAll([DurationMapper()]);
    }
    return _instance!;
  }

  @override
  final String id = 'TimelineEvent';

  static Duration _$time(TimelineEvent v) => v.time;
  static const Field<TimelineEvent, Duration> _f$time = Field('time', _$time);
  static String _$text(TimelineEvent v) => v.text;
  static const Field<TimelineEvent, String> _f$text = Field('text', _$text);

  @override
  final MappableFields<TimelineEvent> fields = const {
    #time: _f$time,
    #text: _f$text,
  };

  static TimelineEvent _instantiate(DecodingData data) {
    return TimelineEvent(time: data.dec(_f$time), text: data.dec(_f$text));
  }

  @override
  final Function instantiate = _instantiate;

  static TimelineEvent fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<TimelineEvent>(map);
  }

  static TimelineEvent fromJson(String json) {
    return ensureInitialized().decodeJson<TimelineEvent>(json);
  }
}

mixin TimelineEventMappable {
  String toJson() {
    return TimelineEventMapper.ensureInitialized().encodeJson<TimelineEvent>(
      this as TimelineEvent,
    );
  }

  Map<String, dynamic> toMap() {
    return TimelineEventMapper.ensureInitialized().encodeMap<TimelineEvent>(
      this as TimelineEvent,
    );
  }

  TimelineEventCopyWith<TimelineEvent, TimelineEvent, TimelineEvent>
  get copyWith => _TimelineEventCopyWithImpl<TimelineEvent, TimelineEvent>(
    this as TimelineEvent,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return TimelineEventMapper.ensureInitialized().stringifyValue(
      this as TimelineEvent,
    );
  }

  @override
  bool operator ==(Object other) {
    return TimelineEventMapper.ensureInitialized().equalsValue(
      this as TimelineEvent,
      other,
    );
  }

  @override
  int get hashCode {
    return TimelineEventMapper.ensureInitialized().hashValue(
      this as TimelineEvent,
    );
  }
}

extension TimelineEventValueCopy<$R, $Out>
    on ObjectCopyWith<$R, TimelineEvent, $Out> {
  TimelineEventCopyWith<$R, TimelineEvent, $Out> get $asTimelineEvent =>
      $base.as((v, t, t2) => _TimelineEventCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class TimelineEventCopyWith<$R, $In extends TimelineEvent, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({Duration? time, String? text});
  TimelineEventCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _TimelineEventCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, TimelineEvent, $Out>
    implements TimelineEventCopyWith<$R, TimelineEvent, $Out> {
  _TimelineEventCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<TimelineEvent> $mapper =
      TimelineEventMapper.ensureInitialized();
  @override
  $R call({Duration? time, String? text}) => $apply(
    FieldCopyWithData({
      if (time != null) #time: time,
      if (text != null) #text: text,
    }),
  );
  @override
  TimelineEvent $make(CopyWithData data) => TimelineEvent(
    time: data.get(#time, or: $value.time),
    text: data.get(#text, or: $value.text),
  );

  @override
  TimelineEventCopyWith<$R2, TimelineEvent, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _TimelineEventCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class OriginalBoardMapper extends SubClassMapperBase<OriginalBoard> {
  OriginalBoardMapper._();

  static OriginalBoardMapper? _instance;
  static OriginalBoardMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = OriginalBoardMapper._());
      SideTaskBoardMapper.ensureInitialized().addSubMapper(_instance!);
      SignedContentMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'OriginalBoard';

  static String _$issuer(OriginalBoard v) => v.issuer;
  static const Field<OriginalBoard, String> _f$issuer = Field(
    'issuer',
    _$issuer,
  );
  static String _$signature(OriginalBoard v) => v.signature;
  static const Field<OriginalBoard, String> _f$signature = Field(
    'signature',
    _$signature,
  );
  static List<SignedContent> _$contents(OriginalBoard v) => v.contents;
  static const Field<OriginalBoard, List<SignedContent>> _f$contents = Field(
    'contents',
    _$contents,
  );

  @override
  final MappableFields<OriginalBoard> fields = const {
    #issuer: _f$issuer,
    #signature: _f$signature,
    #contents: _f$contents,
  };

  @override
  final String discriminatorKey = 'type';
  @override
  final dynamic discriminatorValue = 'original';
  @override
  late final ClassMapperBase superMapper =
      SideTaskBoardMapper.ensureInitialized();

  static OriginalBoard _instantiate(DecodingData data) {
    return OriginalBoard(
      issuer: data.dec(_f$issuer),
      signature: data.dec(_f$signature),
      contents: data.dec(_f$contents),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static OriginalBoard fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<OriginalBoard>(map);
  }

  static OriginalBoard fromJson(String json) {
    return ensureInitialized().decodeJson<OriginalBoard>(json);
  }
}

mixin OriginalBoardMappable {
  String toJson() {
    return OriginalBoardMapper.ensureInitialized().encodeJson<OriginalBoard>(
      this as OriginalBoard,
    );
  }

  Map<String, dynamic> toMap() {
    return OriginalBoardMapper.ensureInitialized().encodeMap<OriginalBoard>(
      this as OriginalBoard,
    );
  }

  OriginalBoardCopyWith<OriginalBoard, OriginalBoard, OriginalBoard>
  get copyWith => _OriginalBoardCopyWithImpl<OriginalBoard, OriginalBoard>(
    this as OriginalBoard,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return OriginalBoardMapper.ensureInitialized().stringifyValue(
      this as OriginalBoard,
    );
  }

  @override
  bool operator ==(Object other) {
    return OriginalBoardMapper.ensureInitialized().equalsValue(
      this as OriginalBoard,
      other,
    );
  }

  @override
  int get hashCode {
    return OriginalBoardMapper.ensureInitialized().hashValue(
      this as OriginalBoard,
    );
  }
}

extension OriginalBoardValueCopy<$R, $Out>
    on ObjectCopyWith<$R, OriginalBoard, $Out> {
  OriginalBoardCopyWith<$R, OriginalBoard, $Out> get $asOriginalBoard =>
      $base.as((v, t, t2) => _OriginalBoardCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class OriginalBoardCopyWith<$R, $In extends OriginalBoard, $Out>
    implements SideTaskBoardCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    SignedContent,
    SignedContentCopyWith<$R, SignedContent, SignedContent>
  >
  get contents;
  @override
  $R call({String? issuer, String? signature, List<SignedContent>? contents});
  OriginalBoardCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _OriginalBoardCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, OriginalBoard, $Out>
    implements OriginalBoardCopyWith<$R, OriginalBoard, $Out> {
  _OriginalBoardCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<OriginalBoard> $mapper =
      OriginalBoardMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    SignedContent,
    SignedContentCopyWith<$R, SignedContent, SignedContent>
  >
  get contents => ListCopyWith(
    $value.contents,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(contents: v),
  );
  @override
  $R call({String? issuer, String? signature, List<SignedContent>? contents}) =>
      $apply(
        FieldCopyWithData({
          if (issuer != null) #issuer: issuer,
          if (signature != null) #signature: signature,
          if (contents != null) #contents: contents,
        }),
      );
  @override
  OriginalBoard $make(CopyWithData data) => OriginalBoard(
    issuer: data.get(#issuer, or: $value.issuer),
    signature: data.get(#signature, or: $value.signature),
    contents: data.get(#contents, or: $value.contents),
  );

  @override
  OriginalBoardCopyWith<$R2, OriginalBoard, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _OriginalBoardCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class SignedContentMapper extends ClassMapperBase<SignedContent> {
  SignedContentMapper._();

  static SignedContentMapper? _instance;
  static SignedContentMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SignedContentMapper._());
      ContentFieldMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'SignedContent';

  static List<ContentField> _$fields(SignedContent v) => v.fields;
  static const Field<SignedContent, List<ContentField>> _f$fields = Field(
    'fields',
    _$fields,
  );

  @override
  final MappableFields<SignedContent> fields = const {#fields: _f$fields};

  static SignedContent _instantiate(DecodingData data) {
    return SignedContent(fields: data.dec(_f$fields));
  }

  @override
  final Function instantiate = _instantiate;

  static SignedContent fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SignedContent>(map);
  }

  static SignedContent fromJson(String json) {
    return ensureInitialized().decodeJson<SignedContent>(json);
  }
}

mixin SignedContentMappable {
  String toJson() {
    return SignedContentMapper.ensureInitialized().encodeJson<SignedContent>(
      this as SignedContent,
    );
  }

  Map<String, dynamic> toMap() {
    return SignedContentMapper.ensureInitialized().encodeMap<SignedContent>(
      this as SignedContent,
    );
  }

  SignedContentCopyWith<SignedContent, SignedContent, SignedContent>
  get copyWith => _SignedContentCopyWithImpl<SignedContent, SignedContent>(
    this as SignedContent,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return SignedContentMapper.ensureInitialized().stringifyValue(
      this as SignedContent,
    );
  }

  @override
  bool operator ==(Object other) {
    return SignedContentMapper.ensureInitialized().equalsValue(
      this as SignedContent,
      other,
    );
  }

  @override
  int get hashCode {
    return SignedContentMapper.ensureInitialized().hashValue(
      this as SignedContent,
    );
  }
}

extension SignedContentValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SignedContent, $Out> {
  SignedContentCopyWith<$R, SignedContent, $Out> get $asSignedContent =>
      $base.as((v, t, t2) => _SignedContentCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class SignedContentCopyWith<$R, $In extends SignedContent, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    ContentField,
    ContentFieldCopyWith<$R, ContentField, ContentField>
  >
  get fields;
  $R call({List<ContentField>? fields});
  SignedContentCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _SignedContentCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SignedContent, $Out>
    implements SignedContentCopyWith<$R, SignedContent, $Out> {
  _SignedContentCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SignedContent> $mapper =
      SignedContentMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    ContentField,
    ContentFieldCopyWith<$R, ContentField, ContentField>
  >
  get fields => ListCopyWith(
    $value.fields,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(fields: v),
  );
  @override
  $R call({List<ContentField>? fields}) =>
      $apply(FieldCopyWithData({if (fields != null) #fields: fields}));
  @override
  SignedContent $make(CopyWithData data) =>
      SignedContent(fields: data.get(#fields, or: $value.fields));

  @override
  SignedContentCopyWith<$R2, SignedContent, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _SignedContentCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ContentFieldMapper extends ClassMapperBase<ContentField> {
  ContentFieldMapper._();

  static ContentFieldMapper? _instance;
  static ContentFieldMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ContentFieldMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'ContentField';

  static String _$label(ContentField v) => v.label;
  static const Field<ContentField, String> _f$label = Field('label', _$label);
  static String _$value(ContentField v) => v.value;
  static const Field<ContentField, String> _f$value = Field('value', _$value);

  @override
  final MappableFields<ContentField> fields = const {
    #label: _f$label,
    #value: _f$value,
  };

  static ContentField _instantiate(DecodingData data) {
    return ContentField(label: data.dec(_f$label), value: data.dec(_f$value));
  }

  @override
  final Function instantiate = _instantiate;

  static ContentField fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ContentField>(map);
  }

  static ContentField fromJson(String json) {
    return ensureInitialized().decodeJson<ContentField>(json);
  }
}

mixin ContentFieldMappable {
  String toJson() {
    return ContentFieldMapper.ensureInitialized().encodeJson<ContentField>(
      this as ContentField,
    );
  }

  Map<String, dynamic> toMap() {
    return ContentFieldMapper.ensureInitialized().encodeMap<ContentField>(
      this as ContentField,
    );
  }

  ContentFieldCopyWith<ContentField, ContentField, ContentField> get copyWith =>
      _ContentFieldCopyWithImpl<ContentField, ContentField>(
        this as ContentField,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ContentFieldMapper.ensureInitialized().stringifyValue(
      this as ContentField,
    );
  }

  @override
  bool operator ==(Object other) {
    return ContentFieldMapper.ensureInitialized().equalsValue(
      this as ContentField,
      other,
    );
  }

  @override
  int get hashCode {
    return ContentFieldMapper.ensureInitialized().hashValue(
      this as ContentField,
    );
  }
}

extension ContentFieldValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ContentField, $Out> {
  ContentFieldCopyWith<$R, ContentField, $Out> get $asContentField =>
      $base.as((v, t, t2) => _ContentFieldCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ContentFieldCopyWith<$R, $In extends ContentField, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? label, String? value});
  ContentFieldCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ContentFieldCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ContentField, $Out>
    implements ContentFieldCopyWith<$R, ContentField, $Out> {
  _ContentFieldCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ContentField> $mapper =
      ContentFieldMapper.ensureInitialized();
  @override
  $R call({String? label, String? value}) => $apply(
    FieldCopyWithData({
      if (label != null) #label: label,
      if (value != null) #value: value,
    }),
  );
  @override
  ContentField $make(CopyWithData data) => ContentField(
    label: data.get(#label, or: $value.label),
    value: data.get(#value, or: $value.value),
  );

  @override
  ContentFieldCopyWith<$R2, ContentField, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ContentFieldCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class TreeBoardMapper extends SubClassMapperBase<TreeBoard> {
  TreeBoardMapper._();

  static TreeBoardMapper? _instance;
  static TreeBoardMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TreeBoardMapper._());
      SideTaskBoardMapper.ensureInitialized().addSubMapper(_instance!);
      TreeNodeMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'TreeBoard';

  static String _$incident(TreeBoard v) => v.incident;
  static const Field<TreeBoard, String> _f$incident = Field(
    'incident',
    _$incident,
  );
  static List<TreeNode> _$nodes(TreeBoard v) => v.nodes;
  static const Field<TreeBoard, List<TreeNode>> _f$nodes = Field(
    'nodes',
    _$nodes,
  );

  @override
  final MappableFields<TreeBoard> fields = const {
    #incident: _f$incident,
    #nodes: _f$nodes,
  };

  @override
  final String discriminatorKey = 'type';
  @override
  final dynamic discriminatorValue = 'tree';
  @override
  late final ClassMapperBase superMapper =
      SideTaskBoardMapper.ensureInitialized();

  static TreeBoard _instantiate(DecodingData data) {
    return TreeBoard(
      incident: data.dec(_f$incident),
      nodes: data.dec(_f$nodes),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static TreeBoard fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<TreeBoard>(map);
  }

  static TreeBoard fromJson(String json) {
    return ensureInitialized().decodeJson<TreeBoard>(json);
  }
}

mixin TreeBoardMappable {
  String toJson() {
    return TreeBoardMapper.ensureInitialized().encodeJson<TreeBoard>(
      this as TreeBoard,
    );
  }

  Map<String, dynamic> toMap() {
    return TreeBoardMapper.ensureInitialized().encodeMap<TreeBoard>(
      this as TreeBoard,
    );
  }

  TreeBoardCopyWith<TreeBoard, TreeBoard, TreeBoard> get copyWith =>
      _TreeBoardCopyWithImpl<TreeBoard, TreeBoard>(
        this as TreeBoard,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return TreeBoardMapper.ensureInitialized().stringifyValue(
      this as TreeBoard,
    );
  }

  @override
  bool operator ==(Object other) {
    return TreeBoardMapper.ensureInitialized().equalsValue(
      this as TreeBoard,
      other,
    );
  }

  @override
  int get hashCode {
    return TreeBoardMapper.ensureInitialized().hashValue(this as TreeBoard);
  }
}

extension TreeBoardValueCopy<$R, $Out> on ObjectCopyWith<$R, TreeBoard, $Out> {
  TreeBoardCopyWith<$R, TreeBoard, $Out> get $asTreeBoard =>
      $base.as((v, t, t2) => _TreeBoardCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class TreeBoardCopyWith<$R, $In extends TreeBoard, $Out>
    implements SideTaskBoardCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, TreeNode, TreeNodeCopyWith<$R, TreeNode, TreeNode>>
  get nodes;
  @override
  $R call({String? incident, List<TreeNode>? nodes});
  TreeBoardCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _TreeBoardCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, TreeBoard, $Out>
    implements TreeBoardCopyWith<$R, TreeBoard, $Out> {
  _TreeBoardCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<TreeBoard> $mapper =
      TreeBoardMapper.ensureInitialized();
  @override
  ListCopyWith<$R, TreeNode, TreeNodeCopyWith<$R, TreeNode, TreeNode>>
  get nodes => ListCopyWith(
    $value.nodes,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(nodes: v),
  );
  @override
  $R call({String? incident, List<TreeNode>? nodes}) => $apply(
    FieldCopyWithData({
      if (incident != null) #incident: incident,
      if (nodes != null) #nodes: nodes,
    }),
  );
  @override
  TreeBoard $make(CopyWithData data) => TreeBoard(
    incident: data.get(#incident, or: $value.incident),
    nodes: data.get(#nodes, or: $value.nodes),
  );

  @override
  TreeBoardCopyWith<$R2, TreeBoard, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _TreeBoardCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class TreeNodeMapper extends ClassMapperBase<TreeNode> {
  TreeNodeMapper._();

  static TreeNodeMapper? _instance;
  static TreeNodeMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TreeNodeMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'TreeNode';

  static String _$name(TreeNode v) => v.name;
  static const Field<TreeNode, String> _f$name = Field('name', _$name);
  static int? _$parent(TreeNode v) => v.parent;
  static const Field<TreeNode, int> _f$parent = Field('parent', _$parent);

  @override
  final MappableFields<TreeNode> fields = const {
    #name: _f$name,
    #parent: _f$parent,
  };

  static TreeNode _instantiate(DecodingData data) {
    return TreeNode(name: data.dec(_f$name), parent: data.dec(_f$parent));
  }

  @override
  final Function instantiate = _instantiate;

  static TreeNode fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<TreeNode>(map);
  }

  static TreeNode fromJson(String json) {
    return ensureInitialized().decodeJson<TreeNode>(json);
  }
}

mixin TreeNodeMappable {
  String toJson() {
    return TreeNodeMapper.ensureInitialized().encodeJson<TreeNode>(
      this as TreeNode,
    );
  }

  Map<String, dynamic> toMap() {
    return TreeNodeMapper.ensureInitialized().encodeMap<TreeNode>(
      this as TreeNode,
    );
  }

  TreeNodeCopyWith<TreeNode, TreeNode, TreeNode> get copyWith =>
      _TreeNodeCopyWithImpl<TreeNode, TreeNode>(
        this as TreeNode,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return TreeNodeMapper.ensureInitialized().stringifyValue(this as TreeNode);
  }

  @override
  bool operator ==(Object other) {
    return TreeNodeMapper.ensureInitialized().equalsValue(
      this as TreeNode,
      other,
    );
  }

  @override
  int get hashCode {
    return TreeNodeMapper.ensureInitialized().hashValue(this as TreeNode);
  }
}

extension TreeNodeValueCopy<$R, $Out> on ObjectCopyWith<$R, TreeNode, $Out> {
  TreeNodeCopyWith<$R, TreeNode, $Out> get $asTreeNode =>
      $base.as((v, t, t2) => _TreeNodeCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class TreeNodeCopyWith<$R, $In extends TreeNode, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? name, int? parent});
  TreeNodeCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _TreeNodeCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, TreeNode, $Out>
    implements TreeNodeCopyWith<$R, TreeNode, $Out> {
  _TreeNodeCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<TreeNode> $mapper =
      TreeNodeMapper.ensureInitialized();
  @override
  $R call({String? name, Object? parent = $none}) => $apply(
    FieldCopyWithData({
      if (name != null) #name: name,
      if (parent != $none) #parent: parent,
    }),
  );
  @override
  TreeNode $make(CopyWithData data) => TreeNode(
    name: data.get(#name, or: $value.name),
    parent: data.get(#parent, or: $value.parent),
  );

  @override
  TreeNodeCopyWith<$R2, TreeNode, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _TreeNodeCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class AttackBoardMapper extends SubClassMapperBase<AttackBoard> {
  AttackBoardMapper._();

  static AttackBoardMapper? _instance;
  static AttackBoardMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = AttackBoardMapper._());
      SideTaskBoardMapper.ensureInitialized().addSubMapper(_instance!);
      BreakInAttackMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'AttackBoard';

  static String _$target(AttackBoard v) => v.target;
  static const Field<AttackBoard, String> _f$target = Field('target', _$target);
  static List<BreakInAttack> _$attacks(AttackBoard v) => v.attacks;
  static const Field<AttackBoard, List<BreakInAttack>> _f$attacks = Field(
    'attacks',
    _$attacks,
  );
  static int _$positions(AttackBoard v) => v.positions;
  static const Field<AttackBoard, int> _f$positions = Field(
    'positions',
    _$positions,
  );

  @override
  final MappableFields<AttackBoard> fields = const {
    #target: _f$target,
    #attacks: _f$attacks,
    #positions: _f$positions,
  };

  @override
  final String discriminatorKey = 'type';
  @override
  final dynamic discriminatorValue = 'attack';
  @override
  late final ClassMapperBase superMapper =
      SideTaskBoardMapper.ensureInitialized();

  static AttackBoard _instantiate(DecodingData data) {
    return AttackBoard(
      target: data.dec(_f$target),
      attacks: data.dec(_f$attacks),
      positions: data.dec(_f$positions),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static AttackBoard fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<AttackBoard>(map);
  }

  static AttackBoard fromJson(String json) {
    return ensureInitialized().decodeJson<AttackBoard>(json);
  }
}

mixin AttackBoardMappable {
  String toJson() {
    return AttackBoardMapper.ensureInitialized().encodeJson<AttackBoard>(
      this as AttackBoard,
    );
  }

  Map<String, dynamic> toMap() {
    return AttackBoardMapper.ensureInitialized().encodeMap<AttackBoard>(
      this as AttackBoard,
    );
  }

  AttackBoardCopyWith<AttackBoard, AttackBoard, AttackBoard> get copyWith =>
      _AttackBoardCopyWithImpl<AttackBoard, AttackBoard>(
        this as AttackBoard,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return AttackBoardMapper.ensureInitialized().stringifyValue(
      this as AttackBoard,
    );
  }

  @override
  bool operator ==(Object other) {
    return AttackBoardMapper.ensureInitialized().equalsValue(
      this as AttackBoard,
      other,
    );
  }

  @override
  int get hashCode {
    return AttackBoardMapper.ensureInitialized().hashValue(this as AttackBoard);
  }
}

extension AttackBoardValueCopy<$R, $Out>
    on ObjectCopyWith<$R, AttackBoard, $Out> {
  AttackBoardCopyWith<$R, AttackBoard, $Out> get $asAttackBoard =>
      $base.as((v, t, t2) => _AttackBoardCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class AttackBoardCopyWith<$R, $In extends AttackBoard, $Out>
    implements SideTaskBoardCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    BreakInAttack,
    BreakInAttackCopyWith<$R, BreakInAttack, BreakInAttack>
  >
  get attacks;
  @override
  $R call({String? target, List<BreakInAttack>? attacks, int? positions});
  AttackBoardCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _AttackBoardCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, AttackBoard, $Out>
    implements AttackBoardCopyWith<$R, AttackBoard, $Out> {
  _AttackBoardCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<AttackBoard> $mapper =
      AttackBoardMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    BreakInAttack,
    BreakInAttackCopyWith<$R, BreakInAttack, BreakInAttack>
  >
  get attacks => ListCopyWith(
    $value.attacks,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(attacks: v),
  );
  @override
  $R call({String? target, List<BreakInAttack>? attacks, int? positions}) =>
      $apply(
        FieldCopyWithData({
          if (target != null) #target: target,
          if (attacks != null) #attacks: attacks,
          if (positions != null) #positions: positions,
        }),
      );
  @override
  AttackBoard $make(CopyWithData data) => AttackBoard(
    target: data.get(#target, or: $value.target),
    attacks: data.get(#attacks, or: $value.attacks),
    positions: data.get(#positions, or: $value.positions),
  );

  @override
  AttackBoardCopyWith<$R2, AttackBoard, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _AttackBoardCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class BreakInAttackMapper extends ClassMapperBase<BreakInAttack> {
  BreakInAttackMapper._();

  static BreakInAttackMapper? _instance;
  static BreakInAttackMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = BreakInAttackMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'BreakInAttack';

  static String _$name(BreakInAttack v) => v.name;
  static const Field<BreakInAttack, String> _f$name = Field('name', _$name);
  static String _$appearance(BreakInAttack v) => v.appearance;
  static const Field<BreakInAttack, String> _f$appearance = Field(
    'appearance',
    _$appearance,
  );

  @override
  final MappableFields<BreakInAttack> fields = const {
    #name: _f$name,
    #appearance: _f$appearance,
  };

  static BreakInAttack _instantiate(DecodingData data) {
    return BreakInAttack(
      name: data.dec(_f$name),
      appearance: data.dec(_f$appearance),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static BreakInAttack fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<BreakInAttack>(map);
  }

  static BreakInAttack fromJson(String json) {
    return ensureInitialized().decodeJson<BreakInAttack>(json);
  }
}

mixin BreakInAttackMappable {
  String toJson() {
    return BreakInAttackMapper.ensureInitialized().encodeJson<BreakInAttack>(
      this as BreakInAttack,
    );
  }

  Map<String, dynamic> toMap() {
    return BreakInAttackMapper.ensureInitialized().encodeMap<BreakInAttack>(
      this as BreakInAttack,
    );
  }

  BreakInAttackCopyWith<BreakInAttack, BreakInAttack, BreakInAttack>
  get copyWith => _BreakInAttackCopyWithImpl<BreakInAttack, BreakInAttack>(
    this as BreakInAttack,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return BreakInAttackMapper.ensureInitialized().stringifyValue(
      this as BreakInAttack,
    );
  }

  @override
  bool operator ==(Object other) {
    return BreakInAttackMapper.ensureInitialized().equalsValue(
      this as BreakInAttack,
      other,
    );
  }

  @override
  int get hashCode {
    return BreakInAttackMapper.ensureInitialized().hashValue(
      this as BreakInAttack,
    );
  }
}

extension BreakInAttackValueCopy<$R, $Out>
    on ObjectCopyWith<$R, BreakInAttack, $Out> {
  BreakInAttackCopyWith<$R, BreakInAttack, $Out> get $asBreakInAttack =>
      $base.as((v, t, t2) => _BreakInAttackCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class BreakInAttackCopyWith<$R, $In extends BreakInAttack, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? name, String? appearance});
  BreakInAttackCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _BreakInAttackCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, BreakInAttack, $Out>
    implements BreakInAttackCopyWith<$R, BreakInAttack, $Out> {
  _BreakInAttackCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<BreakInAttack> $mapper =
      BreakInAttackMapper.ensureInitialized();
  @override
  $R call({String? name, String? appearance}) => $apply(
    FieldCopyWithData({
      if (name != null) #name: name,
      if (appearance != null) #appearance: appearance,
    }),
  );
  @override
  BreakInAttack $make(CopyWithData data) => BreakInAttack(
    name: data.get(#name, or: $value.name),
    appearance: data.get(#appearance, or: $value.appearance),
  );

  @override
  BreakInAttackCopyWith<$R2, BreakInAttack, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _BreakInAttackCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class DefenceBoardMapper extends SubClassMapperBase<DefenceBoard> {
  DefenceBoardMapper._();

  static DefenceBoardMapper? _instance;
  static DefenceBoardMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DefenceBoardMapper._());
      SideTaskBoardMapper.ensureInitialized().addSubMapper(_instance!);
      DefenceConnectionMapper.ensureInitialized();
      RejectionReasonMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'DefenceBoard';

  static String? _$attacker(DefenceBoard v) => v.attacker;
  static const Field<DefenceBoard, String> _f$attacker = Field(
    'attacker',
    _$attacker,
  );
  static List<DefenceConnection> _$connections(DefenceBoard v) => v.connections;
  static const Field<DefenceBoard, List<DefenceConnection>> _f$connections =
      Field('connections', _$connections);
  static List<RejectionReason> _$reasons(DefenceBoard v) => v.reasons;
  static const Field<DefenceBoard, List<RejectionReason>> _f$reasons = Field(
    'reasons',
    _$reasons,
  );

  @override
  final MappableFields<DefenceBoard> fields = const {
    #attacker: _f$attacker,
    #connections: _f$connections,
    #reasons: _f$reasons,
  };

  @override
  final String discriminatorKey = 'type';
  @override
  final dynamic discriminatorValue = 'defence';
  @override
  late final ClassMapperBase superMapper =
      SideTaskBoardMapper.ensureInitialized();

  static DefenceBoard _instantiate(DecodingData data) {
    return DefenceBoard(
      attacker: data.dec(_f$attacker),
      connections: data.dec(_f$connections),
      reasons: data.dec(_f$reasons),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static DefenceBoard fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DefenceBoard>(map);
  }

  static DefenceBoard fromJson(String json) {
    return ensureInitialized().decodeJson<DefenceBoard>(json);
  }
}

mixin DefenceBoardMappable {
  String toJson() {
    return DefenceBoardMapper.ensureInitialized().encodeJson<DefenceBoard>(
      this as DefenceBoard,
    );
  }

  Map<String, dynamic> toMap() {
    return DefenceBoardMapper.ensureInitialized().encodeMap<DefenceBoard>(
      this as DefenceBoard,
    );
  }

  DefenceBoardCopyWith<DefenceBoard, DefenceBoard, DefenceBoard> get copyWith =>
      _DefenceBoardCopyWithImpl<DefenceBoard, DefenceBoard>(
        this as DefenceBoard,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return DefenceBoardMapper.ensureInitialized().stringifyValue(
      this as DefenceBoard,
    );
  }

  @override
  bool operator ==(Object other) {
    return DefenceBoardMapper.ensureInitialized().equalsValue(
      this as DefenceBoard,
      other,
    );
  }

  @override
  int get hashCode {
    return DefenceBoardMapper.ensureInitialized().hashValue(
      this as DefenceBoard,
    );
  }
}

extension DefenceBoardValueCopy<$R, $Out>
    on ObjectCopyWith<$R, DefenceBoard, $Out> {
  DefenceBoardCopyWith<$R, DefenceBoard, $Out> get $asDefenceBoard =>
      $base.as((v, t, t2) => _DefenceBoardCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class DefenceBoardCopyWith<$R, $In extends DefenceBoard, $Out>
    implements SideTaskBoardCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    DefenceConnection,
    DefenceConnectionCopyWith<$R, DefenceConnection, DefenceConnection>
  >
  get connections;
  ListCopyWith<
    $R,
    RejectionReason,
    ObjectCopyWith<$R, RejectionReason, RejectionReason>
  >
  get reasons;
  @override
  $R call({
    String? attacker,
    List<DefenceConnection>? connections,
    List<RejectionReason>? reasons,
  });
  DefenceBoardCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _DefenceBoardCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DefenceBoard, $Out>
    implements DefenceBoardCopyWith<$R, DefenceBoard, $Out> {
  _DefenceBoardCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DefenceBoard> $mapper =
      DefenceBoardMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    DefenceConnection,
    DefenceConnectionCopyWith<$R, DefenceConnection, DefenceConnection>
  >
  get connections => ListCopyWith(
    $value.connections,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(connections: v),
  );
  @override
  ListCopyWith<
    $R,
    RejectionReason,
    ObjectCopyWith<$R, RejectionReason, RejectionReason>
  >
  get reasons => ListCopyWith(
    $value.reasons,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(reasons: v),
  );
  @override
  $R call({
    Object? attacker = $none,
    List<DefenceConnection>? connections,
    List<RejectionReason>? reasons,
  }) => $apply(
    FieldCopyWithData({
      if (attacker != $none) #attacker: attacker,
      if (connections != null) #connections: connections,
      if (reasons != null) #reasons: reasons,
    }),
  );
  @override
  DefenceBoard $make(CopyWithData data) => DefenceBoard(
    attacker: data.get(#attacker, or: $value.attacker),
    connections: data.get(#connections, or: $value.connections),
    reasons: data.get(#reasons, or: $value.reasons),
  );

  @override
  DefenceBoardCopyWith<$R2, DefenceBoard, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DefenceBoardCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class DefenceConnectionMapper extends ClassMapperBase<DefenceConnection> {
  DefenceConnectionMapper._();

  static DefenceConnectionMapper? _instance;
  static DefenceConnectionMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DefenceConnectionMapper._());
      CertificateDetailsMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'DefenceConnection';

  static String _$target(DefenceConnection v) => v.target;
  static const Field<DefenceConnection, String> _f$target = Field(
    'target',
    _$target,
  );
  static List<CertificateDetails> _$chain(DefenceConnection v) => v.chain;
  static const Field<DefenceConnection, List<CertificateDetails>> _f$chain =
      Field('chain', _$chain);

  @override
  final MappableFields<DefenceConnection> fields = const {
    #target: _f$target,
    #chain: _f$chain,
  };

  static DefenceConnection _instantiate(DecodingData data) {
    return DefenceConnection(
      target: data.dec(_f$target),
      chain: data.dec(_f$chain),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static DefenceConnection fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DefenceConnection>(map);
  }

  static DefenceConnection fromJson(String json) {
    return ensureInitialized().decodeJson<DefenceConnection>(json);
  }
}

mixin DefenceConnectionMappable {
  String toJson() {
    return DefenceConnectionMapper.ensureInitialized()
        .encodeJson<DefenceConnection>(this as DefenceConnection);
  }

  Map<String, dynamic> toMap() {
    return DefenceConnectionMapper.ensureInitialized()
        .encodeMap<DefenceConnection>(this as DefenceConnection);
  }

  DefenceConnectionCopyWith<
    DefenceConnection,
    DefenceConnection,
    DefenceConnection
  >
  get copyWith =>
      _DefenceConnectionCopyWithImpl<DefenceConnection, DefenceConnection>(
        this as DefenceConnection,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return DefenceConnectionMapper.ensureInitialized().stringifyValue(
      this as DefenceConnection,
    );
  }

  @override
  bool operator ==(Object other) {
    return DefenceConnectionMapper.ensureInitialized().equalsValue(
      this as DefenceConnection,
      other,
    );
  }

  @override
  int get hashCode {
    return DefenceConnectionMapper.ensureInitialized().hashValue(
      this as DefenceConnection,
    );
  }
}

extension DefenceConnectionValueCopy<$R, $Out>
    on ObjectCopyWith<$R, DefenceConnection, $Out> {
  DefenceConnectionCopyWith<$R, DefenceConnection, $Out>
  get $asDefenceConnection => $base.as(
    (v, t, t2) => _DefenceConnectionCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class DefenceConnectionCopyWith<
  $R,
  $In extends DefenceConnection,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    CertificateDetails,
    CertificateDetailsCopyWith<$R, CertificateDetails, CertificateDetails>
  >
  get chain;
  $R call({String? target, List<CertificateDetails>? chain});
  DefenceConnectionCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _DefenceConnectionCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DefenceConnection, $Out>
    implements DefenceConnectionCopyWith<$R, DefenceConnection, $Out> {
  _DefenceConnectionCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DefenceConnection> $mapper =
      DefenceConnectionMapper.ensureInitialized();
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
  $R call({String? target, List<CertificateDetails>? chain}) => $apply(
    FieldCopyWithData({
      if (target != null) #target: target,
      if (chain != null) #chain: chain,
    }),
  );
  @override
  DefenceConnection $make(CopyWithData data) => DefenceConnection(
    target: data.get(#target, or: $value.target),
    chain: data.get(#chain, or: $value.chain),
  );

  @override
  DefenceConnectionCopyWith<$R2, DefenceConnection, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DefenceConnectionCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class SideTaskChoiceRequestMapper
    extends ClassMapperBase<SideTaskChoiceRequest> {
  SideTaskChoiceRequestMapper._();

  static SideTaskChoiceRequestMapper? _instance;
  static SideTaskChoiceRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SideTaskChoiceRequestMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'SideTaskChoiceRequest';

  static String _$id(SideTaskChoiceRequest v) => v.id;
  static const Field<SideTaskChoiceRequest, String> _f$id = Field('id', _$id);
  static int _$row(SideTaskChoiceRequest v) => v.row;
  static const Field<SideTaskChoiceRequest, int> _f$row = Field('row', _$row);
  static int? _$choice(SideTaskChoiceRequest v) => v.choice;
  static const Field<SideTaskChoiceRequest, int> _f$choice = Field(
    'choice',
    _$choice,
  );

  @override
  final MappableFields<SideTaskChoiceRequest> fields = const {
    #id: _f$id,
    #row: _f$row,
    #choice: _f$choice,
  };

  static SideTaskChoiceRequest _instantiate(DecodingData data) {
    return SideTaskChoiceRequest(
      id: data.dec(_f$id),
      row: data.dec(_f$row),
      choice: data.dec(_f$choice),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static SideTaskChoiceRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SideTaskChoiceRequest>(map);
  }

  static SideTaskChoiceRequest fromJson(String json) {
    return ensureInitialized().decodeJson<SideTaskChoiceRequest>(json);
  }
}

mixin SideTaskChoiceRequestMappable {
  String toJson() {
    return SideTaskChoiceRequestMapper.ensureInitialized()
        .encodeJson<SideTaskChoiceRequest>(this as SideTaskChoiceRequest);
  }

  Map<String, dynamic> toMap() {
    return SideTaskChoiceRequestMapper.ensureInitialized()
        .encodeMap<SideTaskChoiceRequest>(this as SideTaskChoiceRequest);
  }

  SideTaskChoiceRequestCopyWith<
    SideTaskChoiceRequest,
    SideTaskChoiceRequest,
    SideTaskChoiceRequest
  >
  get copyWith =>
      _SideTaskChoiceRequestCopyWithImpl<
        SideTaskChoiceRequest,
        SideTaskChoiceRequest
      >(this as SideTaskChoiceRequest, $identity, $identity);
  @override
  String toString() {
    return SideTaskChoiceRequestMapper.ensureInitialized().stringifyValue(
      this as SideTaskChoiceRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return SideTaskChoiceRequestMapper.ensureInitialized().equalsValue(
      this as SideTaskChoiceRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return SideTaskChoiceRequestMapper.ensureInitialized().hashValue(
      this as SideTaskChoiceRequest,
    );
  }
}

extension SideTaskChoiceRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SideTaskChoiceRequest, $Out> {
  SideTaskChoiceRequestCopyWith<$R, SideTaskChoiceRequest, $Out>
  get $asSideTaskChoiceRequest => $base.as(
    (v, t, t2) => _SideTaskChoiceRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class SideTaskChoiceRequestCopyWith<
  $R,
  $In extends SideTaskChoiceRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? id, int? row, int? choice});
  SideTaskChoiceRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _SideTaskChoiceRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SideTaskChoiceRequest, $Out>
    implements SideTaskChoiceRequestCopyWith<$R, SideTaskChoiceRequest, $Out> {
  _SideTaskChoiceRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SideTaskChoiceRequest> $mapper =
      SideTaskChoiceRequestMapper.ensureInitialized();
  @override
  $R call({String? id, int? row, Object? choice = $none}) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (row != null) #row: row,
      if (choice != $none) #choice: choice,
    }),
  );
  @override
  SideTaskChoiceRequest $make(CopyWithData data) => SideTaskChoiceRequest(
    id: data.get(#id, or: $value.id),
    row: data.get(#row, or: $value.row),
    choice: data.get(#choice, or: $value.choice),
  );

  @override
  SideTaskChoiceRequestCopyWith<$R2, SideTaskChoiceRequest, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _SideTaskChoiceRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class SubmitSideTaskRequestMapper
    extends ClassMapperBase<SubmitSideTaskRequest> {
  SubmitSideTaskRequestMapper._();

  static SubmitSideTaskRequestMapper? _instance;
  static SubmitSideTaskRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SubmitSideTaskRequestMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'SubmitSideTaskRequest';

  static String _$id(SubmitSideTaskRequest v) => v.id;
  static const Field<SubmitSideTaskRequest, String> _f$id = Field('id', _$id);
  static List<int?> _$answer(SubmitSideTaskRequest v) => v.answer;
  static const Field<SubmitSideTaskRequest, List<int?>> _f$answer = Field(
    'answer',
    _$answer,
  );

  @override
  final MappableFields<SubmitSideTaskRequest> fields = const {
    #id: _f$id,
    #answer: _f$answer,
  };

  static SubmitSideTaskRequest _instantiate(DecodingData data) {
    return SubmitSideTaskRequest(
      id: data.dec(_f$id),
      answer: data.dec(_f$answer),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static SubmitSideTaskRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SubmitSideTaskRequest>(map);
  }

  static SubmitSideTaskRequest fromJson(String json) {
    return ensureInitialized().decodeJson<SubmitSideTaskRequest>(json);
  }
}

mixin SubmitSideTaskRequestMappable {
  String toJson() {
    return SubmitSideTaskRequestMapper.ensureInitialized()
        .encodeJson<SubmitSideTaskRequest>(this as SubmitSideTaskRequest);
  }

  Map<String, dynamic> toMap() {
    return SubmitSideTaskRequestMapper.ensureInitialized()
        .encodeMap<SubmitSideTaskRequest>(this as SubmitSideTaskRequest);
  }

  SubmitSideTaskRequestCopyWith<
    SubmitSideTaskRequest,
    SubmitSideTaskRequest,
    SubmitSideTaskRequest
  >
  get copyWith =>
      _SubmitSideTaskRequestCopyWithImpl<
        SubmitSideTaskRequest,
        SubmitSideTaskRequest
      >(this as SubmitSideTaskRequest, $identity, $identity);
  @override
  String toString() {
    return SubmitSideTaskRequestMapper.ensureInitialized().stringifyValue(
      this as SubmitSideTaskRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return SubmitSideTaskRequestMapper.ensureInitialized().equalsValue(
      this as SubmitSideTaskRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return SubmitSideTaskRequestMapper.ensureInitialized().hashValue(
      this as SubmitSideTaskRequest,
    );
  }
}

extension SubmitSideTaskRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SubmitSideTaskRequest, $Out> {
  SubmitSideTaskRequestCopyWith<$R, SubmitSideTaskRequest, $Out>
  get $asSubmitSideTaskRequest => $base.as(
    (v, t, t2) => _SubmitSideTaskRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class SubmitSideTaskRequestCopyWith<
  $R,
  $In extends SubmitSideTaskRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, int?, ObjectCopyWith<$R, int?, int?>?> get answer;
  $R call({String? id, List<int?>? answer});
  SubmitSideTaskRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _SubmitSideTaskRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SubmitSideTaskRequest, $Out>
    implements SubmitSideTaskRequestCopyWith<$R, SubmitSideTaskRequest, $Out> {
  _SubmitSideTaskRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SubmitSideTaskRequest> $mapper =
      SubmitSideTaskRequestMapper.ensureInitialized();
  @override
  ListCopyWith<$R, int?, ObjectCopyWith<$R, int?, int?>?> get answer =>
      ListCopyWith(
        $value.answer,
        (v, t) => ObjectCopyWith(v, $identity, t),
        (v) => call(answer: v),
      );
  @override
  $R call({String? id, List<int?>? answer}) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (answer != null) #answer: answer,
    }),
  );
  @override
  SubmitSideTaskRequest $make(CopyWithData data) => SubmitSideTaskRequest(
    id: data.get(#id, or: $value.id),
    answer: data.get(#answer, or: $value.answer),
  );

  @override
  SubmitSideTaskRequestCopyWith<$R2, SubmitSideTaskRequest, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _SubmitSideTaskRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class DismissSideTaskRequestMapper
    extends ClassMapperBase<DismissSideTaskRequest> {
  DismissSideTaskRequestMapper._();

  static DismissSideTaskRequestMapper? _instance;
  static DismissSideTaskRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DismissSideTaskRequestMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'DismissSideTaskRequest';

  static String _$id(DismissSideTaskRequest v) => v.id;
  static const Field<DismissSideTaskRequest, String> _f$id = Field('id', _$id);

  @override
  final MappableFields<DismissSideTaskRequest> fields = const {#id: _f$id};

  static DismissSideTaskRequest _instantiate(DecodingData data) {
    return DismissSideTaskRequest(data.dec(_f$id));
  }

  @override
  final Function instantiate = _instantiate;

  static DismissSideTaskRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DismissSideTaskRequest>(map);
  }

  static DismissSideTaskRequest fromJson(String json) {
    return ensureInitialized().decodeJson<DismissSideTaskRequest>(json);
  }
}

mixin DismissSideTaskRequestMappable {
  String toJson() {
    return DismissSideTaskRequestMapper.ensureInitialized()
        .encodeJson<DismissSideTaskRequest>(this as DismissSideTaskRequest);
  }

  Map<String, dynamic> toMap() {
    return DismissSideTaskRequestMapper.ensureInitialized()
        .encodeMap<DismissSideTaskRequest>(this as DismissSideTaskRequest);
  }

  DismissSideTaskRequestCopyWith<
    DismissSideTaskRequest,
    DismissSideTaskRequest,
    DismissSideTaskRequest
  >
  get copyWith =>
      _DismissSideTaskRequestCopyWithImpl<
        DismissSideTaskRequest,
        DismissSideTaskRequest
      >(this as DismissSideTaskRequest, $identity, $identity);
  @override
  String toString() {
    return DismissSideTaskRequestMapper.ensureInitialized().stringifyValue(
      this as DismissSideTaskRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return DismissSideTaskRequestMapper.ensureInitialized().equalsValue(
      this as DismissSideTaskRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return DismissSideTaskRequestMapper.ensureInitialized().hashValue(
      this as DismissSideTaskRequest,
    );
  }
}

extension DismissSideTaskRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, DismissSideTaskRequest, $Out> {
  DismissSideTaskRequestCopyWith<$R, DismissSideTaskRequest, $Out>
  get $asDismissSideTaskRequest => $base.as(
    (v, t, t2) => _DismissSideTaskRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class DismissSideTaskRequestCopyWith<
  $R,
  $In extends DismissSideTaskRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? id});
  DismissSideTaskRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _DismissSideTaskRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DismissSideTaskRequest, $Out>
    implements
        DismissSideTaskRequestCopyWith<$R, DismissSideTaskRequest, $Out> {
  _DismissSideTaskRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DismissSideTaskRequest> $mapper =
      DismissSideTaskRequestMapper.ensureInitialized();
  @override
  $R call({String? id}) => $apply(FieldCopyWithData({if (id != null) #id: id}));
  @override
  DismissSideTaskRequest $make(CopyWithData data) =>
      DismissSideTaskRequest(data.get(#id, or: $value.id));

  @override
  DismissSideTaskRequestCopyWith<$R2, DismissSideTaskRequest, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _DismissSideTaskRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class SideTaskCheckRequestMapper extends ClassMapperBase<SideTaskCheckRequest> {
  SideTaskCheckRequestMapper._();

  static SideTaskCheckRequestMapper? _instance;
  static SideTaskCheckRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SideTaskCheckRequestMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'SideTaskCheckRequest';

  static String _$id(SideTaskCheckRequest v) => v.id;
  static const Field<SideTaskCheckRequest, String> _f$id = Field('id', _$id);
  static String _$certificate(SideTaskCheckRequest v) => v.certificate;
  static const Field<SideTaskCheckRequest, String> _f$certificate = Field(
    'certificate',
    _$certificate,
  );
  static String _$keyCertificate(SideTaskCheckRequest v) => v.keyCertificate;
  static const Field<SideTaskCheckRequest, String> _f$keyCertificate = Field(
    'keyCertificate',
    _$keyCertificate,
  );

  @override
  final MappableFields<SideTaskCheckRequest> fields = const {
    #id: _f$id,
    #certificate: _f$certificate,
    #keyCertificate: _f$keyCertificate,
  };

  static SideTaskCheckRequest _instantiate(DecodingData data) {
    return SideTaskCheckRequest(
      id: data.dec(_f$id),
      certificate: data.dec(_f$certificate),
      keyCertificate: data.dec(_f$keyCertificate),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static SideTaskCheckRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SideTaskCheckRequest>(map);
  }

  static SideTaskCheckRequest fromJson(String json) {
    return ensureInitialized().decodeJson<SideTaskCheckRequest>(json);
  }
}

mixin SideTaskCheckRequestMappable {
  String toJson() {
    return SideTaskCheckRequestMapper.ensureInitialized()
        .encodeJson<SideTaskCheckRequest>(this as SideTaskCheckRequest);
  }

  Map<String, dynamic> toMap() {
    return SideTaskCheckRequestMapper.ensureInitialized()
        .encodeMap<SideTaskCheckRequest>(this as SideTaskCheckRequest);
  }

  SideTaskCheckRequestCopyWith<
    SideTaskCheckRequest,
    SideTaskCheckRequest,
    SideTaskCheckRequest
  >
  get copyWith =>
      _SideTaskCheckRequestCopyWithImpl<
        SideTaskCheckRequest,
        SideTaskCheckRequest
      >(this as SideTaskCheckRequest, $identity, $identity);
  @override
  String toString() {
    return SideTaskCheckRequestMapper.ensureInitialized().stringifyValue(
      this as SideTaskCheckRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return SideTaskCheckRequestMapper.ensureInitialized().equalsValue(
      this as SideTaskCheckRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return SideTaskCheckRequestMapper.ensureInitialized().hashValue(
      this as SideTaskCheckRequest,
    );
  }
}

extension SideTaskCheckRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SideTaskCheckRequest, $Out> {
  SideTaskCheckRequestCopyWith<$R, SideTaskCheckRequest, $Out>
  get $asSideTaskCheckRequest => $base.as(
    (v, t, t2) => _SideTaskCheckRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class SideTaskCheckRequestCopyWith<
  $R,
  $In extends SideTaskCheckRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? id, String? certificate, String? keyCertificate});
  SideTaskCheckRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _SideTaskCheckRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SideTaskCheckRequest, $Out>
    implements SideTaskCheckRequestCopyWith<$R, SideTaskCheckRequest, $Out> {
  _SideTaskCheckRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SideTaskCheckRequest> $mapper =
      SideTaskCheckRequestMapper.ensureInitialized();
  @override
  $R call({String? id, String? certificate, String? keyCertificate}) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (certificate != null) #certificate: certificate,
      if (keyCertificate != null) #keyCertificate: keyCertificate,
    }),
  );
  @override
  SideTaskCheckRequest $make(CopyWithData data) => SideTaskCheckRequest(
    id: data.get(#id, or: $value.id),
    certificate: data.get(#certificate, or: $value.certificate),
    keyCertificate: data.get(#keyCertificate, or: $value.keyCertificate),
  );

  @override
  SideTaskCheckRequestCopyWith<$R2, SideTaskCheckRequest, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _SideTaskCheckRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class SideTaskCheckResultMapper extends ClassMapperBase<SideTaskCheckResult> {
  SideTaskCheckResultMapper._();

  static SideTaskCheckResultMapper? _instance;
  static SideTaskCheckResultMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SideTaskCheckResultMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'SideTaskCheckResult';

  static bool _$matches(SideTaskCheckResult v) => v.matches;
  static const Field<SideTaskCheckResult, bool> _f$matches = Field(
    'matches',
    _$matches,
  );

  @override
  final MappableFields<SideTaskCheckResult> fields = const {
    #matches: _f$matches,
  };

  static SideTaskCheckResult _instantiate(DecodingData data) {
    return SideTaskCheckResult(matches: data.dec(_f$matches));
  }

  @override
  final Function instantiate = _instantiate;

  static SideTaskCheckResult fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SideTaskCheckResult>(map);
  }

  static SideTaskCheckResult fromJson(String json) {
    return ensureInitialized().decodeJson<SideTaskCheckResult>(json);
  }
}

mixin SideTaskCheckResultMappable {
  String toJson() {
    return SideTaskCheckResultMapper.ensureInitialized()
        .encodeJson<SideTaskCheckResult>(this as SideTaskCheckResult);
  }

  Map<String, dynamic> toMap() {
    return SideTaskCheckResultMapper.ensureInitialized()
        .encodeMap<SideTaskCheckResult>(this as SideTaskCheckResult);
  }

  SideTaskCheckResultCopyWith<
    SideTaskCheckResult,
    SideTaskCheckResult,
    SideTaskCheckResult
  >
  get copyWith =>
      _SideTaskCheckResultCopyWithImpl<
        SideTaskCheckResult,
        SideTaskCheckResult
      >(this as SideTaskCheckResult, $identity, $identity);
  @override
  String toString() {
    return SideTaskCheckResultMapper.ensureInitialized().stringifyValue(
      this as SideTaskCheckResult,
    );
  }

  @override
  bool operator ==(Object other) {
    return SideTaskCheckResultMapper.ensureInitialized().equalsValue(
      this as SideTaskCheckResult,
      other,
    );
  }

  @override
  int get hashCode {
    return SideTaskCheckResultMapper.ensureInitialized().hashValue(
      this as SideTaskCheckResult,
    );
  }
}

extension SideTaskCheckResultValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SideTaskCheckResult, $Out> {
  SideTaskCheckResultCopyWith<$R, SideTaskCheckResult, $Out>
  get $asSideTaskCheckResult => $base.as(
    (v, t, t2) => _SideTaskCheckResultCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class SideTaskCheckResultCopyWith<
  $R,
  $In extends SideTaskCheckResult,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({bool? matches});
  SideTaskCheckResultCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _SideTaskCheckResultCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SideTaskCheckResult, $Out>
    implements SideTaskCheckResultCopyWith<$R, SideTaskCheckResult, $Out> {
  _SideTaskCheckResultCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SideTaskCheckResult> $mapper =
      SideTaskCheckResultMapper.ensureInitialized();
  @override
  $R call({bool? matches}) =>
      $apply(FieldCopyWithData({if (matches != null) #matches: matches}));
  @override
  SideTaskCheckResult $make(CopyWithData data) =>
      SideTaskCheckResult(matches: data.get(#matches, or: $value.matches));

  @override
  SideTaskCheckResultCopyWith<$R2, SideTaskCheckResult, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _SideTaskCheckResultCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class SideTaskChecksumRequestMapper
    extends ClassMapperBase<SideTaskChecksumRequest> {
  SideTaskChecksumRequestMapper._();

  static SideTaskChecksumRequestMapper? _instance;
  static SideTaskChecksumRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(
        _instance = SideTaskChecksumRequestMapper._(),
      );
    }
    return _instance!;
  }

  @override
  final String id = 'SideTaskChecksumRequest';

  static String _$id(SideTaskChecksumRequest v) => v.id;
  static const Field<SideTaskChecksumRequest, String> _f$id = Field('id', _$id);
  static int? _$content(SideTaskChecksumRequest v) => v.content;
  static const Field<SideTaskChecksumRequest, int> _f$content = Field(
    'content',
    _$content,
  );

  @override
  final MappableFields<SideTaskChecksumRequest> fields = const {
    #id: _f$id,
    #content: _f$content,
  };

  static SideTaskChecksumRequest _instantiate(DecodingData data) {
    return SideTaskChecksumRequest(
      id: data.dec(_f$id),
      content: data.dec(_f$content),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static SideTaskChecksumRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SideTaskChecksumRequest>(map);
  }

  static SideTaskChecksumRequest fromJson(String json) {
    return ensureInitialized().decodeJson<SideTaskChecksumRequest>(json);
  }
}

mixin SideTaskChecksumRequestMappable {
  String toJson() {
    return SideTaskChecksumRequestMapper.ensureInitialized()
        .encodeJson<SideTaskChecksumRequest>(this as SideTaskChecksumRequest);
  }

  Map<String, dynamic> toMap() {
    return SideTaskChecksumRequestMapper.ensureInitialized()
        .encodeMap<SideTaskChecksumRequest>(this as SideTaskChecksumRequest);
  }

  SideTaskChecksumRequestCopyWith<
    SideTaskChecksumRequest,
    SideTaskChecksumRequest,
    SideTaskChecksumRequest
  >
  get copyWith =>
      _SideTaskChecksumRequestCopyWithImpl<
        SideTaskChecksumRequest,
        SideTaskChecksumRequest
      >(this as SideTaskChecksumRequest, $identity, $identity);
  @override
  String toString() {
    return SideTaskChecksumRequestMapper.ensureInitialized().stringifyValue(
      this as SideTaskChecksumRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return SideTaskChecksumRequestMapper.ensureInitialized().equalsValue(
      this as SideTaskChecksumRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return SideTaskChecksumRequestMapper.ensureInitialized().hashValue(
      this as SideTaskChecksumRequest,
    );
  }
}

extension SideTaskChecksumRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SideTaskChecksumRequest, $Out> {
  SideTaskChecksumRequestCopyWith<$R, SideTaskChecksumRequest, $Out>
  get $asSideTaskChecksumRequest => $base.as(
    (v, t, t2) => _SideTaskChecksumRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class SideTaskChecksumRequestCopyWith<
  $R,
  $In extends SideTaskChecksumRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? id, int? content});
  SideTaskChecksumRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _SideTaskChecksumRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SideTaskChecksumRequest, $Out>
    implements
        SideTaskChecksumRequestCopyWith<$R, SideTaskChecksumRequest, $Out> {
  _SideTaskChecksumRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SideTaskChecksumRequest> $mapper =
      SideTaskChecksumRequestMapper.ensureInitialized();
  @override
  $R call({String? id, Object? content = $none}) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (content != $none) #content: content,
    }),
  );
  @override
  SideTaskChecksumRequest $make(CopyWithData data) => SideTaskChecksumRequest(
    id: data.get(#id, or: $value.id),
    content: data.get(#content, or: $value.content),
  );

  @override
  SideTaskChecksumRequestCopyWith<$R2, SideTaskChecksumRequest, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _SideTaskChecksumRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class SideTaskChecksumMapper extends ClassMapperBase<SideTaskChecksum> {
  SideTaskChecksumMapper._();

  static SideTaskChecksumMapper? _instance;
  static SideTaskChecksumMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SideTaskChecksumMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'SideTaskChecksum';

  static String _$checksum(SideTaskChecksum v) => v.checksum;
  static const Field<SideTaskChecksum, String> _f$checksum = Field(
    'checksum',
    _$checksum,
  );

  @override
  final MappableFields<SideTaskChecksum> fields = const {
    #checksum: _f$checksum,
  };

  static SideTaskChecksum _instantiate(DecodingData data) {
    return SideTaskChecksum(data.dec(_f$checksum));
  }

  @override
  final Function instantiate = _instantiate;

  static SideTaskChecksum fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SideTaskChecksum>(map);
  }

  static SideTaskChecksum fromJson(String json) {
    return ensureInitialized().decodeJson<SideTaskChecksum>(json);
  }
}

mixin SideTaskChecksumMappable {
  String toJson() {
    return SideTaskChecksumMapper.ensureInitialized()
        .encodeJson<SideTaskChecksum>(this as SideTaskChecksum);
  }

  Map<String, dynamic> toMap() {
    return SideTaskChecksumMapper.ensureInitialized()
        .encodeMap<SideTaskChecksum>(this as SideTaskChecksum);
  }

  SideTaskChecksumCopyWith<SideTaskChecksum, SideTaskChecksum, SideTaskChecksum>
  get copyWith =>
      _SideTaskChecksumCopyWithImpl<SideTaskChecksum, SideTaskChecksum>(
        this as SideTaskChecksum,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return SideTaskChecksumMapper.ensureInitialized().stringifyValue(
      this as SideTaskChecksum,
    );
  }

  @override
  bool operator ==(Object other) {
    return SideTaskChecksumMapper.ensureInitialized().equalsValue(
      this as SideTaskChecksum,
      other,
    );
  }

  @override
  int get hashCode {
    return SideTaskChecksumMapper.ensureInitialized().hashValue(
      this as SideTaskChecksum,
    );
  }
}

extension SideTaskChecksumValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SideTaskChecksum, $Out> {
  SideTaskChecksumCopyWith<$R, SideTaskChecksum, $Out>
  get $asSideTaskChecksum =>
      $base.as((v, t, t2) => _SideTaskChecksumCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class SideTaskChecksumCopyWith<$R, $In extends SideTaskChecksum, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? checksum});
  SideTaskChecksumCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _SideTaskChecksumCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SideTaskChecksum, $Out>
    implements SideTaskChecksumCopyWith<$R, SideTaskChecksum, $Out> {
  _SideTaskChecksumCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SideTaskChecksum> $mapper =
      SideTaskChecksumMapper.ensureInitialized();
  @override
  $R call({String? checksum}) =>
      $apply(FieldCopyWithData({if (checksum != null) #checksum: checksum}));
  @override
  SideTaskChecksum $make(CopyWithData data) =>
      SideTaskChecksum(data.get(#checksum, or: $value.checksum));

  @override
  SideTaskChecksumCopyWith<$R2, SideTaskChecksum, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _SideTaskChecksumCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

