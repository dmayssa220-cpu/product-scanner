import 'package:flutter/foundation.dart';

import '../../data/models/dashboard_data.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../../data/services/api_client.dart';

class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel(this._repository);

  final DashboardRepository _repository;

  bool loading = false;
  DashboardData? data;
  String? error;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      data = await _repository.load();
    } on ApiException catch (exception) {
      error = exception.message;
    } catch (_) {
      error = 'Impossible de charger le tableau de bord.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
