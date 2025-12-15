import 'dart:async';
import '../../../../core/network/security.dart';
import '../../../../core/network/token_refresh_interceptor.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/errors/failures.dart';

/// Session manager for handling authentication sessions
class SessionManager {
  SessionManager._();

  static Timer? _refreshTimer;
  static bool _isInitialized = false;

  /// Initialize session management
  /// Starts automatic token refresh and session monitoring
  static Future<void> initialize() async {
    if (_isInitialized) return;

    _isInitialized = true;
    await _startSessionMonitoring();
  }

  /// Start monitoring session and auto-refresh tokens
  static Future<void> _startSessionMonitoring() async {
    // Check token validity every minute
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (timer) async {
      await _checkAndRefreshToken();
    });

    // Initial check
    await _checkAndRefreshToken();
  }

  /// Check token and refresh if needed
  static Future<void> _checkAndRefreshToken() async {
    final isExpired = await SecurityManager.isTokenExpired();
    if (isExpired) {
      final needsRefresh = await SecurityManager.needsRefresh();
      if (needsRefresh) {
        // Attempt to refresh token
        final result = await TokenRefreshInterceptor.refreshToken();
        result.when(
          success: (newToken) {
            // Token refreshed successfully
          },
          failure: (failure) {
            // Token refresh failed, session is invalid
            // Clear auth data and potentially redirect to login
            SecurityManager.clearAuthData();
          },
        );
      } else {
        // Token expired and can't refresh
        await SecurityManager.clearAuthData();
      }
    }
  }

  /// Ensure valid session before making API calls
  static Future<Result<String?>> ensureValidSession() async {
    return await TokenRefreshInterceptor.ensureValidToken();
  }

  /// Check if current session is valid
  static Future<bool> isSessionValid() async {
    return await SecurityManager.isAuthenticated();
  }

  /// Clear session and stop monitoring
  static Future<void> clearSession() async {
    _refreshTimer?.cancel();
    _refreshTimer = null;
    _isInitialized = false;
    await SecurityManager.clearAuthData();
  }

  /// Get session expiry time
  static Future<DateTime?> getSessionExpiry() async {
    // This would require storing expiry time, which SecurityManager already does
    // We can extend SecurityManager if needed
    return null; // For now, return null as expiry is handled internally
  }

  /// Refresh session manually
  static Future<Result<String>> refreshSession() async {
    return await TokenRefreshInterceptor.refreshToken();
  }
}

