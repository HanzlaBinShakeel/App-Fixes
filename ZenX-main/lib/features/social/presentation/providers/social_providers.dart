import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../../../../core/network/graphql_client.dart';
import '../../../../core/network/graphql_queries.dart';

/// Provider for creating workout post
final createWorkoutPostProvider = FutureProvider.family.autoDispose<Map<String, dynamic>, Map<String, dynamic>>((ref, params) async {
  try {
    final client = ref.read(graphqlClientProvider);
    final result = await client.mutate(
      MutationOptions(
        document: gql(GraphQLQueries.createWorkoutPost),
        variables: {
          'workoutId': params['workoutId'],
          'caption': params['caption'],
          'imageUrl': params['imageUrl'],
        },
      ),
    );

    if (result.hasException) {
      throw result.exception!;
    }

    final data = result.data?['createWorkoutPost'] as Map<String, dynamic>? ?? {};
    
    // Invalidate feeds to refresh
    // ref.invalidate(homeFeedProvider);
    // ref.invalidate(discoverFeedProvider);
    
    return data;
  } catch (e) {
    throw Exception('Failed to create workout post: $e');
  }
});

