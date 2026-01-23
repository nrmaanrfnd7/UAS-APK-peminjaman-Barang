class User {
  final String username;
  final String password;
  final String role; // 'admin' atau 'user'
  final String nama;
  final String? panggilan;
  final String? ttl;
  final String? alamat;

  User({
    required this.username,
    required this.password,
    required this.role,
    required this.nama,
    this.panggilan,
    this.ttl,
    this.alamat,
  });

  bool isAdmin() => role == 'admin';
  bool isUser() => role == 'user';

  User copyWith({
    String? username,
    String? password,
    String? role,
    String? nama,
    String? panggilan,
    String? ttl,
    String? alamat,
  }) {
    return User(
      username: username ?? this.username,
      password: password ?? this.password,
      role: role ?? this.role,
      nama: nama ?? this.nama,
      panggilan: panggilan ?? this.panggilan,
      ttl: ttl ?? this.ttl,
      alamat: alamat ?? this.alamat,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
      'role': role,
      'nama': nama,
      'panggilan': panggilan,
      'ttl': ttl,
      'alamat': alamat,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      username: json['username'],
      password: json['password'],
      role: json['role'],
      nama: json['nama'],
      panggilan: json['panggilan'],
      ttl: json['ttl'],
      alamat: json['alamat'],
    );
  }
}
