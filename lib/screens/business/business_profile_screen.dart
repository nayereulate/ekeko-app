import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../config.dart';
import '../../models/business.dart';
import '../../services/location_service.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/link_actions.dart';
import '../../widgets/plan_badge.dart';
import '../../widgets/product_card.dart';
import '../../widgets/rating_stars.dart';
import '../../widgets/section_title.dart';
import 'product_detail_screen.dart';

class BusinessProfileScreen extends StatefulWidget {
  final Business business;
  const BusinessProfileScreen({super.key, required this.business});

  @override
  State<BusinessProfileScreen> createState() => _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends State<BusinessProfileScreen> {
  Business get business => widget.business;
  double? _userLat;
  double? _userLng;

  @override
  void initState() {
    super.initState();
    LocationService.instance.getCurrentLocation().then((result) {
      if (!mounted || !result.hasPosition) return;
      setState(() {
        _userLat = result.lat;
        _userLng = result.lng;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isFav = appState.isFavorite(business.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 150,
            backgroundColor: business.color,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [business.color.withValues(alpha: 0.55), business.color],
                  ),
                ),
                alignment: Alignment.center,
                child: Text(business.avatarEmoji, style: const TextStyle(fontSize: 56)),
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => appState.toggleFavorite(business.id),
                icon: Icon(isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: Colors.white),
              ),
              IconButton(
                onPressed: () => SharePlus.instance.share(
                  ShareParams(
                    title: 'Catálogo de ${business.name}',
                    text: 'Mira el catálogo de ${business.name} en EKEKO 🛍️\n${publicBusinessUrl(business.slug)}',
                  ),
                ),
                icon: const Icon(Icons.share_rounded, color: Colors.white),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(business.name,
                                      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
                                ),
                                if (business.isVerified) ...[
                                  const SizedBox(width: 6),
                                  const VerifiedBadge(),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text('${business.category} · ${business.zone}, ${business.city}',
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                          ],
                        ),
                      ),
                      PlanBadge(plan: business.plan),
                    ],
                  ),
                  const SizedBox(height: 10),
                  RatingStars(rating: business.rating, reviewCount: business.reviewCount, size: 16),
                  const SizedBox(height: 14),
                  Text(business.description, style: const TextStyle(fontSize: 13.5, height: 1.5)),
                  const SizedBox(height: 16),
                  Wrap(spacing: 8, runSpacing: 8, children: LinkActions.availableChips(context, business)),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      height: 140,
                      child: Stack(
                        children: [
                          GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: LatLng(business.lat, business.lng),
                              zoom: 15,
                            ),
                            markers: {
                              Marker(markerId: MarkerId(business.id), position: LatLng(business.lat, business.lng)),
                            },
                            zoomControlsEnabled: false,
                            scrollGesturesEnabled: false,
                            rotateGesturesEnabled: false,
                            tiltGesturesEnabled: false,
                            liteModeEnabled: true,
                          ),
                          Positioned(
                            right: 10,
                            bottom: 10,
                            child: ElevatedButton.icon(
                              onPressed: () => LinkActions.openDirections(
                                context,
                                destLat: business.lat,
                                destLng: business.lng,
                                originLat: _userLat,
                                originLng: _userLng,
                              ),
                              icon: const Icon(Icons.directions_rounded, size: 16),
                              label: const Text('Cómo llegar'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => LinkActions.openWhatsApp(
                        context,
                        business.links.whatsappPhone,
                        message: 'Hola ${business.name}, vi tu catálogo en EKEKO y quisiera más información 😊',
                      ),
                      icon: const FaIcon(FontAwesomeIcons.whatsapp, size: 18),
                      label: const Text('Contactar por WhatsApp'),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        'EKEKO conecta compradores y vendedores; la compra, el pago y la entrega\nse coordinan directamente con el negocio.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 10.5, color: Colors.grey),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SectionTitle(title: 'Catálogo (${business.products.length})'),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final product = business.products[i];
                  return ProductCard(
                    product: product,
                    color: business.color,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product, business: business)),
                    ),
                  );
                },
                childCount: business.products.length,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 8),
              child: SectionTitle(title: 'Reseñas (${business.reviews.length})'),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.separated(
              itemCount: business.reviews.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final r = business.reviews[i];
                return Container(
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
                      const SizedBox(height: 4),
                      Text('Hace ${r.daysAgo} días', style: TextStyle(fontSize: 10.5, color: Colors.grey.shade500)),
                    ],
                  ),
                );
              },
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}
