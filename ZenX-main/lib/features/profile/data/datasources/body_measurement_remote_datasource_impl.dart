import 'package:graphql_flutter/graphql_flutter.dart';
import '../../../../core/network/graphql_client.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/body_measurement.dart';
import '../models/body_measurement_model.dart';
import 'body_measurement_remote_datasource.dart';

/// GraphQL queries and mutations for body measurements
class BodyMeasurementQueries {
  static const String getBodyMeasurements = '''
    query GetBodyMeasurements(\$limit: Int, \$offset: Int) {
      measurements(limit: \$limit, offset: \$offset) {
        id
        userId
        measurementDate
        weightKg
        bodyFatPercentage
        muscleMassKg
        measurements
        createdAt
      }
    }
  ''';

  static const String recordMeasurement = '''
    mutation RecordMeasurement(\$input: MeasurementInput!) {
      recordMeasurement(input: \$input) {
        id
        userId
        measurementDate
        weightKg
        bodyFatPercentage
        muscleMassKg
        measurements
        createdAt
      }
    }
  ''';
}

/// Body measurement remote data source implementation
class BodyMeasurementRemoteDataSourceImpl implements BodyMeasurementRemoteDataSource {
  final GraphQLClient client;

  BodyMeasurementRemoteDataSourceImpl({required this.client});

  @override
  AsyncResult<List<BodyMeasurement>> getBodyMeasurements({
    int? limit,
    int? offset,
  }) async {
    try {
      final variables = <String, dynamic>{};
      if (limit != null) variables['limit'] = limit;
      if (offset != null) variables['offset'] = offset;

      final result = await client.query(
        QueryOptions(
          document: gql(BodyMeasurementQueries.getBodyMeasurements),
          variables: variables,
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        return Result.failure(
          ServerFailure(
            message: result.exception?.graphqlErrors.firstOrNull?.message ??
                'Failed to fetch body measurements',
          ),
        );
      }

      final data = result.data?['measurements'] as List<dynamic>?;
      if (data == null) {
        return const Result.success([]);
      }

      final measurements = data
          .map((e) => BodyMeasurementModel.fromGraphQL(e as Map<String, dynamic>).toEntity())
          .toList();

      return Result.success(measurements);
    } catch (e) {
      return Result.failure(
        ServerFailure(message: 'Error fetching body measurements: ${e.toString()}'),
      );
    }
  }

  @override
  AsyncResult<BodyMeasurement> recordMeasurement({
    required DateTime measurementDate,
    double? weightKg,
    double? bodyFatPercentage,
    double? muscleMassKg,
    Map<String, dynamic>? measurements,
  }) async {
    try {
      final input = <String, dynamic>{
        'measurementDate': measurementDate.toIso8601String().split('T')[0], // YYYY-MM-DD format
      };
      if (weightKg != null) input['weightKg'] = weightKg;
      if (bodyFatPercentage != null) input['bodyFatPercentage'] = bodyFatPercentage;
      if (muscleMassKg != null) input['muscleMassKg'] = muscleMassKg;
      if (measurements != null) input['measurements'] = measurements;

      final result = await client.mutate(
        MutationOptions(
          document: gql(BodyMeasurementQueries.recordMeasurement),
          variables: {'input': input},
        ),
      );

      if (result.hasException) {
        return Result.failure(
          ServerFailure(
            message: result.exception?.graphqlErrors.firstOrNull?.message ??
                'Failed to record measurement',
          ),
        );
      }

      final data = result.data?['recordMeasurement'];
      if (data == null) {
        return Result.failure(
          ServerFailure(message: 'Failed to record measurement'),
        );
      }

      final measurementModel = BodyMeasurementModel.fromGraphQL(data as Map<String, dynamic>);
      return Result.success(measurementModel.toEntity());
    } catch (e) {
      return Result.failure(
        ServerFailure(message: 'Error recording measurement: ${e.toString()}'),
      );
    }
  }
}

