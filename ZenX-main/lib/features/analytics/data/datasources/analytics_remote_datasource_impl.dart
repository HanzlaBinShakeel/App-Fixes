import 'package:graphql_flutter/graphql_flutter.dart';
import '../../../../core/network/graphql_client.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/personal_record.dart';
import '../../domain/entities/progress_snapshot.dart';
import '../models/personal_record_model.dart';
import '../models/progress_snapshot_model.dart';
import 'analytics_remote_datasource.dart';

/// GraphQL queries for analytics
class AnalyticsQueries {
  static const String getProgressSnapshot = '''
    query GetProgressSnapshot {
      progressSnapshot {
        userId
        capturedAt
        totalVolumeKg
        averageRpe
        workoutCount
        prs {
          id
          exerciseId
          recordType
          value
          achievedAt
          workoutId
        }
      }
    }
  ''';

  static const String getPersonalRecords = '''
    query GetPersonalRecords(\$exerciseId: ID) {
      personalRecords(exerciseId: \$exerciseId) {
        id
        userId
        exerciseId
        recordType
        value
        achievedAt
        workoutId
        exercise {
          id
          name
          category
        }
      }
    }
  ''';
}

/// Analytics remote data source implementation
class AnalyticsRemoteDataSourceImpl implements AnalyticsRemoteDataSource {
  final GraphQLClient client;

  AnalyticsRemoteDataSourceImpl({required this.client});

  @override
  AsyncResult<ProgressSnapshot> getProgressSnapshot() async {
    try {
      final result = await client.query(
        QueryOptions(
          document: gql(AnalyticsQueries.getProgressSnapshot),
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        return Result.failure(
          ServerFailure(
            message: result.exception?.graphqlErrors.firstOrNull?.message ??
                'Failed to fetch progress snapshot',
          ),
        );
      }

      final data = result.data?['progressSnapshot'];
      if (data == null) {
        return Result.failure(
          ServerFailure(message: 'Progress snapshot not found'),
        );
      }

      final snapshotModel = ProgressSnapshotModel.fromGraphQL(data as Map<String, dynamic>);
      return Result.success(snapshotModel.toEntity());
    } catch (e) {
      return Result.failure(
        ServerFailure(message: 'Error fetching progress snapshot: ${e.toString()}'),
      );
    }
  }

  @override
  AsyncResult<List<PersonalRecord>> getPersonalRecords({String? exerciseId}) async {
    try {
      final variables = <String, dynamic>{};
      if (exerciseId != null) {
        variables['exerciseId'] = exerciseId;
      }

      final result = await client.query(
        QueryOptions(
          document: gql(AnalyticsQueries.getPersonalRecords),
          variables: variables,
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        return Result.failure(
          ServerFailure(
            message: result.exception?.graphqlErrors.firstOrNull?.message ??
                'Failed to fetch personal records',
          ),
        );
      }

      final data = result.data?['personalRecords'] as List<dynamic>?;
      if (data == null) {
        return const Result.success([]);
      }

      final records = data
          .map((e) => PersonalRecordModel.fromGraphQL(e as Map<String, dynamic>).toEntity())
          .toList();

      return Result.success(records);
    } catch (e) {
      return Result.failure(
        ServerFailure(message: 'Error fetching personal records: ${e.toString()}'),
      );
    }
  }
}

