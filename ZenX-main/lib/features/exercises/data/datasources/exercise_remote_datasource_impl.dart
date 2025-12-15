import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/graphql_client.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/typedefs.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/exercise.dart';
import '../models/exercise_model.dart';
import 'exercise_remote_datasource.dart';

/// GraphQL queries and mutations for exercises
class ExerciseQueries {
  static const String getExercise = '''
    query GetExercise(\$id: ID!) {
      getExercise(id: \$id) {
        id
        name
        description
        category
        primaryMuscleGroup
        secondaryMuscleGroups
        equipmentRequired
        exerciseType
        imageUrl
        videoUrl
        isCustom
        createdBy
        createdAt
        updatedAt
      }
    }
  ''';

  static const String getExercises = '''
    query GetExercises(\$limit: Int, \$offset: Int, \$category: String, \$equipment: String, \$muscleGroup: String) {
      getExercises(limit: \$limit, offset: \$offset, category: \$category, equipment: \$equipment, muscleGroup: \$muscleGroup) {
        id
        name
        description
        category
        primaryMuscleGroup
        secondaryMuscleGroups
        equipmentRequired
        exerciseType
        imageUrl
        videoUrl
        isCustom
        createdBy
        createdAt
        updatedAt
      }
    }
  ''';

  static const String searchExercises = '''
    query SearchExercises(\$searchTerm: String!, \$limit: Int) {
      searchExercises(searchTerm: \$searchTerm, limit: \$limit) {
        id
        name
        description
        category
        primaryMuscleGroup
        secondaryMuscleGroups
        equipmentRequired
        exerciseType
        imageUrl
        videoUrl
        isCustom
        createdBy
        createdAt
        updatedAt
      }
    }
  ''';

  static const String getExercisesByCategory = '''
    query GetExercisesByCategory(\$category: String!) {
      getExercisesByCategory(category: \$category) {
        id
        name
        description
        category
        primaryMuscleGroup
        secondaryMuscleGroups
        equipmentRequired
        exerciseType
        imageUrl
        videoUrl
        isCustom
        createdBy
        createdAt
        updatedAt
      }
    }
  ''';

  static const String createExercise = '''
    mutation CreateExercise(\$input: CreateExerciseInput!) {
      createExercise(input: \$input) {
        id
        name
        description
        category
        primaryMuscleGroup
        secondaryMuscleGroups
        equipmentRequired
        exerciseType
        imageUrl
        videoUrl
        isCustom
        createdBy
        createdAt
        updatedAt
      }
    }
  ''';

  static const String updateExercise = '''
    mutation UpdateExercise(\$id: ID!, \$input: UpdateExerciseInput!) {
      updateExercise(id: \$id, input: \$input) {
        id
        name
        description
        category
        primaryMuscleGroup
        secondaryMuscleGroups
        equipmentRequired
        exerciseType
        imageUrl
        videoUrl
        isCustom
        createdBy
        createdAt
        updatedAt
      }
    }
  ''';

  static const String deleteExercise = '''
    mutation DeleteExercise(\$id: ID!) {
      deleteExercise(id: \$id)
    }
  ''';
}

/// Implementation of remote exercise data source
class ExerciseRemoteDataSourceImpl implements ExerciseRemoteDataSource {
  final GraphQLClient _client;

  ExerciseRemoteDataSourceImpl({
    GraphQLClient? client,
    WidgetRef? ref,
  }) : _client = client ?? (ref != null ? ref.read(graphqlClientProvider) : throw ArgumentError('Either client or ref must be provided'));

  @override
  AsyncResult<Exercise> getExercise(String id) async {
    try {
      final result = await _client.query(
        QueryOptions(
          document: gql(ExerciseQueries.getExercise),
          variables: {'id': id},
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Failed to fetch exercise';
        return Result.failure(Failure.network(message: errorMessage));
      }

      final data = result.data?['getExercise'];
      if (data == null) {
        return const Result.failure(
          Failure.network(message: 'Exercise not found'),
        );
      }

      final exerciseModel = ExerciseModel.fromGraphQLResponse(data);
      return Result.success(exerciseModel.toEntity());
    } catch (e) {
      return Result.failure(
        Failure.network(message: 'Failed to fetch exercise: ${e.toString()}'),
      );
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
      final variables = <String, dynamic>{};
      if (limit != null) variables['limit'] = limit;
      if (offset != null) variables['offset'] = offset;
      if (category != null) variables['category'] = category;
      if (equipment != null) variables['equipment'] = equipment;
      if (muscleGroup != null) variables['muscleGroup'] = muscleGroup;

      final result = await _client.query(
        QueryOptions(
          document: gql(ExerciseQueries.getExercises),
          variables: variables,
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Failed to fetch exercises';
        return Result.failure(Failure.network(message: errorMessage));
      }

      final data = result.data?['getExercises'] as List<dynamic>?;
      if (data == null) {
        return const Result.success([]);
      }

      final exercises = data
          .map((e) => ExerciseModel.fromGraphQLResponse(e as Map<String, dynamic>).toEntity())
          .toList();

      return Result.success(exercises);
    } catch (e) {
      return Result.failure(
        Failure.network(message: 'Failed to fetch exercises: ${e.toString()}'),
      );
    }
  }

  @override
  AsyncResult<List<Exercise>> searchExercises(String searchTerm, {int? limit}) async {
    try {
      final result = await _client.query(
        QueryOptions(
          document: gql(ExerciseQueries.searchExercises),
          variables: {
            'searchTerm': searchTerm,
            if (limit != null) 'limit': limit,
          },
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Failed to search exercises';
        return Result.failure(Failure.network(message: errorMessage));
      }

      final data = result.data?['searchExercises'] as List<dynamic>?;
      if (data == null) {
        return const Result.success([]);
      }

      final exercises = data
          .map((e) => ExerciseModel.fromGraphQLResponse(e as Map<String, dynamic>).toEntity())
          .toList();

      return Result.success(exercises);
    } catch (e) {
      return Result.failure(
        Failure.network(message: 'Failed to search exercises: ${e.toString()}'),
      );
    }
  }

  @override
  AsyncResult<List<Exercise>> getExercisesByCategory(String category) async {
    try {
      final result = await _client.query(
        QueryOptions(
          document: gql(ExerciseQueries.getExercisesByCategory),
          variables: {'category': category},
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Failed to fetch exercises by category';
        return Result.failure(Failure.network(message: errorMessage));
      }

      final data = result.data?['getExercisesByCategory'] as List<dynamic>?;
      if (data == null) {
        return const Result.success([]);
      }

      final exercises = data
          .map((e) => ExerciseModel.fromGraphQLResponse(e as Map<String, dynamic>).toEntity())
          .toList();

      return Result.success(exercises);
    } catch (e) {
      return Result.failure(
        Failure.network(message: 'Failed to fetch exercises by category: ${e.toString()}'),
      );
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
      final input = <String, dynamic>{
        'name': name,
        'category': category,
        'primaryMuscleGroup': primaryMuscleGroup,
        'equipmentRequired': equipmentRequired,
      };

      if (description != null) input['description'] = description;
      if (secondaryMuscleGroups != null) input['secondaryMuscleGroups'] = secondaryMuscleGroups;
      if (exerciseType != null) input['exerciseType'] = exerciseType;
      if (imageUrl != null) input['imageUrl'] = imageUrl;
      if (videoUrl != null) input['videoUrl'] = videoUrl;

      final result = await _client.mutate(
        MutationOptions(
          document: gql(ExerciseQueries.createExercise),
          variables: {'input': input},
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Failed to create exercise';
        return Result.failure(Failure.network(message: errorMessage));
      }

      final data = result.data?['createExercise'];
      if (data == null) {
        return const Result.failure(
          Failure.network(message: 'Invalid response from server'),
        );
      }

      final exerciseModel = ExerciseModel.fromGraphQLResponse(data);
      return Result.success(exerciseModel.toEntity());
    } catch (e) {
      return Result.failure(
        Failure.network(message: 'Failed to create exercise: ${e.toString()}'),
      );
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
      final input = <String, dynamic>{};
      if (name != null) input['name'] = name;
      if (description != null) input['description'] = description;
      if (category != null) input['category'] = category;
      if (primaryMuscleGroup != null) input['primaryMuscleGroup'] = primaryMuscleGroup;
      if (secondaryMuscleGroups != null) input['secondaryMuscleGroups'] = secondaryMuscleGroups;
      if (equipmentRequired != null) input['equipmentRequired'] = equipmentRequired;
      if (exerciseType != null) input['exerciseType'] = exerciseType;
      if (imageUrl != null) input['imageUrl'] = imageUrl;
      if (videoUrl != null) input['videoUrl'] = videoUrl;

      final result = await _client.mutate(
        MutationOptions(
          document: gql(ExerciseQueries.updateExercise),
          variables: {'id': id, 'input': input},
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Failed to update exercise';
        return Result.failure(Failure.network(message: errorMessage));
      }

      final data = result.data?['updateExercise'];
      if (data == null) {
        return const Result.failure(
          Failure.network(message: 'Invalid response from server'),
        );
      }

      final exerciseModel = ExerciseModel.fromGraphQLResponse(data);
      return Result.success(exerciseModel.toEntity());
    } catch (e) {
      return Result.failure(
        Failure.network(message: 'Failed to update exercise: ${e.toString()}'),
      );
    }
  }

  @override
  AsyncVoidResult deleteExercise(String id) async {
    try {
      final result = await _client.mutate(
        MutationOptions(
          document: gql(ExerciseQueries.deleteExercise),
          variables: {'id': id},
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Failed to delete exercise';
        return Result.failure(Failure.network(message: errorMessage));
      }

      final success = result.data?['deleteExercise'] as bool? ?? false;
      if (!success) {
        return const Result.failure(
          Failure.network(message: 'Failed to delete exercise'),
        );
      }

      return const Result.success(null);
    } catch (e) {
      return Result.failure(
        Failure.network(message: 'Failed to delete exercise: ${e.toString()}'),
      );
    }
  }
}

