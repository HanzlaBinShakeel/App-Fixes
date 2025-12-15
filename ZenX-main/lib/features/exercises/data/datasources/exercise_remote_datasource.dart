import '../../../../core/data/datasource.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/exercise.dart';

/// Remote data source interface for exercises
abstract class ExerciseRemoteDataSource implements DataSource {
  /// Get a single exercise by ID
  AsyncResult<Exercise> getExercise(String id);

  /// Get all exercises with optional filters
  AsyncResult<List<Exercise>> getExercises({
    int? limit,
    int? offset,
    String? category,
    String? equipment,
    String? muscleGroup,
  });

  /// Search exercises by term
  AsyncResult<List<Exercise>> searchExercises(String searchTerm, {int? limit});

  /// Get exercises by category
  AsyncResult<List<Exercise>> getExercisesByCategory(String category);

  /// Create a new exercise
  AsyncResult<Exercise> createExercise({
    required String name,
    String? description,
    required String category,
    required String primaryMuscleGroup,
    List<String>? secondaryMuscleGroups,
    required String equipmentRequired,
    String? exerciseType,
    String? imageUrl,
    String? videoUrl,
  });

  /// Update an exercise
  AsyncResult<Exercise> updateExercise(String id, {
    String? name,
    String? description,
    String? category,
    String? primaryMuscleGroup,
    List<String>? secondaryMuscleGroups,
    String? equipmentRequired,
    String? exerciseType,
    String? imageUrl,
    String? videoUrl,
  });

  /// Delete an exercise
  AsyncVoidResult deleteExercise(String id);
}

