import '../../../../core/utils/result.dart';
import '../../domain/entities/body_measurement.dart';
import '../../domain/repositories/body_measurement_repository.dart';
import '../datasources/body_measurement_remote_datasource.dart';

/// Body measurement repository implementation
class BodyMeasurementRepositoryImpl implements BodyMeasurementRepository {
  final BodyMeasurementRemoteDataSource remoteDataSource;

  BodyMeasurementRepositoryImpl({required this.remoteDataSource});

  @override
  AsyncResult<List<BodyMeasurement>> getBodyMeasurements({
    int? limit,
    int? offset,
  }) {
    return remoteDataSource.getBodyMeasurements(
      limit: limit,
      offset: offset,
    );
  }

  @override
  AsyncResult<BodyMeasurement> recordMeasurement({
    required DateTime measurementDate,
    double? weightKg,
    double? bodyFatPercentage,
    double? muscleMassKg,
    Map<String, dynamic>? measurements,
  }) {
    return remoteDataSource.recordMeasurement(
      measurementDate: measurementDate,
      weightKg: weightKg,
      bodyFatPercentage: bodyFatPercentage,
      muscleMassKg: muscleMassKg,
      measurements: measurements,
    );
  }
}

