import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../../../../core/services/realtime_service.dart';
import '../../../../core/network/graphql_client.dart';
import '../../../../core/network/graphql_queries.dart';
import '../../domain/entities/notification.dart' as notification_entity;
import '../../../auth/data/datasources/auth_local_datasource_impl.dart';

/// Provider for notifications with real-time updates
final notificationsProvider = StreamProvider.autoDispose<List<notification_entity.AppNotification>>((ref) {
  final realtimeService = ref.watch(realtimeServiceProvider);
  final client = ref.watch(graphqlClientProvider);
  final authLocalDataSource = ref.watch(authLocalDataSourceProvider);
  final controller = StreamController<List<notification_entity.AppNotification>>.broadcast();

  // Load initial notifications and subscribe to updates
  () async {
    try {
      final userId = await authLocalDataSource.getUserId();
      if (userId == null) {
        controller.add([]);
        return;
      }

      // Load initial notifications
      final result = await client.query(
        QueryOptions(
          document: gql(GraphQLQueries.getNotifications),
          variables: {'limit': 50},
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        controller.addError(result.exception!);
        return;
      }

      final data = result.data?['notifications'] as List<dynamic>? ?? [];
      final notifications = data
          .map((e) => _parseNotification(e as Map<String, dynamic>))
          .toList();
      
      controller.add(notifications);

      // Subscribe to real-time updates
      final updateStream = realtimeService.subscribeToNotifications(userId);
      updateStream.listen((update) {
        // When new notification arrives, reload the list
        _loadNotifications(client, controller);
      });
    } catch (e) {
      controller.addError(e);
    }
  }();

  ref.onDispose(() {
    controller.close();
  });

  return controller.stream;
});

Future<void> _loadNotifications(GraphQLClient client, StreamController<List<notification_entity.AppNotification>> controller) async {
  try {
    final result = await client.query(
      QueryOptions(
        document: gql(GraphQLQueries.getNotifications),
        variables: {'limit': 50},
        fetchPolicy: FetchPolicy.networkOnly,
      ),
    );

    if (result.hasException) {
      return;
    }

    final data = result.data?['notifications'] as List<dynamic>? ?? [];
    final notifications = data
        .map((e) => _parseNotification(e as Map<String, dynamic>))
        .toList();
    
    controller.add(notifications);
  } catch (e) {
    // Silently fail on refresh
  }
}

/// Provider for unread notifications count with real-time updates
final unreadNotificationsCountProvider = StreamProvider.autoDispose<int>((ref) {
  final notificationsAsync = ref.watch(notificationsProvider);
  
  return notificationsAsync.whenData((notifications) {
    return notifications.where((n) => !n.read).length;
  }).asStream();
});

/// Provider for marking notification as read
final markNotificationReadProvider = FutureProvider.family.autoDispose<bool, String>((ref, notificationId) async {
  try {
    final client = ref.read(graphqlClientProvider);
    final result = await client.mutate(
      MutationOptions(
        document: gql(GraphQLQueries.markNotificationRead),
        variables: {'notificationId': notificationId},
      ),
    );

    if (result.hasException) {
      throw result.exception!;
    }

    // Invalidate to refresh notifications
    ref.invalidate(notificationsProvider);
    return true;
  } catch (e) {
    return false;
  }
});

/// Parse notification from GraphQL response
notification_entity.AppNotification _parseNotification(Map<String, dynamic> data) {
  return notification_entity.AppNotification(
    id: data['id'] as String,
    type: notification_entity.NotificationType.values.firstWhere(
      (e) => e.value == (data['type'] as String),
      orElse: () => notification_entity.NotificationType.like,
    ),
    title: data['title'] as String,
    body: data['body'] as String?,
    userId: data['userId'] as String?,
    workoutId: data['workoutId'] as String?,
    postId: data['postId'] as String?,
    read: data['read'] as bool? ?? false,
    createdAt: DateTime.parse(data['createdAt'] as String),
  );
}
