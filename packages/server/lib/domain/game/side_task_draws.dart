import 'package:trustnet_shared/trustnet_shared.dart' show SideTaskKind;

/// How often each kind of side task has been drawn in all games so far
/// (Spielregeln §14.2). It outlives a game and the server.
abstract interface class SideTaskDraws {
  int countOf(SideTaskKind kind);

  /// The [kind] has been drawn once more.
  void add(SideTaskKind kind);
}
