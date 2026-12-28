import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'probe/probe_page.dart';

/// The app with its routes. The server delivers the same paths
/// (api/client_files.dart).
class TrustNetApp extends StatefulWidget {
  const TrustNetApp({super.key});

  @override
  State<TrustNetApp> createState() => _TrustNetAppState();
}

class _TrustNetAppState extends State<TrustNetApp> {
  final _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('TrustNet'))),
      ),
      GoRoute(
        path: '/pruefseite',
        builder: (context, state) => const ProbePage(),
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'TrustNet',
      theme: ThemeData(fontFamily: 'Roboto'),
      routerConfig: _router,
    );
  }
}
