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

  @override
  final MappableFields<SideTaskResolution> fields = const {
    #points: _f$points,
    #solution: _f$solution,
    #notes: _f$notes,
    #explanation: _f$explanation,
    #chain: _f$chain,
  };

  static SideTaskResolution _instantiate(DecodingData data) {
    return SideTaskResolution(
      points: data.dec(_f$points),
      solution: data.dec(_f$solution),
      notes: data.dec(_f$notes),
      explanation: data.dec(_f$explanation),
      chain: data.dec(_f$chain),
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
  $R call({
    int? points,
    List<int?>? solution,
    List<String?>? notes,
    String? explanation,
    ChainPicture? chain,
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
  $R call({
    int? points,
    List<int?>? solution,
    List<String?>? notes,
    String? explanation,
    Object? chain = $none,
  }) => $apply(
    FieldCopyWithData({
      if (points != null) #points: points,
      if (solution != null) #solution: solution,
      if (notes != null) #notes: notes,
      if (explanation != null) #explanation: explanation,
      if (chain != $none) #chain: chain,
    }),
  );
  @override
  SideTaskResolution $make(CopyWithData data) => SideTaskResolution(
    points: data.get(#points, or: $value.points),
    solution: data.get(#solution, or: $value.solution),
    notes: data.get(#notes, or: $value.notes),
    explanation: data.get(#explanation, or: $value.explanation),
    chain: data.get(#chain, or: $value.chain),
  );

  @override
  SideTaskResolutionCopyWith<$R2, SideTaskResolution, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _SideTaskResolutionCopyWithImpl<$R2, $Out2>($value, $cast, t);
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

