// Complete exercise remote datasource - add createExercise method
// Add this method to exercise_remote_datasource.dart

Future<Result<Exercise>> createExercise({
  required String name,
  String? description,
  String? category,
  String? primaryMuscleGroup,
  List<String>? secondaryMuscleGroups,
  String? equipmentRequired,
  String? difficultyLevel,
  String? imageUrl,
}) async {
  try {
    final result = await _client.mutate(
      MutationOptions(
        document: gql(GraphQLQueries.createExercise),
        variables: {
          'input': {
            'name': name,
            'description': description,
            'category': category,
            'primaryMuscleGroup': primaryMuscleGroup,
            'secondaryMuscleGroups': secondaryMuscleGroups,
            'equipmentRequired': equipmentRequired,
            'difficultyLevel': difficultyLevel,
            'imageUrl': imageUrl,
          },
        },
      ),
    );

    if (result.hasException) {
      return Result.failure(
        ServerFailure(
          message: result.exception?.graphqlErrors.first.message ?? 'Failed to create exercise',
        ),
      );
    }

    final data = result.data?['createExercise'] as Map<String, dynamic>?;
    if (data == null) {
      return Result.failure(ServerFailure(message: 'No data returned'));
    }

    final exercise = Exercise.fromGraphql(data);
    return Result.success(exercise);
  } catch (e) {
    return Result.failure(ServerFailure(message: e.toString()));
  }
}


