import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../../../../core/network/graphql_client.dart';
import '../../../../core/network/graphql_queries.dart';

/// Provider for updating body measurement
final updateBodyMeasurementProvider = FutureProvider.family.autoDispose<Map<String, dynamic>, Map<String, String>>((ref, params) async {
  try {
    final client = ref.read(graphqlClientProvider);
    final result = await client.mutate(
      MutationOptions(
        document: gql(GraphQLQueries.updateBodyMeasurement),
        variables: {
          'id': params['id']!,
          'input': {
            'measurementDate': params['measurementDate'],
            'weightKg': params['weightKg'] != null ? double.tryParse(params['weightKg']!) : null,
            'bodyFatPercentage': params['bodyFatPercentage'] != null ? double.tryParse(params['bodyFatPercentage']!) : null,
            'muscleMassKg': params['muscleMassKg'] != null ? double.tryParse(params['muscleMassKg']!) : null,
          },
        },
      ),
    );

    if (result.hasException) {
      throw result.exception!;
    }

    final data = result.data?['updateBodyMeasurement'] as Map<String, dynamic>? ?? {};
    
    // Invalidate body measurements list
    // ref.invalidate(bodyMeasurementsProvider);
    
    return data;
  } catch (e) {
    throw Exception('Failed to update body measurement: $e');
  }
});

/// Provider for deleting body measurement
final deleteBodyMeasurementProvider = FutureProvider.family.autoDispose<bool, String>((ref, id) async {
  try {
    final client = ref.read(graphqlClientProvider);
    final result = await client.mutate(
      MutationOptions(
        document: gql(GraphQLQueries.deleteBodyMeasurement),
        variables: {'id': id},
      ),
    );

    if (result.hasException) {
      throw result.exception!;
    }

    final deleted = result.data?['deleteBodyMeasurement'] as bool? ?? false;
    
    // Invalidate body measurements list
    // ref.invalidate(bodyMeasurementsProvider);
    
    return deleted;
  } catch (e) {
    throw Exception('Failed to delete body measurement: $e');
  }
});

