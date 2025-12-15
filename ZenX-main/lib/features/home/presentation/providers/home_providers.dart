import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../../../../core/services/realtime_service.dart';
import '../../../../core/network/graphql_client.dart';
import '../../../../core/network/graphql_queries.dart';
import '../../domain/entities/workout_post.dart';
import '../../domain/entities/suggested_athlete.dart';
import '../../domain/entities/post_comment.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../workouts/domain/entities/workout.dart';
import '../../../workouts/domain/entities/workout_exercise.dart';

/// Provider for home feed posts with real-time updates
final homeFeedProvider = StreamProvider.autoDispose<List<WorkoutPost>>((ref) {
  final realtimeService = ref.watch(realtimeServiceProvider);
  final client = ref.watch(graphqlClientProvider);
  final controller = StreamController<List<WorkoutPost>>.broadcast();

  // Initial load
  _loadHomeFeed(client, controller);

  // Subscribe to real-time updates
  final updateStream = realtimeService.subscribeToFeedUpdates();
  updateStream.listen((update) {
    // Refresh feed on update
    _loadHomeFeed(client, controller);
  });

  ref.onDispose(() {
    controller.close();
  });

  return controller.stream;
});

Future<void> _loadHomeFeed(GraphQLClient client, StreamController<List<WorkoutPost>> controller) async {
  try {
    final result = await client.query(
      QueryOptions(
        document: gql(GraphQLQueries.getHomeFeed),
        variables: {'limit': 20},
        fetchPolicy: FetchPolicy.networkOnly,
      ),
    );

    if (result.hasException) {
      controller.addError(result.exception!);
      return;
    }

    final data = result.data?['homeFeed']?['posts'] as List<dynamic>? ?? [];
    final posts = data.map((e) => _parseWorkoutPost(e as Map<String, dynamic>)).toList();
    controller.add(posts);
  } catch (e) {
    controller.addError(e);
  }
}

/// Provider for discover feed posts with real-time updates
final discoverFeedProvider = StreamProvider.autoDispose<List<WorkoutPost>>((ref) {
  final realtimeService = ref.watch(realtimeServiceProvider);
  final client = ref.watch(graphqlClientProvider);
  final controller = StreamController<List<WorkoutPost>>.broadcast();

  // Initial load
  _loadDiscoverFeed(client, controller);

  // Subscribe to real-time updates
  final updateStream = realtimeService.subscribeToFeedUpdates();
  updateStream.listen((update) {
    // Refresh feed on update
    _loadDiscoverFeed(client, controller);
  });

  ref.onDispose(() {
    controller.close();
  });

  return controller.stream;
});

Future<void> _loadDiscoverFeed(GraphQLClient client, StreamController<List<WorkoutPost>> controller) async {
  try {
    final result = await client.query(
      QueryOptions(
        document: gql(GraphQLQueries.getDiscoverFeed),
        variables: {'limit': 20},
        fetchPolicy: FetchPolicy.networkOnly,
      ),
    );

    if (result.hasException) {
      controller.addError(result.exception!);
      return;
    }

    final data = result.data?['discoverFeed']?['posts'] as List<dynamic>? ?? [];
    final posts = data.map((e) => _parseWorkoutPost(e as Map<String, dynamic>)).toList();
    controller.add(posts);
  } catch (e) {
    controller.addError(e);
  }
}

/// Provider for suggested athletes
final suggestedAthletesProvider = FutureProvider.autoDispose<List<SuggestedAthlete>>((ref) async {
  try {
    final client = ref.watch(graphqlClientProvider);
    final result = await client.query(
      QueryOptions(
        document: gql(GraphQLQueries.getSuggestedAthletes),
        variables: {'limit': 10},
        fetchPolicy: FetchPolicy.networkOnly,
      ),
    );

    if (result.hasException) {
      throw result.exception!;
    }

    final data = result.data?['suggestedAthletes'] as List<dynamic>? ?? [];
    return data.map((e) => _parseSuggestedAthlete(e as Map<String, dynamic>)).toList();
  } catch (e) {
    return [];
  }
});

/// Provider for post comments with real-time updates
final postCommentsProvider = StreamProvider.family.autoDispose<List<PostComment>, String>((ref, postId) {
  final realtimeService = ref.watch(realtimeServiceProvider);
  final client = ref.watch(graphqlClientProvider);
  final controller = StreamController<List<PostComment>>.broadcast();

  // Initial load
  _loadPostComments(client, postId, controller);

  // Subscribe to real-time updates for this post
  final updateStream = realtimeService.subscribeToPostUpdates(postId);
  updateStream.listen((update) {
    if (update['type'] == 'comment_added' || update['type'] == 'comment_deleted') {
      _loadPostComments(client, postId, controller);
    }
  });

  ref.onDispose(() {
    controller.close();
  });

  return controller.stream;
});

Future<void> _loadPostComments(GraphQLClient client, String postId, StreamController<List<PostComment>> controller) async {
  try {
    final result = await client.query(
      QueryOptions(
        document: gql(GraphQLQueries.getPostComments),
        variables: {'postId': postId, 'limit': 50},
        fetchPolicy: FetchPolicy.networkOnly,
      ),
    );

    if (result.hasException) {
      controller.addError(result.exception!);
      return;
    }

    final data = result.data?['postComments']?['comments'] as List<dynamic>? ?? [];
    final comments = data.map((e) => _parsePostComment(e as Map<String, dynamic>)).toList();
    controller.add(comments);
  } catch (e) {
    controller.addError(e);
  }
}

/// Provider for liking a post (with real-time updates)
final likePostProvider = FutureProvider.family.autoDispose<Map<String, dynamic>, String>((ref, postId) async {
  try {
    final client = ref.watch(graphqlClientProvider);
    final result = await client.mutate(
      MutationOptions(
        document: gql(GraphQLQueries.likePost),
        variables: {'postId': postId},
      ),
    );

    if (result.hasException) {
      throw result.exception!;
    }

    final data = result.data?['likePost'] as Map<String, dynamic>? ?? {};
    
    // Return structured data for easy access
    final returnData = {
      'isLiked': data['isLiked'] as bool? ?? data['is_liked'] as bool? ?? false,
      'likesCount': (data['likesCount'] as num?)?.toInt() ?? (data['likes_count'] as num?)?.toInt() ?? 0,
      'postId': postId,
    };
    
    // Invalidate feed to refresh with updated like count
    ref.invalidate(homeFeedProvider);
    ref.invalidate(discoverFeedProvider);
    
    return returnData;
  } catch (e) {
    throw e;
  }
});

/// Provider for adding a comment (with real-time updates)
final addCommentProvider = FutureProvider.family.autoDispose<PostComment, Map<String, String>>((ref, params) async {
  try {
    final client = ref.watch(graphqlClientProvider);
    final result = await client.mutate(
      MutationOptions(
        document: gql(GraphQLQueries.addComment),
        variables: {'postId': params['postId']!, 'content': params['content']!},
      ),
    );

    if (result.hasException) {
      throw result.exception!;
    }

    final data = result.data?['addComment'] as Map<String, dynamic>? ?? {};
    final comment = _parsePostComment(data);
    
    // Invalidate comments to refresh
    ref.invalidate(postCommentsProvider(params['postId']!));
    
    return comment;
  } catch (e) {
    throw e;
  }
});

/// Provider for following a user
final followUserProvider = FutureProvider.family.autoDispose<bool, String>((ref, userId) async {
  try {
    final client = ref.watch(graphqlClientProvider);
    final result = await client.mutate(
      MutationOptions(
        document: gql(GraphQLQueries.followUser),
        variables: {'userId': userId},
      ),
    );

    if (result.hasException) {
      throw result.exception!;
    }

    // Invalidate suggested athletes and feed
    ref.invalidate(suggestedAthletesProvider);
    ref.invalidate(homeFeedProvider);
    
    return result.data?['followUser']?['isFollowing'] as bool? ?? false;
  } catch (e) {
    return false;
  }
});

// Helper functions to parse entities
WorkoutPost _parseWorkoutPost(Map<String, dynamic> data) {
  return WorkoutPost(
    id: data['id'] as String,
    workoutId: data['workoutId'] as String? ?? data['workout_id'] as String? ?? '',
    workout: _parseWorkout(data['workout'] as Map<String, dynamic>? ?? {}),
    author: _parseUser(data['author'] as Map<String, dynamic>? ?? {}),
    imageUrl: data['imageUrl'] as String? ?? data['image_url'] as String?,
    caption: data['caption'] as String?,
    likesCount: (data['likesCount'] as num?)?.toInt() ?? (data['likes_count'] as num?)?.toInt() ?? 0,
    commentsCount: (data['commentsCount'] as num?)?.toInt() ?? (data['comments_count'] as num?)?.toInt() ?? 0,
    isLiked: data['isLiked'] as bool? ?? data['is_liked'] as bool? ?? data['likedByViewer'] as bool? ?? false,
    likedByUserIds: (data['likedByUserIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() 
        ?? (data['liked_by_user_ids'] as List<dynamic>?)?.map((e) => e.toString()).toList()
        ?? (data['sampleLikerIDs'] as List<dynamic>?)?.map((e) => e.toString()).toList()
        ?? [],
    createdAt: data['createdAt'] != null 
        ? DateTime.parse(data['createdAt'] as String)
        : (data['created_at'] != null ? DateTime.parse(data['created_at'] as String) : DateTime.now()),
    updatedAt: data['updatedAt'] != null
        ? DateTime.parse(data['updatedAt'] as String)
        : (data['updated_at'] != null ? DateTime.parse(data['updated_at'] as String) : DateTime.now()),
  );
}

Workout _parseWorkout(Map<String, dynamic> data) {
  // Parse exercises if available
  List<WorkoutExercise>? exercises;
  if (data['exercises'] != null) {
    final exercisesData = data['exercises'] as List<dynamic>?;
    if (exercisesData != null) {
      exercises = exercisesData.map((e) {
        final exData = e as Map<String, dynamic>;
        final exerciseData = exData['exercise'] as Map<String, dynamic>?;
        final setsData = exData['sets'] as List<dynamic>?;
        return WorkoutExercise(
          id: exData['id'] as String? ?? '',
          workoutId: data['id'] as String,
          exerciseId: exData['exerciseId'] as String? ?? exData['exercise_id'] as String? ?? '',
          orderIndex: (exData['orderIndex'] as num?)?.toInt() ?? (exData['order'] as num?)?.toInt() ?? 0,
          exerciseName: exerciseData?['name'] as String?,
          setsCount: setsData?.length,
          createdAt: exData['createdAt'] != null
              ? DateTime.parse(exData['createdAt'] as String)
              : (exData['created_at'] != null ? DateTime.parse(exData['created_at'] as String) : DateTime.now()),
        );
      }).toList();
    }
  }

  // Parse workout from GraphQL response with fallback to snake_case
  return Workout(
    id: data['id'] as String,
    userId: data['userId'] as String? ?? data['user_id'] as String? ?? '',
    name: data['name'] as String?,
    notes: data['notes'] as String?,
    startedAt: data['startedAt'] != null 
        ? DateTime.parse(data['startedAt'] as String) 
        : (data['started_at'] != null ? DateTime.parse(data['started_at'] as String) : null),
    completedAt: data['completedAt'] != null 
        ? DateTime.parse(data['completedAt'] as String) 
        : (data['completed_at'] != null ? DateTime.parse(data['completed_at'] as String) : null),
    durationSeconds: (data['durationSeconds'] as num?)?.toInt() ?? (data['duration_seconds'] as num?)?.toInt(),
    totalVolumeKg: (data['totalVolumeKg'] as num?)?.toDouble() ?? (data['total_volume_kg'] as num?)?.toDouble(),
    exercises: exercises,
    createdAt: data['createdAt'] != null 
        ? DateTime.parse(data['createdAt'] as String)
        : (data['created_at'] != null ? DateTime.parse(data['created_at'] as String) : DateTime.now()),
    updatedAt: data['updatedAt'] != null
        ? DateTime.parse(data['updatedAt'] as String)
        : (data['updated_at'] != null ? DateTime.parse(data['updated_at'] as String) : DateTime.now()),
  );
}

User _parseUser(Map<String, dynamic> data) {
  return User(
    id: data['id'] as String,
    email: data['email'] as String? ?? '',
    name: data['name'] as String? ?? '',
    avatarUrl: data['avatarUrl'] as String?,
    createdAt: data['createdAt'] != null 
        ? DateTime.parse(data['createdAt'] as String)
        : DateTime.now(),
    updatedAt: data['updatedAt'] != null
        ? DateTime.parse(data['updatedAt'] as String)
        : DateTime.now(),
  );
}

SuggestedAthlete _parseSuggestedAthlete(Map<String, dynamic> data) {
  return SuggestedAthlete(
    id: data['id'] as String,
    user: _parseUser(data['user'] as Map<String, dynamic>? ?? data),
    reason: data['reason'] as String?,
    mutualFollowersCount: (data['mutualFollowersCount'] as num?)?.toInt() 
        ?? (data['mutual_followers_count'] as num?)?.toInt(),
  );
}

PostComment _parsePostComment(Map<String, dynamic> data) {
  return PostComment(
    id: data['id'] as String,
    postId: data['postId'] as String? ?? data['post_id'] as String? ?? '',
    author: _parseUser(data['author'] as Map<String, dynamic>? ?? data['user'] as Map<String, dynamic>? ?? {}),
    content: data['content'] as String? ?? data['text'] as String? ?? '',
    createdAt: data['createdAt'] != null
        ? DateTime.parse(data['createdAt'] as String)
        : (data['created_at'] != null ? DateTime.parse(data['created_at'] as String) : DateTime.now()),
    updatedAt: data['updatedAt'] != null
        ? DateTime.parse(data['updatedAt'] as String)
        : (data['updated_at'] != null ? DateTime.parse(data['updated_at'] as String) : DateTime.now()),
  );
}

