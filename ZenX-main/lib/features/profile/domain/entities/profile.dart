import '../../../../core/domain/entity.dart';

/// Profile entity
class Profile extends Entity {
  final String id;
  final String userId;
  final String? displayName;
  final String? bio;
  final String? avatarUrl;
  final DateTime? dateOfBirth;
  final String? gender;

  const Profile({
    required this.id,
    required this.userId,
    this.displayName,
    this.bio,
    this.avatarUrl,
    this.dateOfBirth,
    this.gender,
  });

  @override
  List<Object?> get props => [id, userId, displayName, bio, avatarUrl, dateOfBirth, gender];
}

