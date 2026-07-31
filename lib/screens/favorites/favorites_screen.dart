import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../widgets/business_card.dart';
import '../../widgets/empty_state.dart';
import '../business/business_profile_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final favorites = appState.favoriteBusinesses;

    return Scaffold(
      appBar: AppBar(title: const Text('Favoritos'), automaticallyImplyLeading: false),
      body: favorites.isEmpty
          ? const EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'Aún no tienes favoritos',
              subtitle: 'Toca el corazón en un negocio para guardarlo aquí.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) => BusinessCard(
                business: favorites[i],
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => BusinessProfileScreen(business: favorites[i])),
                ),
              ),
            ),
    );
  }
}
