import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_client.dart';
import '../core/app_config.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    api = ApiClient(
      baseUrlProvider: () => _baseUrl,
      tokenProvider: () => _token,
    );
  }

  static const _storage = FlutterSecureStorage();

  late final ApiClient api;

  String _baseUrl = AppConfig.defaultApiUrl;
  String? _token;
  UserModel? _user;
  bool _initialized = false;
  bool _busy = false;
  String? _error;

  String get baseUrl => _baseUrl;
  String? get token => _token;
  UserModel? get user => _user;
  bool get isInitialized => _initialized;
  bool get isAuthenticated => _token != null && _user != null;
  bool get isBusy => _busy;
  String? get error => _error;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUrl = prefs.getString(AppConfig.prefApiUrlKey);
    if (savedUrl != null && savedUrl.trim().isNotEmpty) {
      _baseUrl = AppConfig.normalizeBaseUrl(savedUrl);
    }

    _token = await _storage.read(key: AppConfig.secureTokenKey);
    if (_token != null && _token!.isNotEmpty) {
      try {
        final res = await api.get('/auth/me');
        if (res['user'] is Map<String, dynamic>) {
          _user = UserModel.fromJson(res['user'] as Map<String, dynamic>);
        }
      } on ApiException catch (e) {
        if (e.isUnauthorized) {
          await _clearSession();
        }
      } catch (_) {
        // Keep token if offline; user can retry when connected
      }
    }

    _initialized = true;
    notifyListeners();
  }

  Future<void> setBaseUrl(String rawUrl) async {
    final normalized = AppConfig.normalizeBaseUrl(rawUrl);
    _baseUrl = normalized;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConfig.prefApiUrlKey, normalized);
    notifyListeners();
  }

  Future<bool> login(String login, String password) async {
    _busy = true;
    _error = null;
    notifyListeners();

    try {
      final res = await api.post(
        '/auth/login',
        body: {
          'login': login.trim(),
          'password': password,
          'device_name': 'perpusdupat-android',
        },
      );
      await _saveSession(res);
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String name,
    required String nisNip,
    required String kelasTingkat,
    required String kelasHuruf,
    required String angkatan,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    _busy = true;
    _error = null;
    notifyListeners();

    try {
      final res = await api.post(
        '/auth/register',
        body: {
          'name': name.trim(),
          'nis_nip': nisNip.trim(),
          'kelas_tingkat': kelasTingkat,
          'kelas_huruf': kelasHuruf,
          'angkatan': angkatan.trim(),
          'email': email.trim().toLowerCase(),
          'phone': phone.trim(),
          'password': password,
          'password_confirmation': passwordConfirmation,
          'device_name': 'perpusdupat-android',
        },
      );
      await _saveSession(res);
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> refreshProfile() async {
    if (_token == null) return;
    try {
      final res = await api.get('/auth/me');
      if (res['user'] is Map<String, dynamic>) {
        _user = UserModel.fromJson(res['user'] as Map<String, dynamic>);
        notifyListeners();
      }
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await _clearSession();
        notifyListeners();
      }
    }
  }

  Future<void> logout() async {
    try {
      if (_token != null) {
        await api.post('/auth/logout');
      }
    } catch (_) {
      // Ignore network errors during logout
    }
    await _clearSession();
    notifyListeners();
  }

  Future<void> handleUnauthorized() async {
    await _clearSession();
    notifyListeners();
  }

  void setHasUnfinishedLoans(bool value) {
    if (_user == null || _user!.hasUnfinishedLoans == value) return;
    _user = _user!.copyWith(hasUnfinishedLoans: value);
    notifyListeners();
  }

  void clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }

  Future<void> _saveSession(Map<String, dynamic> res) async {
    final token = res['token']?.toString();
    final userMap = res['user'];
    if (token == null || userMap is! Map<String, dynamic>) {
      throw ApiException('Respons login dari server tidak lengkap.');
    }
    _token = token;
    _user = UserModel.fromJson(userMap);
    await _storage.write(key: AppConfig.secureTokenKey, value: token);
  }

  Future<void> _clearSession() async {
    _token = null;
    _user = null;
    await _storage.delete(key: AppConfig.secureTokenKey);
  }
}
