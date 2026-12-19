import '../models/admin_profile.dart';
import '../services/api_client.dart';
import '../services/token_storage.dart';

class AuthRepository {
  AuthRepository(this._api, this._storage);

  final ApiClient _api;
  final TokenStorage _storage;

  Future<AdminProfile> login(String email, String password) async {
    final data = await _api.post('/auth/login', {
      'email': email,
      'password': password,
    });
    final token = data['access_token'] as String;
    await _storage.save(token, email);
    return _loadAdminProfile();
  }

  Future<AdminProfile> restoreSession() async {
    if (await _storage.readToken() == null) {
      throw SessionMissingException();
    }
    return _loadAdminProfile();
  }

  Future<AdminProfile> _loadAdminProfile() async {
    final data = await _api.get('/auth/me', auth: true);
    final profile = AdminProfile.fromJson(data);
    if (!profile.isAdmin) {
      await _storage.clear();
      throw NotAdminException();
    }
    return profile;
  }

  Future<void> logout() => _storage.clear();
}

class SessionMissingException implements Exception {}

class NotAdminException implements Exception {}
