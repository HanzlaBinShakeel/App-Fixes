import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/graphql_client.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/typedefs.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/workout.dart';
import '../models/workout_model.dart';
import 'workout_remote_datasource.dart';

/// GraphQL queries and mutations for workouts
class WorkoutQueries {
  static const String getWorkout = '''
    query GetWorkout(\$id: ID!) {
      getWorkout(id: \$id) {
        id
        userId
        name
        notes
        startedAt
        completedAt
        duration
        visibility
        imageUrl
        videoUrl
        isTemplate
        templateName
        createdAt
        updatedAt
        workoutExercises {
          id
          workoutId
          exerciseId
          order
          targetSets
          targetReps
          targetWeight
          restSeconds
          notes
          createdAt
          updatedAt
          exercise {
            id
            name
            description
            category
            primaryMuscleGroup
            equipmentRequired
          }
          sets {
            id
            workoutExerciseId
            setNumber
            weight
            reps
            duration
            distance
            rpe
            isWarmup
            notes
            createdAt
            updatedAt
          }
        }
      }
    }
  ''';

  static const String getWorkouts = '''
    query GetWorkouts(\$limit: Int, \$offset: Int) {
      getWorkouts(limit: \$limit, offset: \$offset) {
        id
        userId
        name
        notes
        startedAt
        completedAt
        duration
        visibility
        imageUrl
        videoUrl
        isTemplate
        templateName
        createdAt
        updatedAt
        workoutExercises {
          id
          workoutId
          exerciseId
          order
          targetSets
          targetReps
          targetWeight
          restSeconds
          notes
          createdAt
          updatedAt
          exercise {
            id
            name
          }
          sets {
            id
            workoutExerciseId
            setNumber
            weight
            reps
            duration
            rpe
            isWarmup
            notes
            createdAt
            updatedAt
          }
        }
      }
    }
  ''';

  static const String getWorkoutHistory = '''
    query GetWorkoutHistory(\$limit: Int, \$offset: Int, \$startDate: DateTime, \$endDate: DateTime) {
      getWorkoutHistory(limit: \$limit, offset: \$offset, startDate: \$startDate, endDate: \$endDate) {
        id
        userId
        name
        notes
        startedAt
        completedAt
        duration
        visibility
        imageUrl
        videoUrl
        isTemplate
        templateName
        createdAt
        updatedAt
        workoutExercises {
          id
          workoutId
          exerciseId
          order
          targetSets
          targetReps
          targetWeight
          restSeconds
          notes
          createdAt
          updatedAt
          exercise {
            id
            name
          }
          sets {
            id
            workoutExerciseId
            setNumber
            weight
            reps
            duration
            rpe
            isWarmup
            notes
            createdAt
            updatedAt
          }
        }
      }
    }
  ''';

  static const String createWorkout = '''
    mutation CreateWorkout(\$input: CreateWorkoutInput!) {
      createWorkout(input: \$input) {
        id
        userId
        name
        notes
        startedAt
        completedAt
        duration
        visibility
        imageUrl
        videoUrl
        isTemplate
        templateName
        createdAt
        updatedAt
        workoutExercises {
          id
          workoutId
          exerciseId
          order
          targetSets
          targetReps
          targetWeight
          restSeconds
          notes
          createdAt
          updatedAt
          exercise {
            id
            name
          }
          sets {
            id
            workoutExerciseId
            setNumber
            weight
            reps
            duration
            rpe
            isWarmup
            notes
            createdAt
            updatedAt
          }
        }
      }
    }
  ''';

  static const String updateWorkout = '''
    mutation UpdateWorkout(\$id: ID!, \$input: UpdateWorkoutInput!) {
      updateWorkout(id: \$id, input: \$input) {
        id
        userId
        name
        notes
        startedAt
        completedAt
        duration
        visibility
        imageUrl
        videoUrl
        isTemplate
        templateName
        createdAt
        updatedAt
        workoutExercises {
          id
          workoutId
          exerciseId
          order
          targetSets
          targetReps
          targetWeight
          restSeconds
          notes
          createdAt
          updatedAt
          exercise {
            id
            name
          }
          sets {
            id
            workoutExerciseId
            setNumber
            weight
            reps
            duration
            rpe
            isWarmup
            notes
            createdAt
            updatedAt
          }
        }
      }
    }
  ''';

  static const String deleteWorkout = '''
    mutation DeleteWorkout(\$id: ID!) {
      deleteWorkout(id: \$id)
    }
  ''';

  static const String startWorkout = '''
    mutation StartWorkout(\$id: ID!) {
      startWorkout(id: \$id) {
        id
        userId
        name
        notes
        startedAt
        completedAt
        duration
        visibility
        imageUrl
        videoUrl
        isTemplate
        templateName
        createdAt
        updatedAt
      }
    }
  ''';

  static const String completeWorkout = '''
    mutation CompleteWorkout(\$id: ID!, \$duration: Int) {
      completeWorkout(id: \$id, duration: \$duration) {
        id
        userId
        name
        notes
        startedAt
        completedAt
        duration
        visibility
        imageUrl
        videoUrl
        isTemplate
        templateName
        createdAt
        updatedAt
        workoutExercises {
          id
          workoutId
          exerciseId
          order
          targetSets
          targetReps
          targetWeight
          restSeconds
          notes
          createdAt
          updatedAt
          exercise {
            id
            name
          }
          sets {
            id
            workoutExerciseId
            setNumber
            weight
            reps
            duration
            rpe
            isWarmup
            notes
            createdAt
            updatedAt
          }
        }
      }
    }
  ''';
}

/// Implementation of remote workout data source
class WorkoutRemoteDataSourceImpl implements WorkoutRemoteDataSource {
  final GraphQLClient _client;

  WorkoutRemoteDataSourceImpl({
    GraphQLClient? client,
    WidgetRef? ref,
  }) : _client = client ?? (ref != null ? ref.read(graphqlClientProvider) : throw ArgumentError('Either client or ref must be provided'));

  @override
  AsyncResult<Workout> getWorkout(String id) async {
    try {
      final result = await _client.query(
        QueryOptions(
          document: gql(WorkoutQueries.getWorkout),
          variables: {'id': id},
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Failed to fetch workout';
        return Result.failure(Failure.network(message: errorMessage));
      }

      final data = result.data?['getWorkout'];
      if (data == null) {
        return const Result.failure(
          Failure.network(message: 'Workout not found'),
        );
      }

      final workoutModel = WorkoutModel.fromGraphQLResponse(data);
      return Result.success(workoutModel.toEntity());
    } catch (e) {
      return Result.failure(
        Failure.network(message: 'Failed to fetch workout: ${e.toString()}'),
      );
    }
  }

  @override
  AsyncResult<List<Workout>> getWorkouts({int? limit, int? offset}) async {
    try {
      final variables = <String, dynamic>{};
      if (limit != null) variables['limit'] = limit;
      if (offset != null) variables['offset'] = offset;

      final result = await _client.query(
        QueryOptions(
          document: gql(WorkoutQueries.getWorkouts),
          variables: variables,
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Failed to fetch workouts';
        return Result.failure(Failure.network(message: errorMessage));
      }

      final data = result.data?['getWorkouts'] as List<dynamic>?;
      if (data == null) {
        return const Result.success([]);
      }

      final workouts = data
          .map((e) => WorkoutModel.fromGraphQLResponse(e as Map<String, dynamic>).toEntity())
          .toList();

      return Result.success(workouts);
    } catch (e) {
      return Result.failure(
        Failure.network(message: 'Failed to fetch workouts: ${e.toString()}'),
      );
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
      final variables = <String, dynamic>{};
      if (limit != null) variables['limit'] = limit;
      if (offset != null) variables['offset'] = offset;
      if (startDate != null) variables['startDate'] = startDate.toIso8601String();
      if (endDate != null) variables['endDate'] = endDate.toIso8601String();

      final result = await _client.query(
        QueryOptions(
          document: gql(WorkoutQueries.getWorkoutHistory),
          variables: variables,
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Failed to fetch workout history';
        return Result.failure(Failure.network(message: errorMessage));
      }

      final data = result.data?['getWorkoutHistory'] as List<dynamic>?;
      if (data == null) {
        return const Result.success([]);
      }

      final workouts = data
          .map((e) => WorkoutModel.fromGraphQLResponse(e as Map<String, dynamic>).toEntity())
          .toList();

      return Result.success(workouts);
    } catch (e) {
      return Result.failure(
        Failure.network(message: 'Failed to fetch workout history: ${e.toString()}'),
      );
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
      final input = <String, dynamic>{
        'name': name,
      };

      if (notes != null) input['notes'] = notes;
      if (visibility != null) input['visibility'] = visibility;
      if (imageUrl != null) input['imageUrl'] = imageUrl;
      if (videoUrl != null) input['videoUrl'] = videoUrl;
      if (workoutExercises != null) input['exercises'] = workoutExercises;

      final result = await _client.mutate(
        MutationOptions(
          document: gql(WorkoutQueries.createWorkout),
          variables: {'input': input},
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Failed to create workout';
        return Result.failure(Failure.network(message: errorMessage));
      }

      final data = result.data?['createWorkout'];
      if (data == null) {
        return const Result.failure(
          Failure.network(message: 'Invalid response from server'),
        );
      }

      final workoutModel = WorkoutModel.fromGraphQLResponse(data);
      return Result.success(workoutModel.toEntity());
    } catch (e) {
      return Result.failure(
        Failure.network(message: 'Failed to create workout: ${e.toString()}'),
      );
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
      final input = <String, dynamic>{};
      if (name != null) input['name'] = name;
      if (notes != null) input['notes'] = notes;
      if (visibility != null) input['visibility'] = visibility;
      if (imageUrl != null) input['imageUrl'] = imageUrl;
      if (videoUrl != null) input['videoUrl'] = videoUrl;
      if (startedAt != null) input['startedAt'] = startedAt.toIso8601String();
      if (completedAt != null) input['completedAt'] = completedAt.toIso8601String();
      if (workoutExercises != null) input['exercises'] = workoutExercises;

      final result = await _client.mutate(
        MutationOptions(
          document: gql(WorkoutQueries.updateWorkout),
          variables: {'id': id, 'input': input},
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Failed to update workout';
        return Result.failure(Failure.network(message: errorMessage));
      }

      final data = result.data?['updateWorkout'];
      if (data == null) {
        return const Result.failure(
          Failure.network(message: 'Invalid response from server'),
        );
      }

      final workoutModel = WorkoutModel.fromGraphQLResponse(data);
      return Result.success(workoutModel.toEntity());
    } catch (e) {
      return Result.failure(
        Failure.network(message: 'Failed to update workout: ${e.toString()}'),
      );
    }
  }

  @override
  AsyncVoidResult deleteWorkout(String id) async {
    try {
      final result = await _client.mutate(
        MutationOptions(
          document: gql(WorkoutQueries.deleteWorkout),
          variables: {'id': id},
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Failed to delete workout';
        return Result.failure(Failure.network(message: errorMessage));
      }

      final success = result.data?['deleteWorkout'] as bool? ?? false;
      if (!success) {
        return const Result.failure(
          Failure.network(message: 'Failed to delete workout'),
        );
      }

      return const Result.success(null);
    } catch (e) {
      return Result.failure(
        Failure.network(message: 'Failed to delete workout: ${e.toString()}'),
      );
    }
  }

  @override
  AsyncResult<Workout> startWorkout(String id) async {
    try {
      final result = await _client.mutate(
        MutationOptions(
          document: gql(WorkoutQueries.startWorkout),
          variables: {'id': id},
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Failed to start workout';
        return Result.failure(Failure.network(message: errorMessage));
      }

      final data = result.data?['startWorkout'];
      if (data == null) {
        return const Result.failure(
          Failure.network(message: 'Invalid response from server'),
        );
      }

      final workoutModel = WorkoutModel.fromGraphQLResponse(data);
      return Result.success(workoutModel.toEntity());
    } catch (e) {
      return Result.failure(
        Failure.network(message: 'Failed to start workout: ${e.toString()}'),
      );
    }
  }

  @override
  AsyncResult<Workout> completeWorkout(String id, {int? durationSeconds}) async {
    try {
      final variables = <String, dynamic>{'id': id};
      if (durationSeconds != null) variables['duration'] = durationSeconds;

      final result = await _client.mutate(
        MutationOptions(
          document: gql(WorkoutQueries.completeWorkout),
          variables: variables,
        ),
      );

      if (result.hasException) {
        final errorMessage = result.exception?.graphqlErrors.isNotEmpty == true
            ? result.exception!.graphqlErrors.first.message
            : 'Failed to complete workout';
        return Result.failure(Failure.network(message: errorMessage));
      }

      final data = result.data?['completeWorkout'];
      if (data == null) {
        return const Result.failure(
          Failure.network(message: 'Invalid response from server'),
        );
      }

      final workoutModel = WorkoutModel.fromGraphQLResponse(data);
      return Result.success(workoutModel.toEntity());
    } catch (e) {
      return Result.failure(
        Failure.network(message: 'Failed to complete workout: ${e.toString()}'),
      );
    }
  }
}

