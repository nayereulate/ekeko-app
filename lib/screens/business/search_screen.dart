import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/mock_data.dart';
import '../../models/business.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/business_card.dart';
import '../../widgets/empty_state.dart';
import 'business_profile_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _queryCtrl = TextEditingController();
  String _query = '';
  String? _category;
  String? _city;
  bool _onlyVerified = false;

  List<Business> _filter(List<Business> all) {
    return all.where((b) {
      final matchesQuery = _query.isEmpty ||
          b.name.toLowerCase().contains(_query.toLowerCase()) ||
          b.category.toLowerCase().contains(_query.toLowerCase()) ||
          b.products.any((p) => p.name.toLowerCase().contains(_query.toLowerCase()));
      final matchesCategory = _category == null || b.category == _category;
      final matchesCity = _city == null || b.city == _city;
      final matchesVerified = !_onlyVerified || b.isVerified;
      return matchesQuery && matchesCategory && matchesCity && matchesVerified;
    }).toList();
  }

  bool get _hasFilters => _category != null || _city != null || _onlyVerified;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final results = _filter(appState.businesses);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _queryCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Busca un producto, negocio o rubro…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _queryCtrl.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 38,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: [
                FilterChip(
                  label: const Text('Verificados'),
                  selected: _onlyVerified,
                  avatar: _onlyVerified ? null : const Icon(Icons.verified_outlined, size: 16),
                  onSelected: (v) => setState(() => _onlyVerified = v),
                ),
                const SizedBox(width: 8),
                _FilterMenu(
                  label: _category ?? 'Categoría',
                  active: _category != null,
                  options: kCategories,
                  onSelected: (v) => setState(() => _category = v),
                  onClear: () => setState(() => _category = null),
                ),
                const SizedBox(width: 8),
                _FilterMenu(
                  label: _city ?? 'Ciudad',
                  active: _city != null,
                  options: kCities,
                  onSelected: (v) => setState(() => _city = v),
                  onClear: () => setState(() => _city = null),
                ),
                if (_hasFilters) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => setState(() {
                      _category = null;
                      _city = null;
                      _onlyVerified = false;
                    }),
                    child: const Text('Limpiar'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: results.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: _query.isEmpty ? 'Ajusta los filtros para ver resultados' : 'No encontramos resultados para "$_query"',
                    subtitle: 'Prueba con otra palabra clave o quita algún filtro.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) => BusinessCard(
                      business: results[i],
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => BusinessProfileScreen(business: results[i])),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterMenu extends StatelessWidget {
  final String label;
  final bool active;
  final List<String> options;
  final ValueChanged<String> onSelected;
  final VoidCallback onClear;

  const _FilterMenu({
    required this.label,
    required this.active,
    required this.options,
    required this.onSelected,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (v) => v == '__clear__' ? onClear() : onSelected(v),
      itemBuilder: (context) => [
        if (active) const PopupMenuItem(value: '__clear__', child: Text('Quitar filtro')),
        ...options.map((o) => PopupMenuItem(value: o, child: Text(o))),
      ],
      child: Chip(
        label: Text(label),
        avatar: const Icon(Icons.expand_more_rounded, size: 16),
        backgroundColor: active ? AppColors.primary : AppColors.bgAlt,
        labelStyle: TextStyle(color: active ? Colors.white : AppColors.textDark, fontSize: 12.5),
        side: BorderSide(color: active ? AppColors.primary : AppColors.border),
      ),
    );
  }
}
