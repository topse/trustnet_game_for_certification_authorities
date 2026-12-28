import 'package:dart_mappable/dart_mappable.dart';

/// Carries a [Duration] as whole milliseconds; dart_mappable has no mapper of
/// its own for it.
class DurationMapper extends SimpleMapper<Duration> {
  const DurationMapper();

  @override
  Duration decode(Object value) => Duration(milliseconds: value as int);

  @override
  Object? encode(Duration self) => self.inMilliseconds;
}
