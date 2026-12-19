import '../models/admin_list_models.dart';
import '../services/api_client.dart';

class AdminRepository {
  AdminRepository(this._api);

  final ApiClient _api;

  Future<PaginatedResult<AdminProduct>> loadProducts({
    required int page,
    String query = '',
  }) async {
    final path = _pagePath(
      '/admin/products',
      page: page,
      query: query,
    );
    final data = await _api.get(path, auth: true);
    return _parse(data, AdminProduct.fromJson);
  }

  Future<PaginatedResult<AdminUser>> loadUsers({
    required int page,
    String query = '',
  }) async {
    final path = _pagePath(
      '/admin/users',
      page: page,
      query: query,
    );
    final data = await _api.get(path, auth: true);
    return _parse(data, AdminUser.fromJson);
  }

  Future<PaginatedResult<AdminSubmission>> loadSubmissions({
    required int page,
    String? status,
  }) async {
    var path = _pagePath('/admin/submissions', page: page);
    if (status != null) {
      path += '&status=$status';
    }
    final data = await _api.get(path, auth: true);
    return _parse(data, AdminSubmission.fromJson);
  }

  Future<void> approveSubmission(String submissionId) async {
    await _api.postVoid(
      '/submissions/admin/$submissionId/approve',
      {},
      auth: true,
    );
  }

  Future<void> rejectSubmission(
    String submissionId,
    String reason,
  ) async {
    final encodedReason = Uri.encodeQueryComponent(reason);
    await _api.postVoid(
      '/submissions/admin/$submissionId/reject?reason=$encodedReason',
      {},
      auth: true,
    );
  }

  String _pagePath(
    String path, {
    required int page,
    String query = '',
  }) {
    var result = '$path?page=$page&page_size=20';
    if (query.trim().isNotEmpty) {
      result += '&q=${Uri.encodeQueryComponent(query.trim())}';
    }
    return result;
  }

  PaginatedResult<T> _parse<T>(
    Map<String, dynamic> data,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final rawItems = data['items'] as List<dynamic>;
    return PaginatedResult<T>(
      items: rawItems
          .map((item) => fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      page: data['page'] as int,
      pageSize: data['page_size'] as int,
      total: data['total'] as int,
    );
  }
}
