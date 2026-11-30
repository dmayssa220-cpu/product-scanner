import 'package:flutter/foundation.dart';
import '../../data/services/api_client.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';

class ScanViewModel extends ChangeNotifier {
  ScanViewModel(this._repository);

  final ProductRepository _repository;

  Product? product;
  bool loading = false;
  String? error;

  Future<void> onBarcodeDetected(String barcode) async {
    if (loading) return;

    loading = true;
    error = null;
    product = null;
    notifyListeners();

    try {
      product = await _repository.findByBarcode(barcode);
    } on ApiException catch (exception) {
      error = exception.statusCode == 404
          ? 'Produit introuvable dans notre base et sur Open Food Facts.'
          : 'Erreur lors de la récupération du produit.';
    } catch (_) {
      error = 'Erreur lors de la récupération du produit.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void reset() {
    product = null;
    error = null;
    loading = false;
    notifyListeners();
  }
}
