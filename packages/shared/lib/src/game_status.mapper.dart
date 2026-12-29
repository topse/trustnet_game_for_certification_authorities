// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'game_status.dart';

class GameStateMapper extends EnumMapper<GameState> {
  GameStateMapper._();

  static GameStateMapper? _instance;
  static GameStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = GameStateMapper._());
    }
    return _instance!;
  }

  static GameState fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  GameState decode(dynamic value) {
    switch (value) {
      case r'lobby':
        return GameState.lobby;
      case r'tutorial':
        return GameState.tutorial;
      case r'ready':
        return GameState.ready;
      case r'round':
        return GameState.round;
      case r'settlement':
        return GameState.settlement;
      case r'ended':
        return GameState.ended;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(GameState self) {
    switch (self) {
      case GameState.lobby:
        return r'lobby';
      case GameState.tutorial:
        return r'tutorial';
      case GameState.ready:
        return r'ready';
      case GameState.round:
        return r'round';
      case GameState.settlement:
        return r'settlement';
      case GameState.ended:
        return r'ended';
    }
  }
}

extension GameStateMapperExtension on GameState {
  String toValue() {
    GameStateMapper.ensureInitialized();
    return MapperContainer.globals.toValue<GameState>(this) as String;
  }
}

class GameStatusMapper extends ClassMapperBase<GameStatus> {
  GameStatusMapper._();

  static GameStatusMapper? _instance;
  static GameStatusMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = GameStatusMapper._());
      GameStateMapper.ensureInitialized();
      RoundStatusMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'GameStatus';

  static GameState _$state(GameStatus v) => v.state;
  static const Field<GameStatus, GameState> _f$state = Field('state', _$state);
  static RoundStatus? _$round(GameStatus v) => v.round;
  static const Field<GameStatus, RoundStatus> _f$round = Field(
    'round',
    _$round,
    opt: true,
  );

  @override
  final MappableFields<GameStatus> fields = const {
    #state: _f$state,
    #round: _f$round,
  };

  static GameStatus _instantiate(DecodingData data) {
    return GameStatus(state: data.dec(_f$state), round: data.dec(_f$round));
  }

  @override
  final Function instantiate = _instantiate;

  static GameStatus fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<GameStatus>(map);
  }

  static GameStatus fromJson(String json) {
    return ensureInitialized().decodeJson<GameStatus>(json);
  }
}

mixin GameStatusMappable {
  String toJson() {
    return GameStatusMapper.ensureInitialized().encodeJson<GameStatus>(
      this as GameStatus,
    );
  }

  Map<String, dynamic> toMap() {
    return GameStatusMapper.ensureInitialized().encodeMap<GameStatus>(
      this as GameStatus,
    );
  }

  GameStatusCopyWith<GameStatus, GameStatus, GameStatus> get copyWith =>
      _GameStatusCopyWithImpl<GameStatus, GameStatus>(
        this as GameStatus,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return GameStatusMapper.ensureInitialized().stringifyValue(
      this as GameStatus,
    );
  }

  @override
  bool operator ==(Object other) {
    return GameStatusMapper.ensureInitialized().equalsValue(
      this as GameStatus,
      other,
    );
  }

  @override
  int get hashCode {
    return GameStatusMapper.ensureInitialized().hashValue(this as GameStatus);
  }
}

extension GameStatusValueCopy<$R, $Out>
    on ObjectCopyWith<$R, GameStatus, $Out> {
  GameStatusCopyWith<$R, GameStatus, $Out> get $asGameStatus =>
      $base.as((v, t, t2) => _GameStatusCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class GameStatusCopyWith<$R, $In extends GameStatus, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  RoundStatusCopyWith<$R, RoundStatus, RoundStatus>? get round;
  $R call({GameState? state, RoundStatus? round});
  GameStatusCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _GameStatusCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, GameStatus, $Out>
    implements GameStatusCopyWith<$R, GameStatus, $Out> {
  _GameStatusCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<GameStatus> $mapper =
      GameStatusMapper.ensureInitialized();
  @override
  RoundStatusCopyWith<$R, RoundStatus, RoundStatus>? get round =>
      $value.round?.copyWith.$chain((v) => call(round: v));
  @override
  $R call({GameState? state, Object? round = $none}) => $apply(
    FieldCopyWithData({
      if (state != null) #state: state,
      if (round != $none) #round: round,
    }),
  );
  @override
  GameStatus $make(CopyWithData data) => GameStatus(
    state: data.get(#state, or: $value.state),
    round: data.get(#round, or: $value.round),
  );

  @override
  GameStatusCopyWith<$R2, GameStatus, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _GameStatusCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class RoundStatusMapper extends ClassMapperBase<RoundStatus> {
  RoundStatusMapper._();

  static RoundStatusMapper? _instance;
  static RoundStatusMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = RoundStatusMapper._());
      MapperContainer.globals.useAll([DurationMapper()]);
    }
    return _instance!;
  }

  @override
  final String id = 'RoundStatus';

  static int _$number(RoundStatus v) => v.number;
  static const Field<RoundStatus, int> _f$number = Field('number', _$number);
  static String _$topic(RoundStatus v) => v.topic;
  static const Field<RoundStatus, String> _f$topic = Field('topic', _$topic);
  static Duration? _$remaining(RoundStatus v) => v.remaining;
  static const Field<RoundStatus, Duration> _f$remaining = Field(
    'remaining',
    _$remaining,
    opt: true,
  );
  static Duration? _$untilHalftime(RoundStatus v) => v.untilHalftime;
  static const Field<RoundStatus, Duration> _f$untilHalftime = Field(
    'untilHalftime',
    _$untilHalftime,
    opt: true,
  );
  static bool _$paused(RoundStatus v) => v.paused;
  static const Field<RoundStatus, bool> _f$paused = Field(
    'paused',
    _$paused,
    opt: true,
    def: false,
  );
  static bool _$last(RoundStatus v) => v.last;
  static const Field<RoundStatus, bool> _f$last = Field(
    'last',
    _$last,
    opt: true,
    def: false,
  );

  @override
  final MappableFields<RoundStatus> fields = const {
    #number: _f$number,
    #topic: _f$topic,
    #remaining: _f$remaining,
    #untilHalftime: _f$untilHalftime,
    #paused: _f$paused,
    #last: _f$last,
  };

  static RoundStatus _instantiate(DecodingData data) {
    return RoundStatus(
      number: data.dec(_f$number),
      topic: data.dec(_f$topic),
      remaining: data.dec(_f$remaining),
      untilHalftime: data.dec(_f$untilHalftime),
      paused: data.dec(_f$paused),
      last: data.dec(_f$last),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static RoundStatus fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<RoundStatus>(map);
  }

  static RoundStatus fromJson(String json) {
    return ensureInitialized().decodeJson<RoundStatus>(json);
  }
}

mixin RoundStatusMappable {
  String toJson() {
    return RoundStatusMapper.ensureInitialized().encodeJson<RoundStatus>(
      this as RoundStatus,
    );
  }

  Map<String, dynamic> toMap() {
    return RoundStatusMapper.ensureInitialized().encodeMap<RoundStatus>(
      this as RoundStatus,
    );
  }

  RoundStatusCopyWith<RoundStatus, RoundStatus, RoundStatus> get copyWith =>
      _RoundStatusCopyWithImpl<RoundStatus, RoundStatus>(
        this as RoundStatus,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return RoundStatusMapper.ensureInitialized().stringifyValue(
      this as RoundStatus,
    );
  }

  @override
  bool operator ==(Object other) {
    return RoundStatusMapper.ensureInitialized().equalsValue(
      this as RoundStatus,
      other,
    );
  }

  @override
  int get hashCode {
    return RoundStatusMapper.ensureInitialized().hashValue(this as RoundStatus);
  }
}

extension RoundStatusValueCopy<$R, $Out>
    on ObjectCopyWith<$R, RoundStatus, $Out> {
  RoundStatusCopyWith<$R, RoundStatus, $Out> get $asRoundStatus =>
      $base.as((v, t, t2) => _RoundStatusCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class RoundStatusCopyWith<$R, $In extends RoundStatus, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    int? number,
    String? topic,
    Duration? remaining,
    Duration? untilHalftime,
    bool? paused,
    bool? last,
  });
  RoundStatusCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _RoundStatusCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, RoundStatus, $Out>
    implements RoundStatusCopyWith<$R, RoundStatus, $Out> {
  _RoundStatusCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<RoundStatus> $mapper =
      RoundStatusMapper.ensureInitialized();
  @override
  $R call({
    int? number,
    String? topic,
    Object? remaining = $none,
    Object? untilHalftime = $none,
    bool? paused,
    bool? last,
  }) => $apply(
    FieldCopyWithData({
      if (number != null) #number: number,
      if (topic != null) #topic: topic,
      if (remaining != $none) #remaining: remaining,
      if (untilHalftime != $none) #untilHalftime: untilHalftime,
      if (paused != null) #paused: paused,
      if (last != null) #last: last,
    }),
  );
  @override
  RoundStatus $make(CopyWithData data) => RoundStatus(
    number: data.get(#number, or: $value.number),
    topic: data.get(#topic, or: $value.topic),
    remaining: data.get(#remaining, or: $value.remaining),
    untilHalftime: data.get(#untilHalftime, or: $value.untilHalftime),
    paused: data.get(#paused, or: $value.paused),
    last: data.get(#last, or: $value.last),
  );

  @override
  RoundStatusCopyWith<$R2, RoundStatus, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _RoundStatusCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

