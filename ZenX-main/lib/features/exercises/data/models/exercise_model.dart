import '../../domain/entities/exercise.dart';

/// Exercise model for data layer
class ExerciseModel {
  final String id;
  final String name;
  final String? description;
  final String? category;
  final String? primaryMuscleGroup;
  final List<String> secondaryMuscleGroups;
  final String? equipmentRequired;
  final String? difficultyLevel;
  final bool isCustom;
  final String? createdBy;
  final DateTime createdAt;

  ExerciseModel({
    required this.id,
    required this.name,
    this.description,
    this.category,
    this.primaryMuscleGroup,
    this.secondaryMuscleGroups = const [],
    this.equipmentRequired,
    this.difficultyLevel,
    this.isCustom = false,
    this.createdBy,
    required this.createdAt,
  });

  /// Convert from GraphQL response
  factory ExerciseModel.fromGraphQLResponse(Map<String, dynamic> data) {
    return ExerciseModel(
      id: data['id'] as String,
      name: data['name'] as String,
      description: data['description'] as String?,
      category: data['category'] as String?,
      primaryMuscleGroup: data['primaryMuscleGroup'] as String?,
      secondaryMuscleGroups: (data['secondaryMuscleGroups'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      equipmentRequired: data['equipmentRequired'] as String?,
      difficultyLevel: data['exerciseType'] as String?,
      isCustom: data['isCustom'] as bool? ?? false,
      createdBy: data['createdBy'] as String?,
      createdAt: DateTime.parse(data['createdAt'] as String),
    );
  }

  /// Convert to domain entity
  Exercise toEntity() {
    return Exercise(
      id: id,
      name: name,
      description: description,
      category: category,
      primaryMuscleGroup: primaryMuscleGroup,
      secondaryMuscleGroups: secondaryMuscleGroups,
      equipmentRequired: equipmentRequired,
      difficultyLevel: difficultyLevel,
      isCustom: isCustom,
      createdBy: createdBy,
      createdAt: createdAt,
    );
  }
}

