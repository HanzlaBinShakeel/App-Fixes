import '../../../../core/domain/repository.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/personal_record.dart';
import '../entities/progress_snapshot.dart';

/// Analytics repository interface
abstract class AnalyticsRepository implements Repository {
  /// Get progress snapshot
  AsyncResult<ProgressSnapshot> getProgressSnapshot();

  /// Get personal records
  AsyncResult<List<PersonalRecord>> getPersonalRecords({String? exerciseId});
}

