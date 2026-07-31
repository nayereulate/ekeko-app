import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../business/business_profile_screen.dart';

/// Punto de entrada público (sin login) al que llega alguien que toca el
/// enlace del negocio en Instagram/Facebook/WhatsApp — ej. ekeko.app/negocio/tejidos-wara.
class PublicCatalogScreen extends StatelessWidget {
  final String slug;
  const PublicCatalogScreen({super.key, required this.slug});

  @override
  Widget build(BuildContext context) {
    final businesses = context.watch<AppState>().businesses;
    final business = businesses.where((b) => b.slug == slug).firstOrNull;

    if (business == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('EKEKO')),
        body: Center(
          child: EmptyState(
            icon: Icons.storefront_outlined,
            title: 'No encontramos este negocio',
            subtitle: 'El enlace puede estar mal escrito o el negocio ya no está disponible.',
          ),
        ),
      );
    }

    return Stack(
      children: [
        BusinessProfileScreen(business: business),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: SafeArea(
            top: false,
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
              ),
              child: Row(
                children: [
                  const Text('🛍️', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Estás viendo este catálogo en EKEKO',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12.5),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/'),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    child: const Text('Explorar más', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
