class UserModel {
  final String username;
  final String email;
  final String password;
  final String? profileImageUrl;
  final String? bio;
  final List<String> following;

  UserModel({
    required this.username,
    required this.email,
    required this.password,
    this.profileImageUrl,
    this.bio,
    this.following = const [],
  });

  UserModel copyWith({
    String? username,
    String? email,
    String? password,
    String? profileImageUrl,
    String? bio,
    List<String>? following,
  }) {
    return UserModel(
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      bio: bio ?? this.bio,
      following: following ?? this.following,
    );
  }
}
