import '../../../../core/utils/result.dart';
import '../../domain/entities/body_measurement.dart';

/// Body measurement remote data source interface
abstract class BodyMeasurementRemoteDataSource {
  /// Get body measurements
  AsyncResult<List<BodyMeasurement>> getBodyMeasurements({
    int? limit,
    int? offset,
  });

  /// Record a new body measurement
  AsyncResult<BodyMeasurement> recordMeasurement({
    required DateTime measurementDate,
    double? weightKg,
    double? bodyFatPercentage,
    double? muscleMassKg,
    Map<String, dynamic>? measurements,
  });
}

