// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'console.dart';

class GameActionMapper extends EnumMapper<GameAction> {
  GameActionMapper._();

  static GameActionMapper? _instance;
  static GameActionMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = GameActionMapper._());
    }
    return _instance!;
  }

  static GameAction fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  GameAction decode(dynamic value) {
    switch (value) {
      case r'openTutorial':
        return GameAction.openTutorial;
      case r'skipTutorial':
        return GameAction.skipTutorial;
      case r'prepareRounds':
        return GameAction.prepareRounds;
      case r'startRound':
        return GameAction.startRound;
      case r'pauseRound':
        return GameAction.pauseRound;
      case r'resumeRound':
        return GameAction.resumeRound;
      case r'extendRound':
        return GameAction.extendRound;
      case r'endRound':
        return GameAction.endRound;
      case r'showNextStep':
        return GameAction.showNextStep;
      case r'continueAfterOutage':
        return GameAction.continueAfterOutage;
      case r'startNextRound':
        return GameAction.startNextRound;
      case r'repeatRound':
        return GameAction.repeatRound;
      case r'endGame':
        return GameAction.endGame;
      case r'newGame':
        return GameAction.newGame;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(GameAction self) {
    switch (self) {
      case GameAction.openTutorial:
        return r'openTutorial';
      case GameAction.skipTutorial:
        return r'skipTutorial';
      case GameAction.prepareRounds:
        return r'prepareRounds';
      case GameAction.startRound:
        return r'startRound';
      case GameAction.pauseRound:
        return r'pauseRound';
      case GameAction.resumeRound:
        return r'resumeRound';
      case GameAction.extendRound:
        return r'extendRound';
      case GameAction.endRound:
        return r'endRound';
      case GameAction.showNextStep:
        return r'showNextStep';
      case GameAction.continueAfterOutage:
        return r'continueAfterOutage';
      case GameAction.startNextRound:
        return r'startNextRound';
      case GameAction.repeatRound:
        return r'repeatRound';
      case GameAction.endGame:
        return r'endGame';
      case GameAction.newGame:
        return r'newGame';
    }
  }
}

extension GameActionMapperExtension on GameAction {
  String toValue() {
    GameActionMapper.ensureInitialized();
    return MapperContainer.globals.toValue<GameAction>(this) as String;
  }
}

class DifficultyMapper extends EnumMapper<Difficulty> {
  DifficultyMapper._();

  static DifficultyMapper? _instance;
  static DifficultyMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DifficultyMapper._());
    }
    return _instance!;
  }

  static Difficulty fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  Difficulty decode(dynamic value) {
    switch (value) {
      case r'easy':
        return Difficulty.easy;
      case r'normal':
        return Difficulty.normal;
      case r'hard':
        return Difficulty.hard;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(Difficulty self) {
    switch (self) {
      case Difficulty.easy:
        return r'easy';
      case Difficulty.normal:
        return r'normal';
      case Difficulty.hard:
        return r'hard';
    }
  }
}

extension DifficultyMapperExtension on Difficulty {
  String toValue() {
    DifficultyMapper.ensureInitialized();
    return MapperContainer.globals.toValue<Difficulty>(this) as String;
  }
}

class ComplaintStateMapper extends EnumMapper<ComplaintState> {
  ComplaintStateMapper._();

  static ComplaintStateMapper? _instance;
  static ComplaintStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ComplaintStateMapper._());
    }
    return _instance!;
  }

  static ComplaintState fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  ComplaintState decode(dynamic value) {
    switch (value) {
      case r'open':
        return ComplaintState.open;
      case r'resolved':
        return ComplaintState.resolved;
      case r'discarded':
        return ComplaintState.discarded;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(ComplaintState self) {
    switch (self) {
      case ComplaintState.open:
        return r'open';
      case ComplaintState.resolved:
        return r'resolved';
      case ComplaintState.discarded:
        return r'discarded';
    }
  }
}

extension ComplaintStateMapperExtension on ComplaintState {
  String toValue() {
    ComplaintStateMapper.ensureInitialized();
    return MapperContainer.globals.toValue<ComplaintState>(this) as String;
  }
}

class ConsoleLoginRequestMapper extends ClassMapperBase<ConsoleLoginRequest> {
  ConsoleLoginRequestMapper._();

  static ConsoleLoginRequestMapper? _instance;
  static ConsoleLoginRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ConsoleLoginRequestMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'ConsoleLoginRequest';

  static String _$password(ConsoleLoginRequest v) => v.password;
  static const Field<ConsoleLoginRequest, String> _f$password = Field(
    'password',
    _$password,
  );

  @override
  final MappableFields<ConsoleLoginRequest> fields = const {
    #password: _f$password,
  };

  static ConsoleLoginRequest _instantiate(DecodingData data) {
    return ConsoleLoginRequest(data.dec(_f$password));
  }

  @override
  final Function instantiate = _instantiate;

  static ConsoleLoginRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ConsoleLoginRequest>(map);
  }

  static ConsoleLoginRequest fromJson(String json) {
    return ensureInitialized().decodeJson<ConsoleLoginRequest>(json);
  }
}

mixin ConsoleLoginRequestMappable {
  String toJson() {
    return ConsoleLoginRequestMapper.ensureInitialized()
        .encodeJson<ConsoleLoginRequest>(this as ConsoleLoginRequest);
  }

  Map<String, dynamic> toMap() {
    return ConsoleLoginRequestMapper.ensureInitialized()
        .encodeMap<ConsoleLoginRequest>(this as ConsoleLoginRequest);
  }

  ConsoleLoginRequestCopyWith<
    ConsoleLoginRequest,
    ConsoleLoginRequest,
    ConsoleLoginRequest
  >
  get copyWith =>
      _ConsoleLoginRequestCopyWithImpl<
        ConsoleLoginRequest,
        ConsoleLoginRequest
      >(this as ConsoleLoginRequest, $identity, $identity);
  @override
  String toString() {
    return ConsoleLoginRequestMapper.ensureInitialized().stringifyValue(
      this as ConsoleLoginRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return ConsoleLoginRequestMapper.ensureInitialized().equalsValue(
      this as ConsoleLoginRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return ConsoleLoginRequestMapper.ensureInitialized().hashValue(
      this as ConsoleLoginRequest,
    );
  }
}

extension ConsoleLoginRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ConsoleLoginRequest, $Out> {
  ConsoleLoginRequestCopyWith<$R, ConsoleLoginRequest, $Out>
  get $asConsoleLoginRequest => $base.as(
    (v, t, t2) => _ConsoleLoginRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class ConsoleLoginRequestCopyWith<
  $R,
  $In extends ConsoleLoginRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? password});
  ConsoleLoginRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _ConsoleLoginRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ConsoleLoginRequest, $Out>
    implements ConsoleLoginRequestCopyWith<$R, ConsoleLoginRequest, $Out> {
  _ConsoleLoginRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ConsoleLoginRequest> $mapper =
      ConsoleLoginRequestMapper.ensureInitialized();
  @override
  $R call({String? password}) =>
      $apply(FieldCopyWithData({if (password != null) #password: password}));
  @override
  ConsoleLoginRequest $make(CopyWithData data) =>
      ConsoleLoginRequest(data.get(#password, or: $value.password));

  @override
  ConsoleLoginRequestCopyWith<$R2, ConsoleLoginRequest, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _ConsoleLoginRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ConsoleSessionMapper extends ClassMapperBase<ConsoleSession> {
  ConsoleSessionMapper._();

  static ConsoleSessionMapper? _instance;
  static ConsoleSessionMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ConsoleSessionMapper._());
      ConsoleViewMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ConsoleSession';

  static String _$token(ConsoleSession v) => v.token;
  static const Field<ConsoleSession, String> _f$token = Field('token', _$token);
  static ConsoleView _$view(ConsoleSession v) => v.view;
  static const Field<ConsoleSession, ConsoleView> _f$view = Field(
    'view',
    _$view,
  );

  @override
  final MappableFields<ConsoleSession> fields = const {
    #token: _f$token,
    #view: _f$view,
  };

  static ConsoleSession _instantiate(DecodingData data) {
    return ConsoleSession(token: data.dec(_f$token), view: data.dec(_f$view));
  }

  @override
  final Function instantiate = _instantiate;

  static ConsoleSession fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ConsoleSession>(map);
  }

  static ConsoleSession fromJson(String json) {
    return ensureInitialized().decodeJson<ConsoleSession>(json);
  }
}

mixin ConsoleSessionMappable {
  String toJson() {
    return ConsoleSessionMapper.ensureInitialized().encodeJson<ConsoleSession>(
      this as ConsoleSession,
    );
  }

  Map<String, dynamic> toMap() {
    return ConsoleSessionMapper.ensureInitialized().encodeMap<ConsoleSession>(
      this as ConsoleSession,
    );
  }

  ConsoleSessionCopyWith<ConsoleSession, ConsoleSession, ConsoleSession>
  get copyWith => _ConsoleSessionCopyWithImpl<ConsoleSession, ConsoleSession>(
    this as ConsoleSession,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return ConsoleSessionMapper.ensureInitialized().stringifyValue(
      this as ConsoleSession,
    );
  }

  @override
  bool operator ==(Object other) {
    return ConsoleSessionMapper.ensureInitialized().equalsValue(
      this as ConsoleSession,
      other,
    );
  }

  @override
  int get hashCode {
    return ConsoleSessionMapper.ensureInitialized().hashValue(
      this as ConsoleSession,
    );
  }
}

extension ConsoleSessionValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ConsoleSession, $Out> {
  ConsoleSessionCopyWith<$R, ConsoleSession, $Out> get $asConsoleSession =>
      $base.as((v, t, t2) => _ConsoleSessionCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ConsoleSessionCopyWith<$R, $In extends ConsoleSession, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ConsoleViewCopyWith<$R, ConsoleView, ConsoleView> get view;
  $R call({String? token, ConsoleView? view});
  ConsoleSessionCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _ConsoleSessionCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ConsoleSession, $Out>
    implements ConsoleSessionCopyWith<$R, ConsoleSession, $Out> {
  _ConsoleSessionCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ConsoleSession> $mapper =
      ConsoleSessionMapper.ensureInitialized();
  @override
  ConsoleViewCopyWith<$R, ConsoleView, ConsoleView> get view =>
      $value.view.copyWith.$chain((v) => call(view: v));
  @override
  $R call({String? token, ConsoleView? view}) => $apply(
    FieldCopyWithData({
      if (token != null) #token: token,
      if (view != null) #view: view,
    }),
  );
  @override
  ConsoleSession $make(CopyWithData data) => ConsoleSession(
    token: data.get(#token, or: $value.token),
    view: data.get(#view, or: $value.view),
  );

  @override
  ConsoleSessionCopyWith<$R2, ConsoleSession, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ConsoleSessionCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ConsoleViewMapper extends ClassMapperBase<ConsoleView> {
  ConsoleViewMapper._();

  static ConsoleViewMapper? _instance;
  static ConsoleViewMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ConsoleViewMapper._());
      GameStatusMapper.ensureInitialized();
      GameActionMapper.ensureInitialized();
      ConsoleCompanyMapper.ensureInitialized();
      GameSettingsMapper.ensureInitialized();
      ConsoleSettlementMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ConsoleView';

  static GameStatus _$game(ConsoleView v) => v.game;
  static const Field<ConsoleView, GameStatus> _f$game = Field('game', _$game);
  static List<GameAction> _$possibleActions(ConsoleView v) => v.possibleActions;
  static const Field<ConsoleView, List<GameAction>> _f$possibleActions = Field(
    'possibleActions',
    _$possibleActions,
  );
  static List<String> _$gameAddresses(ConsoleView v) => v.gameAddresses;
  static const Field<ConsoleView, List<String>> _f$gameAddresses = Field(
    'gameAddresses',
    _$gameAddresses,
  );
  static String _$selectedAddress(ConsoleView v) => v.selectedAddress;
  static const Field<ConsoleView, String> _f$selectedAddress = Field(
    'selectedAddress',
    _$selectedAddress,
  );
  static List<ConsoleCompany> _$companies(ConsoleView v) => v.companies;
  static const Field<ConsoleView, List<ConsoleCompany>> _f$companies = Field(
    'companies',
    _$companies,
  );
  static int _$trust(ConsoleView v) => v.trust;
  static const Field<ConsoleView, int> _f$trust = Field('trust', _$trust);
  static int _$runningDamage(ConsoleView v) => v.runningDamage;
  static const Field<ConsoleView, int> _f$runningDamage = Field(
    'runningDamage',
    _$runningDamage,
  );
  static GameSettings _$settings(ConsoleView v) => v.settings;
  static const Field<ConsoleView, GameSettings> _f$settings = Field(
    'settings',
    _$settings,
  );
  static bool _$settingsChangeable(ConsoleView v) => v.settingsChangeable;
  static const Field<ConsoleView, bool> _f$settingsChangeable = Field(
    'settingsChangeable',
    _$settingsChangeable,
  );
  static String? _$sideTask(ConsoleView v) => v.sideTask;
  static const Field<ConsoleView, String> _f$sideTask = Field(
    'sideTask',
    _$sideTask,
    opt: true,
  );
  static ConsoleSettlement? _$settlement(ConsoleView v) => v.settlement;
  static const Field<ConsoleView, ConsoleSettlement> _f$settlement = Field(
    'settlement',
    _$settlement,
    opt: true,
  );

  @override
  final MappableFields<ConsoleView> fields = const {
    #game: _f$game,
    #possibleActions: _f$possibleActions,
    #gameAddresses: _f$gameAddresses,
    #selectedAddress: _f$selectedAddress,
    #companies: _f$companies,
    #trust: _f$trust,
    #runningDamage: _f$runningDamage,
    #settings: _f$settings,
    #settingsChangeable: _f$settingsChangeable,
    #sideTask: _f$sideTask,
    #settlement: _f$settlement,
  };

  static ConsoleView _instantiate(DecodingData data) {
    return ConsoleView(
      game: data.dec(_f$game),
      possibleActions: data.dec(_f$possibleActions),
      gameAddresses: data.dec(_f$gameAddresses),
      selectedAddress: data.dec(_f$selectedAddress),
      companies: data.dec(_f$companies),
      trust: data.dec(_f$trust),
      runningDamage: data.dec(_f$runningDamage),
      settings: data.dec(_f$settings),
      settingsChangeable: data.dec(_f$settingsChangeable),
      sideTask: data.dec(_f$sideTask),
      settlement: data.dec(_f$settlement),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ConsoleView fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ConsoleView>(map);
  }

  static ConsoleView fromJson(String json) {
    return ensureInitialized().decodeJson<ConsoleView>(json);
  }
}

mixin ConsoleViewMappable {
  String toJson() {
    return ConsoleViewMapper.ensureInitialized().encodeJson<ConsoleView>(
      this as ConsoleView,
    );
  }

  Map<String, dynamic> toMap() {
    return ConsoleViewMapper.ensureInitialized().encodeMap<ConsoleView>(
      this as ConsoleView,
    );
  }

  ConsoleViewCopyWith<ConsoleView, ConsoleView, ConsoleView> get copyWith =>
      _ConsoleViewCopyWithImpl<ConsoleView, ConsoleView>(
        this as ConsoleView,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ConsoleViewMapper.ensureInitialized().stringifyValue(
      this as ConsoleView,
    );
  }

  @override
  bool operator ==(Object other) {
    return ConsoleViewMapper.ensureInitialized().equalsValue(
      this as ConsoleView,
      other,
    );
  }

  @override
  int get hashCode {
    return ConsoleViewMapper.ensureInitialized().hashValue(this as ConsoleView);
  }
}

extension ConsoleViewValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ConsoleView, $Out> {
  ConsoleViewCopyWith<$R, ConsoleView, $Out> get $asConsoleView =>
      $base.as((v, t, t2) => _ConsoleViewCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ConsoleViewCopyWith<$R, $In extends ConsoleView, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  GameStatusCopyWith<$R, GameStatus, GameStatus> get game;
  ListCopyWith<$R, GameAction, ObjectCopyWith<$R, GameAction, GameAction>>
  get possibleActions;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get gameAddresses;
  ListCopyWith<
    $R,
    ConsoleCompany,
    ConsoleCompanyCopyWith<$R, ConsoleCompany, ConsoleCompany>
  >
  get companies;
  GameSettingsCopyWith<$R, GameSettings, GameSettings> get settings;
  ConsoleSettlementCopyWith<$R, ConsoleSettlement, ConsoleSettlement>?
  get settlement;
  $R call({
    GameStatus? game,
    List<GameAction>? possibleActions,
    List<String>? gameAddresses,
    String? selectedAddress,
    List<ConsoleCompany>? companies,
    int? trust,
    int? runningDamage,
    GameSettings? settings,
    bool? settingsChangeable,
    String? sideTask,
    ConsoleSettlement? settlement,
  });
  ConsoleViewCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ConsoleViewCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ConsoleView, $Out>
    implements ConsoleViewCopyWith<$R, ConsoleView, $Out> {
  _ConsoleViewCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ConsoleView> $mapper =
      ConsoleViewMapper.ensureInitialized();
  @override
  GameStatusCopyWith<$R, GameStatus, GameStatus> get game =>
      $value.game.copyWith.$chain((v) => call(game: v));
  @override
  ListCopyWith<$R, GameAction, ObjectCopyWith<$R, GameAction, GameAction>>
  get possibleActions => ListCopyWith(
    $value.possibleActions,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(possibleActions: v),
  );
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get gameAddresses => ListCopyWith(
    $value.gameAddresses,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(gameAddresses: v),
  );
  @override
  ListCopyWith<
    $R,
    ConsoleCompany,
    ConsoleCompanyCopyWith<$R, ConsoleCompany, ConsoleCompany>
  >
  get companies => ListCopyWith(
    $value.companies,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(companies: v),
  );
  @override
  GameSettingsCopyWith<$R, GameSettings, GameSettings> get settings =>
      $value.settings.copyWith.$chain((v) => call(settings: v));
  @override
  ConsoleSettlementCopyWith<$R, ConsoleSettlement, ConsoleSettlement>?
  get settlement =>
      $value.settlement?.copyWith.$chain((v) => call(settlement: v));
  @override
  $R call({
    GameStatus? game,
    List<GameAction>? possibleActions,
    List<String>? gameAddresses,
    String? selectedAddress,
    List<ConsoleCompany>? companies,
    int? trust,
    int? runningDamage,
    GameSettings? settings,
    bool? settingsChangeable,
    Object? sideTask = $none,
    Object? settlement = $none,
  }) => $apply(
    FieldCopyWithData({
      if (game != null) #game: game,
      if (possibleActions != null) #possibleActions: possibleActions,
      if (gameAddresses != null) #gameAddresses: gameAddresses,
      if (selectedAddress != null) #selectedAddress: selectedAddress,
      if (companies != null) #companies: companies,
      if (trust != null) #trust: trust,
      if (runningDamage != null) #runningDamage: runningDamage,
      if (settings != null) #settings: settings,
      if (settingsChangeable != null) #settingsChangeable: settingsChangeable,
      if (sideTask != $none) #sideTask: sideTask,
      if (settlement != $none) #settlement: settlement,
    }),
  );
  @override
  ConsoleView $make(CopyWithData data) => ConsoleView(
    game: data.get(#game, or: $value.game),
    possibleActions: data.get(#possibleActions, or: $value.possibleActions),
    gameAddresses: data.get(#gameAddresses, or: $value.gameAddresses),
    selectedAddress: data.get(#selectedAddress, or: $value.selectedAddress),
    companies: data.get(#companies, or: $value.companies),
    trust: data.get(#trust, or: $value.trust),
    runningDamage: data.get(#runningDamage, or: $value.runningDamage),
    settings: data.get(#settings, or: $value.settings),
    settingsChangeable: data.get(
      #settingsChangeable,
      or: $value.settingsChangeable,
    ),
    sideTask: data.get(#sideTask, or: $value.sideTask),
    settlement: data.get(#settlement, or: $value.settlement),
  );

  @override
  ConsoleViewCopyWith<$R2, ConsoleView, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ConsoleViewCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ConsoleCompanyMapper extends ClassMapperBase<ConsoleCompany> {
  ConsoleCompanyMapper._();

  static ConsoleCompanyMapper? _instance;
  static ConsoleCompanyMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ConsoleCompanyMapper._());
      MapperContainer.globals.useAll([DurationMapper()]);
      TutorialStepMapper.ensureInitialized();
      CounterRecordMapper.ensureInitialized();
      GateRecordMapper.ensureInitialized();
      DeskTallyMapper.ensureInitialized();
      NoticeRecordMapper.ensureInitialized();
      SideTaskStateMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ConsoleCompany';

  static String _$name(ConsoleCompany v) => v.name;
  static const Field<ConsoleCompany, String> _f$name = Field('name', _$name);
  static String _$slug(ConsoleCompany v) => v.slug;
  static const Field<ConsoleCompany, String> _f$slug = Field('slug', _$slug);
  static String _$joinCode(ConsoleCompany v) => v.joinCode;
  static const Field<ConsoleCompany, String> _f$joinCode = Field(
    'joinCode',
    _$joinCode,
  );
  static int _$deviceCount(ConsoleCompany v) => v.deviceCount;
  static const Field<ConsoleCompany, int> _f$deviceCount = Field(
    'deviceCount',
    _$deviceCount,
  );
  static bool _$operational(ConsoleCompany v) => v.operational;
  static const Field<ConsoleCompany, bool> _f$operational = Field(
    'operational',
    _$operational,
  );
  static int _$tutorialPassed(ConsoleCompany v) => v.tutorialPassed;
  static const Field<ConsoleCompany, int> _f$tutorialPassed = Field(
    'tutorialPassed',
    _$tutorialPassed,
  );
  static TutorialStep? _$tutorialStep(ConsoleCompany v) => v.tutorialStep;
  static const Field<ConsoleCompany, TutorialStep> _f$tutorialStep = Field(
    'tutorialStep',
    _$tutorialStep,
  );
  static bool _$onboardingResettable(ConsoleCompany v) =>
      v.onboardingResettable;
  static const Field<ConsoleCompany, bool> _f$onboardingResettable = Field(
    'onboardingResettable',
    _$onboardingResettable,
  );
  static CounterRecord _$counter(ConsoleCompany v) => v.counter;
  static const Field<ConsoleCompany, CounterRecord> _f$counter = Field(
    'counter',
    _$counter,
  );
  static GateRecord _$gate(ConsoleCompany v) => v.gate;
  static const Field<ConsoleCompany, GateRecord> _f$gate = Field(
    'gate',
    _$gate,
  );
  static DeskTally _$counterTally(ConsoleCompany v) => v.counterTally;
  static const Field<ConsoleCompany, DeskTally> _f$counterTally = Field(
    'counterTally',
    _$counterTally,
  );
  static DeskTally _$gateTally(ConsoleCompany v) => v.gateTally;
  static const Field<ConsoleCompany, DeskTally> _f$gateTally = Field(
    'gateTally',
    _$gateTally,
  );
  static int _$points(ConsoleCompany v) => v.points;
  static const Field<ConsoleCompany, int> _f$points = Field('points', _$points);
  static Duration? _$sinceLastVerdict(ConsoleCompany v) => v.sinceLastVerdict;
  static const Field<ConsoleCompany, Duration> _f$sinceLastVerdict = Field(
    'sinceLastVerdict',
    _$sinceLastVerdict,
  );
  static NoticeRecord? _$notice(ConsoleCompany v) => v.notice;
  static const Field<ConsoleCompany, NoticeRecord> _f$notice = Field(
    'notice',
    _$notice,
  );
  static bool _$held(ConsoleCompany v) => v.held;
  static const Field<ConsoleCompany, bool> _f$held = Field('held', _$held);
  static int _$hints(ConsoleCompany v) => v.hints;
  static const Field<ConsoleCompany, int> _f$hints = Field('hints', _$hints);
  static SideTaskState? _$sideTask(ConsoleCompany v) => v.sideTask;
  static const Field<ConsoleCompany, SideTaskState> _f$sideTask = Field(
    'sideTask',
    _$sideTask,
  );

  @override
  final MappableFields<ConsoleCompany> fields = const {
    #name: _f$name,
    #slug: _f$slug,
    #joinCode: _f$joinCode,
    #deviceCount: _f$deviceCount,
    #operational: _f$operational,
    #tutorialPassed: _f$tutorialPassed,
    #tutorialStep: _f$tutorialStep,
    #onboardingResettable: _f$onboardingResettable,
    #counter: _f$counter,
    #gate: _f$gate,
    #counterTally: _f$counterTally,
    #gateTally: _f$gateTally,
    #points: _f$points,
    #sinceLastVerdict: _f$sinceLastVerdict,
    #notice: _f$notice,
    #held: _f$held,
    #hints: _f$hints,
    #sideTask: _f$sideTask,
  };

  static ConsoleCompany _instantiate(DecodingData data) {
    return ConsoleCompany(
      name: data.dec(_f$name),
      slug: data.dec(_f$slug),
      joinCode: data.dec(_f$joinCode),
      deviceCount: data.dec(_f$deviceCount),
      operational: data.dec(_f$operational),
      tutorialPassed: data.dec(_f$tutorialPassed),
      tutorialStep: data.dec(_f$tutorialStep),
      onboardingResettable: data.dec(_f$onboardingResettable),
      counter: data.dec(_f$counter),
      gate: data.dec(_f$gate),
      counterTally: data.dec(_f$counterTally),
      gateTally: data.dec(_f$gateTally),
      points: data.dec(_f$points),
      sinceLastVerdict: data.dec(_f$sinceLastVerdict),
      notice: data.dec(_f$notice),
      held: data.dec(_f$held),
      hints: data.dec(_f$hints),
      sideTask: data.dec(_f$sideTask),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ConsoleCompany fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ConsoleCompany>(map);
  }

  static ConsoleCompany fromJson(String json) {
    return ensureInitialized().decodeJson<ConsoleCompany>(json);
  }
}

mixin ConsoleCompanyMappable {
  String toJson() {
    return ConsoleCompanyMapper.ensureInitialized().encodeJson<ConsoleCompany>(
      this as ConsoleCompany,
    );
  }

  Map<String, dynamic> toMap() {
    return ConsoleCompanyMapper.ensureInitialized().encodeMap<ConsoleCompany>(
      this as ConsoleCompany,
    );
  }

  ConsoleCompanyCopyWith<ConsoleCompany, ConsoleCompany, ConsoleCompany>
  get copyWith => _ConsoleCompanyCopyWithImpl<ConsoleCompany, ConsoleCompany>(
    this as ConsoleCompany,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return ConsoleCompanyMapper.ensureInitialized().stringifyValue(
      this as ConsoleCompany,
    );
  }

  @override
  bool operator ==(Object other) {
    return ConsoleCompanyMapper.ensureInitialized().equalsValue(
      this as ConsoleCompany,
      other,
    );
  }

  @override
  int get hashCode {
    return ConsoleCompanyMapper.ensureInitialized().hashValue(
      this as ConsoleCompany,
    );
  }
}

extension ConsoleCompanyValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ConsoleCompany, $Out> {
  ConsoleCompanyCopyWith<$R, ConsoleCompany, $Out> get $asConsoleCompany =>
      $base.as((v, t, t2) => _ConsoleCompanyCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ConsoleCompanyCopyWith<$R, $In extends ConsoleCompany, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  CounterRecordCopyWith<$R, CounterRecord, CounterRecord> get counter;
  GateRecordCopyWith<$R, GateRecord, GateRecord> get gate;
  DeskTallyCopyWith<$R, DeskTally, DeskTally> get counterTally;
  DeskTallyCopyWith<$R, DeskTally, DeskTally> get gateTally;
  NoticeRecordCopyWith<$R, NoticeRecord, NoticeRecord>? get notice;
  $R call({
    String? name,
    String? slug,
    String? joinCode,
    int? deviceCount,
    bool? operational,
    int? tutorialPassed,
    TutorialStep? tutorialStep,
    bool? onboardingResettable,
    CounterRecord? counter,
    GateRecord? gate,
    DeskTally? counterTally,
    DeskTally? gateTally,
    int? points,
    Duration? sinceLastVerdict,
    NoticeRecord? notice,
    bool? held,
    int? hints,
    SideTaskState? sideTask,
  });
  ConsoleCompanyCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _ConsoleCompanyCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ConsoleCompany, $Out>
    implements ConsoleCompanyCopyWith<$R, ConsoleCompany, $Out> {
  _ConsoleCompanyCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ConsoleCompany> $mapper =
      ConsoleCompanyMapper.ensureInitialized();
  @override
  CounterRecordCopyWith<$R, CounterRecord, CounterRecord> get counter =>
      $value.counter.copyWith.$chain((v) => call(counter: v));
  @override
  GateRecordCopyWith<$R, GateRecord, GateRecord> get gate =>
      $value.gate.copyWith.$chain((v) => call(gate: v));
  @override
  DeskTallyCopyWith<$R, DeskTally, DeskTally> get counterTally =>
      $value.counterTally.copyWith.$chain((v) => call(counterTally: v));
  @override
  DeskTallyCopyWith<$R, DeskTally, DeskTally> get gateTally =>
      $value.gateTally.copyWith.$chain((v) => call(gateTally: v));
  @override
  NoticeRecordCopyWith<$R, NoticeRecord, NoticeRecord>? get notice =>
      $value.notice?.copyWith.$chain((v) => call(notice: v));
  @override
  $R call({
    String? name,
    String? slug,
    String? joinCode,
    int? deviceCount,
    bool? operational,
    int? tutorialPassed,
    Object? tutorialStep = $none,
    bool? onboardingResettable,
    CounterRecord? counter,
    GateRecord? gate,
    DeskTally? counterTally,
    DeskTally? gateTally,
    int? points,
    Object? sinceLastVerdict = $none,
    Object? notice = $none,
    bool? held,
    int? hints,
    Object? sideTask = $none,
  }) => $apply(
    FieldCopyWithData({
      if (name != null) #name: name,
      if (slug != null) #slug: slug,
      if (joinCode != null) #joinCode: joinCode,
      if (deviceCount != null) #deviceCount: deviceCount,
      if (operational != null) #operational: operational,
      if (tutorialPassed != null) #tutorialPassed: tutorialPassed,
      if (tutorialStep != $none) #tutorialStep: tutorialStep,
      if (onboardingResettable != null)
        #onboardingResettable: onboardingResettable,
      if (counter != null) #counter: counter,
      if (gate != null) #gate: gate,
      if (counterTally != null) #counterTally: counterTally,
      if (gateTally != null) #gateTally: gateTally,
      if (points != null) #points: points,
      if (sinceLastVerdict != $none) #sinceLastVerdict: sinceLastVerdict,
      if (notice != $none) #notice: notice,
      if (held != null) #held: held,
      if (hints != null) #hints: hints,
      if (sideTask != $none) #sideTask: sideTask,
    }),
  );
  @override
  ConsoleCompany $make(CopyWithData data) => ConsoleCompany(
    name: data.get(#name, or: $value.name),
    slug: data.get(#slug, or: $value.slug),
    joinCode: data.get(#joinCode, or: $value.joinCode),
    deviceCount: data.get(#deviceCount, or: $value.deviceCount),
    operational: data.get(#operational, or: $value.operational),
    tutorialPassed: data.get(#tutorialPassed, or: $value.tutorialPassed),
    tutorialStep: data.get(#tutorialStep, or: $value.tutorialStep),
    onboardingResettable: data.get(
      #onboardingResettable,
      or: $value.onboardingResettable,
    ),
    counter: data.get(#counter, or: $value.counter),
    gate: data.get(#gate, or: $value.gate),
    counterTally: data.get(#counterTally, or: $value.counterTally),
    gateTally: data.get(#gateTally, or: $value.gateTally),
    points: data.get(#points, or: $value.points),
    sinceLastVerdict: data.get(#sinceLastVerdict, or: $value.sinceLastVerdict),
    notice: data.get(#notice, or: $value.notice),
    held: data.get(#held, or: $value.held),
    hints: data.get(#hints, or: $value.hints),
    sideTask: data.get(#sideTask, or: $value.sideTask),
  );

  @override
  ConsoleCompanyCopyWith<$R2, ConsoleCompany, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ConsoleCompanyCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class CounterRecordMapper extends ClassMapperBase<CounterRecord> {
  CounterRecordMapper._();

  static CounterRecordMapper? _instance;
  static CounterRecordMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = CounterRecordMapper._());
      IssuedRecordMapper.ensureInitialized();
      RefusedRecordMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'CounterRecord';

  static int _$open(CounterRecord v) => v.open;
  static const Field<CounterRecord, int> _f$open = Field('open', _$open);
  static int _$expired(CounterRecord v) => v.expired;
  static const Field<CounterRecord, int> _f$expired = Field(
    'expired',
    _$expired,
  );
  static List<IssuedRecord> _$issued(CounterRecord v) => v.issued;
  static const Field<CounterRecord, List<IssuedRecord>> _f$issued = Field(
    'issued',
    _$issued,
  );
  static List<RefusedRecord> _$refused(CounterRecord v) => v.refused;
  static const Field<CounterRecord, List<RefusedRecord>> _f$refused = Field(
    'refused',
    _$refused,
  );

  @override
  final MappableFields<CounterRecord> fields = const {
    #open: _f$open,
    #expired: _f$expired,
    #issued: _f$issued,
    #refused: _f$refused,
  };

  static CounterRecord _instantiate(DecodingData data) {
    return CounterRecord(
      open: data.dec(_f$open),
      expired: data.dec(_f$expired),
      issued: data.dec(_f$issued),
      refused: data.dec(_f$refused),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static CounterRecord fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<CounterRecord>(map);
  }

  static CounterRecord fromJson(String json) {
    return ensureInitialized().decodeJson<CounterRecord>(json);
  }
}

mixin CounterRecordMappable {
  String toJson() {
    return CounterRecordMapper.ensureInitialized().encodeJson<CounterRecord>(
      this as CounterRecord,
    );
  }

  Map<String, dynamic> toMap() {
    return CounterRecordMapper.ensureInitialized().encodeMap<CounterRecord>(
      this as CounterRecord,
    );
  }

  CounterRecordCopyWith<CounterRecord, CounterRecord, CounterRecord>
  get copyWith => _CounterRecordCopyWithImpl<CounterRecord, CounterRecord>(
    this as CounterRecord,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return CounterRecordMapper.ensureInitialized().stringifyValue(
      this as CounterRecord,
    );
  }

  @override
  bool operator ==(Object other) {
    return CounterRecordMapper.ensureInitialized().equalsValue(
      this as CounterRecord,
      other,
    );
  }

  @override
  int get hashCode {
    return CounterRecordMapper.ensureInitialized().hashValue(
      this as CounterRecord,
    );
  }
}

extension CounterRecordValueCopy<$R, $Out>
    on ObjectCopyWith<$R, CounterRecord, $Out> {
  CounterRecordCopyWith<$R, CounterRecord, $Out> get $asCounterRecord =>
      $base.as((v, t, t2) => _CounterRecordCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class CounterRecordCopyWith<$R, $In extends CounterRecord, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    IssuedRecord,
    IssuedRecordCopyWith<$R, IssuedRecord, IssuedRecord>
  >
  get issued;
  ListCopyWith<
    $R,
    RefusedRecord,
    RefusedRecordCopyWith<$R, RefusedRecord, RefusedRecord>
  >
  get refused;
  $R call({
    int? open,
    int? expired,
    List<IssuedRecord>? issued,
    List<RefusedRecord>? refused,
  });
  CounterRecordCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _CounterRecordCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, CounterRecord, $Out>
    implements CounterRecordCopyWith<$R, CounterRecord, $Out> {
  _CounterRecordCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<CounterRecord> $mapper =
      CounterRecordMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    IssuedRecord,
    IssuedRecordCopyWith<$R, IssuedRecord, IssuedRecord>
  >
  get issued => ListCopyWith(
    $value.issued,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(issued: v),
  );
  @override
  ListCopyWith<
    $R,
    RefusedRecord,
    RefusedRecordCopyWith<$R, RefusedRecord, RefusedRecord>
  >
  get refused => ListCopyWith(
    $value.refused,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(refused: v),
  );
  @override
  $R call({
    int? open,
    int? expired,
    List<IssuedRecord>? issued,
    List<RefusedRecord>? refused,
  }) => $apply(
    FieldCopyWithData({
      if (open != null) #open: open,
      if (expired != null) #expired: expired,
      if (issued != null) #issued: issued,
      if (refused != null) #refused: refused,
    }),
  );
  @override
  CounterRecord $make(CopyWithData data) => CounterRecord(
    open: data.get(#open, or: $value.open),
    expired: data.get(#expired, or: $value.expired),
    issued: data.get(#issued, or: $value.issued),
    refused: data.get(#refused, or: $value.refused),
  );

  @override
  CounterRecordCopyWith<$R2, CounterRecord, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _CounterRecordCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class IssuedRecordMapper extends ClassMapperBase<IssuedRecord> {
  IssuedRecordMapper._();

  static IssuedRecordMapper? _instance;
  static IssuedRecordMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = IssuedRecordMapper._());
      DefectNoteMapper.ensureInitialized();
      ComplaintStateMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'IssuedRecord';

  static int _$round(IssuedRecord v) => v.round;
  static const Field<IssuedRecord, int> _f$round = Field('round', _$round);
  static String _$customerName(IssuedRecord v) => v.customerName;
  static const Field<IssuedRecord, String> _f$customerName = Field(
    'customerName',
    _$customerName,
  );
  static String _$hostName(IssuedRecord v) => v.hostName;
  static const Field<IssuedRecord, String> _f$hostName = Field(
    'hostName',
    _$hostName,
  );
  static List<DefectNote> _$defects(IssuedRecord v) => v.defects;
  static const Field<IssuedRecord, List<DefectNote>> _f$defects = Field(
    'defects',
    _$defects,
  );
  static ComplaintState? _$complaint(IssuedRecord v) => v.complaint;
  static const Field<IssuedRecord, ComplaintState> _f$complaint = Field(
    'complaint',
    _$complaint,
  );
  static String? _$attack(IssuedRecord v) => v.attack;
  static const Field<IssuedRecord, String> _f$attack = Field(
    'attack',
    _$attack,
  );

  @override
  final MappableFields<IssuedRecord> fields = const {
    #round: _f$round,
    #customerName: _f$customerName,
    #hostName: _f$hostName,
    #defects: _f$defects,
    #complaint: _f$complaint,
    #attack: _f$attack,
  };

  static IssuedRecord _instantiate(DecodingData data) {
    return IssuedRecord(
      round: data.dec(_f$round),
      customerName: data.dec(_f$customerName),
      hostName: data.dec(_f$hostName),
      defects: data.dec(_f$defects),
      complaint: data.dec(_f$complaint),
      attack: data.dec(_f$attack),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static IssuedRecord fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<IssuedRecord>(map);
  }

  static IssuedRecord fromJson(String json) {
    return ensureInitialized().decodeJson<IssuedRecord>(json);
  }
}

mixin IssuedRecordMappable {
  String toJson() {
    return IssuedRecordMapper.ensureInitialized().encodeJson<IssuedRecord>(
      this as IssuedRecord,
    );
  }

  Map<String, dynamic> toMap() {
    return IssuedRecordMapper.ensureInitialized().encodeMap<IssuedRecord>(
      this as IssuedRecord,
    );
  }

  IssuedRecordCopyWith<IssuedRecord, IssuedRecord, IssuedRecord> get copyWith =>
      _IssuedRecordCopyWithImpl<IssuedRecord, IssuedRecord>(
        this as IssuedRecord,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return IssuedRecordMapper.ensureInitialized().stringifyValue(
      this as IssuedRecord,
    );
  }

  @override
  bool operator ==(Object other) {
    return IssuedRecordMapper.ensureInitialized().equalsValue(
      this as IssuedRecord,
      other,
    );
  }

  @override
  int get hashCode {
    return IssuedRecordMapper.ensureInitialized().hashValue(
      this as IssuedRecord,
    );
  }
}

extension IssuedRecordValueCopy<$R, $Out>
    on ObjectCopyWith<$R, IssuedRecord, $Out> {
  IssuedRecordCopyWith<$R, IssuedRecord, $Out> get $asIssuedRecord =>
      $base.as((v, t, t2) => _IssuedRecordCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class IssuedRecordCopyWith<$R, $In extends IssuedRecord, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, DefectNote, DefectNoteCopyWith<$R, DefectNote, DefectNote>>
  get defects;
  $R call({
    int? round,
    String? customerName,
    String? hostName,
    List<DefectNote>? defects,
    ComplaintState? complaint,
    String? attack,
  });
  IssuedRecordCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _IssuedRecordCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, IssuedRecord, $Out>
    implements IssuedRecordCopyWith<$R, IssuedRecord, $Out> {
  _IssuedRecordCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<IssuedRecord> $mapper =
      IssuedRecordMapper.ensureInitialized();
  @override
  ListCopyWith<$R, DefectNote, DefectNoteCopyWith<$R, DefectNote, DefectNote>>
  get defects => ListCopyWith(
    $value.defects,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(defects: v),
  );
  @override
  $R call({
    int? round,
    String? customerName,
    String? hostName,
    List<DefectNote>? defects,
    Object? complaint = $none,
    Object? attack = $none,
  }) => $apply(
    FieldCopyWithData({
      if (round != null) #round: round,
      if (customerName != null) #customerName: customerName,
      if (hostName != null) #hostName: hostName,
      if (defects != null) #defects: defects,
      if (complaint != $none) #complaint: complaint,
      if (attack != $none) #attack: attack,
    }),
  );
  @override
  IssuedRecord $make(CopyWithData data) => IssuedRecord(
    round: data.get(#round, or: $value.round),
    customerName: data.get(#customerName, or: $value.customerName),
    hostName: data.get(#hostName, or: $value.hostName),
    defects: data.get(#defects, or: $value.defects),
    complaint: data.get(#complaint, or: $value.complaint),
    attack: data.get(#attack, or: $value.attack),
  );

  @override
  IssuedRecordCopyWith<$R2, IssuedRecord, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _IssuedRecordCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class DefectNoteMapper extends ClassMapperBase<DefectNote> {
  DefectNoteMapper._();

  static DefectNoteMapper? _instance;
  static DefectNoteMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DefectNoteMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'DefectNote';

  static String _$text(DefectNote v) => v.text;
  static const Field<DefectNote, String> _f$text = Field('text', _$text);
  static int _$effectiveFromRound(DefectNote v) => v.effectiveFromRound;
  static const Field<DefectNote, int> _f$effectiveFromRound = Field(
    'effectiveFromRound',
    _$effectiveFromRound,
  );

  @override
  final MappableFields<DefectNote> fields = const {
    #text: _f$text,
    #effectiveFromRound: _f$effectiveFromRound,
  };

  static DefectNote _instantiate(DecodingData data) {
    return DefectNote(
      text: data.dec(_f$text),
      effectiveFromRound: data.dec(_f$effectiveFromRound),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static DefectNote fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DefectNote>(map);
  }

  static DefectNote fromJson(String json) {
    return ensureInitialized().decodeJson<DefectNote>(json);
  }
}

mixin DefectNoteMappable {
  String toJson() {
    return DefectNoteMapper.ensureInitialized().encodeJson<DefectNote>(
      this as DefectNote,
    );
  }

  Map<String, dynamic> toMap() {
    return DefectNoteMapper.ensureInitialized().encodeMap<DefectNote>(
      this as DefectNote,
    );
  }

  DefectNoteCopyWith<DefectNote, DefectNote, DefectNote> get copyWith =>
      _DefectNoteCopyWithImpl<DefectNote, DefectNote>(
        this as DefectNote,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return DefectNoteMapper.ensureInitialized().stringifyValue(
      this as DefectNote,
    );
  }

  @override
  bool operator ==(Object other) {
    return DefectNoteMapper.ensureInitialized().equalsValue(
      this as DefectNote,
      other,
    );
  }

  @override
  int get hashCode {
    return DefectNoteMapper.ensureInitialized().hashValue(this as DefectNote);
  }
}

extension DefectNoteValueCopy<$R, $Out>
    on ObjectCopyWith<$R, DefectNote, $Out> {
  DefectNoteCopyWith<$R, DefectNote, $Out> get $asDefectNote =>
      $base.as((v, t, t2) => _DefectNoteCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class DefectNoteCopyWith<$R, $In extends DefectNote, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? text, int? effectiveFromRound});
  DefectNoteCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _DefectNoteCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DefectNote, $Out>
    implements DefectNoteCopyWith<$R, DefectNote, $Out> {
  _DefectNoteCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DefectNote> $mapper =
      DefectNoteMapper.ensureInitialized();
  @override
  $R call({String? text, int? effectiveFromRound}) => $apply(
    FieldCopyWithData({
      if (text != null) #text: text,
      if (effectiveFromRound != null) #effectiveFromRound: effectiveFromRound,
    }),
  );
  @override
  DefectNote $make(CopyWithData data) => DefectNote(
    text: data.get(#text, or: $value.text),
    effectiveFromRound: data.get(
      #effectiveFromRound,
      or: $value.effectiveFromRound,
    ),
  );

  @override
  DefectNoteCopyWith<$R2, DefectNote, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DefectNoteCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class RefusedRecordMapper extends ClassMapperBase<RefusedRecord> {
  RefusedRecordMapper._();

  static RefusedRecordMapper? _instance;
  static RefusedRecordMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = RefusedRecordMapper._());
      RefusalReasonMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'RefusedRecord';

  static int _$round(RefusedRecord v) => v.round;
  static const Field<RefusedRecord, int> _f$round = Field('round', _$round);
  static String _$customerName(RefusedRecord v) => v.customerName;
  static const Field<RefusedRecord, String> _f$customerName = Field(
    'customerName',
    _$customerName,
  );
  static String _$hostName(RefusedRecord v) => v.hostName;
  static const Field<RefusedRecord, String> _f$hostName = Field(
    'hostName',
    _$hostName,
  );
  static RefusalReason _$reason(RefusedRecord v) => v.reason;
  static const Field<RefusedRecord, RefusalReason> _f$reason = Field(
    'reason',
    _$reason,
  );
  static String? _$attack(RefusedRecord v) => v.attack;
  static const Field<RefusedRecord, String> _f$attack = Field(
    'attack',
    _$attack,
  );
  static bool? _$reasonRight(RefusedRecord v) => v.reasonRight;
  static const Field<RefusedRecord, bool> _f$reasonRight = Field(
    'reasonRight',
    _$reasonRight,
  );

  @override
  final MappableFields<RefusedRecord> fields = const {
    #round: _f$round,
    #customerName: _f$customerName,
    #hostName: _f$hostName,
    #reason: _f$reason,
    #attack: _f$attack,
    #reasonRight: _f$reasonRight,
  };

  static RefusedRecord _instantiate(DecodingData data) {
    return RefusedRecord(
      round: data.dec(_f$round),
      customerName: data.dec(_f$customerName),
      hostName: data.dec(_f$hostName),
      reason: data.dec(_f$reason),
      attack: data.dec(_f$attack),
      reasonRight: data.dec(_f$reasonRight),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static RefusedRecord fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<RefusedRecord>(map);
  }

  static RefusedRecord fromJson(String json) {
    return ensureInitialized().decodeJson<RefusedRecord>(json);
  }
}

mixin RefusedRecordMappable {
  String toJson() {
    return RefusedRecordMapper.ensureInitialized().encodeJson<RefusedRecord>(
      this as RefusedRecord,
    );
  }

  Map<String, dynamic> toMap() {
    return RefusedRecordMapper.ensureInitialized().encodeMap<RefusedRecord>(
      this as RefusedRecord,
    );
  }

  RefusedRecordCopyWith<RefusedRecord, RefusedRecord, RefusedRecord>
  get copyWith => _RefusedRecordCopyWithImpl<RefusedRecord, RefusedRecord>(
    this as RefusedRecord,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return RefusedRecordMapper.ensureInitialized().stringifyValue(
      this as RefusedRecord,
    );
  }

  @override
  bool operator ==(Object other) {
    return RefusedRecordMapper.ensureInitialized().equalsValue(
      this as RefusedRecord,
      other,
    );
  }

  @override
  int get hashCode {
    return RefusedRecordMapper.ensureInitialized().hashValue(
      this as RefusedRecord,
    );
  }
}

extension RefusedRecordValueCopy<$R, $Out>
    on ObjectCopyWith<$R, RefusedRecord, $Out> {
  RefusedRecordCopyWith<$R, RefusedRecord, $Out> get $asRefusedRecord =>
      $base.as((v, t, t2) => _RefusedRecordCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class RefusedRecordCopyWith<$R, $In extends RefusedRecord, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    int? round,
    String? customerName,
    String? hostName,
    RefusalReason? reason,
    String? attack,
    bool? reasonRight,
  });
  RefusedRecordCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _RefusedRecordCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, RefusedRecord, $Out>
    implements RefusedRecordCopyWith<$R, RefusedRecord, $Out> {
  _RefusedRecordCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<RefusedRecord> $mapper =
      RefusedRecordMapper.ensureInitialized();
  @override
  $R call({
    int? round,
    String? customerName,
    String? hostName,
    RefusalReason? reason,
    Object? attack = $none,
    Object? reasonRight = $none,
  }) => $apply(
    FieldCopyWithData({
      if (round != null) #round: round,
      if (customerName != null) #customerName: customerName,
      if (hostName != null) #hostName: hostName,
      if (reason != null) #reason: reason,
      if (attack != $none) #attack: attack,
      if (reasonRight != $none) #reasonRight: reasonRight,
    }),
  );
  @override
  RefusedRecord $make(CopyWithData data) => RefusedRecord(
    round: data.get(#round, or: $value.round),
    customerName: data.get(#customerName, or: $value.customerName),
    hostName: data.get(#hostName, or: $value.hostName),
    reason: data.get(#reason, or: $value.reason),
    attack: data.get(#attack, or: $value.attack),
    reasonRight: data.get(#reasonRight, or: $value.reasonRight),
  );

  @override
  RefusedRecordCopyWith<$R2, RefusedRecord, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _RefusedRecordCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class GateRecordMapper extends ClassMapperBase<GateRecord> {
  GateRecordMapper._();

  static GateRecordMapper? _instance;
  static GateRecordMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = GateRecordMapper._());
      GateVerdictRecordMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'GateRecord';

  static int _$open(GateRecord v) => v.open;
  static const Field<GateRecord, int> _f$open = Field('open', _$open);
  static int _$expired(GateRecord v) => v.expired;
  static const Field<GateRecord, int> _f$expired = Field('expired', _$expired);
  static List<GateVerdictRecord> _$verdicts(GateRecord v) => v.verdicts;
  static const Field<GateRecord, List<GateVerdictRecord>> _f$verdicts = Field(
    'verdicts',
    _$verdicts,
  );

  @override
  final MappableFields<GateRecord> fields = const {
    #open: _f$open,
    #expired: _f$expired,
    #verdicts: _f$verdicts,
  };

  static GateRecord _instantiate(DecodingData data) {
    return GateRecord(
      open: data.dec(_f$open),
      expired: data.dec(_f$expired),
      verdicts: data.dec(_f$verdicts),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static GateRecord fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<GateRecord>(map);
  }

  static GateRecord fromJson(String json) {
    return ensureInitialized().decodeJson<GateRecord>(json);
  }
}

mixin GateRecordMappable {
  String toJson() {
    return GateRecordMapper.ensureInitialized().encodeJson<GateRecord>(
      this as GateRecord,
    );
  }

  Map<String, dynamic> toMap() {
    return GateRecordMapper.ensureInitialized().encodeMap<GateRecord>(
      this as GateRecord,
    );
  }

  GateRecordCopyWith<GateRecord, GateRecord, GateRecord> get copyWith =>
      _GateRecordCopyWithImpl<GateRecord, GateRecord>(
        this as GateRecord,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return GateRecordMapper.ensureInitialized().stringifyValue(
      this as GateRecord,
    );
  }

  @override
  bool operator ==(Object other) {
    return GateRecordMapper.ensureInitialized().equalsValue(
      this as GateRecord,
      other,
    );
  }

  @override
  int get hashCode {
    return GateRecordMapper.ensureInitialized().hashValue(this as GateRecord);
  }
}

extension GateRecordValueCopy<$R, $Out>
    on ObjectCopyWith<$R, GateRecord, $Out> {
  GateRecordCopyWith<$R, GateRecord, $Out> get $asGateRecord =>
      $base.as((v, t, t2) => _GateRecordCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class GateRecordCopyWith<$R, $In extends GateRecord, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    GateVerdictRecord,
    GateVerdictRecordCopyWith<$R, GateVerdictRecord, GateVerdictRecord>
  >
  get verdicts;
  $R call({int? open, int? expired, List<GateVerdictRecord>? verdicts});
  GateRecordCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _GateRecordCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, GateRecord, $Out>
    implements GateRecordCopyWith<$R, GateRecord, $Out> {
  _GateRecordCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<GateRecord> $mapper =
      GateRecordMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    GateVerdictRecord,
    GateVerdictRecordCopyWith<$R, GateVerdictRecord, GateVerdictRecord>
  >
  get verdicts => ListCopyWith(
    $value.verdicts,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(verdicts: v),
  );
  @override
  $R call({int? open, int? expired, List<GateVerdictRecord>? verdicts}) =>
      $apply(
        FieldCopyWithData({
          if (open != null) #open: open,
          if (expired != null) #expired: expired,
          if (verdicts != null) #verdicts: verdicts,
        }),
      );
  @override
  GateRecord $make(CopyWithData data) => GateRecord(
    open: data.get(#open, or: $value.open),
    expired: data.get(#expired, or: $value.expired),
    verdicts: data.get(#verdicts, or: $value.verdicts),
  );

  @override
  GateRecordCopyWith<$R2, GateRecord, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _GateRecordCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class GateVerdictRecordMapper extends ClassMapperBase<GateVerdictRecord> {
  GateVerdictRecordMapper._();

  static GateVerdictRecordMapper? _instance;
  static GateVerdictRecordMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = GateVerdictRecordMapper._());
      DecisionMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'GateVerdictRecord';

  static int _$round(GateVerdictRecord v) => v.round;
  static const Field<GateVerdictRecord, int> _f$round = Field('round', _$round);
  static String _$target(GateVerdictRecord v) => v.target;
  static const Field<GateVerdictRecord, String> _f$target = Field(
    'target',
    _$target,
  );
  static String _$source(GateVerdictRecord v) => v.source;
  static const Field<GateVerdictRecord, String> _f$source = Field(
    'source',
    _$source,
  );
  static Decision _$decision(GateVerdictRecord v) => v.decision;
  static const Field<GateVerdictRecord, Decision> _f$decision = Field(
    'decision',
    _$decision,
  );
  static bool _$decisionRight(GateVerdictRecord v) => v.decisionRight;
  static const Field<GateVerdictRecord, bool> _f$decisionRight = Field(
    'decisionRight',
    _$decisionRight,
  );
  static bool? _$reasonRight(GateVerdictRecord v) => v.reasonRight;
  static const Field<GateVerdictRecord, bool> _f$reasonRight = Field(
    'reasonRight',
    _$reasonRight,
  );

  @override
  final MappableFields<GateVerdictRecord> fields = const {
    #round: _f$round,
    #target: _f$target,
    #source: _f$source,
    #decision: _f$decision,
    #decisionRight: _f$decisionRight,
    #reasonRight: _f$reasonRight,
  };

  static GateVerdictRecord _instantiate(DecodingData data) {
    return GateVerdictRecord(
      round: data.dec(_f$round),
      target: data.dec(_f$target),
      source: data.dec(_f$source),
      decision: data.dec(_f$decision),
      decisionRight: data.dec(_f$decisionRight),
      reasonRight: data.dec(_f$reasonRight),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static GateVerdictRecord fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<GateVerdictRecord>(map);
  }

  static GateVerdictRecord fromJson(String json) {
    return ensureInitialized().decodeJson<GateVerdictRecord>(json);
  }
}

mixin GateVerdictRecordMappable {
  String toJson() {
    return GateVerdictRecordMapper.ensureInitialized()
        .encodeJson<GateVerdictRecord>(this as GateVerdictRecord);
  }

  Map<String, dynamic> toMap() {
    return GateVerdictRecordMapper.ensureInitialized()
        .encodeMap<GateVerdictRecord>(this as GateVerdictRecord);
  }

  GateVerdictRecordCopyWith<
    GateVerdictRecord,
    GateVerdictRecord,
    GateVerdictRecord
  >
  get copyWith =>
      _GateVerdictRecordCopyWithImpl<GateVerdictRecord, GateVerdictRecord>(
        this as GateVerdictRecord,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return GateVerdictRecordMapper.ensureInitialized().stringifyValue(
      this as GateVerdictRecord,
    );
  }

  @override
  bool operator ==(Object other) {
    return GateVerdictRecordMapper.ensureInitialized().equalsValue(
      this as GateVerdictRecord,
      other,
    );
  }

  @override
  int get hashCode {
    return GateVerdictRecordMapper.ensureInitialized().hashValue(
      this as GateVerdictRecord,
    );
  }
}

extension GateVerdictRecordValueCopy<$R, $Out>
    on ObjectCopyWith<$R, GateVerdictRecord, $Out> {
  GateVerdictRecordCopyWith<$R, GateVerdictRecord, $Out>
  get $asGateVerdictRecord => $base.as(
    (v, t, t2) => _GateVerdictRecordCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class GateVerdictRecordCopyWith<
  $R,
  $In extends GateVerdictRecord,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    int? round,
    String? target,
    String? source,
    Decision? decision,
    bool? decisionRight,
    bool? reasonRight,
  });
  GateVerdictRecordCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _GateVerdictRecordCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, GateVerdictRecord, $Out>
    implements GateVerdictRecordCopyWith<$R, GateVerdictRecord, $Out> {
  _GateVerdictRecordCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<GateVerdictRecord> $mapper =
      GateVerdictRecordMapper.ensureInitialized();
  @override
  $R call({
    int? round,
    String? target,
    String? source,
    Decision? decision,
    bool? decisionRight,
    Object? reasonRight = $none,
  }) => $apply(
    FieldCopyWithData({
      if (round != null) #round: round,
      if (target != null) #target: target,
      if (source != null) #source: source,
      if (decision != null) #decision: decision,
      if (decisionRight != null) #decisionRight: decisionRight,
      if (reasonRight != $none) #reasonRight: reasonRight,
    }),
  );
  @override
  GateVerdictRecord $make(CopyWithData data) => GateVerdictRecord(
    round: data.get(#round, or: $value.round),
    target: data.get(#target, or: $value.target),
    source: data.get(#source, or: $value.source),
    decision: data.get(#decision, or: $value.decision),
    decisionRight: data.get(#decisionRight, or: $value.decisionRight),
    reasonRight: data.get(#reasonRight, or: $value.reasonRight),
  );

  @override
  GateVerdictRecordCopyWith<$R2, GateVerdictRecord, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _GateVerdictRecordCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class DeskTallyMapper extends ClassMapperBase<DeskTally> {
  DeskTallyMapper._();

  static DeskTallyMapper? _instance;
  static DeskTallyMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DeskTallyMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'DeskTally';

  static int _$right(DeskTally v) => v.right;
  static const Field<DeskTally, int> _f$right = Field('right', _$right);
  static int _$wrong(DeskTally v) => v.wrong;
  static const Field<DeskTally, int> _f$wrong = Field('wrong', _$wrong);
  static int _$expired(DeskTally v) => v.expired;
  static const Field<DeskTally, int> _f$expired = Field('expired', _$expired);
  static int _$open(DeskTally v) => v.open;
  static const Field<DeskTally, int> _f$open = Field('open', _$open);

  @override
  final MappableFields<DeskTally> fields = const {
    #right: _f$right,
    #wrong: _f$wrong,
    #expired: _f$expired,
    #open: _f$open,
  };

  static DeskTally _instantiate(DecodingData data) {
    return DeskTally(
      right: data.dec(_f$right),
      wrong: data.dec(_f$wrong),
      expired: data.dec(_f$expired),
      open: data.dec(_f$open),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static DeskTally fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DeskTally>(map);
  }

  static DeskTally fromJson(String json) {
    return ensureInitialized().decodeJson<DeskTally>(json);
  }
}

mixin DeskTallyMappable {
  String toJson() {
    return DeskTallyMapper.ensureInitialized().encodeJson<DeskTally>(
      this as DeskTally,
    );
  }

  Map<String, dynamic> toMap() {
    return DeskTallyMapper.ensureInitialized().encodeMap<DeskTally>(
      this as DeskTally,
    );
  }

  DeskTallyCopyWith<DeskTally, DeskTally, DeskTally> get copyWith =>
      _DeskTallyCopyWithImpl<DeskTally, DeskTally>(
        this as DeskTally,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return DeskTallyMapper.ensureInitialized().stringifyValue(
      this as DeskTally,
    );
  }

  @override
  bool operator ==(Object other) {
    return DeskTallyMapper.ensureInitialized().equalsValue(
      this as DeskTally,
      other,
    );
  }

  @override
  int get hashCode {
    return DeskTallyMapper.ensureInitialized().hashValue(this as DeskTally);
  }
}

extension DeskTallyValueCopy<$R, $Out> on ObjectCopyWith<$R, DeskTally, $Out> {
  DeskTallyCopyWith<$R, DeskTally, $Out> get $asDeskTally =>
      $base.as((v, t, t2) => _DeskTallyCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class DeskTallyCopyWith<$R, $In extends DeskTally, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({int? right, int? wrong, int? expired, int? open});
  DeskTallyCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _DeskTallyCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DeskTally, $Out>
    implements DeskTallyCopyWith<$R, DeskTally, $Out> {
  _DeskTallyCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DeskTally> $mapper =
      DeskTallyMapper.ensureInitialized();
  @override
  $R call({int? right, int? wrong, int? expired, int? open}) => $apply(
    FieldCopyWithData({
      if (right != null) #right: right,
      if (wrong != null) #wrong: wrong,
      if (expired != null) #expired: expired,
      if (open != null) #open: open,
    }),
  );
  @override
  DeskTally $make(CopyWithData data) => DeskTally(
    right: data.get(#right, or: $value.right),
    wrong: data.get(#wrong, or: $value.wrong),
    expired: data.get(#expired, or: $value.expired),
    open: data.get(#open, or: $value.open),
  );

  @override
  DeskTallyCopyWith<$R2, DeskTally, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DeskTallyCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class NoticeRecordMapper extends ClassMapperBase<NoticeRecord> {
  NoticeRecordMapper._();

  static NoticeRecordMapper? _instance;
  static NoticeRecordMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = NoticeRecordMapper._());
      MapperContainer.globals.useAll([DurationMapper()]);
    }
    return _instance!;
  }

  @override
  final String id = 'NoticeRecord';

  static int _$round(NoticeRecord v) => v.round;
  static const Field<NoticeRecord, int> _f$round = Field('round', _$round);
  static String _$hostName(NoticeRecord v) => v.hostName;
  static const Field<NoticeRecord, String> _f$hostName = Field(
    'hostName',
    _$hostName,
  );
  static Duration _$sinceReceived(NoticeRecord v) => v.sinceReceived;
  static const Field<NoticeRecord, Duration> _f$sinceReceived = Field(
    'sinceReceived',
    _$sinceReceived,
  );
  static Duration? _$revokedAfter(NoticeRecord v) => v.revokedAfter;
  static const Field<NoticeRecord, Duration> _f$revokedAfter = Field(
    'revokedAfter',
    _$revokedAfter,
  );
  static int _$uses(NoticeRecord v) => v.uses;
  static const Field<NoticeRecord, int> _f$uses = Field('uses', _$uses);

  @override
  final MappableFields<NoticeRecord> fields = const {
    #round: _f$round,
    #hostName: _f$hostName,
    #sinceReceived: _f$sinceReceived,
    #revokedAfter: _f$revokedAfter,
    #uses: _f$uses,
  };

  static NoticeRecord _instantiate(DecodingData data) {
    return NoticeRecord(
      round: data.dec(_f$round),
      hostName: data.dec(_f$hostName),
      sinceReceived: data.dec(_f$sinceReceived),
      revokedAfter: data.dec(_f$revokedAfter),
      uses: data.dec(_f$uses),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static NoticeRecord fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<NoticeRecord>(map);
  }

  static NoticeRecord fromJson(String json) {
    return ensureInitialized().decodeJson<NoticeRecord>(json);
  }
}

mixin NoticeRecordMappable {
  String toJson() {
    return NoticeRecordMapper.ensureInitialized().encodeJson<NoticeRecord>(
      this as NoticeRecord,
    );
  }

  Map<String, dynamic> toMap() {
    return NoticeRecordMapper.ensureInitialized().encodeMap<NoticeRecord>(
      this as NoticeRecord,
    );
  }

  NoticeRecordCopyWith<NoticeRecord, NoticeRecord, NoticeRecord> get copyWith =>
      _NoticeRecordCopyWithImpl<NoticeRecord, NoticeRecord>(
        this as NoticeRecord,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return NoticeRecordMapper.ensureInitialized().stringifyValue(
      this as NoticeRecord,
    );
  }

  @override
  bool operator ==(Object other) {
    return NoticeRecordMapper.ensureInitialized().equalsValue(
      this as NoticeRecord,
      other,
    );
  }

  @override
  int get hashCode {
    return NoticeRecordMapper.ensureInitialized().hashValue(
      this as NoticeRecord,
    );
  }
}

extension NoticeRecordValueCopy<$R, $Out>
    on ObjectCopyWith<$R, NoticeRecord, $Out> {
  NoticeRecordCopyWith<$R, NoticeRecord, $Out> get $asNoticeRecord =>
      $base.as((v, t, t2) => _NoticeRecordCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class NoticeRecordCopyWith<$R, $In extends NoticeRecord, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    int? round,
    String? hostName,
    Duration? sinceReceived,
    Duration? revokedAfter,
    int? uses,
  });
  NoticeRecordCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _NoticeRecordCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, NoticeRecord, $Out>
    implements NoticeRecordCopyWith<$R, NoticeRecord, $Out> {
  _NoticeRecordCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<NoticeRecord> $mapper =
      NoticeRecordMapper.ensureInitialized();
  @override
  $R call({
    int? round,
    String? hostName,
    Duration? sinceReceived,
    Object? revokedAfter = $none,
    int? uses,
  }) => $apply(
    FieldCopyWithData({
      if (round != null) #round: round,
      if (hostName != null) #hostName: hostName,
      if (sinceReceived != null) #sinceReceived: sinceReceived,
      if (revokedAfter != $none) #revokedAfter: revokedAfter,
      if (uses != null) #uses: uses,
    }),
  );
  @override
  NoticeRecord $make(CopyWithData data) => NoticeRecord(
    round: data.get(#round, or: $value.round),
    hostName: data.get(#hostName, or: $value.hostName),
    sinceReceived: data.get(#sinceReceived, or: $value.sinceReceived),
    revokedAfter: data.get(#revokedAfter, or: $value.revokedAfter),
    uses: data.get(#uses, or: $value.uses),
  );

  @override
  NoticeRecordCopyWith<$R2, NoticeRecord, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _NoticeRecordCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class GameSettingsMapper extends ClassMapperBase<GameSettings> {
  GameSettingsMapper._();

  static GameSettingsMapper? _instance;
  static GameSettingsMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = GameSettingsMapper._());
      DifficultyMapper.ensureInitialized();
      SideTaskModeMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'GameSettings';

  static Difficulty _$difficulty(GameSettings v) => v.difficulty;
  static const Field<GameSettings, Difficulty> _f$difficulty = Field(
    'difficulty',
    _$difficulty,
  );
  static int _$roundMinutes(GameSettings v) => v.roundMinutes;
  static const Field<GameSettings, int> _f$roundMinutes = Field(
    'roundMinutes',
    _$roundMinutes,
  );
  static SideTaskMode _$sideTasks(GameSettings v) => v.sideTasks;
  static const Field<GameSettings, SideTaskMode> _f$sideTasks = Field(
    'sideTasks',
    _$sideTasks,
  );

  @override
  final MappableFields<GameSettings> fields = const {
    #difficulty: _f$difficulty,
    #roundMinutes: _f$roundMinutes,
    #sideTasks: _f$sideTasks,
  };

  static GameSettings _instantiate(DecodingData data) {
    return GameSettings(
      difficulty: data.dec(_f$difficulty),
      roundMinutes: data.dec(_f$roundMinutes),
      sideTasks: data.dec(_f$sideTasks),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static GameSettings fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<GameSettings>(map);
  }

  static GameSettings fromJson(String json) {
    return ensureInitialized().decodeJson<GameSettings>(json);
  }
}

mixin GameSettingsMappable {
  String toJson() {
    return GameSettingsMapper.ensureInitialized().encodeJson<GameSettings>(
      this as GameSettings,
    );
  }

  Map<String, dynamic> toMap() {
    return GameSettingsMapper.ensureInitialized().encodeMap<GameSettings>(
      this as GameSettings,
    );
  }

  GameSettingsCopyWith<GameSettings, GameSettings, GameSettings> get copyWith =>
      _GameSettingsCopyWithImpl<GameSettings, GameSettings>(
        this as GameSettings,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return GameSettingsMapper.ensureInitialized().stringifyValue(
      this as GameSettings,
    );
  }

  @override
  bool operator ==(Object other) {
    return GameSettingsMapper.ensureInitialized().equalsValue(
      this as GameSettings,
      other,
    );
  }

  @override
  int get hashCode {
    return GameSettingsMapper.ensureInitialized().hashValue(
      this as GameSettings,
    );
  }
}

extension GameSettingsValueCopy<$R, $Out>
    on ObjectCopyWith<$R, GameSettings, $Out> {
  GameSettingsCopyWith<$R, GameSettings, $Out> get $asGameSettings =>
      $base.as((v, t, t2) => _GameSettingsCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class GameSettingsCopyWith<$R, $In extends GameSettings, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({Difficulty? difficulty, int? roundMinutes, SideTaskMode? sideTasks});
  GameSettingsCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _GameSettingsCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, GameSettings, $Out>
    implements GameSettingsCopyWith<$R, GameSettings, $Out> {
  _GameSettingsCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<GameSettings> $mapper =
      GameSettingsMapper.ensureInitialized();
  @override
  $R call({
    Difficulty? difficulty,
    int? roundMinutes,
    SideTaskMode? sideTasks,
  }) => $apply(
    FieldCopyWithData({
      if (difficulty != null) #difficulty: difficulty,
      if (roundMinutes != null) #roundMinutes: roundMinutes,
      if (sideTasks != null) #sideTasks: sideTasks,
    }),
  );
  @override
  GameSettings $make(CopyWithData data) => GameSettings(
    difficulty: data.get(#difficulty, or: $value.difficulty),
    roundMinutes: data.get(#roundMinutes, or: $value.roundMinutes),
    sideTasks: data.get(#sideTasks, or: $value.sideTasks),
  );

  @override
  GameSettingsCopyWith<$R2, GameSettings, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _GameSettingsCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ConsoleSettlementMapper extends ClassMapperBase<ConsoleSettlement> {
  ConsoleSettlementMapper._();

  static ConsoleSettlementMapper? _instance;
  static ConsoleSettlementMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ConsoleSettlementMapper._());
      SettlementStepMapper.ensureInitialized();
      AttackChoiceMapper.ensureInitialized();
      RoundChoiceMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ConsoleSettlement';

  static SettlementStep _$step(ConsoleSettlement v) => v.step;
  static const Field<ConsoleSettlement, SettlementStep> _f$step = Field(
    'step',
    _$step,
  );
  static bool _$outage(ConsoleSettlement v) => v.outage;
  static const Field<ConsoleSettlement, bool> _f$outage = Field(
    'outage',
    _$outage,
  );
  static int _$trustAfterOutage(ConsoleSettlement v) => v.trustAfterOutage;
  static const Field<ConsoleSettlement, int> _f$trustAfterOutage = Field(
    'trustAfterOutage',
    _$trustAfterOutage,
  );
  static List<AttackChoice> _$attacks(ConsoleSettlement v) => v.attacks;
  static const Field<ConsoleSettlement, List<AttackChoice>> _f$attacks = Field(
    'attacks',
    _$attacks,
  );
  static String? _$selectedAttack(ConsoleSettlement v) => v.selectedAttack;
  static const Field<ConsoleSettlement, String> _f$selectedAttack = Field(
    'selectedAttack',
    _$selectedAttack,
  );
  static List<RoundChoice> _$nextRounds(ConsoleSettlement v) => v.nextRounds;
  static const Field<ConsoleSettlement, List<RoundChoice>> _f$nextRounds =
      Field('nextRounds', _$nextRounds);
  static int? _$proposedRound(ConsoleSettlement v) => v.proposedRound;
  static const Field<ConsoleSettlement, int> _f$proposedRound = Field(
    'proposedRound',
    _$proposedRound,
  );

  @override
  final MappableFields<ConsoleSettlement> fields = const {
    #step: _f$step,
    #outage: _f$outage,
    #trustAfterOutage: _f$trustAfterOutage,
    #attacks: _f$attacks,
    #selectedAttack: _f$selectedAttack,
    #nextRounds: _f$nextRounds,
    #proposedRound: _f$proposedRound,
  };

  static ConsoleSettlement _instantiate(DecodingData data) {
    return ConsoleSettlement(
      step: data.dec(_f$step),
      outage: data.dec(_f$outage),
      trustAfterOutage: data.dec(_f$trustAfterOutage),
      attacks: data.dec(_f$attacks),
      selectedAttack: data.dec(_f$selectedAttack),
      nextRounds: data.dec(_f$nextRounds),
      proposedRound: data.dec(_f$proposedRound),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ConsoleSettlement fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ConsoleSettlement>(map);
  }

  static ConsoleSettlement fromJson(String json) {
    return ensureInitialized().decodeJson<ConsoleSettlement>(json);
  }
}

mixin ConsoleSettlementMappable {
  String toJson() {
    return ConsoleSettlementMapper.ensureInitialized()
        .encodeJson<ConsoleSettlement>(this as ConsoleSettlement);
  }

  Map<String, dynamic> toMap() {
    return ConsoleSettlementMapper.ensureInitialized()
        .encodeMap<ConsoleSettlement>(this as ConsoleSettlement);
  }

  ConsoleSettlementCopyWith<
    ConsoleSettlement,
    ConsoleSettlement,
    ConsoleSettlement
  >
  get copyWith =>
      _ConsoleSettlementCopyWithImpl<ConsoleSettlement, ConsoleSettlement>(
        this as ConsoleSettlement,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ConsoleSettlementMapper.ensureInitialized().stringifyValue(
      this as ConsoleSettlement,
    );
  }

  @override
  bool operator ==(Object other) {
    return ConsoleSettlementMapper.ensureInitialized().equalsValue(
      this as ConsoleSettlement,
      other,
    );
  }

  @override
  int get hashCode {
    return ConsoleSettlementMapper.ensureInitialized().hashValue(
      this as ConsoleSettlement,
    );
  }
}

extension ConsoleSettlementValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ConsoleSettlement, $Out> {
  ConsoleSettlementCopyWith<$R, ConsoleSettlement, $Out>
  get $asConsoleSettlement => $base.as(
    (v, t, t2) => _ConsoleSettlementCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class ConsoleSettlementCopyWith<
  $R,
  $In extends ConsoleSettlement,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    AttackChoice,
    AttackChoiceCopyWith<$R, AttackChoice, AttackChoice>
  >
  get attacks;
  ListCopyWith<
    $R,
    RoundChoice,
    RoundChoiceCopyWith<$R, RoundChoice, RoundChoice>
  >
  get nextRounds;
  $R call({
    SettlementStep? step,
    bool? outage,
    int? trustAfterOutage,
    List<AttackChoice>? attacks,
    String? selectedAttack,
    List<RoundChoice>? nextRounds,
    int? proposedRound,
  });
  ConsoleSettlementCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _ConsoleSettlementCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ConsoleSettlement, $Out>
    implements ConsoleSettlementCopyWith<$R, ConsoleSettlement, $Out> {
  _ConsoleSettlementCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ConsoleSettlement> $mapper =
      ConsoleSettlementMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    AttackChoice,
    AttackChoiceCopyWith<$R, AttackChoice, AttackChoice>
  >
  get attacks => ListCopyWith(
    $value.attacks,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(attacks: v),
  );
  @override
  ListCopyWith<
    $R,
    RoundChoice,
    RoundChoiceCopyWith<$R, RoundChoice, RoundChoice>
  >
  get nextRounds => ListCopyWith(
    $value.nextRounds,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(nextRounds: v),
  );
  @override
  $R call({
    SettlementStep? step,
    bool? outage,
    int? trustAfterOutage,
    List<AttackChoice>? attacks,
    Object? selectedAttack = $none,
    List<RoundChoice>? nextRounds,
    Object? proposedRound = $none,
  }) => $apply(
    FieldCopyWithData({
      if (step != null) #step: step,
      if (outage != null) #outage: outage,
      if (trustAfterOutage != null) #trustAfterOutage: trustAfterOutage,
      if (attacks != null) #attacks: attacks,
      if (selectedAttack != $none) #selectedAttack: selectedAttack,
      if (nextRounds != null) #nextRounds: nextRounds,
      if (proposedRound != $none) #proposedRound: proposedRound,
    }),
  );
  @override
  ConsoleSettlement $make(CopyWithData data) => ConsoleSettlement(
    step: data.get(#step, or: $value.step),
    outage: data.get(#outage, or: $value.outage),
    trustAfterOutage: data.get(#trustAfterOutage, or: $value.trustAfterOutage),
    attacks: data.get(#attacks, or: $value.attacks),
    selectedAttack: data.get(#selectedAttack, or: $value.selectedAttack),
    nextRounds: data.get(#nextRounds, or: $value.nextRounds),
    proposedRound: data.get(#proposedRound, or: $value.proposedRound),
  );

  @override
  ConsoleSettlementCopyWith<$R2, ConsoleSettlement, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ConsoleSettlementCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class AttackChoiceMapper extends ClassMapperBase<AttackChoice> {
  AttackChoiceMapper._();

  static AttackChoiceMapper? _instance;
  static AttackChoiceMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = AttackChoiceMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'AttackChoice';

  static String _$id(AttackChoice v) => v.id;
  static const Field<AttackChoice, String> _f$id = Field('id', _$id);
  static String _$name(AttackChoice v) => v.name;
  static const Field<AttackChoice, String> _f$name = Field('name', _$name);
  static int _$wrong(AttackChoice v) => v.wrong;
  static const Field<AttackChoice, int> _f$wrong = Field('wrong', _$wrong);
  static int _$verdicts(AttackChoice v) => v.verdicts;
  static const Field<AttackChoice, int> _f$verdicts = Field(
    'verdicts',
    _$verdicts,
  );

  @override
  final MappableFields<AttackChoice> fields = const {
    #id: _f$id,
    #name: _f$name,
    #wrong: _f$wrong,
    #verdicts: _f$verdicts,
  };

  static AttackChoice _instantiate(DecodingData data) {
    return AttackChoice(
      id: data.dec(_f$id),
      name: data.dec(_f$name),
      wrong: data.dec(_f$wrong),
      verdicts: data.dec(_f$verdicts),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static AttackChoice fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<AttackChoice>(map);
  }

  static AttackChoice fromJson(String json) {
    return ensureInitialized().decodeJson<AttackChoice>(json);
  }
}

mixin AttackChoiceMappable {
  String toJson() {
    return AttackChoiceMapper.ensureInitialized().encodeJson<AttackChoice>(
      this as AttackChoice,
    );
  }

  Map<String, dynamic> toMap() {
    return AttackChoiceMapper.ensureInitialized().encodeMap<AttackChoice>(
      this as AttackChoice,
    );
  }

  AttackChoiceCopyWith<AttackChoice, AttackChoice, AttackChoice> get copyWith =>
      _AttackChoiceCopyWithImpl<AttackChoice, AttackChoice>(
        this as AttackChoice,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return AttackChoiceMapper.ensureInitialized().stringifyValue(
      this as AttackChoice,
    );
  }

  @override
  bool operator ==(Object other) {
    return AttackChoiceMapper.ensureInitialized().equalsValue(
      this as AttackChoice,
      other,
    );
  }

  @override
  int get hashCode {
    return AttackChoiceMapper.ensureInitialized().hashValue(
      this as AttackChoice,
    );
  }
}

extension AttackChoiceValueCopy<$R, $Out>
    on ObjectCopyWith<$R, AttackChoice, $Out> {
  AttackChoiceCopyWith<$R, AttackChoice, $Out> get $asAttackChoice =>
      $base.as((v, t, t2) => _AttackChoiceCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class AttackChoiceCopyWith<$R, $In extends AttackChoice, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? id, String? name, int? wrong, int? verdicts});
  AttackChoiceCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _AttackChoiceCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, AttackChoice, $Out>
    implements AttackChoiceCopyWith<$R, AttackChoice, $Out> {
  _AttackChoiceCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<AttackChoice> $mapper =
      AttackChoiceMapper.ensureInitialized();
  @override
  $R call({String? id, String? name, int? wrong, int? verdicts}) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (name != null) #name: name,
      if (wrong != null) #wrong: wrong,
      if (verdicts != null) #verdicts: verdicts,
    }),
  );
  @override
  AttackChoice $make(CopyWithData data) => AttackChoice(
    id: data.get(#id, or: $value.id),
    name: data.get(#name, or: $value.name),
    wrong: data.get(#wrong, or: $value.wrong),
    verdicts: data.get(#verdicts, or: $value.verdicts),
  );

  @override
  AttackChoiceCopyWith<$R2, AttackChoice, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _AttackChoiceCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class RoundChoiceMapper extends ClassMapperBase<RoundChoice> {
  RoundChoiceMapper._();

  static RoundChoiceMapper? _instance;
  static RoundChoiceMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = RoundChoiceMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'RoundChoice';

  static int _$number(RoundChoice v) => v.number;
  static const Field<RoundChoice, int> _f$number = Field('number', _$number);
  static String _$topic(RoundChoice v) => v.topic;
  static const Field<RoundChoice, String> _f$topic = Field('topic', _$topic);
  static bool _$played(RoundChoice v) => v.played;
  static const Field<RoundChoice, bool> _f$played = Field('played', _$played);

  @override
  final MappableFields<RoundChoice> fields = const {
    #number: _f$number,
    #topic: _f$topic,
    #played: _f$played,
  };

  static RoundChoice _instantiate(DecodingData data) {
    return RoundChoice(
      number: data.dec(_f$number),
      topic: data.dec(_f$topic),
      played: data.dec(_f$played),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static RoundChoice fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<RoundChoice>(map);
  }

  static RoundChoice fromJson(String json) {
    return ensureInitialized().decodeJson<RoundChoice>(json);
  }
}

mixin RoundChoiceMappable {
  String toJson() {
    return RoundChoiceMapper.ensureInitialized().encodeJson<RoundChoice>(
      this as RoundChoice,
    );
  }

  Map<String, dynamic> toMap() {
    return RoundChoiceMapper.ensureInitialized().encodeMap<RoundChoice>(
      this as RoundChoice,
    );
  }

  RoundChoiceCopyWith<RoundChoice, RoundChoice, RoundChoice> get copyWith =>
      _RoundChoiceCopyWithImpl<RoundChoice, RoundChoice>(
        this as RoundChoice,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return RoundChoiceMapper.ensureInitialized().stringifyValue(
      this as RoundChoice,
    );
  }

  @override
  bool operator ==(Object other) {
    return RoundChoiceMapper.ensureInitialized().equalsValue(
      this as RoundChoice,
      other,
    );
  }

  @override
  int get hashCode {
    return RoundChoiceMapper.ensureInitialized().hashValue(this as RoundChoice);
  }
}

extension RoundChoiceValueCopy<$R, $Out>
    on ObjectCopyWith<$R, RoundChoice, $Out> {
  RoundChoiceCopyWith<$R, RoundChoice, $Out> get $asRoundChoice =>
      $base.as((v, t, t2) => _RoundChoiceCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class RoundChoiceCopyWith<$R, $In extends RoundChoice, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({int? number, String? topic, bool? played});
  RoundChoiceCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _RoundChoiceCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, RoundChoice, $Out>
    implements RoundChoiceCopyWith<$R, RoundChoice, $Out> {
  _RoundChoiceCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<RoundChoice> $mapper =
      RoundChoiceMapper.ensureInitialized();
  @override
  $R call({int? number, String? topic, bool? played}) => $apply(
    FieldCopyWithData({
      if (number != null) #number: number,
      if (topic != null) #topic: topic,
      if (played != null) #played: played,
    }),
  );
  @override
  RoundChoice $make(CopyWithData data) => RoundChoice(
    number: data.get(#number, or: $value.number),
    topic: data.get(#topic, or: $value.topic),
    played: data.get(#played, or: $value.played),
  );

  @override
  RoundChoiceCopyWith<$R2, RoundChoice, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _RoundChoiceCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class GameActionRequestMapper extends ClassMapperBase<GameActionRequest> {
  GameActionRequestMapper._();

  static GameActionRequestMapper? _instance;
  static GameActionRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = GameActionRequestMapper._());
      GameActionMapper.ensureInitialized();
      SettlementStepMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'GameActionRequest';

  static GameAction _$action(GameActionRequest v) => v.action;
  static const Field<GameActionRequest, GameAction> _f$action = Field(
    'action',
    _$action,
  );
  static SettlementStep? _$shownStep(GameActionRequest v) => v.shownStep;
  static const Field<GameActionRequest, SettlementStep> _f$shownStep = Field(
    'shownStep',
    _$shownStep,
    opt: true,
  );
  static int? _$round(GameActionRequest v) => v.round;
  static const Field<GameActionRequest, int> _f$round = Field(
    'round',
    _$round,
    opt: true,
  );

  @override
  final MappableFields<GameActionRequest> fields = const {
    #action: _f$action,
    #shownStep: _f$shownStep,
    #round: _f$round,
  };

  static GameActionRequest _instantiate(DecodingData data) {
    return GameActionRequest(
      data.dec(_f$action),
      shownStep: data.dec(_f$shownStep),
      round: data.dec(_f$round),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static GameActionRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<GameActionRequest>(map);
  }

  static GameActionRequest fromJson(String json) {
    return ensureInitialized().decodeJson<GameActionRequest>(json);
  }
}

mixin GameActionRequestMappable {
  String toJson() {
    return GameActionRequestMapper.ensureInitialized()
        .encodeJson<GameActionRequest>(this as GameActionRequest);
  }

  Map<String, dynamic> toMap() {
    return GameActionRequestMapper.ensureInitialized()
        .encodeMap<GameActionRequest>(this as GameActionRequest);
  }

  GameActionRequestCopyWith<
    GameActionRequest,
    GameActionRequest,
    GameActionRequest
  >
  get copyWith =>
      _GameActionRequestCopyWithImpl<GameActionRequest, GameActionRequest>(
        this as GameActionRequest,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return GameActionRequestMapper.ensureInitialized().stringifyValue(
      this as GameActionRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return GameActionRequestMapper.ensureInitialized().equalsValue(
      this as GameActionRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return GameActionRequestMapper.ensureInitialized().hashValue(
      this as GameActionRequest,
    );
  }
}

extension GameActionRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, GameActionRequest, $Out> {
  GameActionRequestCopyWith<$R, GameActionRequest, $Out>
  get $asGameActionRequest => $base.as(
    (v, t, t2) => _GameActionRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class GameActionRequestCopyWith<
  $R,
  $In extends GameActionRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({GameAction? action, SettlementStep? shownStep, int? round});
  GameActionRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _GameActionRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, GameActionRequest, $Out>
    implements GameActionRequestCopyWith<$R, GameActionRequest, $Out> {
  _GameActionRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<GameActionRequest> $mapper =
      GameActionRequestMapper.ensureInitialized();
  @override
  $R call({
    GameAction? action,
    Object? shownStep = $none,
    Object? round = $none,
  }) => $apply(
    FieldCopyWithData({
      if (action != null) #action: action,
      if (shownStep != $none) #shownStep: shownStep,
      if (round != $none) #round: round,
    }),
  );
  @override
  GameActionRequest $make(CopyWithData data) => GameActionRequest(
    data.get(#action, or: $value.action),
    shownStep: data.get(#shownStep, or: $value.shownStep),
    round: data.get(#round, or: $value.round),
  );

  @override
  GameActionRequestCopyWith<$R2, GameActionRequest, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _GameActionRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class SelectAddressRequestMapper extends ClassMapperBase<SelectAddressRequest> {
  SelectAddressRequestMapper._();

  static SelectAddressRequestMapper? _instance;
  static SelectAddressRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SelectAddressRequestMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'SelectAddressRequest';

  static String _$address(SelectAddressRequest v) => v.address;
  static const Field<SelectAddressRequest, String> _f$address = Field(
    'address',
    _$address,
  );

  @override
  final MappableFields<SelectAddressRequest> fields = const {
    #address: _f$address,
  };

  static SelectAddressRequest _instantiate(DecodingData data) {
    return SelectAddressRequest(data.dec(_f$address));
  }

  @override
  final Function instantiate = _instantiate;

  static SelectAddressRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SelectAddressRequest>(map);
  }

  static SelectAddressRequest fromJson(String json) {
    return ensureInitialized().decodeJson<SelectAddressRequest>(json);
  }
}

mixin SelectAddressRequestMappable {
  String toJson() {
    return SelectAddressRequestMapper.ensureInitialized()
        .encodeJson<SelectAddressRequest>(this as SelectAddressRequest);
  }

  Map<String, dynamic> toMap() {
    return SelectAddressRequestMapper.ensureInitialized()
        .encodeMap<SelectAddressRequest>(this as SelectAddressRequest);
  }

  SelectAddressRequestCopyWith<
    SelectAddressRequest,
    SelectAddressRequest,
    SelectAddressRequest
  >
  get copyWith =>
      _SelectAddressRequestCopyWithImpl<
        SelectAddressRequest,
        SelectAddressRequest
      >(this as SelectAddressRequest, $identity, $identity);
  @override
  String toString() {
    return SelectAddressRequestMapper.ensureInitialized().stringifyValue(
      this as SelectAddressRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return SelectAddressRequestMapper.ensureInitialized().equalsValue(
      this as SelectAddressRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return SelectAddressRequestMapper.ensureInitialized().hashValue(
      this as SelectAddressRequest,
    );
  }
}

extension SelectAddressRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SelectAddressRequest, $Out> {
  SelectAddressRequestCopyWith<$R, SelectAddressRequest, $Out>
  get $asSelectAddressRequest => $base.as(
    (v, t, t2) => _SelectAddressRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class SelectAddressRequestCopyWith<
  $R,
  $In extends SelectAddressRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? address});
  SelectAddressRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _SelectAddressRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SelectAddressRequest, $Out>
    implements SelectAddressRequestCopyWith<$R, SelectAddressRequest, $Out> {
  _SelectAddressRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SelectAddressRequest> $mapper =
      SelectAddressRequestMapper.ensureInitialized();
  @override
  $R call({String? address}) =>
      $apply(FieldCopyWithData({if (address != null) #address: address}));
  @override
  SelectAddressRequest $make(CopyWithData data) =>
      SelectAddressRequest(data.get(#address, or: $value.address));

  @override
  SelectAddressRequestCopyWith<$R2, SelectAddressRequest, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _SelectAddressRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class SelectAttackRequestMapper extends ClassMapperBase<SelectAttackRequest> {
  SelectAttackRequestMapper._();

  static SelectAttackRequestMapper? _instance;
  static SelectAttackRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SelectAttackRequestMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'SelectAttackRequest';

  static String _$id(SelectAttackRequest v) => v.id;
  static const Field<SelectAttackRequest, String> _f$id = Field('id', _$id);

  @override
  final MappableFields<SelectAttackRequest> fields = const {#id: _f$id};

  static SelectAttackRequest _instantiate(DecodingData data) {
    return SelectAttackRequest(data.dec(_f$id));
  }

  @override
  final Function instantiate = _instantiate;

  static SelectAttackRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<SelectAttackRequest>(map);
  }

  static SelectAttackRequest fromJson(String json) {
    return ensureInitialized().decodeJson<SelectAttackRequest>(json);
  }
}

mixin SelectAttackRequestMappable {
  String toJson() {
    return SelectAttackRequestMapper.ensureInitialized()
        .encodeJson<SelectAttackRequest>(this as SelectAttackRequest);
  }

  Map<String, dynamic> toMap() {
    return SelectAttackRequestMapper.ensureInitialized()
        .encodeMap<SelectAttackRequest>(this as SelectAttackRequest);
  }

  SelectAttackRequestCopyWith<
    SelectAttackRequest,
    SelectAttackRequest,
    SelectAttackRequest
  >
  get copyWith =>
      _SelectAttackRequestCopyWithImpl<
        SelectAttackRequest,
        SelectAttackRequest
      >(this as SelectAttackRequest, $identity, $identity);
  @override
  String toString() {
    return SelectAttackRequestMapper.ensureInitialized().stringifyValue(
      this as SelectAttackRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return SelectAttackRequestMapper.ensureInitialized().equalsValue(
      this as SelectAttackRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return SelectAttackRequestMapper.ensureInitialized().hashValue(
      this as SelectAttackRequest,
    );
  }
}

extension SelectAttackRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SelectAttackRequest, $Out> {
  SelectAttackRequestCopyWith<$R, SelectAttackRequest, $Out>
  get $asSelectAttackRequest => $base.as(
    (v, t, t2) => _SelectAttackRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class SelectAttackRequestCopyWith<
  $R,
  $In extends SelectAttackRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? id});
  SelectAttackRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _SelectAttackRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SelectAttackRequest, $Out>
    implements SelectAttackRequestCopyWith<$R, SelectAttackRequest, $Out> {
  _SelectAttackRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SelectAttackRequest> $mapper =
      SelectAttackRequestMapper.ensureInitialized();
  @override
  $R call({String? id}) => $apply(FieldCopyWithData({if (id != null) #id: id}));
  @override
  SelectAttackRequest $make(CopyWithData data) =>
      SelectAttackRequest(data.get(#id, or: $value.id));

  @override
  SelectAttackRequestCopyWith<$R2, SelectAttackRequest, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _SelectAttackRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class HoldCompanyRequestMapper extends ClassMapperBase<HoldCompanyRequest> {
  HoldCompanyRequestMapper._();

  static HoldCompanyRequestMapper? _instance;
  static HoldCompanyRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = HoldCompanyRequestMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'HoldCompanyRequest';

  static String _$slug(HoldCompanyRequest v) => v.slug;
  static const Field<HoldCompanyRequest, String> _f$slug = Field(
    'slug',
    _$slug,
  );
  static bool _$held(HoldCompanyRequest v) => v.held;
  static const Field<HoldCompanyRequest, bool> _f$held = Field('held', _$held);

  @override
  final MappableFields<HoldCompanyRequest> fields = const {
    #slug: _f$slug,
    #held: _f$held,
  };

  static HoldCompanyRequest _instantiate(DecodingData data) {
    return HoldCompanyRequest(slug: data.dec(_f$slug), held: data.dec(_f$held));
  }

  @override
  final Function instantiate = _instantiate;

  static HoldCompanyRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<HoldCompanyRequest>(map);
  }

  static HoldCompanyRequest fromJson(String json) {
    return ensureInitialized().decodeJson<HoldCompanyRequest>(json);
  }
}

mixin HoldCompanyRequestMappable {
  String toJson() {
    return HoldCompanyRequestMapper.ensureInitialized()
        .encodeJson<HoldCompanyRequest>(this as HoldCompanyRequest);
  }

  Map<String, dynamic> toMap() {
    return HoldCompanyRequestMapper.ensureInitialized()
        .encodeMap<HoldCompanyRequest>(this as HoldCompanyRequest);
  }

  HoldCompanyRequestCopyWith<
    HoldCompanyRequest,
    HoldCompanyRequest,
    HoldCompanyRequest
  >
  get copyWith =>
      _HoldCompanyRequestCopyWithImpl<HoldCompanyRequest, HoldCompanyRequest>(
        this as HoldCompanyRequest,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return HoldCompanyRequestMapper.ensureInitialized().stringifyValue(
      this as HoldCompanyRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return HoldCompanyRequestMapper.ensureInitialized().equalsValue(
      this as HoldCompanyRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return HoldCompanyRequestMapper.ensureInitialized().hashValue(
      this as HoldCompanyRequest,
    );
  }
}

extension HoldCompanyRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, HoldCompanyRequest, $Out> {
  HoldCompanyRequestCopyWith<$R, HoldCompanyRequest, $Out>
  get $asHoldCompanyRequest => $base.as(
    (v, t, t2) => _HoldCompanyRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class HoldCompanyRequestCopyWith<
  $R,
  $In extends HoldCompanyRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? slug, bool? held});
  HoldCompanyRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _HoldCompanyRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, HoldCompanyRequest, $Out>
    implements HoldCompanyRequestCopyWith<$R, HoldCompanyRequest, $Out> {
  _HoldCompanyRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<HoldCompanyRequest> $mapper =
      HoldCompanyRequestMapper.ensureInitialized();
  @override
  $R call({String? slug, bool? held}) => $apply(
    FieldCopyWithData({
      if (slug != null) #slug: slug,
      if (held != null) #held: held,
    }),
  );
  @override
  HoldCompanyRequest $make(CopyWithData data) => HoldCompanyRequest(
    slug: data.get(#slug, or: $value.slug),
    held: data.get(#held, or: $value.held),
  );

  @override
  HoldCompanyRequestCopyWith<$R2, HoldCompanyRequest, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _HoldCompanyRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ResetOnboardingRequestMapper
    extends ClassMapperBase<ResetOnboardingRequest> {
  ResetOnboardingRequestMapper._();

  static ResetOnboardingRequestMapper? _instance;
  static ResetOnboardingRequestMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ResetOnboardingRequestMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'ResetOnboardingRequest';

  static String _$slug(ResetOnboardingRequest v) => v.slug;
  static const Field<ResetOnboardingRequest, String> _f$slug = Field(
    'slug',
    _$slug,
  );

  @override
  final MappableFields<ResetOnboardingRequest> fields = const {#slug: _f$slug};

  static ResetOnboardingRequest _instantiate(DecodingData data) {
    return ResetOnboardingRequest(data.dec(_f$slug));
  }

  @override
  final Function instantiate = _instantiate;

  static ResetOnboardingRequest fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ResetOnboardingRequest>(map);
  }

  static ResetOnboardingRequest fromJson(String json) {
    return ensureInitialized().decodeJson<ResetOnboardingRequest>(json);
  }
}

mixin ResetOnboardingRequestMappable {
  String toJson() {
    return ResetOnboardingRequestMapper.ensureInitialized()
        .encodeJson<ResetOnboardingRequest>(this as ResetOnboardingRequest);
  }

  Map<String, dynamic> toMap() {
    return ResetOnboardingRequestMapper.ensureInitialized()
        .encodeMap<ResetOnboardingRequest>(this as ResetOnboardingRequest);
  }

  ResetOnboardingRequestCopyWith<
    ResetOnboardingRequest,
    ResetOnboardingRequest,
    ResetOnboardingRequest
  >
  get copyWith =>
      _ResetOnboardingRequestCopyWithImpl<
        ResetOnboardingRequest,
        ResetOnboardingRequest
      >(this as ResetOnboardingRequest, $identity, $identity);
  @override
  String toString() {
    return ResetOnboardingRequestMapper.ensureInitialized().stringifyValue(
      this as ResetOnboardingRequest,
    );
  }

  @override
  bool operator ==(Object other) {
    return ResetOnboardingRequestMapper.ensureInitialized().equalsValue(
      this as ResetOnboardingRequest,
      other,
    );
  }

  @override
  int get hashCode {
    return ResetOnboardingRequestMapper.ensureInitialized().hashValue(
      this as ResetOnboardingRequest,
    );
  }
}

extension ResetOnboardingRequestValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ResetOnboardingRequest, $Out> {
  ResetOnboardingRequestCopyWith<$R, ResetOnboardingRequest, $Out>
  get $asResetOnboardingRequest => $base.as(
    (v, t, t2) => _ResetOnboardingRequestCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class ResetOnboardingRequestCopyWith<
  $R,
  $In extends ResetOnboardingRequest,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? slug});
  ResetOnboardingRequestCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _ResetOnboardingRequestCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ResetOnboardingRequest, $Out>
    implements
        ResetOnboardingRequestCopyWith<$R, ResetOnboardingRequest, $Out> {
  _ResetOnboardingRequestCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ResetOnboardingRequest> $mapper =
      ResetOnboardingRequestMapper.ensureInitialized();
  @override
  $R call({String? slug}) =>
      $apply(FieldCopyWithData({if (slug != null) #slug: slug}));
  @override
  ResetOnboardingRequest $make(CopyWithData data) =>
      ResetOnboardingRequest(data.get(#slug, or: $value.slug));

  @override
  ResetOnboardingRequestCopyWith<$R2, ResetOnboardingRequest, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _ResetOnboardingRequestCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

