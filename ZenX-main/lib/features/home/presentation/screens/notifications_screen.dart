import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/design/design_tokens.dart';
import '../../../../core/design/hevy_colors.dart';
import '../../domain/entities/notification.dart' as notification_entity;
import '../providers/notifications_providers.dart';

/// Notifications screen (Hevy Pro style)
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        color: HevyColors.textPrimary,
        onPressed: () => context.pop(),
      ),
      title: const Text(
        'Notifications',
        style: TextStyle(
          fontSize: DesignTokens.titleLarge,
          fontWeight: FontWeight.w600,
          color: HevyColors.textPrimary,
        ),
      ),
      backgroundColor: HevyColors.background,
      elevation: 0,
      ),
      body: buildBody(context, ref),
    );
  }

  Widget buildBody(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsProvider);

    return notificationsAsync.when(
      data: (notifications) {
    if (notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_outlined,
              size: 80,
              color: HevyColors.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: DesignTokens.spacingXL),
            const Text(
              'No recent notifications',
              style: TextStyle(
                fontSize: DesignTokens.titleLarge,
                fontWeight: FontWeight.w600,
                color: HevyColors.textPrimary,
              ),
            ),
            const SizedBox(height: DesignTokens.spacingM),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: DesignTokens.spacingXXL),
              child: Text(
                "We'll notify you when you have new activity",
                style: TextStyle(
                  fontSize: DesignTokens.bodyMedium,
                  color: HevyColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }

        return RefreshIndicator(
          onRefresh: () => ref.refresh(notificationsProvider.future),
          child: ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: DesignTokens.spacingS),
      itemCount: notifications.length,
      itemBuilder: (context, index) {
        final notification = notifications[index];
        return _NotificationItem(
          notification: notification,
          onTap: () {
            // Handle notification tap based on type
            if (notification.workoutId != null) {
              context.push('/workouts/${notification.workoutId}');
            } else if (notification.postId != null) {
                    // TODO: Navigate to post when post detail screen is available
                  }
                },
                onMarkRead: () {
                  // Mark as read
                  ref.read(markNotificationReadProvider(notification.id));
                  ref.invalidate(notificationsProvider);
                },
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 80,
              color: HevyColors.error,
            ),
            const SizedBox(height: DesignTokens.spacingXL),
            const Text(
              'Error loading notifications',
              style: TextStyle(
                fontSize: DesignTokens.titleLarge,
                fontWeight: FontWeight.w600,
                color: HevyColors.textPrimary,
              ),
            ),
            const SizedBox(height: DesignTokens.spacingM),
            TextButton(
              onPressed: () => ref.refresh(notificationsProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationItem extends StatelessWidget {
  final notification_entity.AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback? onMarkRead;

  const _NotificationItem({
    required this.notification,
    required this.onTap,
    this.onMarkRead,
  });

  IconData _getIconForType(notification_entity.NotificationType type) {
    switch (type) {
      case notification_entity.NotificationType.like:
        return Icons.thumb_up;
      case notification_entity.NotificationType.comment:
        return Icons.comment;
      case notification_entity.NotificationType.follow:
        return Icons.person_add;
      case notification_entity.NotificationType.workoutCompleted:
        return Icons.check_circle;
      case notification_entity.NotificationType.personalRecord:
        return Icons.emoji_events;
      case notification_entity.NotificationType.achievement:
        return Icons.star;
      case notification_entity.NotificationType.mention:
        return Icons.alternate_email;
      case notification_entity.NotificationType.workoutShared:
        return Icons.share;
    }
  }

  Color _getIconColorForType(notification_entity.NotificationType type) {
    switch (type) {
      case notification_entity.NotificationType.like:
        return Colors.blue;
      case notification_entity.NotificationType.comment:
        return Colors.green;
      case notification_entity.NotificationType.follow:
        return HevyColors.primary;
      case notification_entity.NotificationType.workoutCompleted:
        return Colors.green;
      case notification_entity.NotificationType.personalRecord:
        return Colors.orange;
      case notification_entity.NotificationType.achievement:
        return Colors.amber;
      case notification_entity.NotificationType.mention:
        return Colors.purple;
      case notification_entity.NotificationType.workoutShared:
        return Colors.blue;
    }
  }

  String _getTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        onTap();
        if (!notification.read && onMarkRead != null) {
          onMarkRead!();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: DesignTokens.paddingScreen,
          vertical: DesignTokens.spacingM,
        ),
        decoration: BoxDecoration(
          color: notification.read ? Colors.transparent : HevyColors.surfaceElevated.withOpacity(0.3),
          border: const Border(
            bottom: BorderSide(color: HevyColors.border, width: 0.5),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _getIconColorForType(notification.type).withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getIconForType(notification.type),
                color: _getIconColorForType(notification.type),
                size: 24,
              ),
            ),
            const SizedBox(width: DesignTokens.spacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: TextStyle(
                      fontSize: DesignTokens.bodyLarge,
                      fontWeight: notification.read ? FontWeight.w400 : FontWeight.w600,
                      color: HevyColors.textPrimary,
                    ),
                  ),
                  if (notification.body != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      notification.body!,
                      style: const TextStyle(
                        fontSize: DesignTokens.bodySmall,
                        color: HevyColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    _getTimeAgo(notification.createdAt),
                    style: const TextStyle(
                      fontSize: DesignTokens.bodySmall,
                      color: HevyColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (!notification.read)
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: HevyColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
