import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../../models/business.dart';
import '../../services/location_service.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/avatar_blob.dart';
import '../../widgets/link_actions.dart';
import '../../widgets/plan_badge.dart';
import '../../widgets/rating_stars.dart';
import '../business/business_profile_screen.dart';

/// Centro por defecto (La Paz) mientras se obtiene el GPS real del usuario.
const _defaultCenter = LatLng(-16.5000, -68.1500);

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _controller;
  LatLng? _userLocation;
  bool _locating = true;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    final result = await LocationService.instance.getCurrentLocation();
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (result.hasPosition) {
        _userLocation = LatLng(result.lat!, result.lng!);
      } else {
        _locationError = switch (result.status) {
          LocationStatus.serviceDisabled => 'Activa el GPS de tu dispositivo para verte en el mapa.',
          LocationStatus.denied => 'Permiso de ubicación denegado.',
          LocationStatus.deniedForever => 'Permiso de ubicación bloqueado en ajustes.',
          _ => 'No se pudo obtener tu ubicación.',
        };
      }
    });
    if (_userLocation != null) {
      _controller?.animateCamera(CameraUpdate.newLatLngZoom(_userLocation!, 13));
    }
  }

  void _showBusinessSheet(Business business) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) {
        final distanceLabel = _userLocation == null
            ? null
            : LocationService.instance.formatDistance(
                LocationService.instance.distanceKm(
                  _userLocation!.latitude,
                  _userLocation!.longitude,
                  business.lat,
                  business.lng,
                ),
              );
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AvatarBlob(emoji: business.avatarEmoji, color: business.color, size: 52),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(business.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        Text('${business.category} · ${business.zone}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            RatingStars(rating: business.rating, reviewCount: business.reviewCount, size: 13),
                            if (distanceLabel != null) ...[
                              const SizedBox(width: 10),
                              Icon(Icons.directions_walk_rounded, size: 14, color: Colors.grey.shade500),
                              const SizedBox(width: 2),
                              Text(distanceLabel, style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  PlanBadge(plan: business.plan),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => LinkActions.openDirections(
                        context,
                        destLat: business.lat,
                        destLng: business.lng,
                        originLat: _userLocation?.latitude,
                        originLng: _userLocation?.longitude,
                      ),
                      icon: const Icon(Icons.directions_rounded, size: 18),
                      label: const Text('Cómo llegar'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => BusinessProfileScreen(business: business)),
                        );
                      },
                      child: const Text('Ver perfil'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  BitmapDescriptor _markerHue(Business business) {
    // Colorea el pin según el plan para diferenciar negocios destacados de un vistazo.
    return switch (business.plan) {
      BusinessPlan.pro => BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
      BusinessPlan.plus => BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRose),
      BusinessPlan.free => BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
    };
  }

  @override
  Widget build(BuildContext context) {
    final businesses = context.watch<AppState>().businesses;

    final markers = businesses.map((b) {
      return Marker(
        markerId: MarkerId(b.id),
        position: LatLng(b.lat, b.lng),
        icon: _markerHue(b),
        infoWindow: InfoWindow(title: b.name, snippet: '${b.category} · ${b.zone}'),
        onTap: () => _showBusinessSheet(b),
      );
    }).toSet();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa de negocios'),
        actions: [
          if (_locating)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.my_location_rounded),
              tooltip: 'Centrar en mi ubicación',
              onPressed: _loadLocation,
            ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: _userLocation ?? _defaultCenter, zoom: 12),
            onMapCreated: (c) => _controller = c,
            markers: markers,
            myLocationEnabled: _userLocation != null,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
          ),
          if (_locationError != null)
            Positioned(
              left: 12,
              right: 12,
              top: 12,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_off_rounded, size: 18, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_locationError!, style: const TextStyle(fontSize: 12))),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
