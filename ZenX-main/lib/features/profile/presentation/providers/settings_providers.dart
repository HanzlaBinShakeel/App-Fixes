import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../../../../core/network/graphql_client.dart';
import '../../../../core/network/graphql_queries.dart';

/// Provider for updating workout settings
final updateSettingsProvider = FutureProvider.family.autoDispose<Map<String, dynamic>, Map<String, dynamic>>((ref, input) async {
  try {
    final client = ref.read(graphqlClientProvider);
    final result = await client.mutate(
      MutationOptions(
        document: gql(GraphQLQueries.updateSettings),
        variables: {'input': input},
      ),
    );

    if (result.hasException) {
      throw result.exception!;
    }

    return result.data?['updateSettings'] as Map<String, dynamic>? ?? {};
  } catch (e) {
    throw Exception('Failed to update settings: $e');
  }
});

/// Provider for getting user settings
final getSettingsProvider = FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
  try {
    final client = ref.read(graphqlClientProvider);
    final result = await client.query(
      QueryOptions(
        document: gql('''
          query GetSettings {
            getSettings {
              id
              unitSystem
              language
              notificationsEnabled
              emailNotifications
              pushNotifications
              preferences
            }
          }
        '''),
        fetchPolicy: FetchPolicy.networkOnly,
      ),
    );

    if (result.hasException) {
      throw result.exception!;
    }

    return result.data?['getSettings'] as Map<String, dynamic>?;
  } catch (e) {
    return null;
  }
});

