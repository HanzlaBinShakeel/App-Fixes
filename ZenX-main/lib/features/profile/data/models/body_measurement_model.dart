import '../../domain/entities/body_measurement.dart';

/// Body measurement model for GraphQL data conversion
class BodyMeasurementModel {
  final String id;
  final String userId;
  final String measurementDate;
  final double? weightKg;
  final double? bodyFatPercentage;
  final double? muscleMassKg;
  final Map<String, dynamic>? measurements;
  final String? createdAt;

  const BodyMeasurementModel({
    required this.id,
    required this.userId,
    required this.measurementDate,
    this.weightKg,
    this.bodyFatPercentage,
    this.muscleMassKg,
    this.measurements,
    this.createdAt,
  });

  factory BodyMeasurementModel.fromGraphQL(Map<String, dynamic> json) {
    return BodyMeasurementModel(
      id: json['id'] as String,
      userId: json['userId'] as String? ?? json['user_id'] as String? ?? '',
      measurementDate: json['measurementDate'] as String? ?? json['measurement_date'] as String? ?? '',
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? (json['weight_kg'] as num?)?.toDouble(),
      bodyFatPercentage: (json['bodyFatPercentage'] as num?)?.toDouble() ?? (json['body_fat_percentage'] as num?)?.toDouble(),
      muscleMassKg: (json['muscleMassKg'] as num?)?.toDouble() ?? (json['muscle_mass_kg'] as num?)?.toDouble(),
      measurements: json['measurements'] as Map<String, dynamic>? ?? json['measurements_json'] as Map<String, dynamic>?,
      createdAt: json['createdAt'] as String? ?? json['created_at'] as String?,
    );
  }

  BodyMeasurement toEntity() {
    return BodyMeasurement(
      id: id,
      userId: userId,
      measurementDate: DateTime.tryParse(measurementDate) ?? DateTime.now(),
      weightKg: weightKg,
      bodyFatPercentage: bodyFatPercentage,
      muscleMassKg: muscleMassKg,
      measurements: measurements,
      createdAt: createdAt != null ? DateTime.tryParse(createdAt!) ?? DateTime.now() : DateTime.now(),
    );
  }

  Map<String, dynamic> toGraphQL() {
    return {
      'measurementDate': measurementDate,
      if (weightKg != null) 'weightKg': weightKg,
      if (bodyFatPercentage != null) 'bodyFatPercentage': bodyFatPercentage,
      if (muscleMassKg != null) 'muscleMassKg': muscleMassKg,
      if (measurements != null) 'measurements': measurements,
    };
  }
}

