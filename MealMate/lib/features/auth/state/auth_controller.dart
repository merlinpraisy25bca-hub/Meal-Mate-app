import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../models/user_model.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._api);

  final ApiClient _api;

  UserModel? user;
  bool isLoading = false;
  String? error;

  bool get isAuthenticated => user != null && _api.token != null;

  Future<bool> login({required String email, required String password}) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final data = await _api.post('/auth/login', body: {
        'email': email.trim(),
        'password': password,
      }) as Map<String, dynamic>;

      _api.setToken(data['access_token'] as String);
      user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      return true;
    } on ApiException catch (e) {
      error = e.message;
      return false;
    } catch (_) {
      error = 'Unable to connect to server.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final data = await _api.post('/auth/register', body: {
        'email': email.trim(),
        'password': password,
        'display_name': displayName.trim(),
      }) as Map<String, dynamic>;

      _api.setToken(data['access_token'] as String);
      user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      return true;
    } on ApiException catch (e) {
      error = e.message;
      return false;
    } catch (_) {
      error = 'Unable to connect to server.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void logout() {
    _api.setToken(null);
    user = null;
    error = null;
    notifyListeners();
  }
}
