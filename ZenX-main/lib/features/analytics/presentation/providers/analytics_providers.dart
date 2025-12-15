import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/graphql_client.dart';
import '../../data/datasources/analytics_remote_datasource_impl.dart';
import '../../data/repositories/analytics_repository_impl.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../../domain/entities/progress_snapshot.dart';
import '../../domain/entities/personal_record.dart';

/// Analytics remote data source provider
final analyticsRemoteDataSourceProvider = Provider<AnalyticsRemoteDataSourceImpl>((ref) {
  final client = ref.watch(graphqlClientProvider);
  return AnalyticsRemoteDataSourceImpl(client: client);
});

/// Analytics repository provider
final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  final remoteDataSource = ref.watch(analyticsRemoteDataSourceProvider);
  return AnalyticsRepositoryImpl(
    remoteDataSource: remoteDataSource,
  );
});

/// Provider for fetching progress snapshot
final progressSnapshotProvider = FutureProvider.autoDispose<ProgressSnapshot>((ref) async {
  final repository = ref.read(analyticsRepositoryProvider);
  final result = await repository.getProgressSnapshot();
  return result.when(
    success: (snapshot) => snapshot,
    failure: (failure) => throw Exception(failure.message ?? 'Failed to load progress snapshot'),
  );
});

/// Provider for fetching personal records
final personalRecordsProvider = FutureProvider.autoDispose<List<PersonalRecord>>((ref) async {
  final repository = ref.read(analyticsRepositoryProvider);
  final result = await repository.getPersonalRecords();
  return result.when(
    success: (records) => records,
    failure: (failure) => throw Exception(failure.message ?? 'Failed to load personal records'),
  );
});

/// Provider for fetching personal records by exercise
final personalRecordsByExerciseProvider = FutureProvider.family.autoDispose<List<PersonalRecord>, String>((ref, exerciseId) async {
  final repository = ref.read(analyticsRepositoryProvider);
  final result = await repository.getPersonalRecords(exerciseId: exerciseId);
  return result.when(
    success: (records) => records,
    failure: (failure) => throw Exception(failure.message ?? 'Failed to load personal records'),
  );
});

