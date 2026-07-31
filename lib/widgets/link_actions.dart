import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/business.dart';
import '../theme/app_theme.dart';

/// Utilidades para abrir enlaces externos del perfil de un negocio.
/// EKEKO solo enlaza a estos canales — el contacto y la venta ocurren
/// directamente entre comprador y vendedor, fuera de la app.
class LinkActions {
  LinkActions._();

  static Future<void> _open(BuildContext context, Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el enlace en este dispositivo.')),
      );
    }
  }

  static Future<void> openWhatsApp(BuildContext context, String phone, {String? message}) {
    final text = Uri.encodeComponent(message ?? 'Hola, vi tu catálogo en EKEKO y quisiera más información.');
    return _open(context, Uri.parse('https://wa.me/$phone?text=$text'));
  }

  static Future<void> openInstagram(BuildContext context, String handle) {
    final clean = handle.replaceAll('@', '');
    return _open(context, Uri.parse('https://instagram.com/$clean'));
  }

  static Future<void> openFacebook(BuildContext context, String handle) {
    return _open(context, Uri.parse('https://facebook.com/$handle'));
  }

  static Future<void> openTiktok(BuildContext context, String handle) {
    final clean = handle.replaceAll('@', '');
    return _open(context, Uri.parse('https://tiktok.com/@$clean'));
  }

  static Future<void> openWebsite(BuildContext context, String url) {
    final normalized = url.startsWith('http') ? url : 'https://$url';
    return _open(context, Uri.parse(normalized));
  }

  static Future<void> openMaps(BuildContext context, String query) {
    return _open(context, Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}'));
  }

  /// Abre Google Maps centrado en la coordenada exacta del negocio.
  static Future<void> openLocation(BuildContext context, double lat, double lng, {String? label}) {
    final query = label != null ? Uri.encodeComponent(label) : '$lat,$lng';
    return _open(context, Uri.parse('https://www.google.com/maps/search/?api=1&query=$query&query_place_id=&center=$lat,$lng'));
  }

  /// Abre la app/web de Google Maps con la ruta calculada desde el origen dado
  /// (típicamente la ubicación GPS actual del usuario) hasta el negocio.
  static Future<void> openDirections(BuildContext context, {required double destLat, required double destLng, double? originLat, double? originLng}) {
    final buffer = StringBuffer('https://www.google.com/maps/dir/?api=1&destination=$destLat,$destLng');
    if (originLat != null && originLng != null) {
      buffer.write('&origin=$originLat,$originLng');
    }
    return _open(context, Uri.parse(buffer.toString()));
  }

  static List<Widget> availableChips(BuildContext context, Business business) {
    final links = business.links;
    final chips = <Widget>[];
    if (links.instagram != null) {
      chips.add(_LinkChip(icon: FontAwesomeIcons.instagram, label: 'Instagram', onTap: () => openInstagram(context, links.instagram!)));
    }
    if (links.facebook != null) {
      chips.add(_LinkChip(icon: FontAwesomeIcons.facebook, label: 'Facebook', onTap: () => openFacebook(context, links.facebook!)));
    }
    if (links.tiktok != null) {
      chips.add(_LinkChip(icon: FontAwesomeIcons.tiktok, label: 'TikTok', onTap: () => openTiktok(context, links.tiktok!)));
    }
    if (links.website != null) {
      chips.add(_LinkChip(icon: FontAwesomeIcons.globe, label: 'Sitio web', onTap: () => openWebsite(context, links.website!)));
    }
    chips.add(_LinkChip(
      icon: FontAwesomeIcons.locationDot,
      label: 'Ubicación',
      onTap: () => openLocation(context, business.lat, business.lng, label: '${business.name}, ${business.zone}'),
    ));
    return chips;
  }
}

class _LinkChip extends StatelessWidget {
  final FaIconData icon;
  final String label;
  final VoidCallback onTap;

  const _LinkChip({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: FaIcon(icon, size: 14, color: AppColors.primary),
      label: Text(label),
      onPressed: onTap,
      backgroundColor: AppColors.bgAlt,
      side: const BorderSide(color: AppColors.border),
    );
  }
}
