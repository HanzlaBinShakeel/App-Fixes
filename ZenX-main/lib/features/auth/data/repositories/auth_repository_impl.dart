import '../../../../core/data/repositories/base_repository.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/typedefs.dart';
import '../../../../core/network/security.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';

/// Authentication repository implementation
class AuthRepositoryImpl extends BaseRepository implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  AsyncResult<User> login(String email, String password) async {
    try {
      final result = await remoteDataSource.login(email, password);
      return await result.when(
        success: (user) async {
          // Get tokens from the login response
          // The remote data source should have stored them, but we ensure they're saved
          final token = await localDataSource.getToken();
          if (token == null) {
            // If token wasn't saved by remote source, try to get it from SecurityManager
            final accessToken = await SecurityManager.getAccessToken();
            if (accessToken == null) {
              return Result.failure(
                const Failure.network(message: 'Failed to save authentication token'),
              );
            }
          }
          return Result.success(user);
        },
        failure: (failure) => Result.failure(failure),
      );
    } catch (e) {
      return handleNetworkError(e);
    }
  }

  @override
  AsyncResult<User> register(String email, String password, String name) async {
    try {
      final result = await remoteDataSource.register(email, password, name);
      return await result.when(
        success: (user) async {
          // Get tokens from the registration response
          final token = await localDataSource.getToken();
          if (token == null) {
            // If token wasn't saved by remote source, try to get it from SecurityManager
            final accessToken = await SecurityManager.getAccessToken();
            if (accessToken == null) {
              return Result.failure(
                const Failure.network(message: 'Failed to save authentication token'),
              );
            }
          }
          return Result.success(user);
        },
        failure: (failure) => Result.failure(failure),
      );
    } catch (e) {
      return handleNetworkError(e);
    }
  }

  @override
  AsyncVoidResult logout() async {
    try {
      await remoteDataSource.logout();
      await localDataSource.clearAuthData();
      return const Result.success(null);
    } catch (e) {
      return handleNetworkError(e);
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    return await localDataSource.isLoggedIn();
  }

  /// Request password reset
  AsyncVoidResult requestPasswordReset(String email) async {
    try {
      return await remoteDataSource.requestPasswordReset(email);
    } catch (e) {
      return handleNetworkError(e);
    }
  }

  /// Reset password with token
  AsyncVoidResult resetPassword(String token, String newPassword) async {
    try {
      return await remoteDataSource.resetPassword(token, newPassword);
    } catch (e) {
      return handleNetworkError(e);
    }
  }

  /// Refresh authentication token
  AsyncResult<String> refreshToken(String refreshToken) async {
    try {
      return await remoteDataSource.refreshToken(refreshToken);
    } catch (e) {
      return handleNetworkError(e);
    }
  }

  /// Sign in with OAuth
  AsyncResult<User> signInWithOAuth(String provider, String idToken, {String? accessToken}) async {
    try {
      // Cast to implementation to access OAuth method
      if (remoteDataSource is AuthRemoteDataSourceImpl) {
        final result = await (remoteDataSource as AuthRemoteDataSourceImpl).signInWithOAuth(
          provider,
          idToken,
          accessToken: accessToken,
        );
        return await result.when(
          success: (user) async {
            final token = await localDataSource.getToken();
            if (token == null) {
              final accessToken = await SecurityManager.getAccessToken();
              if (accessToken == null) {
                return Result.failure(
                  const Failure.network(message: 'Failed to save authentication token'),
                );
              }
            }
            return Result.success(user);
          },
          failure: (failure) => Result.failure(failure),
        );
      }
      return const Result.failure(
        Failure.network(message: 'OAuth not supported by this data source'),
      );
    } catch (e) {
      return handleNetworkError(e);
    }
  }
}









