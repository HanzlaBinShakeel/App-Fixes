import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/graphql_client.dart';
import '../../data/datasources/profile_remote_datasource_impl.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/entities/profile.dart';
import '../../data/datasources/body_measurement_remote_datasource_impl.dart';
import '../../data/repositories/body_measurement_repository_impl.dart';
import '../../domain/repositories/body_measurement_repository.dart';
import '../../domain/entities/body_measurement.dart';

/// Profile remote data source provider
final profileRemoteDataSourceProvider = Provider<ProfileRemoteDataSourceImpl>((ref) {
  final client = ref.watch(graphqlClientProvider);
  return ProfileRemoteDataSourceImpl(client: client);
});

/// Profile repository provider
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final remoteDataSource = ref.watch(profileRemoteDataSourceProvider);
  return ProfileRepositoryImpl(
    remoteDataSource: remoteDataSource,
  );
});

/// Provider for fetching user profile
final profileProvider = FutureProvider.autoDispose<Profile>((ref) async {
  final repository = ref.read(profileRepositoryProvider);
  final result = await repository.getProfile();
  return result.when(
    success: (profile) => profile,
    failure: (failure) => throw Exception(failure.message ?? 'Failed to load profile'),
  );
});

/// Body measurement remote data source provider
final bodyMeasurementRemoteDataSourceProvider = Provider<BodyMeasurementRemoteDataSourceImpl>((ref) {
  final client = ref.watch(graphqlClientProvider);
  return BodyMeasurementRemoteDataSourceImpl(client: client);
});

/// Body measurement repository provider
final bodyMeasurementRepositoryProvider = Provider<BodyMeasurementRepository>((ref) {
  final remoteDataSource = ref.watch(bodyMeasurementRemoteDataSourceProvider);
  return BodyMeasurementRepositoryImpl(
    remoteDataSource: remoteDataSource,
  );
});

/// Provider for fetching body measurements
final bodyMeasurementsProvider = FutureProvider.autoDispose<List<BodyMeasurement>>((ref) async {
  final repository = ref.read(bodyMeasurementRepositoryProvider);
  final result = await repository.getBodyMeasurements(limit: 50, offset: 0);
  return result.when(
    success: (measurements) => measurements,
    failure: (failure) => throw Exception(failure.message ?? 'Failed to load body measurements'),
  );
});

