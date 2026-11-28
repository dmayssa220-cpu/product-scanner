import '../models/product.dart';
import '../services/api_client.dart';
import '../services/offline_cache.dart';

class ProductRepository {
  ProductRepository(this._api, this._cache);
  final ApiClient _api;
  final OfflineCache _cache;
  
  Future<Product> findByBarcode(String barcode) async {
    final data = await _api.get('/products/barcode/$barcode', auth: true);
    return Product.fromJson(data);
  }

  Future<Product> findById(String id) async {
    try {
      final data = await _api.get('/products/$id');
      await _cache.cacheProduct(data);
      return Product.fromJson(data);
    } catch (e) {
      final cached = await _cache.getProduct(id);
      if (cached != null) return Product.fromJson(cached);
      rethrow;
    }
  }

  Future<List<Product>> search(String query) async {
    final data = await _api.getList('/products/search?q=$query');
    return data.map((e) => Product.fromJson(e)).toList();
  }

  Future<List<Product>> findAlternatives(String productId) async {
    final data = await _api.getList('/products/$productId/alternatives');
    return data.map((e) => Product.fromJson(e)).toList();
  }
}
