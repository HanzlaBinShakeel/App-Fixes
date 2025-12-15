import 'package:shared_preferences/shared_preferences.dart';

/// Storage for workout progress state
class WorkoutProgressStorage {
  static const String _keyHasActiveWorkout = 'has_active_workout';
  static const String _keyWorkoutStartTime = 'workout_start_time';
  static const String _keyActiveWorkoutId = 'active_workout_id';
  
  /// Check if there's an active workout
  static Future<bool> hasActiveWorkout() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyHasActiveWorkout) ?? false;
  }
  
  /// Set active workout state
  static Future<void> setActiveWorkout(bool isActive, {String? workoutId}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyHasActiveWorkout, isActive);
    if (isActive) {
      await prefs.setString(_keyWorkoutStartTime, DateTime.now().toIso8601String());
      if (workoutId != null) {
        await prefs.setString(_keyActiveWorkoutId, workoutId);
      }
    } else {
      await prefs.remove(_keyWorkoutStartTime);
      await prefs.remove(_keyActiveWorkoutId);
    }
  }
  
  /// Get active workout ID
  static Future<String?> getActiveWorkoutId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyActiveWorkoutId);
  }
  
  /// Get workout start time
  static Future<DateTime?> getWorkoutStartTime() async {
    final prefs = await SharedPreferences.getInstance();
    final timeString = prefs.getString(_keyWorkoutStartTime);
    if (timeString != null) {
      return DateTime.parse(timeString);
    }
    return null;
  }
  
  /// Clear all workout progress data
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyHasActiveWorkout);
    await prefs.remove(_keyWorkoutStartTime);
    await prefs.remove(_keyActiveWorkoutId);
  }
}





