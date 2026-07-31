import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/mock_data.dart';
import '../../models/business.dart';
import '../../services/location_service.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/avatar_blob.dart';
import '../../widgets/business_card.dart';
import '../../widgets/plan_badge.dart';
import '../../widgets/rating_stars.dart';
import '../../widgets/section_title.dart';
import '../../widgets/empty_state.dart';
import '../../utils/emoji_icon.dart';
import '../map/map_screen.dart';
import 'business_profile_screen.dart';

const _categoryEmoji = {
  'Moda y Accesorios': '👗',
  'Alimentos y Repostería': '🍰',
  'Belleza y Bienestar': '💅',
  'Artesanías y Regalos': '🎁',
  'Tecnología y Servicios': '🔧',
  'Negocios Establecidos': '🏬',
};

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String? _selectedCity;
  double? _userLat;
  double? _userLng;
  bool _sortByNearby = false;
  bool _locatingNearby = false;

  Future<void> _toggleNearby() async {
    if (_sortByNearby) {
      setState(() => _sortByNearby = false);
      return;
    }
    if (_userLat != null && _userLng != null) {
      setState(() => _sortByNearby = true);
      return;
    }
    setState(() => _locatingNearby = true);
    final result = await LocationService.instance.getCurrentLocation();
    if (!mounted) return;
    setState(() {
      _locatingNearby = false;
      if (result.hasPosition) {
        _userLat = result.lat;
        _userLng = result.lng;
        _sortByNearby = true;
      }
    });
    if (!result.hasPosition && mounted) {
      final message = switch (result.status) {
        LocationStatus.serviceDisabled => 'Activa el GPS de tu dispositivo para ver negocios cerca de ti.',
        LocationStatus.denied => 'Necesitamos permiso de ubicación para esto.',
        LocationStatus.deniedForever => 'El permiso de ubicación está bloqueado en los ajustes de la app.',
        _ => 'No se pudo obtener tu ubicación.',
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  double? _distanceKmTo(Business b) {
    if (_userLat == null || _userLng == null) return null;
    return LocationService.instance.distanceKm(_userLat!, _userLng!, b.lat, b.lng);
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    var businesses = appState.businesses
        .where((b) => _selectedCity == null || b.city == _selectedCity)
        .toList();
    if (_sortByNearby && _userLat != null && _userLng != null) {
      businesses.sort((a, b) => _distanceKmTo(a)!.compareTo(_distanceKmTo(b)!));
    }
    final verified = businesses.where((b) => b.isVerified).toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _Header(selectedCity: _selectedCity, onCity: (c) => setState(() => _selectedCity = c))),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: FilterChip(
                        selected: _sortByNearby,
                        onSelected: (_) => _toggleNearby(),
                        avatar: _locatingNearby
                            ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.my_location_rounded, size: 16),
                        label: const Text('Cerca de mí'),
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: _sortByNearby ? Colors.white : AppColors.textDark,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const MapScreen()),
                      ),
                      icon: const Icon(Icons.map_outlined, size: 18),
                      label: const Text('Mapa'),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: SectionTitle(title: 'Categorías'),
              ),
            ),
            SliverToBoxAdapter(child: _CategoryRow()),
            if (verified.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  child: SectionTitle(title: 'Destacados de la semana', icon: Icons.auto_awesome_rounded),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 178,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: verified.take(6).length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, i) => _FeaturedCard(business: verified[i]),
                  ),
                ),
              ),
            ],
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: SectionTitle(title: 'Todos los negocios'),
              ),
            ),
            if (businesses.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.storefront_outlined,
                  title: 'Sin negocios en esta ciudad todavía',
                  subtitle: 'Prueba con "Todas" o elige otra ciudad.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                sliver: SliverList.separated(
                  itemCount: businesses.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => BusinessCard(
                    business: businesses[i],
                    distanceKm: _distanceKmTo(businesses[i]),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => BusinessProfileScreen(business: businesses[i])),
                    ),
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String? selectedCity;
  final ValueChanged<String?> onCity;

  const _Header({required this.selectedCity, required this.onCity});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              emojiIcon('🛍️', color: Colors.white, size: 22),
              const SizedBox(width: 8),
              const Text('EKEKO', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
              const Spacer(),
              const Icon(Icons.notifications_none_rounded, color: Colors.white),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Descubre emprendedores\nbolivianos cerca de ti',
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, height: 1.25),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _CityChip(label: 'Todas', selected: selectedCity == null, onTap: () => onCity(null)),
                ...kCities.map((c) => _CityChip(label: c, selected: selectedCity == c, onTap: () => onCity(c))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CityChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _CityChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        backgroundColor: Colors.white.withValues(alpha: 0.18),
        selectedColor: Colors.white,
        labelStyle: TextStyle(color: selected ? AppColors.primary : Colors.white, fontWeight: FontWeight.w700, fontSize: 12.5),
        side: BorderSide.none,
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: kCategories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final cat = kCategories[i];
          return InkWell(
            onTap: () {},
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 76,
              child: Column(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(color: AppColors.bgAlt, shape: BoxShape.circle, border: Border.all(color: AppColors.border)),
                    alignment: Alignment.center,
                    child: emojiIcon(_categoryEmoji[cat] ?? '🏷️', color: AppColors.primary, size: 24),
                  ),
                  const SizedBox(height: 6),
                  Text(cat, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  final Business business;
  const _FeaturedCard({required this.business});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => BusinessProfileScreen(business: business)),
      ),
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AvatarBlob(emoji: business.avatarEmoji, color: business.color, size: 40),
                const Spacer(),
                const VerifiedBadge(),
              ],
            ),
            const SizedBox(height: 8),
            Text(business.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            const SizedBox(height: 2),
            Text(business.city, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
            const Spacer(),
            RatingStars(rating: business.rating, size: 12),
          ],
        ),
      ),
    );
  }
}
