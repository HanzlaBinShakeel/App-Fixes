import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/graphql_client.dart';
import '../../../../core/network/security.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/typedefs.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user.dart';
import '../models/user_model.dart' show userModelFromGraphQLResponse;
import '../services/oauth_service.dart';
import 'auth_remote_datasource.dart';
import 'auth_local_datasource.dart';

/// GraphQL queries and mutations for authentication
class AuthQueries {
  static const String signIn = '''
    mutation SignIn(\$input: SignInInput!) {
      signIn(input: \$input) {
        jwt
        user {
          id
          role
        }
      }
    }
  ''';

  static const String signUp = '''
    mutation SignUp(\$input: SignUpInput!) {
      signUp(input: \$input) {
        jwt
        user {
          id
          role
        }
      }
    }
  ''';

  static const String signOut = '''
    mutation SignOut {
      signOut
    }
  ''';

  static const String refreshToken = '''
    mutation RefreshAccessToken {
      refreshAccessToken {
        jwt
        user {
          id
          role
        }
      }
    }
  ''';

  static const String requestPasswordReset = '''
    mutation RequestPasswordReset(\$email: String!) {
      requestPasswordReset(email: \$email)
    }
  ''';

  static const String resetPassword = '''
    mutation ResetPassword(\$token: String!, \$newPassword: String!) {
      resetPassword(token: \$token, newPassword: \$newPassword)
    }
  ''';

  static const String oauthSignIn = '''
    mutation OAuthSignIn(\$provider: String!, \$idToken: String!, \$accessToken: String) {
      oauthSignIn(provider: \$provider, idToken: \$idToken, accessToken: \$accessToken) {
        jwt
        user {
          id
          role
        }
      }
    }
  ''';

  static const String getMe = '''
    query GetMe {
      getMe {
        id
        username
        nickname
        role
        createdAt
        updatedAt
      }
    }
  ''';
}

/// Implementation of remote authentication data source
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final GraphQLClient _client;
  final AuthLocalDataSource? _localDataSource;

  AuthRemoteDataSourceImpl({
    GraphQLClient? client,
    WidgetRef? ref,
    AuthLocalDataSource? localDataSource,
  })  : _client = client ?? (ref != null ? ref.read(graphqlClientProvider) : throw ArgumentError('Either client or ref must be provided')),
        _localDataSource = localDataSource;

  @override
  AsyncResult<User> login(String email, String password) async {
    try {
      final result = await _client.mutate(
        MutationOptions(
          document: gql(AuthQueries.signIn),
          variables: {
            'input': {
              'username': email,
              'password': password,
            },
          },
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Login failed';
        return Result.failure(
          Failure.network(message: errorMessage),
        );
      }

      final data = result.data?['signIn'];
      if (data == null) {
        return const Result.failure(
          Failure.network(message: 'Invalid response from server'),
        );
      }

      final jwt = data['jwt'] as String;
      final userData = data['user'] as Map<String, dynamic>;
      
      // Save access token
      final expiry = DateTime.now().add(const Duration(minutes: 15));
      await SecurityManager.saveAccessToken(jwt, expiry);
      
      // Extract refresh token from JWT payload (it's embedded in the JWT)
      // For now, we'll get it from the user entity after fetching details
      
      // Get full user details
      final userResult = await _getUserDetails(userData['id'] as String);
      return userResult.when(
        success: (user) => Result.success(user),
        failure: (failure) => Result.failure(failure),
      );
    } catch (e) {
      return Result.failure(
        Failure.network(message: e.toString()),
      );
    }
  }

  @override
  AsyncResult<User> register(String email, String password, String name) async {
    try {
      final result = await _client.mutate(
        MutationOptions(
          document: gql(AuthQueries.signUp),
          variables: {
            'input': {
              'username': email,
              'password': password,
              'nickname': name,
            },
          },
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Registration failed';
        return Result.failure(
          Failure.network(message: errorMessage),
        );
      }

      final data = result.data?['signUp'];
      if (data == null) {
        return const Result.failure(
          Failure.network(message: 'Invalid response from server'),
        );
      }

      final jwt = data['jwt'] as String;
      final userData = data['user'] as Map<String, dynamic>;
      
      // Save access token
      final expiry = DateTime.now().add(const Duration(minutes: 15));
      await SecurityManager.saveAccessToken(jwt, expiry);
      
      // Get full user details
      final userResult = await _getUserDetails(userData['id'] as String);
      return userResult.when(
        success: (user) => Result.success(user),
        failure: (failure) => Result.failure(failure),
      );
    } catch (e) {
      return Result.failure(
        Failure.network(message: e.toString()),
      );
    }
  }

  /// Sign in with OAuth (Google or Apple)
  AsyncResult<User> signInWithOAuth(String provider, String idToken, {String? accessToken}) async {
    try {
      final result = await _client.mutate(
        MutationOptions(
          document: gql(AuthQueries.oauthSignIn),
          variables: {
            'provider': provider,
            'idToken': idToken,
            if (accessToken != null) 'accessToken': accessToken,
          },
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'OAuth sign-in failed';
        return Result.failure(
          Failure.network(message: errorMessage),
        );
      }

      final data = result.data?['oauthSignIn'];
      if (data == null) {
        return const Result.failure(
          Failure.network(message: 'Invalid response from server'),
        );
      }

      final jwt = data['jwt'] as String;
      final userData = data['user'] as Map<String, dynamic>;
      
      // Save access token
      final expiry = DateTime.now().add(const Duration(minutes: 15));
      await SecurityManager.saveAccessToken(jwt, expiry);
      
      // Get full user details
      final userResult = await _getUserDetails(userData['id'] as String);
      return userResult.when(
        success: (user) => Result.success(user),
        failure: (failure) => Result.failure(failure),
      );
    } catch (e) {
      return Result.failure(
        Failure.network(message: e.toString()),
      );
    }
  }

  @override
  AsyncVoidResult logout() async {
    try {
      final result = await _client.mutate(
        MutationOptions(
          document: gql(AuthQueries.signOut),
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Logout failed';
        return Result.failure(
          Failure.network(message: errorMessage),
        );
      }

      return const Result.success(null);
    } catch (e) {
      return Result.failure(
        Failure.network(message: e.toString()),
      );
    }
  }

  @override
  AsyncResult<String> refreshToken(String refreshToken) async {
    try {
      final result = await _client.mutate(
        MutationOptions(
          document: gql(AuthQueries.refreshToken),
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Token refresh failed';
        return Result.failure(
          Failure.network(message: errorMessage),
        );
      }

      final data = result.data?['refreshAccessToken'];
      if (data == null) {
        return const Result.failure(
          Failure.network(message: 'Invalid response from server'),
        );
      }

      final jwt = data['jwt'] as String;
      
      // Save the new access token
      final expiry = DateTime.now().add(const Duration(minutes: 15));
      await SecurityManager.saveAccessToken(jwt, expiry);
      
      return Result.success(jwt);
    } catch (e) {
      return Result.failure(
        Failure.network(message: e.toString()),
      );
    }
  }

  @override
  AsyncVoidResult requestPasswordReset(String email) async {
    try {
      final result = await _client.mutate(
        MutationOptions(
          document: gql(AuthQueries.requestPasswordReset),
          variables: {
            'email': email,
          },
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Password reset request failed';
        return Result.failure(
          Failure.network(message: errorMessage),
        );
      }

      return const Result.success(null);
    } catch (e) {
      return Result.failure(
        Failure.network(message: e.toString()),
      );
    }
  }

  @override
  AsyncVoidResult resetPassword(String token, String newPassword) async {
    try {
      final result = await _client.mutate(
        MutationOptions(
          document: gql(AuthQueries.resetPassword),
          variables: {
            'token': token,
            'newPassword': newPassword,
          },
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Password reset failed';
        return Result.failure(
          Failure.network(message: errorMessage),
        );
      }

      return const Result.success(null);
    } catch (e) {
      return Result.failure(
        Failure.network(message: e.toString()),
      );
    }
  }

  /// Helper method to get full user details
  AsyncResult<User> _getUserDetails(String userId) async {
    try {
      final result = await _client.query(
        QueryOptions(
          document: gql(AuthQueries.getMe),
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Failed to get user details';
        return Result.failure(
          Failure.network(message: errorMessage),
        );
      }

      final data = result.data?['getMe'];
      if (data == null) {
        return const Result.failure(
          Failure.network(message: 'Invalid response from server'),
        );
      }

      // Use helper function to handle backend field names (username -> email, nickname -> name)
      final userModel = userModelFromGraphQLResponse(data as Map<String, dynamic>);
      return Result.success(userModel.toEntity());
    } catch (e) {
      return Result.failure(
        Failure.network(message: e.toString()),
      );
    }
  }
}
