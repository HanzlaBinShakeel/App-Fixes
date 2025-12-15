import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/user.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

/// User data model (DTO)
@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    required String id,
    required String email,
    required String name,
    String? avatarUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
}

/// Extension to convert between UserModel and User entity
extension UserModelX on UserModel {
  User toEntity() {
    return User(
      id: id,
      email: email,
      name: name,
      avatarUrl: avatarUrl,
      createdAt: createdAt ?? DateTime.now(),
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}

/// Helper to create UserModel from GraphQL response
/// Backend returns 'username' but we use 'email' in the model
/// Also 'nickname' is the display name
UserModel userModelFromGraphQLResponse(Map<String, dynamic> json) {
  return UserModel(
    id: json['id'] as String,
    email: json['username'] as String? ?? json['email'] as String? ?? '',
    name: json['nickname'] as String? ?? json['name'] as String? ?? '',
    avatarUrl: json['avatarUrl'] as String?,
    createdAt: json['createdAt'] != null 
        ? DateTime.parse(json['createdAt'] as String)
        : null,
    updatedAt: json['updatedAt'] != null
        ? DateTime.parse(json['updatedAt'] as String)
        : null,
  );
}

extension UserX on User {
  UserModel toModel() {
    return UserModel(
      id: id,
      email: email,
      name: name,
      avatarUrl: avatarUrl,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

