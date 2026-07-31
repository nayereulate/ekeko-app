import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../models/business.dart';
import '../../models/product.dart';
import '../../theme/app_theme.dart';
import '../../widgets/avatar_blob.dart';
import '../../widgets/link_actions.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  final Business business;

  const ProductDetailScreen({super.key, required this.product, required this.business});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(business.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CoverBlob(emoji: product.emoji, color: business.color, height: 220),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(product.name, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
                ),
                if (product.isFeatured)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(20)),
                    child: const Text('Destacado', style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700)),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              product.price == 0 ? 'Consultar precio' : product.formattedPrice,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.primary),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(product.inStock ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    size: 16, color: product.inStock ? AppColors.success : Colors.redAccent),
                const SizedBox(width: 4),
                Text(product.inStock ? 'Disponible' : 'Agotado', style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700)),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Descripción', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            const SizedBox(height: 6),
            Text(product.description, style: const TextStyle(fontSize: 13.5, height: 1.5)),
            if (product.variants.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Opciones disponibles', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: product.variants.map((v) => Chip(label: Text(v))).toList(),
              ),
            ],
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.bgAlt,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  AvatarBlob(emoji: business.avatarEmoji, color: business.color, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(business.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                        Text('Vendido y entregado por el negocio', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: product.inStock
                    ? () => LinkActions.openWhatsApp(
                          context,
                          business.links.whatsappPhone,
                          message: 'Hola ${business.name}, me interesa "${product.name}" que vi en EKEKO. ¿Sigue disponible?',
                        )
                    : null,
                icon: const FaIcon(FontAwesomeIcons.whatsapp, size: 18),
                label: Text(product.inStock ? 'Consultar por WhatsApp' : 'Producto agotado'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
