import '../../domain/entities/workout.dart';
import '../../domain/entities/workout_exercise.dart';
import '../../domain/entities/set.dart';

/// Workout model for data layer
class WorkoutModel {
  final String id;
  final String userId;
  final String name;
  final String? notes;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final int? durationSeconds;
  final String? visibility;
  final String? imageUrl;
  final String? videoUrl;
  final bool isTemplate;
  final String? templateName;
  final List<WorkoutExerciseModel>? workoutExercises;
  final DateTime createdAt;
  final DateTime updatedAt;

  WorkoutModel({
    required this.id,
    required this.userId,
    required this.name,
    this.notes,
    this.startedAt,
    this.completedAt,
    this.durationSeconds,
    this.visibility,
    this.imageUrl,
    this.videoUrl,
    this.isTemplate = false,
    this.templateName,
    this.workoutExercises,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Convert from GraphQL response
  factory WorkoutModel.fromGraphQLResponse(Map<String, dynamic> data) {
    return WorkoutModel(
      id: data['id'] as String,
      userId: data['userId'] as String,
      name: data['name'] as String,
      notes: data['notes'] as String?,
      startedAt: data['startedAt'] != null ? DateTime.parse(data['startedAt'] as String) : null,
      completedAt: data['completedAt'] != null ? DateTime.parse(data['completedAt'] as String) : null,
      durationSeconds: data['duration'] as int?,
      visibility: data['visibility'] as String?,
      imageUrl: data['imageUrl'] as String?,
      videoUrl: data['videoUrl'] as String?,
      isTemplate: data['isTemplate'] as bool? ?? false,
      templateName: data['templateName'] as String?,
      workoutExercises: data['workoutExercises'] != null
          ? (data['workoutExercises'] as List<dynamic>)
              .map((e) => WorkoutExerciseModel.fromGraphQLResponse(e as Map<String, dynamic>))
              .toList()
          : null,
      createdAt: DateTime.parse(data['createdAt'] as String),
      updatedAt: DateTime.parse(data['updatedAt'] as String),
    );
  }

  /// Convert to domain entity
  Workout toEntity() {
    // Calculate total volume from sets
    double? totalVolumeKg;
    if (workoutExercises != null) {
      totalVolumeKg = 0;
      for (final we in workoutExercises!) {
        if (we.sets != null) {
          for (final set in we.sets!) {
            if (set.reps != null && set.weight != null) {
              totalVolumeKg = (totalVolumeKg ?? 0) + (set.reps! * set.weight!);
            }
          }
        }
      }
    }

    return Workout(
      id: id,
      userId: userId,
      name: name,
      notes: notes,
      startedAt: startedAt,
      completedAt: completedAt,
      durationSeconds: durationSeconds,
      totalVolumeKg: totalVolumeKg,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

/// Workout exercise model
class WorkoutExerciseModel {
  final String id;
  final String workoutId;
  final String exerciseId;
  final int order;
  final int? targetSets;
  final int? targetReps;
  final double? targetWeight;
  final int? restSeconds;
  final String? notes;
  final Map<String, dynamic>? exercise;
  final List<SetModel>? sets;
  final DateTime createdAt;
  final DateTime updatedAt;

  WorkoutExerciseModel({
    required this.id,
    required this.workoutId,
    required this.exerciseId,
    required this.order,
    this.targetSets,
    this.targetReps,
    this.targetWeight,
    this.restSeconds,
    this.notes,
    this.exercise,
    this.sets,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Convert from GraphQL response
  factory WorkoutExerciseModel.fromGraphQLResponse(Map<String, dynamic> data) {
    return WorkoutExerciseModel(
      id: data['id'] as String,
      workoutId: data['workoutId'] as String,
      exerciseId: data['exerciseId'] as String,
      order: data['order'] as int? ?? 1,
      targetSets: data['targetSets'] as int?,
      targetReps: data['targetReps'] as int?,
      targetWeight: (data['targetWeight'] as num?)?.toDouble(),
      restSeconds: data['restSeconds'] as int?,
      notes: data['notes'] as String?,
      exercise: data['exercise'] as Map<String, dynamic>?,
      sets: data['sets'] != null
          ? (data['sets'] as List<dynamic>)
              .map((e) => SetModel.fromGraphQLResponse(e as Map<String, dynamic>))
              .toList()
          : null,
      createdAt: DateTime.parse(data['createdAt'] as String),
      updatedAt: DateTime.parse(data['updatedAt'] as String),
    );
  }

  /// Convert to domain entity
  WorkoutExercise toEntity() {
    return WorkoutExercise(
      id: id,
      workoutId: workoutId,
      exerciseId: exerciseId,
      orderIndex: order,
      createdAt: createdAt,
    );
  }
}

/// Set model
class SetModel {
  final String id;
  final String workoutExerciseId;
  final int setNumber;
  final double? weight;
  final int? reps;
  final int? duration;
  final double? distance;
  final double? rpe;
  final bool isWarmup;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  SetModel({
    required this.id,
    required this.workoutExerciseId,
    required this.setNumber,
    this.weight,
    this.reps,
    this.duration,
    this.distance,
    this.rpe,
    this.isWarmup = false,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Convert from GraphQL response
  factory SetModel.fromGraphQLResponse(Map<String, dynamic> data) {
    return SetModel(
      id: data['id'] as String,
      workoutExerciseId: data['workoutExerciseId'] as String,
      setNumber: data['setNumber'] as int? ?? 1,
      weight: (data['weight'] as num?)?.toDouble(),
      reps: data['reps'] as int?,
      duration: data['duration'] as int?,
      distance: (data['distance'] as num?)?.toDouble(),
      rpe: (data['rpe'] as num?)?.toDouble(),
      isWarmup: data['isWarmup'] as bool? ?? false,
      notes: data['notes'] as String?,
      createdAt: DateTime.parse(data['createdAt'] as String),
      updatedAt: DateTime.parse(data['updatedAt'] as String),
    );
  }

  /// Convert to domain entity
  Set toEntity() {
    return Set(
      id: id,
      workoutExerciseId: workoutExerciseId,
      setNumber: setNumber,
      reps: reps,
      weightKg: weight,
      rpe: rpe,
      notes: notes,
      completed: true, // If it's in the database, it's completed
      createdAt: createdAt,
    );
  }
}

