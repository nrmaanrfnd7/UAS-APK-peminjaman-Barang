import 'package:flutter/material.dart';
import '../models/product.dart';

class AddDataScreen extends StatefulWidget {
  const AddDataScreen({super.key});

  @override
  State<AddDataScreen> createState() => _AddDataScreenState();
}

class _AddDataScreenState extends State<AddDataScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _penulisController = TextEditingController();
  final _tahunController = TextEditingController();
  final _jumlahController = TextEditingController(text: '1');
  final _coverController = TextEditingController();

  String? _selectedKategori;
  String? _selectedStatus = 'tersedia';
  bool _isSubmitting = false;

  final List<String> _kategoriOptions = [
    'Novel',
    'Teknologi',
    'Fiksi',
    'Pendidikan',
    'Self-Help',
    'Non-Fiksi',
    'Lainnya',
  ];
  @override
  void initState() {
    super.initState();
    _jumlahController.addListener(_onJumlahChanged);
    _onJumlahChanged();
  }

  @override
  void dispose() {
    _jumlahController.removeListener(_onJumlahChanged);
    _judulController.dispose();
    _penulisController.dispose();
    _tahunController.dispose();
    _jumlahController.dispose();
    _coverController.dispose();
    super.dispose();
  }

  void _onJumlahChanged() {
    final stok = int.tryParse(_jumlahController.text.trim());
    final computedStatus = (stok != null && stok > 0) ? 'tersedia' : 'dipinjam';
    if (_selectedStatus != computedStatus) {
      setState(() {
        _selectedStatus = computedStatus;
      });
    }
  }

  String? _validateJudul(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Judul buku wajib diisi';
    }
    if (value.trim().length < 3) {
      return 'Judul minimal 3 karakter';
    }
    return null;
  }

  String? _validatePenulis(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama penulis wajib diisi';
    }
    if (value.trim().length < 3) {
      return 'Nama penulis minimal 3 karakter';
    }
    return null;
  }

  String? _validateTahun(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Tahun terbit wajib diisi';
    }
    final tahun = int.tryParse(value);
    if (tahun == null) {
      return 'Tahun terbit harus berupa angka';
    }
    if (tahun < 1900 || tahun > DateTime.now().year + 1) {
      return 'Masukkan tahun terbit yang valid';
    }
    return null;
  }

  String? _validateCover(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final trimmed = value.trim();
    final isValidUrl = trimmed.startsWith('http://') || trimmed.startsWith('https://');
    if (!isValidUrl) {
      return 'Link cover harus berupa URL yang valid';
    }
    return null;
  }

  String? _validateJumlah(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Jumlah buku wajib diisi';
    }
    final stok = int.tryParse(value.trim());
    if (stok == null) {
      return 'Jumlah harus berupa angka';
    }
    if (stok < 0) {
      return 'Jumlah tidak boleh negatif';
    }
    return null;
  }

  void _clearForm() {
    _judulController.clear();
    _penulisController.clear();
    _tahunController.clear();
    _jumlahController.text = '1';
    _coverController.clear();
    setState(() {
      _selectedKategori = null;
      _selectedStatus = 'tersedia';
    });
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedKategori == null) {
        _showSnackBar('Kategori wajib diisi', isError: true);
        return;
      }
      if (_selectedStatus == null) {
        _showSnackBar('Status wajib diisi', isError: true);
        return;
      }

      setState(() {
        _isSubmitting = true;
      });

      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
      });

      final jumlah = int.parse(_jumlahController.text.trim());
      final computedStatus = jumlah > 0 ? 'tersedia' : 'dipinjam';
      final newProduct = Product(
        id: Product.nextId(),
        name: _judulController.text.trim(),
        image: _coverController.text.trim().isEmpty
            ? null
            : _coverController.text.trim(),
        category: _selectedKategori!,
        penulis: _penulisController.text.trim(),
        tahunTerbit: _tahunController.text.trim(),
        status: computedStatus,
        jumlah: jumlah,
      );

      await Product.addProduct(newProduct);

      _showSnackBar('✅ Data berhasil ditambahkan!', isError: false);

      _clearForm();

      // Tutup form dan kembali ke Kelola Buku
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      final args = ModalRoute.of(context)?.settings.arguments;
      final fromManageBooks =
          args is Map && (args['fromManageBooks'] as bool? ?? false);

      if (fromManageBooks) {
        Navigator.pop(context, true);
      } else {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/manage-books',
          ModalRoute.withName('/admin-dashboard'),
        );
      }
    } else {
      _showSnackBar('❌ Mohon lengkapi semua field dengan benar', isError: true);
    }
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

  Widget _buildStatusIndicator(bool isDark) {
    final isTersedia = _selectedStatus == 'tersedia';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status Otomatis',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white70 : Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isTersedia
                ? Colors.green.withOpacity(0.1)
                : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isTersedia ? Colors.green : Colors.red,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isTersedia ? Icons.check_circle : Icons.remove_circle,
                color: isTersedia ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isTersedia ? 'Tersedia' : 'Dipinjam',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isTersedia ? Colors.green : Colors.red,
                    ),
                  ),
                  Text(
                    isTersedia
                        ? 'Buku dapat dipinjam member'
                        : 'Stok buku sedang kosong',
                    style: TextStyle(
                      fontSize: 12,
                      color: isTersedia ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    bool isRequired = true,
    String? hint,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
            children: [
              if (isRequired)
                const TextSpan(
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
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: isDark ? Colors.white30 : Colors.grey[400]),
            filled: true,
            fillColor: isDark ? const Color(0xFF2C2C2C) : Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: isDark ? const Color(0xFF424242) : Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: isDark ? const Color(0xFF424242) : Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFFDB813), width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
    required String hint,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : Colors.black87,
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
        DropdownButtonFormField<String>(
          value: value,
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                  item,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black87)
              ),
            );
          }).toList(),
          onChanged: onChanged,
          dropdownColor: isDark ? const Color(0xFF2C2C2C) : Colors.white,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: isDark ? Colors.white30 : Colors.grey[400]),
            filled: true,
            fillColor: isDark ? const Color(0xFF2C2C2C) : Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: isDark ? const Color(0xFF424242) : Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: isDark ? const Color(0xFF424242) : Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFFDB813), width: 2),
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
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.only(top: 50, left: 20, right: 20, bottom: 20),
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
                  color: Colors.black.withOpacity(0.05),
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
                    'Tambah Data',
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
                    _buildTextField(
                      label: 'Judul Buku',
                      controller: _judulController,
                      validator: _validateJudul,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 20),

                    _buildTextField(
                      label: 'Penulis',
                      controller: _penulisController,
                      validator: _validatePenulis,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 20),

                    _buildDropdown(
                      label: 'Kategori',
                      value: _selectedKategori,
                      items: _kategoriOptions,
                      onChanged: (value) {
                        setState(() {
                          _selectedKategori = value;
                        });
                      },
                      hint: 'Pilih kategori',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 20),

                    _buildTextField(
                      label: 'Tahun Terbit',
                      controller: _tahunController,
                      validator: _validateTahun,
                      keyboardType: TextInputType.number,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 20),

                    _buildTextField(
                      label: 'Jumlah Buku',
                      controller: _jumlahController,
                      validator: _validateJumlah,
                      keyboardType: TextInputType.number,
                      hint: 'Jumlah stok tersedia',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 20),

                    _buildStatusIndicator(isDark),
                    const SizedBox(height: 20),

                    _buildTextField(
                      label: 'Link Cover (opsional)',
                      controller: _coverController,
                      validator: _validateCover,
                      isRequired: false,
                      isDark: isDark,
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
                        shadowColor: Colors.black26,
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
                                Text('MENYIMPAN...'),
                              ],
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add, size: 20),
                                SizedBox(width: 8),
                                Text('TAMBAH'),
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
