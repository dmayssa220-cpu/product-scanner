import 'package:flutter/foundation.dart';

import '../../data/models/admin_list_models.dart';
import '../../data/services/api_client.dart';

typedef PageLoader<T> = Future<PaginatedResult<T>> Function(
  int page,
  String query,
);

class PaginatedViewModel<T> extends ChangeNotifier {
  PaginatedViewModel(this._loader);

  final PageLoader<T> _loader;

  bool loading = false;
  String? error;
  List<T> items = [];
  int page = 1;
  int pageSize = 20;
  int total = 0;
  String query = '';

  int get pageCount =>
      total == 0 ? 1 : ((total + pageSize - 1) / pageSize).ceil();

  Future<void> load({
    int page = 1,
    String query = '',
  }) async {
    loading = true;
    error = null;
    this.query = query;
    notifyListeners();
    try {
      final result = await _loader(page, query);
      items = result.items;
      this.page = result.page;
      pageSize = result.pageSize;
      total = result.total;
    } on ApiException catch (exception) {
      error = exception.message;
    } catch (_) {
      error = 'Impossible de charger les données.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
