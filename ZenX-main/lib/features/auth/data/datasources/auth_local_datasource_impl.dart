import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/network/security.dart';
import 'auth_local_datasource.dart';

/// Implementation of local authentication data source
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final FlutterSecureStorage _secureStorage;
  final SharedPreferences _prefs;

  AuthLocalDataSourceImpl({
    FlutterSecureStorage? secureStorage,
    SharedPreferences? prefs,
  })  : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
        _prefs = prefs ?? throw ArgumentError('SharedPreferences must be provided');

  @override
  Future<void> saveToken(String token) async {
    // Calculate expiry (15 minutes from now)
    final expiry = DateTime.now().add(const Duration(minutes: 15));
    await SecurityManager.saveAccessToken(token, expiry);
  }

  @override
  Future<String?> getToken() async {
    return await SecurityManager.getAccessToken();
  }

  @override
  Future<void> saveRefreshToken(String refreshToken) async {
    await SecurityManager.saveRefreshToken(refreshToken);
  }

  @override
  Future<String?> getRefreshToken() async {
    return await SecurityManager.getRefreshToken();
  }

  @override
  Future<void> clearAuthData() async {
    await SecurityManager.clearAuthData();
  }

  @override
  Future<bool> isLoggedIn() async {
    return await SecurityManager.isAuthenticated();
  }
}

