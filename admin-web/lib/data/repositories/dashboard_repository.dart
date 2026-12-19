import '../models/dashboard_data.dart';
import '../services/api_client.dart';

class DashboardRepository {
  DashboardRepository(this._api);

  final ApiClient _api;

  Future<DashboardData> load() async {
    final data = await _api.get('/admin/dashboard', auth: true);
    return DashboardData.fromJson(data);
  }
}
