import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/network/graphql_client.dart';
import '../../data/datasources/auth_local_datasource_impl.dart';
import '../../data/datasources/auth_remote_datasource_impl.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';

/// SharedPreferences provider
final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return await SharedPreferences.getInstance();
});

/// Auth local data source provider
final authLocalDataSourceProvider = Provider<AuthLocalDataSourceImpl>((ref) {
  final prefsAsync = ref.watch(sharedPreferencesProvider);
  return prefsAsync.when(
    data: (prefs) => AuthLocalDataSourceImpl(prefs: prefs),
    loading: () => throw Exception('SharedPreferences not initialized yet'),
    error: (error, stack) => throw Exception('Failed to initialize SharedPreferences: $error'),
  );
});

/// Auth remote data source provider
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSourceImpl>((ref) {
  final client = ref.watch(graphqlClientProvider);
  return AuthRemoteDataSourceImpl(client: client);
});

/// Auth repository provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final localDataSource = ref.watch(authLocalDataSourceProvider);
  final remoteDataSource = ref.watch(authRemoteDataSourceProvider);
  return AuthRepositoryImpl(
    localDataSource: localDataSource,
    remoteDataSource: remoteDataSource,
  );
});

