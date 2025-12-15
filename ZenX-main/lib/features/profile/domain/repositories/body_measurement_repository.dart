import '../../../../core/domain/repository.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/body_measurement.dart';

/// Body measurement repository interface
abstract class BodyMeasurementRepository implements Repository {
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

