import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/emoji_icon.dart';

const _emojiOptions = ['🛍️', '👗', '👞', '🍰', '🧴', '🏺', '🔧', '📦', '🎁', '💅', '🖌️', '🥘'];

class AddEditProductScreen extends StatefulWidget {
  const AddEditProductScreen({super.key});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _emoji = _emojiOptions.first;
  bool _featured = false;
  bool _inStock = true;

  double? get _parsedPrice => double.tryParse(_priceCtrl.text.trim().replaceAll(',', '.'));

  bool get _canSave =>
      _nameCtrl.text.trim().length >= 3 && _parsedPrice != null && _parsedPrice! >= 0;

  Future<void> _save() async {
    final appState = context.read<AppState>();
    final newProduct = Product(
      id: 'p_${DateTime.now().millisecondsSinceEpoch}',
      businessId: appState.myBusiness.id,
      name: _nameCtrl.text.trim(),
      price: _parsedPrice!,
      description: _descCtrl.text.trim(),
      emoji: _emoji,
      inStock: _inStock,
      isFeatured: _featured,
    );

    final ok = await appState.addProductToMyBusiness(newProduct);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Producto agregado a tu catálogo.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(appState.lastError ?? 'No se pudo guardar el producto.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<AppState>().isSaving;
    return Scaffold(
      appBar: AppBar(title: const Text('Agregar producto')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Ícono del producto', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _emojiOptions.map((e) {
              final selected = e == _emoji;
              return InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: () => setState(() => _emoji = e),
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? AppColors.primary.withValues(alpha: 0.15) : AppColors.bgAlt,
                    border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: selected ? 1.6 : 1),
                  ),
                  alignment: Alignment.center,
                  child: emojiIcon(e, color: selected ? AppColors.primary : AppColors.textMuted, size: 20),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          const Text('Nombre del producto', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 6),
          TextField(
            controller: _nameCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Ej. Chompa de alpaca',
              errorText: _nameCtrl.text.isEmpty || _nameCtrl.text.trim().length >= 3
                  ? null
                  : 'Ingresa al menos 3 caracteres',
            ),
          ),
          const SizedBox(height: 14),
          const Text('Precio (Bs)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 6),
          TextField(
            controller: _priceCtrl,
            onChanged: (_) => setState(() {}),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              hintText: '0 si prefieres "Consultar"',
              errorText: _priceCtrl.text.isEmpty || _parsedPrice != null ? null : 'Ingresa un precio válido',
            ),
          ),
          const SizedBox(height: 14),
          const Text('Descripción', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 6),
          TextField(controller: _descCtrl, maxLines: 3, decoration: const InputDecoration(hintText: 'Detalles, materiales, tallas disponibles…')),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _inStock,
            onChanged: (v) => setState(() => _inStock = v),
            title: const Text('Disponible en stock', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _featured,
            onChanged: (v) => setState(() => _featured = v),
            title: const Text('Marcar como destacado', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _canSave && !isSaving ? _save : null,
              child: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Publicar producto'),
            ),
          ),
        ],
      ),
    );
  }
}
