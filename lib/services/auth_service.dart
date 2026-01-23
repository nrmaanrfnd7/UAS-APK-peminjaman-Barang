import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  // Simulasi database users
  static final List<User> _users = [
    User(
      username: 'admin',
      password: 'admin123',
      role: 'admin',
      nama: 'Administrator',
      panggilan: 'Admin',
      ttl: 'Jakarta, 1 Januari 1990',
      alamat: 'Jl. Admin Pusat No. 1',
    ),
    User(
      username: 'user',
      password: 'user123',
      role: 'user',
      nama: '',
    ),
    User(
      username: 'john',
      password: 'john123',
      role: 'user',
      nama: 'John Doe',
      panggilan: 'Johnny',
      ttl: 'Surabaya, 10 November 1998',
      alamat: 'Jl. Pahlawan No. 10',
    ),
  ];

  static User? _currentUser;

  // Login function
  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    // Simulasi delay network
    await Future.delayed(const Duration(seconds: 1));

    try {
      // Check static list
      User user = _users.firstWhere(
        (u) => u.username == username && u.password == password,
      );

      // Check for saved data override
      try {
        final prefs = await SharedPreferences.getInstance();
        final String? savedUserData = prefs.getString('user_data_${user.username}');
        if (savedUserData != null) {
          final Map<String, dynamic> userMap = jsonDecode(savedUserData);
          final savedUser = User.fromJson(userMap);
          // Only use if password matches (in case mock data password changed but persisted data didn't)
          // For now we assume password logic is simple.
          if (savedUser.password == password) {
             user = savedUser;
          }
        }
      } catch (e) {
        // Ignore persistence errors
        print('Error loading saved user data: $e');
      }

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

  // Update current user
  static Future<void> updateUser(User updatedUser) async {
    if (_currentUser == null) return;
    
    // Update current user
    _currentUser = updatedUser;

    // Update in list
    final index = _users.indexWhere((u) => u.username == updatedUser.username);
    if (index != -1) {
      _users[index] = updatedUser;
    }

    // Persist changes
    try {
      final prefs = await SharedPreferences.getInstance();
      final String userJson = jsonEncode(updatedUser.toJson());
      await prefs.setString('user_data_${updatedUser.username}', userJson);
    } catch (e) {
      print('Error saving user data: $e');
    }
  }
}
