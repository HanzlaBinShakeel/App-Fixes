import '../../../../core/data/repositories/base_repository.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/exercise.dart';
import '../../domain/repositories/exercise_repository.dart';
import '../datasources/exercise_remote_datasource.dart';

/// Exercise repository implementation
class ExerciseRepositoryImpl extends BaseRepository implements ExerciseRepository {
  final ExerciseRemoteDataSource remoteDataSource;

  ExerciseRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  AsyncResult<Exercise> getExercise(String id) async {
    try {
      return await remoteDataSource.getExercise(id);
    } catch (e) {
      return handleNetworkError(e);
    }
  }

  @override
  AsyncResult<List<Exercise>> getExercises({
    int? limit,
    int? offset,
    String? category,
    String? equipment,
    String? muscleGroup,
  }) async {
    try {
      return await remoteDataSource.getExercises(
        limit: limit,
        offset: offset,
        category: category,
        equipment: equipment,
        muscleGroup: muscleGroup,
      );
    } catch (e) {
      return handleNetworkError(e);
    }
  }

  @override
  AsyncResult<List<Exercise>> searchExercises(String searchTerm, {int? limit}) async {
    try {
      return await remoteDataSource.searchExercises(searchTerm, limit: limit);
    } catch (e) {
      return handleNetworkError(e);
    }
  }

  @override
  AsyncResult<List<Exercise>> getExercisesByCategory(String category) async {
    try {
      return await remoteDataSource.getExercisesByCategory(category);
    } catch (e) {
      return handleNetworkError(e);
    }
  }

  @override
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
  }) async {
    try {
      return await remoteDataSource.createExercise(
        name: name,
        description: description,
        category: category,
        primaryMuscleGroup: primaryMuscleGroup,
        secondaryMuscleGroups: secondaryMuscleGroups,
        equipmentRequired: equipmentRequired,
        exerciseType: exerciseType,
        imageUrl: imageUrl,
        videoUrl: videoUrl,
      );
    } catch (e) {
      return handleNetworkError(e);
    }
  }

  @override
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
  }) async {
    try {
      return await remoteDataSource.updateExercise(
        id,
        name: name,
        description: description,
        category: category,
        primaryMuscleGroup: primaryMuscleGroup,
        secondaryMuscleGroups: secondaryMuscleGroups,
        equipmentRequired: equipmentRequired,
        exerciseType: exerciseType,
        imageUrl: imageUrl,
        videoUrl: videoUrl,
      );
    } catch (e) {
      return handleNetworkError(e);
    }
  }

  @override
  AsyncVoidResult deleteExercise(String id) async {
    try {
      return await remoteDataSource.deleteExercise(id);
    } catch (e) {
      return handleNetworkError(e);
    }
  }
}

