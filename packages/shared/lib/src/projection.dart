import 'package:dart_mappable/dart_mappable.dart';

import 'company.dart';
import 'game_status.dart';

part 'projection.mapper.dart';

/// Everything the projection shows.
@MappableClass()
class ProjectionView with ProjectionViewMappable {
  const ProjectionView({
    required this.gameAddress,
    required this.companies,
    required this.game,
  });

  /// The address pupils type in, e.g. `http://192.168.1.20:4211`.
  final String gameAddress;

  final List<CompanySummary> companies;
  final GameStatus game;
}
