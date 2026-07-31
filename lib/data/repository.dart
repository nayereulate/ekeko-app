import '../models/business.dart';
import '../models/product.dart';
import 'mock_data.dart';

/// Contrato de acceso a datos de EKEKO. Hoy solo existe [MockEkekoRepository]
/// (datos de prueba en memoria); cuando haya backend, una implementación como
/// `ApiEkekoRepository` puede reemplazarla sin tocar [AppState] ni las
/// pantallas, ya que ambas hablan el mismo contrato asíncrono y los modelos
/// ya saben serializarse a/desde JSON (ver `toJson`/`fromJson` en
/// lib/models/).
abstract class EkekoRepository {
  Future<List<Business>> fetchBusinesses();

  Future<Business> updateBusiness(Business business);

  Future<Business> addProduct(Business business, Product product);
}

/// Implementación en memoria respaldada por [buildMockBusinesses]. Simula
/// latencia de red para que el resto del código ya esté preparado para un
/// backend real.
class MockEkekoRepository implements EkekoRepository {
  static const _simulatedLatency = Duration(milliseconds: 250);

  @override
  Future<List<Business>> fetchBusinesses() async {
    await Future.delayed(_simulatedLatency);
    return buildMockBusinesses();
  }

  @override
  Future<Business> updateBusiness(Business business) async {
    await Future.delayed(_simulatedLatency);
    return business;
  }

  @override
  Future<Business> addProduct(Business business, Product product) async {
    await Future.delayed(_simulatedLatency);
    return business.copyWith(products: [...business.products, product]);
  }
}
