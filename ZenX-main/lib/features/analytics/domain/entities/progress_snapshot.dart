import '../../../../core/domain/entity.dart';
import 'personal_record.dart';

/// Progress snapshot entity
class ProgressSnapshot extends Entity {
  final String userId;
  final DateTime capturedAt;
  final double totalVolumeKg;
  final double averageRpe;
  final int workoutCount;
  final List<PersonalRecord> prs;

  const ProgressSnapshot({
    required this.userId,
    required this.capturedAt,
    required this.totalVolumeKg,
    required this.averageRpe,
    required this.workoutCount,
    required this.prs,
  });

  @override
  List<Object?> get props => [
        userId,
        capturedAt,
        totalVolumeKg,
        averageRpe,
        workoutCount,
        prs,
      ];
}

