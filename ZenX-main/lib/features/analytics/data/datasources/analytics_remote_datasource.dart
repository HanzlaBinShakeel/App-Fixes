import '../../../../core/utils/result.dart';
import '../../domain/entities/personal_record.dart';
import '../../domain/entities/progress_snapshot.dart';

/// Analytics remote data source interface
abstract class AnalyticsRemoteDataSource {
  /// Get progress snapshot
  AsyncResult<ProgressSnapshot> getProgressSnapshot();

  /// Get personal records
  AsyncResult<List<PersonalRecord>> getPersonalRecords({String? exerciseId});
}

