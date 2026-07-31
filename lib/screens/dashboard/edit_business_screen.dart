import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/mock_data.dart';
import '../../models/business.dart';
import '../../services/location_service.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';

class EditBusinessScreen extends StatefulWidget {
  final Business business;
  const EditBusinessScreen({super.key, required this.business});

  @override
  State<EditBusinessScreen> createState() => _EditBusinessScreenState();
}

class _EditBusinessScreenState extends State<EditBusinessScreen> {
  late final _nameCtrl = TextEditingController(text: widget.business.name);
  late final _descCtrl = TextEditingController(text: widget.business.description);
  late final _zoneCtrl = TextEditingController(text: widget.business.zone);
  late final _igCtrl = TextEditingController(text: widget.business.links.instagram ?? '');
  late final _fbCtrl = TextEditingController(text: widget.business.links.facebook ?? '');
  late final _ttCtrl = TextEditingController(text: widget.business.links.tiktok ?? '');
  late final _webCtrl = TextEditingController(text: widget.business.links.website ?? '');
  late final _waCtrl = TextEditingController(text: widget.business.links.whatsappPhone);
  late String _category = widget.business.category;
  late String _city = widget.business.city;
  late double _lat = widget.business.lat;
  late double _lng = widget.business.lng;
  bool _locating = false;

  Future<void> _useCurrentLocation() async {
    setState(() => _locating = true);
    final result = await LocationService.instance.getCurrentLocation();
    if (!mounted) return;
    setState(() => _locating = false);

    if (result.hasPosition) {
      setState(() {
        _lat = result.lat!;
        _lng = result.lng!;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ubicación fijada con tu GPS actual.')),
      );
      return;
    }

    final message = switch (result.status) {
      LocationStatus.serviceDisabled => 'Activa el GPS/ubicación de tu dispositivo e intenta de nuevo.',
      LocationStatus.denied => 'Necesitamos permiso de ubicación para fijar tu negocio en el mapa.',
      LocationStatus.deniedForever =>
        'El permiso de ubicación está bloqueado. Habilítalo desde los ajustes de la app.',
      _ => 'No se pudo obtener tu ubicación.',
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  bool get _canSave =>
      _nameCtrl.text.trim().length >= 3 &&
      _waCtrl.text.trim().replaceAll(RegExp(r'[^0-9]'), '').length >= 8;

  Future<void> _save() async {
    if (!_canSave) return;
    final appState = context.read<AppState>();
    final ok = await appState.updateMyBusinessProfile(
      name: _nameCtrl.text.trim(),
      category: _category,
      city: _city,
      zone: _zoneCtrl.text.trim(),
      lat: _lat,
      lng: _lng,
      description: _descCtrl.text.trim(),
      links: BusinessLinks(
        instagram: _igCtrl.text.trim().isEmpty ? null : _igCtrl.text.trim(),
        facebook: _fbCtrl.text.trim().isEmpty ? null : _fbCtrl.text.trim(),
        tiktok: _ttCtrl.text.trim().isEmpty ? null : _ttCtrl.text.trim(),
        whatsappPhone: _waCtrl.text.trim(),
        website: _webCtrl.text.trim().isEmpty ? null : _webCtrl.text.trim(),
        mapsQuery: widget.business.links.mapsQuery,
      ),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil actualizado.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(appState.lastError ?? 'No se pudo guardar.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<AppState>().isSaving;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar perfil de negocio'),
        actions: [TextButton(onPressed: _canSave && !isSaving ? _save : null, child: const Text('Guardar'))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Label('Nombre del negocio'),
          TextField(
            controller: _nameCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              errorText: _nameCtrl.text.isEmpty || _nameCtrl.text.trim().length >= 3
                  ? null
                  : 'Ingresa al menos 3 caracteres',
            ),
          ),
          const SizedBox(height: 14),
          _Label('Rubro'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kCategories.map((c) => ChoiceChip(
              label: Text(c),
              selected: c == _category,
              onSelected: (_) => setState(() => _category = c),
            )).toList(),
          ),
          const SizedBox(height: 14),
          _Label('Descripción'),
          TextField(controller: _descCtrl, maxLines: 3),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _city,
                  decoration: const InputDecoration(labelText: 'Ciudad'),
                  items: kCities.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setState(() => _city = v ?? _city),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(controller: _zoneCtrl, decoration: const InputDecoration(labelText: 'Zona')),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.bgAlt,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.my_location_rounded, color: AppColors.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Ubicación del negocio: ${_lat.toStringAsFixed(5)}, ${_lng.toStringAsFixed(5)}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton(
                  onPressed: _locating ? null : _useCurrentLocation,
                  child: _locating
                      ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Usar mi GPS'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 8),
          const Text('Enlaces y contacto', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: 4),
          Text(
            'Estos enlaces se muestran en tu perfil público, como en Linktree.',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 14),
          _Label('WhatsApp (con código de país, sin +)'),
          TextField(
            controller: _waCtrl,
            keyboardType: TextInputType.phone,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: '591700000000',
              errorText: _waCtrl.text.trim().replaceAll(RegExp(r'[^0-9]'), '').length >= 8
                  ? null
                  : 'Ingresa un número válido con código de país',
            ),
          ),
          const SizedBox(height: 14),
          _Label('Instagram'),
          TextField(controller: _igCtrl, decoration: const InputDecoration(hintText: '@tunegocio')),
          const SizedBox(height: 14),
          _Label('Facebook'),
          TextField(controller: _fbCtrl, decoration: const InputDecoration(hintText: 'NombreDePagina')),
          const SizedBox(height: 14),
          _Label('TikTok'),
          TextField(controller: _ttCtrl, decoration: const InputDecoration(hintText: '@tunegocio')),
          const SizedBox(height: 14),
          _Label('Sitio web'),
          TextField(controller: _webCtrl, decoration: const InputDecoration(hintText: 'tunegocio.com')),
          const SizedBox(height: 28),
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
                  : const Text('Guardar cambios'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textDark)),
    );
  }
}
