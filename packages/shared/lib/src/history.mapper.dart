// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'history.dart';

class HistoryViewMapper extends ClassMapperBase<HistoryView> {
  HistoryViewMapper._();

  static HistoryViewMapper? _instance;
  static HistoryViewMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = HistoryViewMapper._());
      CompanyHistoryMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'HistoryView';

  static List<CompanyHistory> _$companies(HistoryView v) => v.companies;
  static const Field<HistoryView, List<CompanyHistory>> _f$companies = Field(
    'companies',
    _$companies,
  );

  @override
  final MappableFields<HistoryView> fields = const {#companies: _f$companies};

  static HistoryView _instantiate(DecodingData data) {
    return HistoryView(companies: data.dec(_f$companies));
  }

  @override
  final Function instantiate = _instantiate;

  static HistoryView fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<HistoryView>(map);
  }

  static HistoryView fromJson(String json) {
    return ensureInitialized().decodeJson<HistoryView>(json);
  }
}

mixin HistoryViewMappable {
  String toJson() {
    return HistoryViewMapper.ensureInitialized().encodeJson<HistoryView>(
      this as HistoryView,
    );
  }

  Map<String, dynamic> toMap() {
    return HistoryViewMapper.ensureInitialized().encodeMap<HistoryView>(
      this as HistoryView,
    );
  }

  HistoryViewCopyWith<HistoryView, HistoryView, HistoryView> get copyWith =>
      _HistoryViewCopyWithImpl<HistoryView, HistoryView>(
        this as HistoryView,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return HistoryViewMapper.ensureInitialized().stringifyValue(
      this as HistoryView,
    );
  }

  @override
  bool operator ==(Object other) {
    return HistoryViewMapper.ensureInitialized().equalsValue(
      this as HistoryView,
      other,
    );
  }

  @override
  int get hashCode {
    return HistoryViewMapper.ensureInitialized().hashValue(this as HistoryView);
  }
}

extension HistoryViewValueCopy<$R, $Out>
    on ObjectCopyWith<$R, HistoryView, $Out> {
  HistoryViewCopyWith<$R, HistoryView, $Out> get $asHistoryView =>
      $base.as((v, t, t2) => _HistoryViewCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class HistoryViewCopyWith<$R, $In extends HistoryView, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    CompanyHistory,
    CompanyHistoryCopyWith<$R, CompanyHistory, CompanyHistory>
  >
  get companies;
  $R call({List<CompanyHistory>? companies});
  HistoryViewCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _HistoryViewCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, HistoryView, $Out>
    implements HistoryViewCopyWith<$R, HistoryView, $Out> {
  _HistoryViewCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<HistoryView> $mapper =
      HistoryViewMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    CompanyHistory,
    CompanyHistoryCopyWith<$R, CompanyHistory, CompanyHistory>
  >
  get companies => ListCopyWith(
    $value.companies,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(companies: v),
  );
  @override
  $R call({List<CompanyHistory>? companies}) =>
      $apply(FieldCopyWithData({if (companies != null) #companies: companies}));
  @override
  HistoryView $make(CopyWithData data) =>
      HistoryView(companies: data.get(#companies, or: $value.companies));

  @override
  HistoryViewCopyWith<$R2, HistoryView, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _HistoryViewCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class CompanyHistoryMapper extends ClassMapperBase<CompanyHistory> {
  CompanyHistoryMapper._();

  static CompanyHistoryMapper? _instance;
  static CompanyHistoryMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = CompanyHistoryMapper._());
      CompanyRoundMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'CompanyHistory';

  static String _$name(CompanyHistory v) => v.name;
  static const Field<CompanyHistory, String> _f$name = Field('name', _$name);
  static int _$tutorialPassed(CompanyHistory v) => v.tutorialPassed;
  static const Field<CompanyHistory, int> _f$tutorialPassed = Field(
    'tutorialPassed',
    _$tutorialPassed,
  );
  static int _$points(CompanyHistory v) => v.points;
  static const Field<CompanyHistory, int> _f$points = Field('points', _$points);
  static List<CompanyRound> _$rounds(CompanyHistory v) => v.rounds;
  static const Field<CompanyHistory, List<CompanyRound>> _f$rounds = Field(
    'rounds',
    _$rounds,
  );

  @override
  final MappableFields<CompanyHistory> fields = const {
    #name: _f$name,
    #tutorialPassed: _f$tutorialPassed,
    #points: _f$points,
    #rounds: _f$rounds,
  };

  static CompanyHistory _instantiate(DecodingData data) {
    return CompanyHistory(
      name: data.dec(_f$name),
      tutorialPassed: data.dec(_f$tutorialPassed),
      points: data.dec(_f$points),
      rounds: data.dec(_f$rounds),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static CompanyHistory fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<CompanyHistory>(map);
  }

  static CompanyHistory fromJson(String json) {
    return ensureInitialized().decodeJson<CompanyHistory>(json);
  }
}

mixin CompanyHistoryMappable {
  String toJson() {
    return CompanyHistoryMapper.ensureInitialized().encodeJson<CompanyHistory>(
      this as CompanyHistory,
    );
  }

  Map<String, dynamic> toMap() {
    return CompanyHistoryMapper.ensureInitialized().encodeMap<CompanyHistory>(
      this as CompanyHistory,
    );
  }

  CompanyHistoryCopyWith<CompanyHistory, CompanyHistory, CompanyHistory>
  get copyWith => _CompanyHistoryCopyWithImpl<CompanyHistory, CompanyHistory>(
    this as CompanyHistory,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return CompanyHistoryMapper.ensureInitialized().stringifyValue(
      this as CompanyHistory,
    );
  }

  @override
  bool operator ==(Object other) {
    return CompanyHistoryMapper.ensureInitialized().equalsValue(
      this as CompanyHistory,
      other,
    );
  }

  @override
  int get hashCode {
    return CompanyHistoryMapper.ensureInitialized().hashValue(
      this as CompanyHistory,
    );
  }
}

extension CompanyHistoryValueCopy<$R, $Out>
    on ObjectCopyWith<$R, CompanyHistory, $Out> {
  CompanyHistoryCopyWith<$R, CompanyHistory, $Out> get $asCompanyHistory =>
      $base.as((v, t, t2) => _CompanyHistoryCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class CompanyHistoryCopyWith<$R, $In extends CompanyHistory, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    CompanyRound,
    CompanyRoundCopyWith<$R, CompanyRound, CompanyRound>
  >
  get rounds;
  $R call({
    String? name,
    int? tutorialPassed,
    int? points,
    List<CompanyRound>? rounds,
  });
  CompanyHistoryCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _CompanyHistoryCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, CompanyHistory, $Out>
    implements CompanyHistoryCopyWith<$R, CompanyHistory, $Out> {
  _CompanyHistoryCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<CompanyHistory> $mapper =
      CompanyHistoryMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    CompanyRound,
    CompanyRoundCopyWith<$R, CompanyRound, CompanyRound>
  >
  get rounds => ListCopyWith(
    $value.rounds,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(rounds: v),
  );
  @override
  $R call({
    String? name,
    int? tutorialPassed,
    int? points,
    List<CompanyRound>? rounds,
  }) => $apply(
    FieldCopyWithData({
      if (name != null) #name: name,
      if (tutorialPassed != null) #tutorialPassed: tutorialPassed,
      if (points != null) #points: points,
      if (rounds != null) #rounds: rounds,
    }),
  );
  @override
  CompanyHistory $make(CopyWithData data) => CompanyHistory(
    name: data.get(#name, or: $value.name),
    tutorialPassed: data.get(#tutorialPassed, or: $value.tutorialPassed),
    points: data.get(#points, or: $value.points),
    rounds: data.get(#rounds, or: $value.rounds),
  );

  @override
  CompanyHistoryCopyWith<$R2, CompanyHistory, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _CompanyHistoryCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class CompanyRoundMapper extends ClassMapperBase<CompanyRound> {
  CompanyRoundMapper._();

  static CompanyRoundMapper? _instance;
  static CompanyRoundMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = CompanyRoundMapper._());
      MapperContainer.globals.useAll([DurationMapper()]);
      DeskHistoryMapper.ensureInitialized();
      SideTaskStateMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'CompanyRound';

  static int _$round(CompanyRound v) => v.round;
  static const Field<CompanyRound, int> _f$round = Field('round', _$round);
  static bool _$running(CompanyRound v) => v.running;
  static const Field<CompanyRound, bool> _f$running = Field(
    'running',
    _$running,
  );
  static DeskHistory _$counter(CompanyRound v) => v.counter;
  static const Field<CompanyRound, DeskHistory> _f$counter = Field(
    'counter',
    _$counter,
  );
  static DeskHistory _$gate(CompanyRound v) => v.gate;
  static const Field<CompanyRound, DeskHistory> _f$gate = Field('gate', _$gate);
  static int _$hints(CompanyRound v) => v.hints;
  static const Field<CompanyRound, int> _f$hints = Field('hints', _$hints);
  static int _$complaints(CompanyRound v) => v.complaints;
  static const Field<CompanyRound, int> _f$complaints = Field(
    'complaints',
    _$complaints,
  );
  static bool _$notice(CompanyRound v) => v.notice;
  static const Field<CompanyRound, bool> _f$notice = Field('notice', _$notice);
  static Duration? _$revokedAfter(CompanyRound v) => v.revokedAfter;
  static const Field<CompanyRound, Duration> _f$revokedAfter = Field(
    'revokedAfter',
    _$revokedAfter,
  );
  static SideTaskState? _$sideTask(CompanyRound v) => v.sideTask;
  static const Field<CompanyRound, SideTaskState> _f$sideTask = Field(
    'sideTask',
    _$sideTask,
  );
  static int _$points(CompanyRound v) => v.points;
  static const Field<CompanyRound, int> _f$points = Field('points', _$points);

  @override
  final MappableFields<CompanyRound> fields = const {
    #round: _f$round,
    #running: _f$running,
    #counter: _f$counter,
    #gate: _f$gate,
    #hints: _f$hints,
    #complaints: _f$complaints,
    #notice: _f$notice,
    #revokedAfter: _f$revokedAfter,
    #sideTask: _f$sideTask,
    #points: _f$points,
  };

  static CompanyRound _instantiate(DecodingData data) {
    return CompanyRound(
      round: data.dec(_f$round),
      running: data.dec(_f$running),
      counter: data.dec(_f$counter),
      gate: data.dec(_f$gate),
      hints: data.dec(_f$hints),
      complaints: data.dec(_f$complaints),
      notice: data.dec(_f$notice),
      revokedAfter: data.dec(_f$revokedAfter),
      sideTask: data.dec(_f$sideTask),
      points: data.dec(_f$points),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static CompanyRound fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<CompanyRound>(map);
  }

  static CompanyRound fromJson(String json) {
    return ensureInitialized().decodeJson<CompanyRound>(json);
  }
}

mixin CompanyRoundMappable {
  String toJson() {
    return CompanyRoundMapper.ensureInitialized().encodeJson<CompanyRound>(
      this as CompanyRound,
    );
  }

  Map<String, dynamic> toMap() {
    return CompanyRoundMapper.ensureInitialized().encodeMap<CompanyRound>(
      this as CompanyRound,
    );
  }

  CompanyRoundCopyWith<CompanyRound, CompanyRound, CompanyRound> get copyWith =>
      _CompanyRoundCopyWithImpl<CompanyRound, CompanyRound>(
        this as CompanyRound,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return CompanyRoundMapper.ensureInitialized().stringifyValue(
      this as CompanyRound,
    );
  }

  @override
  bool operator ==(Object other) {
    return CompanyRoundMapper.ensureInitialized().equalsValue(
      this as CompanyRound,
      other,
    );
  }

  @override
  int get hashCode {
    return CompanyRoundMapper.ensureInitialized().hashValue(
      this as CompanyRound,
    );
  }
}

extension CompanyRoundValueCopy<$R, $Out>
    on ObjectCopyWith<$R, CompanyRound, $Out> {
  CompanyRoundCopyWith<$R, CompanyRound, $Out> get $asCompanyRound =>
      $base.as((v, t, t2) => _CompanyRoundCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class CompanyRoundCopyWith<$R, $In extends CompanyRound, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  DeskHistoryCopyWith<$R, DeskHistory, DeskHistory> get counter;
  DeskHistoryCopyWith<$R, DeskHistory, DeskHistory> get gate;
  $R call({
    int? round,
    bool? running,
    DeskHistory? counter,
    DeskHistory? gate,
    int? hints,
    int? complaints,
    bool? notice,
    Duration? revokedAfter,
    SideTaskState? sideTask,
    int? points,
  });
  CompanyRoundCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _CompanyRoundCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, CompanyRound, $Out>
    implements CompanyRoundCopyWith<$R, CompanyRound, $Out> {
  _CompanyRoundCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<CompanyRound> $mapper =
      CompanyRoundMapper.ensureInitialized();
  @override
  DeskHistoryCopyWith<$R, DeskHistory, DeskHistory> get counter =>
      $value.counter.copyWith.$chain((v) => call(counter: v));
  @override
  DeskHistoryCopyWith<$R, DeskHistory, DeskHistory> get gate =>
      $value.gate.copyWith.$chain((v) => call(gate: v));
  @override
  $R call({
    int? round,
    bool? running,
    DeskHistory? counter,
    DeskHistory? gate,
    int? hints,
    int? complaints,
    bool? notice,
    Object? revokedAfter = $none,
    Object? sideTask = $none,
    int? points,
  }) => $apply(
    FieldCopyWithData({
      if (round != null) #round: round,
      if (running != null) #running: running,
      if (counter != null) #counter: counter,
      if (gate != null) #gate: gate,
      if (hints != null) #hints: hints,
      if (complaints != null) #complaints: complaints,
      if (notice != null) #notice: notice,
      if (revokedAfter != $none) #revokedAfter: revokedAfter,
      if (sideTask != $none) #sideTask: sideTask,
      if (points != null) #points: points,
    }),
  );
  @override
  CompanyRound $make(CopyWithData data) => CompanyRound(
    round: data.get(#round, or: $value.round),
    running: data.get(#running, or: $value.running),
    counter: data.get(#counter, or: $value.counter),
    gate: data.get(#gate, or: $value.gate),
    hints: data.get(#hints, or: $value.hints),
    complaints: data.get(#complaints, or: $value.complaints),
    notice: data.get(#notice, or: $value.notice),
    revokedAfter: data.get(#revokedAfter, or: $value.revokedAfter),
    sideTask: data.get(#sideTask, or: $value.sideTask),
    points: data.get(#points, or: $value.points),
  );

  @override
  CompanyRoundCopyWith<$R2, CompanyRound, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _CompanyRoundCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class DeskHistoryMapper extends ClassMapperBase<DeskHistory> {
  DeskHistoryMapper._();

  static DeskHistoryMapper? _instance;
  static DeskHistoryMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DeskHistoryMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'DeskHistory';

  static int _$right(DeskHistory v) => v.right;
  static const Field<DeskHistory, int> _f$right = Field('right', _$right);
  static int _$wrong(DeskHistory v) => v.wrong;
  static const Field<DeskHistory, int> _f$wrong = Field('wrong', _$wrong);
  static int _$expired(DeskHistory v) => v.expired;
  static const Field<DeskHistory, int> _f$expired = Field('expired', _$expired);
  static int _$reasonsRight(DeskHistory v) => v.reasonsRight;
  static const Field<DeskHistory, int> _f$reasonsRight = Field(
    'reasonsRight',
    _$reasonsRight,
  );
  static int _$reasons(DeskHistory v) => v.reasons;
  static const Field<DeskHistory, int> _f$reasons = Field('reasons', _$reasons);

  @override
  final MappableFields<DeskHistory> fields = const {
    #right: _f$right,
    #wrong: _f$wrong,
    #expired: _f$expired,
    #reasonsRight: _f$reasonsRight,
    #reasons: _f$reasons,
  };

  static DeskHistory _instantiate(DecodingData data) {
    return DeskHistory(
      right: data.dec(_f$right),
      wrong: data.dec(_f$wrong),
      expired: data.dec(_f$expired),
      reasonsRight: data.dec(_f$reasonsRight),
      reasons: data.dec(_f$reasons),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static DeskHistory fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DeskHistory>(map);
  }

  static DeskHistory fromJson(String json) {
    return ensureInitialized().decodeJson<DeskHistory>(json);
  }
}

mixin DeskHistoryMappable {
  String toJson() {
    return DeskHistoryMapper.ensureInitialized().encodeJson<DeskHistory>(
      this as DeskHistory,
    );
  }

  Map<String, dynamic> toMap() {
    return DeskHistoryMapper.ensureInitialized().encodeMap<DeskHistory>(
      this as DeskHistory,
    );
  }

  DeskHistoryCopyWith<DeskHistory, DeskHistory, DeskHistory> get copyWith =>
      _DeskHistoryCopyWithImpl<DeskHistory, DeskHistory>(
        this as DeskHistory,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return DeskHistoryMapper.ensureInitialized().stringifyValue(
      this as DeskHistory,
    );
  }

  @override
  bool operator ==(Object other) {
    return DeskHistoryMapper.ensureInitialized().equalsValue(
      this as DeskHistory,
      other,
    );
  }

  @override
  int get hashCode {
    return DeskHistoryMapper.ensureInitialized().hashValue(this as DeskHistory);
  }
}

extension DeskHistoryValueCopy<$R, $Out>
    on ObjectCopyWith<$R, DeskHistory, $Out> {
  DeskHistoryCopyWith<$R, DeskHistory, $Out> get $asDeskHistory =>
      $base.as((v, t, t2) => _DeskHistoryCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class DeskHistoryCopyWith<$R, $In extends DeskHistory, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    int? right,
    int? wrong,
    int? expired,
    int? reasonsRight,
    int? reasons,
  });
  DeskHistoryCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _DeskHistoryCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DeskHistory, $Out>
    implements DeskHistoryCopyWith<$R, DeskHistory, $Out> {
  _DeskHistoryCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DeskHistory> $mapper =
      DeskHistoryMapper.ensureInitialized();
  @override
  $R call({
    int? right,
    int? wrong,
    int? expired,
    int? reasonsRight,
    int? reasons,
  }) => $apply(
    FieldCopyWithData({
      if (right != null) #right: right,
      if (wrong != null) #wrong: wrong,
      if (expired != null) #expired: expired,
      if (reasonsRight != null) #reasonsRight: reasonsRight,
      if (reasons != null) #reasons: reasons,
    }),
  );
  @override
  DeskHistory $make(CopyWithData data) => DeskHistory(
    right: data.get(#right, or: $value.right),
    wrong: data.get(#wrong, or: $value.wrong),
    expired: data.get(#expired, or: $value.expired),
    reasonsRight: data.get(#reasonsRight, or: $value.reasonsRight),
    reasons: data.get(#reasons, or: $value.reasons),
  );

  @override
  DeskHistoryCopyWith<$R2, DeskHistory, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DeskHistoryCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

