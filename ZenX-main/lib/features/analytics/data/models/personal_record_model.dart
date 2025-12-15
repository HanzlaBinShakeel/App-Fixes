import '../../domain/entities/personal_record.dart';

/// Personal record model for GraphQL data conversion
class PersonalRecordModel {
  final String id;
  final String userId;
  final String exerciseId;
  final String recordType;
  final double value;
  final String achievedAt;
  final String? workoutId;
  final String? createdAt;
  final String? exerciseName;

  const PersonalRecordModel({
    required this.id,
    required this.userId,
    required this.exerciseId,
    required this.recordType,
    required this.value,
    required this.achievedAt,
    this.workoutId,
    this.createdAt,
    this.exerciseName,
  });

  factory PersonalRecordModel.fromGraphQL(Map<String, dynamic> json) {
    final exercise = json['exercise'] as Map<String, dynamic>?;
    return PersonalRecordModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? json['user_id'] as String? ?? '',
      exerciseId: json['exerciseId'] as String? ?? json['exercise_id'] as String? ?? exercise?['id'] as String? ?? '',
      recordType: json['recordType'] as String? ?? json['record_type'] as String? ?? '1RM',
      value: (json['value'] as num?)?.toDouble() ?? 0.0,
      achievedAt: json['achievedAt'] as String? ?? json['achieved_at'] as String? ?? '',
      workoutId: json['workoutId'] as String? ?? json['workout_id'] as String?,
      createdAt: json['createdAt'] as String? ?? json['created_at'] as String?,
      exerciseName: exercise?['name'] as String?,
    );
  }

  PersonalRecord toEntity() {
    PersonalRecordType type;
    switch (recordType.toUpperCase()) {
      case '1RM':
      case 'ONE_REP_MAX':
        type = PersonalRecordType.oneRepMax;
        break;
      case 'MAX_REPS':
        type = PersonalRecordType.maxReps;
        break;
      case 'MAX_VOLUME':
        type = PersonalRecordType.maxVolume;
        break;
      case 'MAX_WEIGHT':
        type = PersonalRecordType.maxWeight;
        break;
      default:
        type = PersonalRecordType.oneRepMax;
    }

    return PersonalRecord(
      id: id,
      userId: userId,
      exerciseId: exerciseId,
      recordType: type,
      value: value,
      achievedAt: DateTime.tryParse(achievedAt) ?? DateTime.now(),
      workoutId: workoutId,
      createdAt: createdAt != null ? DateTime.tryParse(createdAt!) ?? DateTime.now() : DateTime.now(),
    );
  }
}

