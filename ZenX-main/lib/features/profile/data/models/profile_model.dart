import '../../domain/entities/profile.dart';

/// Profile model for GraphQL data conversion
class ProfileModel {
  final String id;
  final String userId;
  final String? displayName;
  final String? bio;
  final String? avatarUrl;
  final String? dateOfBirth;
  final String? gender;

  const ProfileModel({
    required this.id,
    required this.userId,
    this.displayName,
    this.bio,
    this.avatarUrl,
    this.dateOfBirth,
    this.gender,
  });

  factory ProfileModel.fromGraphQL(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String,
      userId: json['userId'] as String? ?? json['user_id'] as String? ?? '',
      displayName: json['displayName'] as String? ?? json['display_name'] as String?,
      bio: json['bio'] as String?,
      avatarUrl: json['avatarUrl'] as String? ?? json['avatar_url'] as String?,
      dateOfBirth: json['dateOfBirth'] as String? ?? json['date_of_birth'] as String?,
      gender: json['gender'] as String?,
    );
  }

  Profile toEntity() {
    return Profile(
      id: id,
      userId: userId,
      displayName: displayName,
      bio: bio,
      avatarUrl: avatarUrl,
      dateOfBirth: dateOfBirth != null ? DateTime.tryParse(dateOfBirth!) : null,
      gender: gender,
    );
  }

  Map<String, dynamic> toGraphQL() {
    return {
      if (displayName != null) 'displayName': displayName,
      if (bio != null) 'bio': bio,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
      if (gender != null) 'gender': gender,
    };
  }
}

