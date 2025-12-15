import 'dart:async';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/graphql_client.dart';
import '../network/graphql_queries.dart';
import '../network/websocket_client.dart';

/// Real-time service for handling all WebSocket subscriptions
class RealtimeService {
  final GraphQLClient _client;
  final Map<String, StreamSubscription> _subscriptions = {};
  final Map<String, StreamController> _controllers = {};

  RealtimeService(this._client);

  /// Subscribe to notifications
  Stream<Map<String, dynamic>> subscribeToNotifications(String userId) {
    final key = 'notifications_$userId';
    
    if (_controllers.containsKey(key)) {
      return _controllers[key]!.stream;
    }

    final controller = StreamController<Map<String, dynamic>>.broadcast();
    _controllers[key] = controller;

    final subscription = _client.subscribe(
      SubscriptionOptions(
        document: gql(GraphQLSubscriptions.notifications),
        variables: {'userId': userId},
      ),
    );

    _subscriptions[key] = subscription.listen(
      (result) {
        if (result.hasException) {
          controller.addError(result.exception!);
        } else {
          final data = result.data?['notifications'];
          if (data != null) {
            controller.add(data as Map<String, dynamic>);
          }
        }
      },
      onError: (error) => controller.addError(error),
      onDone: () => controller.close(),
    );

    return controller.stream;
  }

  /// Subscribe to workout updates
  Stream<Map<String, dynamic>> subscribeToWorkoutUpdates(String workoutId) {
    final key = 'workout_$workoutId';
    
    if (_controllers.containsKey(key)) {
      return _controllers[key]!.stream;
    }

    final controller = StreamController<Map<String, dynamic>>.broadcast();
    _controllers[key] = controller;

    final subscription = _client.subscribe(
      SubscriptionOptions(
        document: gql(GraphQLSubscriptions.workoutUpdates),
        variables: {'workoutId': workoutId},
      ),
    );

    _subscriptions[key] = subscription.listen(
      (result) {
        if (result.hasException) {
          controller.addError(result.exception!);
        } else {
          final data = result.data?['workoutUpdates'];
          if (data != null) {
            controller.add(data as Map<String, dynamic>);
          }
        }
      },
      onError: (error) => controller.addError(error),
      onDone: () => controller.close(),
    );

    return controller.stream;
  }

  /// Subscribe to feed updates (home feed)
  Stream<Map<String, dynamic>> subscribeToFeedUpdates() {
    const key = 'feed_updates';
    
    if (_controllers.containsKey(key)) {
      return _controllers[key]!.stream;
    }

    final controller = StreamController<Map<String, dynamic>>.broadcast();
    _controllers[key] = controller;

    final subscription = _client.subscribe(
      SubscriptionOptions(
        document: gql(GraphQLSubscriptions.feedUpdates),
      ),
    );

    _subscriptions[key] = subscription.listen(
      (result) {
        if (result.hasException) {
          controller.addError(result.exception!);
        } else {
          final data = result.data?['feedUpdates'];
          if (data != null) {
            controller.add(data as Map<String, dynamic>);
          }
        }
      },
      onError: (error) => controller.addError(error),
      onDone: () => controller.close(),
    );

    return controller.stream;
  }

  /// Subscribe to post updates (likes, comments)
  Stream<Map<String, dynamic>> subscribeToPostUpdates(String postId) {
    final key = 'post_$postId';
    
    if (_controllers.containsKey(key)) {
      return _controllers[key]!.stream;
    }

    final controller = StreamController<Map<String, dynamic>>.broadcast();
    _controllers[key] = controller;

    final subscription = _client.subscribe(
      SubscriptionOptions(
        document: gql(GraphQLSubscriptions.postUpdates),
        variables: {'postId': postId},
      ),
    );

    _subscriptions[key] = subscription.listen(
      (result) {
        if (result.hasException) {
          controller.addError(result.exception!);
        } else {
          final data = result.data?['postUpdates'];
          if (data != null) {
            controller.add(data as Map<String, dynamic>);
          }
        }
      },
      onError: (error) => controller.addError(error),
      onDone: () => controller.close(),
    );

    return controller.stream;
  }

  /// Unsubscribe from a specific stream
  void unsubscribe(String key) {
    _subscriptions[key]?.cancel();
    _subscriptions.remove(key);
    _controllers[key]?.close();
    _controllers.remove(key);
  }

  /// Unsubscribe from all streams
  void dispose() {
    for (final subscription in _subscriptions.values) {
      subscription.cancel();
    }
    _subscriptions.clear();
    
    for (final controller in _controllers.values) {
      controller.close();
    }
    _controllers.clear();
  }
}

/// Real-time service provider
final realtimeServiceProvider = Provider<RealtimeService>((ref) {
  final client = ref.watch(graphqlClientWithWebSocketProvider);
  return RealtimeService(client);
});

