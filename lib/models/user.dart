class User {
  final String username;
  final String password;
  final String role; // 'admin' atau 'user'
  final String nama;

  User({
    required this.username,
    required this.password,
    required this.role,
    required this.nama,
  });

  bool isAdmin() => role == 'admin';
  bool isUser() => role == 'user';
}
