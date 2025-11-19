import '../models/user.dart';

class AuthService {
  // Simulasi database users
  static final List<User> _users = [
    User(
      username: 'admin',
      password: 'admin123',
      role: 'admin',
      nama: 'Administrator',
    ),
    User(
      username: 'user',
      password: 'user123',
      role: 'user',
      nama: 'Nourman Ganteng',
    ),
    User(
      username: 'john',
      password: 'john123',
      role: 'user',
      nama: 'John Doe',
    ),
  ];

  static User? _currentUser;

  // Login function
  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    // Simulasi delay network
    await Future.delayed(const Duration(seconds: 1));

    try {
      final user = _users.firstWhere(
        (u) => u.username == username && u.password == password,
      );

      _currentUser = user;
      return {
        'success': true,
        'user': user,
        'message': 'Login berhasil!',
      };
    } catch (e) {
      return {
        'success': false,
        'user': null,
        'message': 'Login gagal, periksa kembali username dan password',
      };
    }
  }

  // Get current user
  static User? getCurrentUser() {
    return _currentUser;
  }

  // Logout function
  static void logout() {
    _currentUser = null;
  }

  // Check if logged in
  static bool isLoggedIn() {
    return _currentUser != null;
  }

  // Check if current user is admin
  static bool isAdmin() {
    return _currentUser?.isAdmin() ?? false;
  }
}
