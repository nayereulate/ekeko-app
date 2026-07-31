import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Traduce los emojis usados como identificadores de categoría/producto en
/// los datos de prueba a íconos vectoriales consistentes — evita depender
/// del set de emojis de cada plataforma para una apariencia profesional.
sealed class _Glyph {
  const _Glyph();
}

class _Mat extends _Glyph {
  final IconData data;
  const _Mat(this.data);
}

class _Fa extends _Glyph {
  final FaIconData data;
  const _Fa(this.data);
}

const Map<String, _Glyph> _glyphs = {
  // Negocios
  '🧶': _Fa(FontAwesomeIcons.mitten),
  '🎂': _Fa(FontAwesomeIcons.cakeCandles),
  '🧴': _Fa(FontAwesomeIcons.pumpSoap),
  '🏺': _Fa(FontAwesomeIcons.jar),
  '🔧': _Fa(FontAwesomeIcons.screwdriverWrench),
  '🛠️': _Fa(FontAwesomeIcons.trowelBricks),
  '👞': _Fa(FontAwesomeIcons.shoePrints),
  '🍽️': _Fa(FontAwesomeIcons.utensils),
  '💅': _Fa(FontAwesomeIcons.handSparkles),
  '👜': _Fa(FontAwesomeIcons.bagShopping),
  '🖌️': _Fa(FontAwesomeIcons.paintbrush),
  '👗': _Fa(FontAwesomeIcons.personDress),

  // Productos
  '🧥': _Fa(FontAwesomeIcons.shirt),
  '🧣': _Mat(Icons.checkroom_rounded),
  '🧢': _Mat(Icons.checkroom_rounded),
  '🧤': _Fa(FontAwesomeIcons.mitten),
  '🍫': _Fa(FontAwesomeIcons.cakeCandles),
  '🧁': _Fa(FontAwesomeIcons.iceCream),
  '🎨': _Fa(FontAwesomeIcons.palette),
  '🧼': _Fa(FontAwesomeIcons.pumpSoap),
  '🍯': _Fa(FontAwesomeIcons.jar),
  '🌿': _Fa(FontAwesomeIcons.leaf),
  '☕': _Fa(FontAwesomeIcons.mugSaucer),
  '🗿': _Mat(Icons.emoji_objects_rounded),
  '📱': _Fa(FontAwesomeIcons.mobileScreenButton),
  '🔋': _Fa(FontAwesomeIcons.batteryFull),
  '💻': _Fa(FontAwesomeIcons.laptop),
  '🧱': _Fa(FontAwesomeIcons.cubes),
  '🪛': _Fa(FontAwesomeIcons.screwdriverWrench),
  '🥾': _Fa(FontAwesomeIcons.shoePrints),
  '🍛': _Fa(FontAwesomeIcons.bowlFood),
  '🥘': _Fa(FontAwesomeIcons.bowlFood),
  '🎉': _Mat(Icons.celebration_rounded),
  '🦶': _Fa(FontAwesomeIcons.spa),
  '✨': _Mat(Icons.auto_awesome_rounded),
  '👛': _Fa(FontAwesomeIcons.wallet),
  '📄': _Fa(FontAwesomeIcons.fileLines),
  '👚': _Fa(FontAwesomeIcons.shirt),

  // Categorías / marca
  '🍰': _Fa(FontAwesomeIcons.cakeCandles),
  '🎁': _Fa(FontAwesomeIcons.gift),
  '🏬': _Fa(FontAwesomeIcons.store),
  '🛍️': _Fa(FontAwesomeIcons.bagShopping),
  '📦': _Mat(Icons.inventory_2_rounded),
  '🧭': _Fa(FontAwesomeIcons.compass),
  '🏪': _Fa(FontAwesomeIcons.shop),
  '🏷️': _Mat(Icons.sell_rounded),
};

const _Glyph _fallback = _Mat(Icons.storefront_rounded);

/// Renderiza el ícono vectorial asociado a [emoji] (clave de categoría/
/// producto en los datos de prueba). Cae a un ícono genérico si no hay
/// coincidencia.
Widget emojiIcon(String emoji, {required Color color, double size = 24}) {
  final glyph = _glyphs[emoji] ?? _fallback;
  return switch (glyph) {
    _Mat(:final data) => Icon(data, color: color, size: size),
    _Fa(:final data) => FaIcon(data, color: color, size: size * 0.86),
  };
}
