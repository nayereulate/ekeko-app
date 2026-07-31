import 'package:flutter/material.dart';
import '../utils/emoji_icon.dart';

/// Avatar circular con ícono vectorial sobre un color de marca — reemplaza
/// fotos reales en este prototipo con datos de prueba.
class AvatarBlob extends StatelessWidget {
  final String emoji;
  final Color color;
  final double size;

  const AvatarBlob({super.key, required this.emoji, required this.color, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1.4),
      ),
      alignment: Alignment.center,
      child: emojiIcon(emoji, color: color, size: size * 0.46),
    );
  }
}

/// Placeholder rectangular con ícono vectorial para "fotos" de producto/portada.
class CoverBlob extends StatelessWidget {
  final String emoji;
  final Color color;
  final double height;
  final BorderRadius? borderRadius;

  const CoverBlob({
    super.key,
    required this.emoji,
    required this.color,
    this.height = 120,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: borderRadius ?? BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0.55)],
        ),
      ),
      alignment: Alignment.center,
      child: emojiIcon(emoji, color: color, size: height * 0.36),
    );
  }
}
