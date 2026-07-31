import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'screens/public/public_catalog_screen.dart';
import 'screens/splash_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  usePathUrlStrategy(); // URLs limpias en web: /negocio/tejidos-wara (sin '#/')
  runApp(const EkekoApp());
}

final GoRouter _router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    GoRoute(
      path: '/negocio/:slug',
      builder: (context, state) => PublicCatalogScreen(slug: state.pathParameters['slug']!),
    ),
  ],
);

class EkekoApp extends StatelessWidget {
  const EkekoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp.router(
        title: 'EKEKO',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: _router,
      ),
    );
  }
}
