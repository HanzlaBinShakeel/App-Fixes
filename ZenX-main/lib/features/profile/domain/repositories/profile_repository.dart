import '../../../../core/domain/repository.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/profile.dart';

/// Profile repository interface
abstract class ProfileRepository implements Repository {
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

