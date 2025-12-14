import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

/// Represents a user in the application.
/// 
/// This model is fully JSON-serializable and compatible with Supabase.
@JsonSerializable()
class AppUser {
  final String id;
  final String name;
  final String email;
  final String avatarUrl;
  final String role;

  /// Creates a new [AppUser] instance.
  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.role,
  });

  /// Creates an [AppUser] instance from a JSON map.
  factory AppUser.fromJson(Map<String, dynamic> json) =>
      _$AppUserFromJson(json);

  /// Converts this user into a JSON map.
  Map<String, dynamic> toJson() => _$AppUserToJson(this);

  /// Creates a new user with modified fields.
  /// 
  /// All unspecified fields will keep their previous values.
  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarUrl,
    String? role,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
    );
  }

  /// Returns true if the user has admin privileges.
  bool get isAdmin => role.toLowerCase() == 'admin';

  /// Returns true if the user has editor privileges.
  bool get isEditor => role.toLowerCase() == 'editor' || isAdmin;

  /// A readable debug representation.
  @override
  String toString() {
    return 'AppUser(id: $id, name: $name, email: $email, role: $role)';
  }
}
