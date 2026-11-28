import '../models/product.dart';
import '../services/api_client.dart';
import '../services/offline_cache.dart';

class FavoritesRepository {
  FavoritesRepository(this._api, this._cache);
  final ApiClient _api;
  final OfflineCache _cache;
  Future<List<Product>> list() async {
  try {
    final data = await _api.getList('/favorites', auth: true);
    final products = data.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
 
    for (final d in data) {
      await _cache.cacheProduct(d as Map<String, dynamic>);
    }
    return products;
  } catch (_) {
   
    final cached = await _cache.getRecentProducts();
    return cached.map((j) => Product.fromJson(j)).toList();
  }
}


  Future<void> add(String productId) async {
    await _api.post('/favorites/$productId', {}, auth: true);
  }

  Future<void> remove(String productId) async {
    await _api.delete('/favorites/$productId', auth: true);
  }

  Future<bool> isFavorite(String productId) async {
    final data = await _api.get('/favorites/$productId/status', auth: true);
    return data['is_favorite'] as bool? ?? false;
  }
}