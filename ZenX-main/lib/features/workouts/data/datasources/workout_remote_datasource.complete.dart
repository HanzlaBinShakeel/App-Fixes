// Complete workout remote datasource - add createWorkoutTemplate method
// Add this method to workout_remote_datasource.dart

Future<Result<WorkoutTemplate>> createWorkoutTemplate({
  required String name,
  required List<WorkoutTemplateExerciseInput> exercises,
}) async {
  try {
    final result = await _client.mutate(
      MutationOptions(
        document: gql(GraphQLQueries.createWorkoutTemplate),
        variables: {
          'input': {
            'name': name,
            'exercises': exercises.map((e) => {
              'exerciseId': e.exerciseId,
              'order': e.order,
            }).toList(),
          },
        },
      ),
    );

    if (result.hasException) {
      return Result.failure(
        ServerFailure(
          message: result.exception?.graphqlErrors.first.message ?? 'Failed to create template',
        ),
      );
    }

    final data = result.data?['createWorkoutTemplate'] as Map<String, dynamic>?;
    if (data == null) {
      return Result.failure(ServerFailure(message: 'No data returned'));
    }

    // Parse and return template
    return Result.success(/* Parse template from data */);
  } catch (e) {
    return Result.failure(ServerFailure(message: e.toString()));
  }
}


