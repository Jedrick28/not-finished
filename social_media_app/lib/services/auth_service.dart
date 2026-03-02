import '../models/user_model.dart';

class AuthService {
  static final List<UserModel> _registeredUsers = [];
  static UserModel? currentUser;

  static bool register(String username, String email, String password) {
    if (_registeredUsers.any((user) => user.email == email)) {
      return false;
    }
    _registeredUsers.add(UserModel(
      username: username,
      email: email,
      password: password,
    ));
    return true;
  }

  static bool login(String email, String password) {
    try {
      final user = _registeredUsers.firstWhere(
        (user) => user.email == email && user.password == password
      );
      currentUser = user;
      return true;
    } catch (e) {
      return false;
    }
  }

  static void logout() {
    currentUser = null;
  }

  static void followUser(String username) {
    if (currentUser != null) {
      List<String> newFollowing = List.from(currentUser!.following);
      if (!newFollowing.contains(username)) {
        newFollowing.add(username);
        currentUser = currentUser!.copyWith(following: newFollowing);
        
        // Update in "database"
        int index = _registeredUsers.indexWhere((u) => u.email == currentUser!.email);
        if (index != -1) {
          _registeredUsers[index] = currentUser!;
        }
      }
    }
  }
}
