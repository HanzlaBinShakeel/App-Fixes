import '../../../../core/utils/result.dart';
import '../../domain/entities/personal_record.dart';
import '../../domain/entities/progress_snapshot.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../datasources/analytics_remote_datasource.dart';

/// Analytics repository implementation
class AnalyticsRepositoryImpl implements AnalyticsRepository {
  final AnalyticsRemoteDataSource remoteDataSource;

  AnalyticsRepositoryImpl({required this.remoteDataSource});

  @override
  AsyncResult<ProgressSnapshot> getProgressSnapshot() {
    return remoteDataSource.getProgressSnapshot();
  }

  @override
  AsyncResult<List<PersonalRecord>> getPersonalRecords({String? exerciseId}) {
    return remoteDataSource.getPersonalRecords(exerciseId: exerciseId);
  }
}

