import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'company/company_page.dart';
import 'console/console_page.dart';
import 'pages/not_found_page.dart';
import 'probe/probe_page.dart';
import 'projection/projection_page.dart';
import 'theme/theme.dart';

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
      GoRoute(path: '/', builder: (context, state) => const CompanyPage()),
      GoRoute(
        path: '/projektion',
        builder: (context, state) => Theme(
          data: appTheme(projection: true),
          child: const ProjectionPage(),
        ),
      ),
      GoRoute(
        path: '/leitstand',
        builder: (context, state) => const ConsolePage(),
      ),
      GoRoute(
        path: '/pruefseite',
        builder: (context, state) => const ProbePage(),
      ),
    ],
    errorBuilder: (context, state) => const NotFoundPage(),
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
      theme: appTheme(),
      themeAnimationStyle: AnimationStyle.noAnimation,
      scrollBehavior: const AppScrollBehavior(),
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
    );
  }
}
