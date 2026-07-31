import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../config.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/avatar_blob.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/plan_badge.dart';
import '../../widgets/product_card.dart';
import '../../widgets/rating_stars.dart';
import '../../widgets/section_title.dart';
import '../../widgets/stat_tile.dart';
import '../business/product_detail_screen.dart';
import 'add_edit_product_screen.dart';
import 'edit_business_screen.dart';
import 'plans_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final business = appState.myBusiness;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Negocio'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Editar perfil',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => EditBusinessScreen(business: business)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                AvatarBlob(emoji: business.avatarEmoji, color: Colors.white, size: 54),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(business.name,
                          style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 3),
                      RatingStars(rating: business.rating, reviewCount: business.reviewCount, size: 13),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          PlanBadge(plan: business.plan),
                          const SizedBox(width: 8),
                          if (business.isVerified)
                            const Icon(Icons.verified_rounded, color: Colors.white, size: 18),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(color: AppColors.bgAlt, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.ios_share_rounded, color: AppColors.primary, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Tu enlace público', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                      Text(
                        publicBusinessUrl(business.slug),
                        style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Copiar enlace',
                  icon: const Icon(Icons.copy_rounded, size: 19),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: publicBusinessUrl(business.slug)));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Enlace copiado.')),
                      );
                    }
                  },
                ),
                FilledButton.icon(
                  onPressed: () => SharePlus.instance.share(
                    ShareParams(
                      title: 'Catálogo de ${business.name}',
                      text: 'Mira el catálogo de ${business.name} en EKEKO 🛍️\n${publicBusinessUrl(business.slug)}',
                    ),
                  ),
                  icon: const Icon(Icons.share_rounded, size: 16),
                  label: const Text('Compartir'),
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionTitle(title: 'Estadísticas (últimos 30 días)'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              StatTile(label: 'Visitas al perfil', value: '${business.profileVisits}', icon: Icons.visibility_outlined, color: AppColors.info),
              StatTile(label: 'Clics en enlaces', value: '${business.linkClicks}', icon: Icons.link_rounded, color: AppColors.accent),
              StatTile(label: 'Contactos generados', value: '${business.contactsGenerated}', icon: Icons.chat_bubble_outline_rounded, color: AppColors.success),
              StatTile(label: 'Productos activos', value: '${business.products.length}', icon: Icons.inventory_2_outlined, color: AppColors.primary),
            ],
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.bgAlt,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.rocket_launch_outlined, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Haz crecer tu negocio', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                      Text('Compará los planes Free, Plus y Pro.', style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => PlansScreen(currentPlan: business.plan)),
                  ),
                  child: const Text('Ver planes'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          SectionTitle(
            title: 'Mi catálogo (${business.products.length})',
            trailing: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddEditProductScreen()),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Agregar'),
            ),
          ),
          if (business.products.isEmpty)
            EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'Todavía no tienes productos',
              subtitle: 'Agrega tu primer producto para que los compradores lo vean en tu catálogo.',
              action: FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AddEditProductScreen()),
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Agregar producto'),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemCount: business.products.length,
              itemBuilder: (context, i) {
                final product = business.products[i];
                return ProductCard(
                  product: product,
                  color: business.color,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product, business: business)),
                  ),
                );
              },
            ),
          const SizedBox(height: 24),
          const SectionTitle(title: 'Reseñas recientes'),
          if (business.reviews.isEmpty)
            const EmptyState(
              icon: Icons.reviews_outlined,
              title: 'Aún no tienes reseñas',
              subtitle: 'Cuando tus clientes te califiquen, aparecerán aquí.',
            )
          else
            ...business.reviews.take(3).map(
                  (r) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(r.authorName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                            const Spacer(),
                            RatingStars(rating: r.rating, size: 13),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(r.comment, style: const TextStyle(fontSize: 12.5)),
                      ],
                    ),
                  ),
                ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
