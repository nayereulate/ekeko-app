import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../data/repository.dart';
import '../models/business.dart';
import '../models/product.dart';

/// Estado global de la app. Las lecturas iniciales se siembran de forma
/// síncrona desde los datos de prueba para que la UI nunca tenga que esperar
/// una pantalla de carga; las escrituras (agregar producto, editar perfil)
/// pasan por [EkekoRepository], que es el punto de reemplazo cuando exista
/// un backend real — ver lib/data/repository.dart.
class AppState extends ChangeNotifier {
  AppState({EkekoRepository? repository}) : _repo = repository ?? MockEkekoRepository() {
    businesses = buildMockBusinesses();
    myBusiness = businesses.first; // negocio del emprendedor "logueado"
  }

  final EkekoRepository _repo;

  late final List<Business> businesses;
  late Business myBusiness;

  bool isSaving = false;
  String? lastError;

  bool isLoggedIn = false;
  bool isEntrepreneurMode = false;

  final Set<String> _favoriteBusinessIds = {};

  bool isFavorite(String businessId) => _favoriteBusinessIds.contains(businessId);

  void toggleFavorite(String businessId) {
    if (_favoriteBusinessIds.contains(businessId)) {
      _favoriteBusinessIds.remove(businessId);
    } else {
      _favoriteBusinessIds.add(businessId);
    }
    notifyListeners();
  }

  List<Business> get favoriteBusinesses =>
      businesses.where((b) => _favoriteBusinessIds.contains(b.id)).toList();

  void login() {
    isLoggedIn = true;
    notifyListeners();
  }

  void continueAsGuest() {
    isLoggedIn = true;
    isEntrepreneurMode = false;
    notifyListeners();
  }

  void logout() {
    isLoggedIn = false;
    isEntrepreneurMode = false;
    notifyListeners();
  }

  void toggleEntrepreneurMode() {
    isEntrepreneurMode = !isEntrepreneurMode;
    notifyListeners();
  }

  void _replaceMyBusiness(Business updated) {
    myBusiness = updated;
    final idx = businesses.indexWhere((b) => b.id == updated.id);
    if (idx != -1) businesses[idx] = updated;
    notifyListeners();
  }

  void upgradePlan(BusinessPlan plan) => _replaceMyBusiness(myBusiness.copyWith(plan: plan));

  Future<bool> _saveThrough(Future<Business> Function() action) async {
    isSaving = true;
    lastError = null;
    notifyListeners();
    try {
      final updated = await action();
      _replaceMyBusiness(updated);
      return true;
    } catch (_) {
      lastError = 'No se pudo guardar. Verifica tu conexión e inténtalo de nuevo.';
      notifyListeners();
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> updateMyBusinessProfile({
    required String name,
    required String category,
    required String city,
    required String zone,
    double? lat,
    double? lng,
    required String description,
    required BusinessLinks links,
  }) {
    return _saveThrough(() => _repo.updateBusiness(myBusiness.copyWith(
          name: name,
          category: category,
          city: city,
          zone: zone,
          lat: lat,
          lng: lng,
          description: description,
          links: links,
        )));
  }

  Future<bool> addProductToMyBusiness(Product product) {
    return _saveThrough(() => _repo.addProduct(myBusiness, product));
  }
}
