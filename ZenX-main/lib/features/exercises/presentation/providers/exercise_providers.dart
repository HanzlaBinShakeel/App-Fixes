import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/graphql_client.dart';
import '../../data/datasources/exercise_remote_datasource_impl.dart';
import '../../data/repositories/exercise_repository_impl.dart';
import '../../domain/repositories/exercise_repository.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../../../../core/network/graphql_queries.dart';

/// Exercise remote data source provider
final exerciseRemoteDataSourceProvider = Provider<ExerciseRemoteDataSourceImpl>((ref) {
  final client = ref.watch(graphqlClientProvider);
  return ExerciseRemoteDataSourceImpl(client: client);
});

/// Exercise repository provider
final exerciseRepositoryProvider = Provider<ExerciseRepository>((ref) {
  final remoteDataSource = ref.watch(exerciseRemoteDataSourceProvider);
  return ExerciseRepositoryImpl(
    remoteDataSource: remoteDataSource,
  );
});

/// Provider for fetching all exercises
final exercisesProvider = FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final repository = ref.read(exerciseRepositoryProvider);
  final result = await repository.getExercises();
  return result.when(
    success: (exercises) => exercises,
    failure: (failure) => throw Exception(failure.message ?? 'Failed to load exercises'),
  );
});

/// Provider for fetching a single exercise by ID
final exerciseProvider = FutureProvider.family.autoDispose<dynamic, String>((ref, exerciseId) async {
  final repository = ref.read(exerciseRepositoryProvider);
  final result = await repository.getExercise(exerciseId);
  return result.when(
    success: (exercise) => exercise,
    failure: (failure) => throw Exception(failure.message ?? 'Failed to load exercise'),
  );
});

/// Provider for creating an exercise
final createExerciseProvider = FutureProvider.family.autoDispose<Map<String, dynamic>, Map<String, dynamic>>((ref, input) async {
  try {
    final client = ref.read(graphqlClientProvider);
    final result = await client.mutate(
      MutationOptions(
        document: gql(GraphQLQueries.createExercise),
        variables: {'input': input},
      ),
    );

    if (result.hasException) {
      throw result.exception!;
    }

    final data = result.data?['createExercise'] as Map<String, dynamic>? ?? {};
    
    // Invalidate exercises list
    ref.invalidate(exercisesProvider);
    
    return data;
  } catch (e) {
    throw Exception('Failed to create exercise: $e');
  }
});
