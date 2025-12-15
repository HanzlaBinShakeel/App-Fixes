import '../../../../core/domain/entity.dart';

/// App notification entity (renamed to avoid conflict with Flutter's Notification)
class AppNotification extends Entity {
  final String id;
  final NotificationType type;
  final String title;
  final String? body;
  final String? userId; // User who triggered the notification
  final String? workoutId;
  final String? postId;
  final bool read;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    this.body,
    this.userId,
    this.workoutId,
    this.postId,
    this.read = false,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        type,
        title,
        body,
        userId,
        workoutId,
        postId,
        read,
        createdAt,
      ];
}

/// Notification types
enum NotificationType {
  like('like'),
  comment('comment'),
  follow('follow'),
  workoutCompleted('workout_completed'),
  personalRecord('personal_record'),
  achievement('achievement'),
  mention('mention'),
  workoutShared('workout_shared');

  final String value;
  const NotificationType(this.value);
}
