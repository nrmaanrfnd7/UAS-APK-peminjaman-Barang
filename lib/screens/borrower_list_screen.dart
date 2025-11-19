import 'package:flutter/material.dart';
import '../models/borrower.dart';
import '../models/product.dart';

class BorrowerListScreen extends StatefulWidget {
  const BorrowerListScreen({super.key});

  @override
  State<BorrowerListScreen> createState() => _BorrowerListScreenState();
}

class _BorrowerListScreenState extends State<BorrowerListScreen> {
  bool _isLoading = true;
  late List<Borrower> _borrowers;
  List<Borrower> _filteredBorrowers = [];
  final List<Map<String, String>> _statusOptions = const [
    {'value': 'active', 'label': 'Aktif'},
    {'value': 'completed', 'label': 'Selesai'},
  ];

  @override
  void initState() {
    super.initState();
    _loadBorrowers();
  }

  Future<void> _loadBorrowers() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final latest = Borrower.getBorrowers();
    setState(() {
      _borrowers = latest.toList();
      _filteredBorrowers = _borrowers.toList();
      _isLoading = false;
    });
  }

  void _updateBorrowerData() {
    final latest = Borrower.getBorrowers();
    setState(() {
      _borrowers = latest.toList();
      _filteredBorrowers = _borrowers.toList();
    });
  }

  void _handleBorrowerAction(String action, Borrower borrower) {
    switch (action) {
      case 'edit':
        _showEditStatusDialog(borrower);
        break;
      case 'delete':
        _deleteBorrower(borrower);
        break;
    }
  }

  Future<void> _showEditStatusDialog(Borrower borrower) async {
    String tempStatus = borrower.status;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Ubah Status Peminjaman'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: _statusOptions.map((option) {
                  final value = option['value']!;
                  final label = option['label']!;
                  return RadioListTile<String>(
                    value: value,
                    groupValue: tempStatus,
                    title: Text(label),
                    onChanged: (selected) {
                      if (selected == null) return;
                      setDialogState(() {
                        tempStatus = selected;
                      });
                    },
                  );
                }).toList(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true && tempStatus != borrower.status) {
      final success = _updateStockForStatusChange(borrower, tempStatus);
      if (!success) {
        return;
      }

      Borrower.updateBorrower(
        borrower.copyWith(status: tempStatus),
      );

      _updateBorrowerData();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Status peminjaman diperbarui'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _deleteBorrower(Borrower borrower) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Apakah Anda yakin ingin menghapus data peminjam ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final product = Product.findByName(borrower.barang);
              if (product != null && borrower.status == 'active') {
                Product.restoreStock(product.id, borrower.jumlah);
              }
              Borrower.removeBorrower(borrower.id);
              Navigator.pop(context);
              _updateBorrowerData();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Data peminjam berhasil dihapus'),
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

  bool _updateStockForStatusChange(Borrower borrower, String newStatus) {
    final product = Product.findByName(borrower.barang);
    if (product == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk terkait tidak ditemukan'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    final previousStatus = borrower.status;
    if (previousStatus == newStatus) {
      return true;
    }

    if (previousStatus == 'active' && newStatus != 'active') {
      Product.restoreStock(product.id, borrower.jumlah);
      return true;
    }

    if (previousStatus != 'active' && newStatus == 'active') {
      final latestProduct = Product.findByName(borrower.barang);
      if (latestProduct == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Produk terkait tidak ditemukan'),
            backgroundColor: Colors.red,
          ),
        );
        return false;
      }

      if (borrower.jumlah > latestProduct.jumlah) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Stok tersedia hanya ${latestProduct.jumlah}. Tidak dapat mengubah ke status aktif.',
            ),
            backgroundColor: Colors.red,
          ),
        );
        return false;
      }

      Product.decreaseStock(latestProduct.id, borrower.jumlah);
      return true;
    }

    return true;
  }

  Widget _buildBorrowerCard(Borrower borrower, int index) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + (index * 100)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value,
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Avatar/Image
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: borrower.image != null
                            ? null
                            : const LinearGradient(
                                colors: [Color(0xFFFDB813), Color(0xFFFDC02F)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                      ),
                      child: borrower.image != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                borrower.image!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Center(
                                    child: Icon(
                                      Icons.person,
                                      size: 35,
                                      color: Colors.white,
                                    ),
                                  );
                                },
                              ),
                            )
                          : const Center(
                              child: Icon(
                                Icons.person,
                                size: 35,
                                color: Colors.white,
                              ),
                            ),
                    ),
                    const SizedBox(width: 16),

                    // Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  borrower.nama,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: borrower.status == 'active'
                                          ? Colors.green.withOpacity(0.15)
                                          : Colors.grey.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          borrower.status == 'active'
                                              ? Icons.check_circle
                                              : Icons.cancel,
                                          size: 14,
                                          color: borrower.status == 'active'
                                              ? Colors.green
                                              : Colors.grey,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          borrower.status == 'active'
                                              ? 'Aktif'
                                              : 'Selesai',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: borrower.status == 'active'
                                                ? Colors.green
                                                : Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  PopupMenuButton<String>(
                                    icon: const Icon(
                                      Icons.more_vert,
                                      color: Colors.black54,
                                    ),
                                    onSelected: (value) =>
                                        _handleBorrowerAction(value, borrower),
                                    itemBuilder: (context) => const [
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Ubah Status'),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Hapus'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _buildInfoRow(
                            label: 'Barang',
                            value: borrower.barang,
                          ),
                          const SizedBox(height: 6),
                          _buildInfoRow(
                            label: 'Jumlah',
                            value: '${borrower.jumlah} item',
                          ),
                          const SizedBox(height: 6),
                          _buildInfoRow(
                            label: 'Tanggal Pinjam',
                            value: borrower.tanggalPinjam,
                          ),
                          const SizedBox(height: 6),
                          _buildInfoRow(
                            label: 'Tanggal Kembali',
                            value: borrower.tanggalKembali,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow({required String label, required String value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            '$label:',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingSpinner() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFDB813)),
          ),
          SizedBox(height: 16),
          Text(
            'Memuat data...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            'Tidak ada data yang ditemukan',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            padding:
                const EdgeInsets.only(top: 50, left: 20, right: 20, bottom: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFDB813), Color(0xFFFDC02F)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black87),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const Center(
                  child: Text(
                    'Daftar Peminjam',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // List
          Expanded(
            child: _isLoading
                ? _buildLoadingSpinner()
                : _filteredBorrowers.isEmpty
                    ? _buildNoResults()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _filteredBorrowers.length,
                        itemBuilder: (context, index) {
                          return _buildBorrowerCard(
                            _filteredBorrowers[index],
                            index,
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
