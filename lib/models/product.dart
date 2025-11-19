import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class Product {
  final int id;
  final String name;
  final String? image;
  final String category;
  final String penulis;
  final String tahunTerbit;
  final String status; // 'tersedia' atau 'dipinjam'
  final int jumlah;

  Product({
    required this.id,
    required this.name,
    this.image,
    required this.category,
    required this.penulis,
    required this.tahunTerbit,
    this.status = 'tersedia',
    required this.jumlah,
  });

  Product copyWith({
    int? id,
    String? name,
    String? image,
    String? category,
    String? penulis,
    String? tahunTerbit,
    String? status,
    int? jumlah,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      image: image ?? this.image,
      category: category ?? this.category,
      penulis: penulis ?? this.penulis,
      tahunTerbit: tahunTerbit ?? this.tahunTerbit,
      status: status ?? this.status,
      jumlah: jumlah ?? this.jumlah,
    );
  }

  static List<Product> _products = [
    Product(
      id: 1,
      name: 'Laskar Pelangi',
      image:
          'https://images.tokopedia.net/img/cache/700/VqbcmM/2021/10/26/1c8e5e5f-3c6c-4f7a-8e5e-5c5c5c5c5c5c.jpg',
      category: 'Novel',
      penulis: 'Andrea Hirata',
      tahunTerbit: '2005',
      status: 'tersedia',
      jumlah: 5,
    ),
    Product(
      id: 2,
      name: 'Bumi Manusia',
      image:
          'https://images.tokopedia.net/img/cache/700/product-1/2019/12/4/5c5c5c5c5c5c5c5c5c5c5c5c5c5c5c5c.jpg',
      category: 'Novel',
      penulis: 'Pramoedya Ananta Toer',
      tahunTerbit: '1980',
      status: 'tersedia',
      jumlah: 3,
    ),
    Product(
      id: 3,
      name: 'Algoritma & Pemrograman',
      image:
          'https://images.tokopedia.net/img/cache/700/product-1/2020/8/12/5f33e5c5c5c5c5c5c5c5c5c5c5c5c5c5.jpg',
      category: 'Teknologi',
      penulis: 'Dr. Munir',
      tahunTerbit: '2019',
      status: 'tersedia',
      jumlah: 6,
    ),
    Product(
      id: 4,
      name: 'Harry Potter',
      image:
          'https://images.tokopedia.net/img/cache/700/product-1/2020/9/15/5f60c5c5c5c5c5c5c5c5c5c5c5c5c5c5.jpg',
      category: 'Fiksi',
      penulis: 'J.K. Rowling',
      tahunTerbit: '1997',
      status: 'tersedia',
      jumlah: 4,
    ),
    Product(
      id: 5,
      name: 'Matematika Dasar',
      image:
          'https://images.tokopedia.net/img/cache/700/product-1/2021/1/20/6008c5c5c5c5c5c5c5c5c5c5c5c5c5c5.jpg',
      category: 'Pendidikan',
      penulis: 'Prof. Suparno',
      tahunTerbit: '2020',
      status: 'tersedia',
      jumlah: 6,
    ),
    Product(
      id: 6,
      name: 'Filosofi Teras',
      image:
          'https://images.tokopedia.net/img/cache/700/product-1/2021/3/10/6049c5c5c5c5c5c5c5c5c5c5c5c5c5c5.jpg',
      category: 'Self-Help',
      penulis: 'Henry Manampiring',
      tahunTerbit: '2018',
      status: 'tersedia',
      jumlah: 3,
    ),
  ];

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString('products');
    if (stored != null) {
      final List<dynamic> decoded = jsonDecode(stored) as List<dynamic>;
      _products = decoded
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
    }
  }

  static Future<void> _persistProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_products.map((p) => p.toJson()).toList());
    await prefs.setString('products', encoded);
  }

  static List<Product> getProducts() => List.unmodifiable(_products);

  static Product? findById(int id) {
    try {
      return _products.firstWhere((product) => product.id == id);
    } catch (_) {
      return null;
    }
  }

  static Future<void> addProduct(Product product) async {
    _products.insert(0, product);
    await _persistProducts();
  }

  static Future<void> updateProduct(Product updatedProduct) async {
    final index = _products.indexWhere((product) => product.id == updatedProduct.id);
    if (index != -1) {
      _products[index] = updatedProduct;
      await _persistProducts();
    }
  }

  static Future<void> updateProductByName(
    String name, {
    String? status,
    int? jumlah,
  }) async {
    final index = _products.indexWhere(
      (product) => product.name.toLowerCase() == name.toLowerCase(),
    );
    if (index != -1) {
      _products[index] = _products[index].copyWith(
        status: status,
        jumlah: jumlah,
      );
      await _persistProducts();
    }
  }

  static Future<void> removeProduct(int id) async {
    _products.removeWhere((product) => product.id == id);
    await _persistProducts();
  }

  static Future<void> decreaseStock(int id, int amount) async {
    final index = _products.indexWhere((product) => product.id == id);
    if (index != -1) {
      final product = _products[index];
      final newJumlah = (product.jumlah - amount).clamp(0, 9999).toInt();
      final newStatus = newJumlah <= 0 ? 'dipinjam' : product.status;
      _products[index] = product.copyWith(
        jumlah: newJumlah,
        status: newStatus,
      );
      await _persistProducts();
    }
  }

  static Future<void> restoreStock(int id, int amount) async {
    final index = _products.indexWhere((product) => product.id == id);
    if (index != -1) {
      final product = _products[index];
      final newJumlah = (product.jumlah + amount).clamp(0, 9999).toInt();
      final newStatus = newJumlah > 0 ? 'tersedia' : product.status;
      _products[index] = product.copyWith(
        jumlah: newJumlah,
        status: newStatus,
      );
      await _persistProducts();
    }
  }

  static Product? findByName(String name) {
    try {
      return _products.firstWhere(
        (product) => product.name.toLowerCase() == name.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  static int nextId() {
    if (_products.isEmpty) {
      return 1;
    }
    final highestId = _products.map((product) => product.id).reduce((a, b) => a > b ? a : b);
    return highestId + 1;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'category': category,
      'penulis': penulis,
      'tahunTerbit': tahunTerbit,
      'status': status,
      'jumlah': jumlah,
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      name: json['name'] as String,
      image: json['image'] as String?,
      category: json['category'] as String,
      penulis: json['penulis'] as String,
      tahunTerbit: json['tahunTerbit'] as String,
      status: json['status'] as String,
      jumlah: json['jumlah'] as int,
    );
  }
}
