import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../models/borrower.dart';
import '../models/product.dart';
import '../services/auth_service.dart';

class BorrowFormScreen extends StatefulWidget {
  const BorrowFormScreen({super.key});

  @override
  State<BorrowFormScreen> createState() => _BorrowFormScreenState();
}

class _BorrowFormScreenState extends State<BorrowFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _peminjamController = TextEditingController();
  final _barangController = TextEditingController();
  final _jumlahController = TextEditingController();

  DateTime? _tanggalPinjam;
  DateTime? _tanggalKembali;
  bool _isSubmitting = false;
  Product? _selectedProduct;

  @override
  void initState() {
    super.initState();
    // Check akan dilakukan di didChangeDependencies
    initializeDateFormatting('id_ID', null);

    _jumlahController.text = ''; // Kosongkan input jumlah

    final currentUser = AuthService.getCurrentUser();
    // if (currentUser != null) {
    //   _peminjamController.text = currentUser.nama; // Kosongkan nama peminjam
    // }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Ambil product dari arguments
    final args = ModalRoute.of(context)?.settings.arguments;
    
    if (args != null && args is Product) {
      _selectedProduct = args;
      // Pre-fill nama barang dengan nama product
      _barangController.text = _selectedProduct!.name;
    } else if (_selectedProduct == null) {
      // Jika tidak ada product dipilih, redirect ke products
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Silakan pilih buku terlebih dahulu'),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pushReplacementNamed(context, '/products');
      });
    }
  }

  @override
  void dispose() {
    _peminjamController.dispose();
    _barangController.dispose();
    _jumlahController.dispose();
    super.dispose();
  }

  String? _validatePeminjam(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama peminjam wajib diisi';
    }
    if (value.trim().length < 3) {
      return 'Nama minimal 3 karakter';
    }
    return null;
  }

  String? _validateBarang(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Barang yang dipinjam wajib diisi';
    }
    return null;
  }

  String? _validateJumlah(String? value) {
    if (value == null || value.isEmpty) {
      return 'Jumlah wajib diisi';
    }
    final jumlah = int.tryParse(value);
    if (jumlah == null) {
      return 'Jumlah harus berupa angka';
    }
    if (jumlah < 1) {
      return 'Jumlah minimal 1';
    }
    return null;
  }

  Future<void> _selectDate(BuildContext context, bool isPinjam) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(DateTime.now().year + 5),

    );

    if (picked != null) {
      setState(() {
        if (isPinjam) {
          _tanggalPinjam = picked;
          // Reset tanggal kembali if it's before tanggal pinjam
          if (_tanggalKembali != null &&
              _tanggalKembali!.isBefore(_tanggalPinjam!)) {
            _tanggalKembali = null;
          }
        } else {
          _tanggalKembali = picked;
        }
      });
    }
  }

  Future<void> _handleSubmit() async {
    bool isValid = _formKey.currentState!.validate();

    if (_tanggalPinjam == null) {
      _showSnackBar('Tanggal pinjam wajib diisi', isError: true);
      isValid = false;
    }

    if (_tanggalKembali == null) {
      _showSnackBar('Tanggal kembali wajib diisi', isError: true);
      isValid = false;
    }

    if (_tanggalPinjam != null &&
        _tanggalKembali != null &&
        !_tanggalKembali!.isAfter(_tanggalPinjam!)) {
      _showSnackBar('Tanggal kembali harus setelah tanggal pinjam',
          isError: true);
      isValid = false;
    }

    if (!isValid) {
      _showSnackBar('❌ Mohon lengkapi semua field dengan benar',
          isError: true);
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final currentUser = AuthService.getCurrentUser();
    final borrowerId = Borrower.nextId();
    final borrowerName = _peminjamController.text.trim();
    final barang = _barangController.text.trim();
    final jumlah = int.parse(_jumlahController.text);
    final tanggalPinjamFormatted =
        DateFormat('dd MMMM yyyy', 'id_ID').format(_tanggalPinjam!);
    final tanggalKembaliFormatted =
        DateFormat('dd MMMM yyyy', 'id_ID').format(_tanggalKembali!);

    Product? productToUpdate;
    if (_selectedProduct != null) {
      productToUpdate = Product.findById(_selectedProduct!.id);
    }
    productToUpdate ??= Product.findByName(barang);

    if (productToUpdate == null) {
      _showSnackBar('Produk tidak ditemukan', isError: true);
      setState(() {
        _isSubmitting = false;
      });
      return;
    }

    if (jumlah > productToUpdate.jumlah) {
      _showSnackBar(
        'Stok tidak mencukupi. Sisa stok: ${productToUpdate.jumlah}',
        isError: true,
      );
      setState(() {
        _isSubmitting = false;
      });
      return;
    }

    final borrower = Borrower(
      id: borrowerId,
      image: null,
      nama: borrowerName,
      barang: barang,
      jumlah: jumlah,
      tanggalPinjam: tanggalPinjamFormatted,
      tanggalKembali: tanggalKembaliFormatted,
      status: 'active',
      username: currentUser?.username ?? 'guest',
    );

    await Borrower.addBorrower(borrower);
    await Product.decreaseStock(productToUpdate.id, jumlah);

    final updatedProduct = Product.findById(productToUpdate.id);
    if (updatedProduct != null && _selectedProduct != null) {
      _selectedProduct = updatedProduct;
    }

    await Future.delayed(const Duration(milliseconds: 400));

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    _showSnackBar('✅ Peminjaman berhasil diajukan!', isError: false);

    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    _formKey.currentState?.reset();
    _jumlahController.text = ''; // Kosongkan input jumlah
    _peminjamController.clear(); // Pastikan nama juga kosong
    _tanggalPinjam = null;
    _tanggalKembali = null;
    Navigator.pushReplacementNamed(context, '/history');
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    String? hint,
    bool readOnly = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
            children: const [
              TextSpan(
                text: ' *',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          readOnly: readOnly,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[400]),
            filled: true,
            fillColor: readOnly 
                ? (isDark ? Colors.grey[800] : Colors.grey[100]) 
                : (isDark ? const Color(0xFF2C2C2C) : Colors.white),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: isDark ? Colors.grey[700]! : Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: isDark ? Colors.grey[700]! : Colors.grey[300]!),
            ),
            suffixIcon: readOnly
                ? const Icon(Icons.lock, size: 16, color: Colors.grey)
                : null,
          ),
        ),
      ],
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
            children: const [
              TextSpan(
                text: ' *',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
              border: Border.all(color: isDark ? const Color(0xFF424242) : const Color(0xFFE0E0E0)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  date != null
                      ? DateFormat('dd MMMM yyyy', 'id_ID').format(date)
                      : 'Pilih tanggal',
                  style: TextStyle(
                    fontSize: 15,
                    color: date != null 
                        ? (isDark ? Colors.white : Colors.black87) 
                        : Colors.grey[400],
                  ),
                ),
                const Icon(
                  Icons.calendar_today,
                  color: Color(0xFFFDB813),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            padding:
                const EdgeInsets.only(top: 50, left: 20, right: 20, bottom: 20),
            decoration: BoxDecoration(
              gradient: isDark 
                ? const LinearGradient(
                    colors: [Color(0xFFB38600), Color(0xFFCC9900)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : const LinearGradient(
                    colors: [Color(0xFFFDB813), Color(0xFFFDC02F)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: Icon(Icons.arrow_back, color: isDark ? Colors.white : Colors.black87),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                 Center(
                  child: Text(
                    'Form Peminjaman',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Form
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Item Preview - Buku yang Dipilih
                    if (_selectedProduct != null)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                             Text(
                              'Buku yang Dipilih:',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark ? Colors.white70 : Colors.grey,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: _selectedProduct!.image != null
                                      ? Image.network(
                                          _selectedProduct!.image!,
                                          height: 80,
                                          width: 60,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              height: 80,
                                              width: 60,
                                              color: Colors.grey[200],
                                              child: const Icon(
                                                Icons.book,
                                                size: 30,
                                                color: Color(0xFFFDB813),
                                              ),
                                            );
                                          },
                                        )
                                      : Container(
                                          height: 80,
                                          width: 60,
                                          color: Colors.grey[200],
                                          child: const Icon(
                                            Icons.book,
                                            size: 30,
                                            color: Color(0xFFFDB813),
                                          ),
                                        ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _selectedProduct!.name,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: isDark ? Colors.white : Colors.black87,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Penulis: ${_selectedProduct!.penulis}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: isDark ? Colors.white60 : Colors.grey[600],
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Kategori: ${_selectedProduct!.category}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: isDark ? Colors.white60 : Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 24),

                    _buildTextField(
                      label: 'Peminjam',
                      controller: _peminjamController,
                      validator: _validatePeminjam,
                      hint: 'Nama peminjam',
                    ),
                    const SizedBox(height: 20),

                    _buildTextField(
                      label: 'Barang yang dipinjam',
                      controller: _barangController,
                      validator: _validateBarang,
                      hint: 'Masukkan nama barang',
                      readOnly: _selectedProduct != null, // Disable jika dari product
                    ),
                    const SizedBox(height: 20),

                    _buildTextField(
                      label: 'Jumlah',
                      controller: _jumlahController,
                      validator: _validateJumlah,
                      keyboardType: TextInputType.number,
                      hint: 'Jumlah',
                    ),
                    const SizedBox(height: 20),

                    _buildDateField(
                      label: 'Tanggal Pinjam',
                      date: _tanggalPinjam,
                      onTap: () => _selectDate(context, true),
                    ),
                    const SizedBox(height: 20),

                    _buildDateField(
                      label: 'Tanggal Kembali',
                      date: _tanggalKembali,
                      onTap: () => _selectDate(context, false),
                    ),
                    const SizedBox(height: 30),

                    // Submit Button
                    ElevatedButton(
                      onPressed: _isSubmitting ? null : _handleSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFDB813),
                        foregroundColor: Colors.black,
                        minimumSize: const Size(double.infinity, 54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                        shadowColor: const Color(0xFFFDB813).withOpacity(0.4),
                      ),
                      child: _isSubmitting
                          ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.black,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text('MENGAJUKAN...'),
                              ],
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.edit_document, size: 20),
                                SizedBox(width: 8),
                                Text('AJUKAN'),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
