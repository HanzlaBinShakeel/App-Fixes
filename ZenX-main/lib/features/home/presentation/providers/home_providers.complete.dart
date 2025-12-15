// Complete home providers - add createWorkoutPost provider
// Add this provider to home_providers.dart

/// Provider for creating a workout post (sharing workout to feed)
final createWorkoutPostProvider = FutureProvider.family.autoDispose<WorkoutPost, Map<String, String?>>((ref, params) async {
  try {
    final client = ref.watch(graphqlClientProvider);
    final result = await client.mutate(
      MutationOptions(
        document: gql(GraphQLQueries.createWorkoutPost),
        variables: {
          'workoutId': params['workoutId']!,
          'caption': params['caption'],
          'imageUrl': params['imageUrl'],
        },
      ),
    );

    if (result.hasException) {
      throw result.exception!;
    }

    final data = result.data?['createWorkoutPost'] as Map<String, dynamic>? ?? {};
    final post = _parseWorkoutPost(data);
    
    // Invalidate feeds to refresh
    ref.invalidate(homeFeedProvider);
    ref.invalidate(discoverFeedProvider);
    
    return post;
  } catch (e) {
    throw e;
  }
});


