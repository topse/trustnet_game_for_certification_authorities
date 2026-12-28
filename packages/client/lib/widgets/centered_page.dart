import 'package:material_ui/material_ui.dart';

/// A view with one narrow element in its middle; scrolls when it doesn't fit.
class CenteredPage extends StatelessWidget {
  const CenteredPage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: child,
        ),
      ),
    ),
  );
}
