import '../../domain/entities/progress_snapshot.dart';
import '../../domain/entities/personal_record.dart';
import 'personal_record_model.dart';

/// Progress snapshot model for GraphQL data conversion
class ProgressSnapshotModel {
  final String userId;
  final String capturedAt;
  final double totalVolumeKg;
  final double averageRpe;
  final int workoutCount;
  final List<dynamic>? prs;

  const ProgressSnapshotModel({
    required this.userId,
    required this.capturedAt,
    required this.totalVolumeKg,
    required this.averageRpe,
    required this.workoutCount,
    this.prs,
  });

  factory ProgressSnapshotModel.fromGraphQL(Map<String, dynamic> json) {
    return ProgressSnapshotModel(
      userId: json['userId'] as String? ?? json['user_id'] as String? ?? '',
      capturedAt: json['capturedAt'] as String? ?? json['captured_at'] as String? ?? '',
      totalVolumeKg: (json['totalVolumeKg'] as num?)?.toDouble() ?? 0.0,
      averageRpe: (json['averageRpe'] as num?)?.toDouble() ?? 0.0,
      workoutCount: (json['workoutCount'] as num?)?.toInt() ?? 0,
      prs: json['prs'] as List<dynamic>?,
    );
  }

  ProgressSnapshot toEntity() {
    final prList = (prs ?? [])
        .map((pr) => PersonalRecordModel.fromGraphQL(pr as Map<String, dynamic>).toEntity())
        .toList();

    return ProgressSnapshot(
      userId: userId,
      capturedAt: DateTime.tryParse(capturedAt) ?? DateTime.now(),
      totalVolumeKg: totalVolumeKg,
      averageRpe: averageRpe,
      workoutCount: workoutCount,
      prs: prList,
    );
  }
}

