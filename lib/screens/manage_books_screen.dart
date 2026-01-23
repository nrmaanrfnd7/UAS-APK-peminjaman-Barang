import 'package:flutter/material.dart';
import '../models/product.dart';
import 'add_data_screen.dart';

class ManageBooksScreen extends StatefulWidget {
  const ManageBooksScreen({super.key});

  @override
  State<ManageBooksScreen> createState() => _ManageBooksScreenState();
}

class _EditProductSheet extends StatefulWidget {
  const _EditProductSheet({
    required this.product,
    required this.kategoriOptions,
  });

  final Product product;
  final List<String> kategoriOptions;

  @override
  State<_EditProductSheet> createState() => _EditProductSheetState();
}

class _EditProductSheetState extends State<_EditProductSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulController;
  late final TextEditingController _penulisController;
  late final TextEditingController _tahunController;
  late final TextEditingController _jumlahController;
  late final TextEditingController _coverController;

  String? _selectedKategori;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _judulController = TextEditingController(text: product.name);
    _penulisController = TextEditingController(text: product.penulis);
    _tahunController = TextEditingController(text: product.tahunTerbit);
    _jumlahController = TextEditingController(text: product.jumlah.toString());
    _coverController = TextEditingController(text: product.image ?? '');
    _selectedKategori = product.category;

    _jumlahController.addListener(_handleJumlahChanged);
  }

  @override
  void dispose() {
    _jumlahController.removeListener(_handleJumlahChanged);
    _judulController.dispose();
    _penulisController.dispose();
    _tahunController.dispose();
    _jumlahController.dispose();
    _coverController.dispose();
    super.dispose();
  }

  void _handleJumlahChanged() {
    if (!mounted) return;
    setState(() {});
  }

  String _computeStatus() {
    final stok = int.tryParse(_jumlahController.text.trim());
    return (stok != null && stok > 0) ? 'tersedia' : 'dipinjam';
  }

  bool _isValidYear(String value) {
    final year = int.tryParse(value);
    if (year == null) return false;
    return year >= 1900 && year <= DateTime.now().year + 1;
  }

  bool _isValidUrl(String value) {
    return value.startsWith('http://') || value.startsWith('https://');
  }

  Future<void> _handleSubmit() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    if (_selectedKategori == null || _selectedKategori!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kategori wajib dipilih'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final jumlah = int.parse(_jumlahController.text.trim());
    final updatedProduct = widget.product.copyWith(
      name: _judulController.text.trim(),
      penulis: _penulisController.text.trim(),
      category: _selectedKategori,
      tahunTerbit: _tahunController.text.trim(),
      image: _coverController.text.trim().isEmpty
          ? null
          : _coverController.text.trim(),
      status: _computeStatus(),
      jumlah: jumlah,
    );

    await Product.updateProduct(updatedProduct);

    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final status = _computeStatus();
    final isTersedia = status == 'tersedia';
    final statusColor = isTersedia ? Colors.green : Colors.orange;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Edit Buku',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _judulController,
              decoration: const InputDecoration(
                labelText: 'Judul Buku',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Judul wajib diisi';
                }
                if (value.trim().length < 3) {
                  return 'Judul minimal 3 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _penulisController,
              decoration: const InputDecoration(
                labelText: 'Penulis',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Penulis wajib diisi';
                }
                if (value.trim().length < 3) {
                  return 'Penulis minimal 3 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedKategori,
              items: widget.kategoriOptions
                  .map(
                    (kategori) => DropdownMenuItem(
                      value: kategori,
                      child: Text(kategori),
                    ),
                  )
                  .toList(),
              decoration: const InputDecoration(
                labelText: 'Kategori',
                hintText: 'Pilih kategori',
              ),
              onChanged: (value) {
                setState(() {
                  _selectedKategori = value;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Kategori wajib dipilih';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _tahunController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Tahun Terbit',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Tahun terbit wajib diisi';
                }
                if (!_isValidYear(value.trim())) {
                  return 'Masukkan tahun terbit yang valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _jumlahController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah Buku',
                hintText: 'Jumlah stok tersedia',
              ),
              validator: (value) {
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
              },
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha:0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: statusColor),
              ),
              child: Row(
                children: [
                  Icon(
                    isTersedia ? Icons.check_circle : Icons.warning,
                    color: statusColor,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    isTersedia ? 'Tersedia' : 'Dipinjam',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Status mengikuti stok: stok > 0 = tersedia, stok = 0 = dipinjam',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _coverController,
              decoration: const InputDecoration(
                labelText: 'Link Cover (opsional)',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return null;
                }
                if (!_isValidUrl(value.trim())) {
                  return 'Link cover harus berupa URL yang valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      if (!mounted) return;
                      Navigator.of(context).pop(false);
                    },
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _handleSubmit,
                    child: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Simpan Perubahan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ManageBooksScreenState extends State<ManageBooksScreen> {
  late List<Product> _products;
  final List<String> _kategoriOptions = const [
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
    _products = Product.getProducts();
  }

  Future<void> _showEditProductModal(Product product) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: _EditProductSheet(
            product: product,
            kategoriOptions: _kategoriOptions,
          ),
        );
      },
    );

    if (result == true && mounted) {
      final latestProducts = Product.getProducts();
      setState(() {
        _products = latestProducts;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Buku berhasil diperbarui'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _refreshProducts() async {
    if (!mounted) return;
    setState(() {
      _products = Product.getProducts();
    });
  }

  void _deleteProduct(int id) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Apakah Anda yakin ingin menghapus buku ini?'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              await Product.removeProduct(id);
              if (!mounted) return;
              setState(() {
                _products = Product.getProducts();
              });
              // Use state context which is guarded by !mounted check
              Navigator.of(context).pop(); 
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Buku berhasil dihapus'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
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
                    'Kelola Buku',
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

          // List Buku
          Expanded(
            child: _products.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 80,
                          color: isDark ? Colors.white24 : Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Belum ada buku',
                          style: TextStyle(
                            fontSize: 16,
                            color: isDark ? Colors.white70 : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _products.length,
                    itemBuilder: (context, index) {
                      final product = _products[index];
                      return Card(
                        color: Theme.of(context).cardColor,
                        margin: const EdgeInsets.only(bottom: 16),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 96,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    AspectRatio(
                                      aspectRatio: 0.75,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: product.image != null
                                            ? Image.network(
                                                product.image!,
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error, stackTrace) {
                                                  return Container(
                                                    color: isDark ? Colors.grey[800] : Colors.grey[200],
                                                    child: Icon(Icons.book, size: 32, color: isDark ? Colors.white54 : Colors.grey),
                                                  );
                                                },
                                              )
                                            : Container(
                                                color: isDark ? Colors.grey[800] : Colors.grey[200],
                                                child: Icon(Icons.book, size: 32, color: isDark ? Colors.white54 : Colors.grey),
                                              ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: () => _showEditProductModal(product),
                                            style: OutlinedButton.styleFrom(
                                              padding: const EdgeInsets.symmetric(vertical: 10),
                                              minimumSize: const Size(0, 40),
                                              foregroundColor: isDark ? const Color(0xFFFDB813) : Colors.blueGrey,
                                              side: BorderSide(color: isDark ? const Color(0xFFFDB813).withOpacity(0.5) : Colors.blueGrey.withOpacity(0.5)),
                                            ),
                                            child: const Icon(Icons.edit, size: 20),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: () => _deleteProduct(product.id),
                                            style: OutlinedButton.styleFrom(
                                              padding: const EdgeInsets.symmetric(vertical: 10),
                                              minimumSize: const Size(0, 40),
                                              foregroundColor: Colors.red,
                                              side: const BorderSide(color: Colors.red),
                                            ),
                                            child: const Icon(Icons.delete, size: 20),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: isDark ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Penulis: ${product.penulis}',
                                      style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : Colors.black87),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Kategori: ${product.category}',
                                      style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : Colors.black87),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Tahun Terbit: ${product.tahunTerbit}',
                                      style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : Colors.black87),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Jumlah: ${product.jumlah}',
                                      style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : Colors.black87),
                                    ),
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: product.status == 'tersedia'
                                                ? Colors.green.withOpacity(0.15)
                                                : Colors.orange.withOpacity(0.15),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            product.status == 'tersedia'
                                                ? 'Tersedia'
                                                : 'Dipinjam',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: product.status == 'tersedia'
                                                  ? Colors.green
                                                  : Colors.orange,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isDark 
                                                ? Colors.white.withOpacity(0.1) 
                                                : Colors.blueGrey.withOpacity(0.12),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            'Stok: ${product.jumlah}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: isDark ? Colors.white70 : Colors.blueGrey,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (context) => const AddDataScreen(),
              settings: const RouteSettings(
                arguments: {'fromManageBooks': true},
              ),
            ),
          );
          if (result == true) {
            await _refreshProducts();
          }
        },
        backgroundColor: const Color(0xFFFDB813),
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Buku'),
      ),
    );
  }
}
