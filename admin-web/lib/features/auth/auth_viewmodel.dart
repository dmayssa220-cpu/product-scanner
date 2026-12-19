import 'package:flutter/foundation.dart';

import '../../data/models/admin_profile.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/services/api_client.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repository);

  final AuthRepository _repository;

  bool loading = true;
  bool isAuthenticated = false;
  AdminProfile? profile;
  String? error;

  Future<void> initialize() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      profile = await _repository.restoreSession();
      isAuthenticated = true;
    } on SessionMissingException {
      isAuthenticated = false;
    } on NotAdminException {
      isAuthenticated = false;
      error = 'not_admin';
    } on ApiException catch (exception) {
      isAuthenticated = false;
      if (exception.statusCode != 401) {
        error = 'server_error';
      }
      if (exception.statusCode == 401) {
        await _repository.logout();
      }
    } catch (_) {
      isAuthenticated = false;
      error = 'session_error';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      profile = await _repository.login(email, password);
      isAuthenticated = true;
      return true;
    } on NotAdminException {
      error = 'not_admin';
      isAuthenticated = false;
      return false;
    } on ApiException catch (exception) {
      error = exception.statusCode == 401
          ? 'invalid_credentials'
          : 'server_error';
      isAuthenticated = false;
      return false;
    } catch (_) {
      error = 'network_error';
      isAuthenticated = false;
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    profile = null;
    isAuthenticated = false;
    error = null;
    notifyListeners();
  }
}
