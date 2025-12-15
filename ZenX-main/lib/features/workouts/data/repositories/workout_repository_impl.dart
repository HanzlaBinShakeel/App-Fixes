import '../../../../core/data/repositories/base_repository.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/workout.dart';
import '../../domain/repositories/workout_repository.dart';
import '../datasources/workout_remote_datasource.dart';

/// Workout repository implementation
class WorkoutRepositoryImpl extends BaseRepository implements WorkoutRepository {
  final WorkoutRemoteDataSource remoteDataSource;

  WorkoutRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  AsyncResult<Workout> getWorkout(String id) async {
    try {
      return await remoteDataSource.getWorkout(id);
    } catch (e) {
      return handleNetworkError(e);
    }
  }

  @override
  AsyncResult<List<Workout>> getWorkouts({int? limit, int? offset}) async {
    try {
      return await remoteDataSource.getWorkouts(limit: limit, offset: offset);
    } catch (e) {
      return handleNetworkError(e);
    }
  }

  @override
  AsyncResult<List<Workout>> getWorkoutHistory({
    int? limit,
    int? offset,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      return await remoteDataSource.getWorkoutHistory(
        limit: limit,
        offset: offset,
        startDate: startDate,
        endDate: endDate,
      );
    } catch (e) {
      return handleNetworkError(e);
    }
  }

  @override
  AsyncResult<Workout> createWorkout({
    required String name,
    String? notes,
    String? visibility,
    String? imageUrl,
    String? videoUrl,
    List<Map<String, dynamic>>? workoutExercises,
  }) async {
    try {
      return await remoteDataSource.createWorkout(
        name: name,
        notes: notes,
        visibility: visibility,
        imageUrl: imageUrl,
        videoUrl: videoUrl,
        workoutExercises: workoutExercises,
      );
    } catch (e) {
      return handleNetworkError(e);
    }
  }

  @override
  AsyncResult<Workout> updateWorkout(
    String id, {
    String? name,
    String? notes,
    String? visibility,
    String? imageUrl,
    String? videoUrl,
    DateTime? startedAt,
    DateTime? completedAt,
    List<Map<String, dynamic>>? workoutExercises,
  }) async {
    try {
      return await remoteDataSource.updateWorkout(
        id,
        name: name,
        notes: notes,
        visibility: visibility,
        imageUrl: imageUrl,
        videoUrl: videoUrl,
        startedAt: startedAt,
        completedAt: completedAt,
        workoutExercises: workoutExercises,
      );
    } catch (e) {
      return handleNetworkError(e);
    }
  }

  @override
  AsyncVoidResult deleteWorkout(String id) async {
    try {
      return await remoteDataSource.deleteWorkout(id);
    } catch (e) {
      return handleNetworkError(e);
    }
  }

  @override
  AsyncResult<Workout> startWorkout(String id) async {
    try {
      return await remoteDataSource.startWorkout(id);
    } catch (e) {
      return handleNetworkError(e);
    }
  }

  @override
  AsyncResult<Workout> completeWorkout(String id, {int? durationSeconds}) async {
    try {
      return await remoteDataSource.completeWorkout(id, durationSeconds: durationSeconds);
    } catch (e) {
      return handleNetworkError(e);
    }
  }
}

