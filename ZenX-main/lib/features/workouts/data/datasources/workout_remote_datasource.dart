import '../../../../core/data/datasource.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/workout.dart';

/// Remote data source interface for workouts
abstract class WorkoutRemoteDataSource implements DataSource {
  /// Get a single workout by ID
  AsyncResult<Workout> getWorkout(String id);

  /// Get all workouts for the current user
  AsyncResult<List<Workout>> getWorkouts({int? limit, int? offset});

  /// Get workout history
  AsyncResult<List<Workout>> getWorkoutHistory({
    int? limit,
    int? offset,
    DateTime? startDate,
    DateTime? endDate,
  });

  /// Create a new workout
  AsyncResult<Workout> createWorkout({
    required String name,
    String? notes,
    String? visibility,
    String? imageUrl,
    String? videoUrl,
    List<Map<String, dynamic>>? workoutExercises,
  });

  /// Update a workout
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
  });

  /// Delete a workout
  AsyncVoidResult deleteWorkout(String id);

  /// Start a workout
  AsyncResult<Workout> startWorkout(String id);

  /// Complete a workout
  AsyncResult<Workout> completeWorkout(String id, {int? durationSeconds});
}

