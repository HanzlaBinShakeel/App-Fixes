import 'package:share_plus/share_plus.dart';

/// Service for sharing content from the app
class ShareService {
  /// Share a workout post
  Future<void> shareWorkoutPost({
    required String workoutName,
    required String authorName,
    String? workoutUrl,
  }) async {
    final text = 'Check out ${authorName}\'s workout: $workoutName${workoutUrl != null ? '\n$workoutUrl' : ''}';
    await Share.share(text);
  }

  /// Share an exercise
  Future<void> shareExercise({
    required String exerciseName,
    String? exerciseUrl,
  }) async {
    final text = 'Check out this exercise: $exerciseName${exerciseUrl != null ? '\n$exerciseUrl' : ''}';
    await Share.share(text);
  }

  /// Share a report
  Future<void> shareReport({
    required String reportTitle,
    required String reportContent,
  }) async {
    final text = '$reportTitle\n\n$reportContent';
    await Share.share(text);
  }

  /// Share text content
  static Future<void> shareText(String text) async {
    await Share.share(text);
  }
}
