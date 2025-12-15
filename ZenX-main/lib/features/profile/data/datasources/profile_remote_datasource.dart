import '../../../../core/utils/result.dart';
import '../../domain/entities/profile.dart';

/// Profile remote data source interface
abstract class ProfileRemoteDataSource {
  /// Get user profile
  AsyncResult<Profile> getProfile();

  /// Update user profile
  AsyncResult<Profile> updateProfile({
    String? displayName,
    String? bio,
    String? avatarUrl,
    DateTime? dateOfBirth,
    String? gender,
  });
}

