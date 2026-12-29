import 'blast_radius.dart';
import 'break_in.dart';
import 'cert_assembly.dart';
import 'chain_puzzle.dart';
import 'find_original.dart';
import 'key_match.dart';
import 'name_blitz.dart';
import 'revocation_timeline.dart';
import 'side_task_type.dart';
import 'template_build.dart';

/// All sorts of side tasks there are.
final List<SideTaskType> sideTaskTypes = const [
  ChainPuzzle(),
  KeyMatch(),
  TemplateBuild(),
  NameBlitz(),
  RevocationTimeline(),
  FindOriginal(),
  CertAssembly(),
  BlastRadius(),
  BreakIn(),
];
