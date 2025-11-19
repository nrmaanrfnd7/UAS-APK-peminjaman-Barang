import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class Borrower {
  final int id;
  final String? image;
  final String nama;
  final String barang;
  final int jumlah;
  final String tanggalPinjam;
  final String tanggalKembali;
  final String status;
  final String username;

  Borrower({
    required this.id,
    this.image,
    required this.nama,
    required this.barang,
    required this.jumlah,
    required this.tanggalPinjam,
    required this.tanggalKembali,
    required this.status,
    required this.username,
  });

  Borrower copyWith({
    int? id,
    String? image,
    String? nama,
    String? barang,
    int? jumlah,
    String? tanggalPinjam,
    String? tanggalKembali,
    String? status,
    String? username,
  }) {
    return Borrower(
      id: id ?? this.id,
      image: image ?? this.image,
      nama: nama ?? this.nama,
      barang: barang ?? this.barang,
      jumlah: jumlah ?? this.jumlah,
      tanggalPinjam: tanggalPinjam ?? this.tanggalPinjam,
      tanggalKembali: tanggalKembali ?? this.tanggalKembali,
      status: status ?? this.status,
      username: username ?? this.username,
    );
  }

  static List<Borrower> _borrowers = [];

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString('borrowers');
    if (stored != null) {
      final List<dynamic> decoded = jsonDecode(stored) as List<dynamic>;
      _borrowers = decoded
          .map((item) => Borrower.fromJson(item as Map<String, dynamic>))
          .toList();
    }
  }

  static Future<void> _persistBorrowers() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_borrowers.map((b) => b.toJson()).toList());
    await prefs.setString('borrowers', encoded);
  }

  static List<Borrower> getBorrowers() => List.unmodifiable(_borrowers);

  static Future<void> addBorrower(Borrower borrower) async {
    _borrowers.insert(0, borrower);
    await _persistBorrowers();
  }

  static Borrower? findById(int id) {
    try {
      return _borrowers.firstWhere((borrower) => borrower.id == id);
    } catch (_) {
      return null;
    }
  }

  static Future<void> updateBorrower(Borrower updatedBorrower) async {
    final index = _borrowers.indexWhere((borrower) => borrower.id == updatedBorrower.id);
    if (index != -1) {
      _borrowers[index] = updatedBorrower;
      await _persistBorrowers();
    }
  }

  static Future<void> removeBorrower(int id) async {
    _borrowers.removeWhere((borrower) => borrower.id == id);
    await _persistBorrowers();
  }

  static int nextId() {
    if (_borrowers.isEmpty) {
      return 1;
    }
    final highestId =
        _borrowers.map((borrower) => borrower.id).reduce((a, b) => a > b ? a : b);
    return highestId + 1;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image': image,
      'nama': nama,
      'barang': barang,
      'jumlah': jumlah,
      'tanggalPinjam': tanggalPinjam,
      'tanggalKembali': tanggalKembali,
      'status': status,
      'username': username,
    };
  }

  factory Borrower.fromJson(Map<String, dynamic> json) {
    return Borrower(
      id: json['id'] as int,
      image: json['image'] as String?,
      nama: json['nama'] as String,
      barang: json['barang'] as String,
      jumlah: json['jumlah'] as int,
      tanggalPinjam: json['tanggalPinjam'] as String,
      tanggalKembali: json['tanggalKembali'] as String,
      status: json['status'] as String,
      username: json['username'] as String,
    );
  }
}
