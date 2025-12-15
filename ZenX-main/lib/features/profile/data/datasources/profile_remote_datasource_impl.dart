import 'package:graphql_flutter/graphql_flutter.dart';
import '../../../../core/network/graphql_client.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/profile.dart';
import '../models/profile_model.dart';
import 'profile_remote_datasource.dart';

/// GraphQL queries and mutations for profile
class ProfileQueries {
  static const String getProfile = '''
    query GetProfile {
      profile {
        id
        displayName
        bio
        avatarUrl
        dateOfBirth
        gender
      }
    }
  ''';

  static const String updateProfile = '''
    mutation UpdateProfile(\$input: ProfileInput!) {
      updateProfile(input: \$input) {
        id
        displayName
        bio
        avatarUrl
        dateOfBirth
        gender
      }
    }
  ''';
}

/// Profile remote data source implementation
class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final GraphQLClient client;

  ProfileRemoteDataSourceImpl({required this.client});

  @override
  AsyncResult<Profile> getProfile() async {
    try {
      final result = await client.query(
        QueryOptions(
          document: gql(ProfileQueries.getProfile),
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );

      if (result.hasException) {
        return Result.failure(
          ServerFailure(
            message: result.exception?.graphqlErrors.firstOrNull?.message ??
                'Failed to fetch profile',
          ),
        );
      }

      final data = result.data?['profile'];
      if (data == null) {
        return Result.failure(
          ServerFailure(message: 'Profile not found'),
        );
      }

      final profileModel = ProfileModel.fromGraphQL(data as Map<String, dynamic>);
      // Get userId from auth context or use id as fallback
      final profile = Profile(
        id: profileModel.id,
        userId: profileModel.userId.isNotEmpty ? profileModel.userId : profileModel.id,
        displayName: profileModel.displayName,
        bio: profileModel.bio,
        avatarUrl: profileModel.avatarUrl,
        dateOfBirth: profileModel.dateOfBirth != null
            ? DateTime.tryParse(profileModel.dateOfBirth!)
            : null,
        gender: profileModel.gender,
      );

      return Result.success(profile);
    } catch (e) {
      return Result.failure(
        ServerFailure(message: 'Error fetching profile: ${e.toString()}'),
      );
    }
  }

  @override
  AsyncResult<Profile> updateProfile({
    String? displayName,
    String? bio,
    String? avatarUrl,
    DateTime? dateOfBirth,
    String? gender,
  }) async {
    try {
      final input = <String, dynamic>{};
      if (displayName != null) input['displayName'] = displayName;
      if (bio != null) input['bio'] = bio;
      if (avatarUrl != null) input['avatarUrl'] = avatarUrl;
      if (dateOfBirth != null) {
        input['dateOfBirth'] = dateOfBirth.toIso8601String();
      }
      if (gender != null) input['gender'] = gender;

      final result = await client.mutate(
        MutationOptions(
          document: gql(ProfileQueries.updateProfile),
          variables: {'input': input},
        ),
      );

      if (result.hasException) {
        return Result.failure(
          ServerFailure(
            message: result.exception?.graphqlErrors.firstOrNull?.message ??
                'Failed to update profile',
          ),
        );
      }

      final data = result.data?['updateProfile'];
      if (data == null) {
        return Result.failure(
          ServerFailure(message: 'Failed to update profile'),
        );
      }

      final profileModel = ProfileModel.fromGraphQL(data as Map<String, dynamic>);
      final profile = Profile(
        id: profileModel.id,
        userId: profileModel.userId.isNotEmpty ? profileModel.userId : profileModel.id,
        displayName: profileModel.displayName,
        bio: profileModel.bio,
        avatarUrl: profileModel.avatarUrl,
        dateOfBirth: profileModel.dateOfBirth != null
            ? DateTime.tryParse(profileModel.dateOfBirth!)
            : null,
        gender: profileModel.gender,
      );

      return Result.success(profile);
    } catch (e) {
      return Result.failure(
        ServerFailure(message: 'Error updating profile: ${e.toString()}'),
      );
    }
  }
}

