import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/graphql_client.dart';
import '../../data/datasources/workout_remote_datasource_impl.dart';
import '../../data/repositories/workout_repository_impl.dart';
import '../../domain/repositories/workout_repository.dart';
import '../../domain/entities/workout.dart';

/// Workout remote data source provider
final workoutRemoteDataSourceProvider = Provider<WorkoutRemoteDataSourceImpl>((ref) {
  final client = ref.watch(graphqlClientProvider);
  return WorkoutRemoteDataSourceImpl(client: client);
});

/// Workout repository provider
final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  final remoteDataSource = ref.watch(workoutRemoteDataSourceProvider);
  return WorkoutRepositoryImpl(
    remoteDataSource: remoteDataSource,
  );
});

/// Provider for fetching a single workout
final workoutProvider = FutureProvider.family<Workout, String>((ref, workoutId) async {
  final repository = ref.read(workoutRepositoryProvider);
  final result = await repository.getWorkout(workoutId);
  return result.when(
    success: (workout) => workout,
    failure: (failure) => throw Exception(failure.message ?? 'Failed to load workout'),
  );
});

/// Provider for fetching user's workouts
final workoutsProvider = FutureProvider.autoDispose<List<Workout>>((ref) async {
  final repository = ref.read(workoutRepositoryProvider);
  final result = await repository.getWorkouts(limit: 20, offset: 0);
  return result.when(
    success: (workouts) => workouts,
    failure: (failure) => throw Exception(failure.message ?? 'Failed to load workouts'),
  );
});

/// Provider for fetching workout history
final workoutHistoryProvider = FutureProvider.autoDispose<List<Workout>>((ref) async {
  final repository = ref.read(workoutRepositoryProvider);
  final result = await repository.getWorkoutHistory(limit: 20, offset: 0);
  return result.when(
    success: (workouts) => workouts,
    failure: (failure) => throw Exception(failure.message ?? 'Failed to load workout history'),
  );
});
