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
    // Check status keterlambatan setiap kali list dimuat
    await Borrower.checkOverdue();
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
                  // ignore: deprecated_member_use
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
      if (!mounted) return;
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
              if (product != null && (borrower.status == 'active' || borrower.status == 'overdue')) {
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
    final bool wasHoldingStock = previousStatus == 'active' || previousStatus == 'overdue';
    final bool willHoldStock = newStatus == 'active' || newStatus == 'overdue';

    if (wasHoldingStock && !willHoldStock) {
      Product.restoreStock(product.id, borrower.jumlah);
      return true;
    }

    if (!wasHoldingStock && willHoldStock) {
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
              'Stok tersedia hanya ${latestProduct.jumlah}. Tidak dapat mengubah status.',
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

  Widget _buildBorrowerCard(Borrower borrower, int index, bool isDark) {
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
                color: Theme.of(context).cardColor,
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
                            : LinearGradient(
                                colors: isDark
                                    ? [const Color(0xFFB38600), const Color(0xFFCC9900)]
                                    : [const Color(0xFFFDB813), const Color(0xFFFDC02F)],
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
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? Colors.white : Colors.black87,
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
                                          : borrower.status == 'overdue'
                                              ? Colors.red.withOpacity(0.15)
                                              : Colors.grey.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          borrower.status == 'active'
                                              ? Icons.check_circle
                                              : borrower.status == 'overdue'
                                                  ? Icons.warning_amber_rounded
                                                  : Icons.check_circle_outline,
                                          size: 14,
                                          color: borrower.status == 'active'
                                              ? Colors.green
                                              : borrower.status == 'overdue'
                                                  ? Colors.red
                                                  : isDark ? Colors.white54 : Colors.grey,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          borrower.status == 'active'
                                              ? 'Aktif'
                                              : borrower.status == 'overdue'
                                                  ? 'Terlambat'
                                                  : 'Selesai',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: borrower.status == 'active'
                                                ? Colors.green
                                                : borrower.status == 'overdue'
                                                    ? Colors.red
                                                    : isDark ? Colors.white54 : Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  PopupMenuButton<String>(
                                    icon: Icon(
                                      Icons.more_vert,
                                      color: isDark ? Colors.white70 : Colors.black54,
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
                            isDark: isDark,
                          ),
                          const SizedBox(height: 6),
                          _buildInfoRow(
                            label: 'Jumlah',
                            value: '${borrower.jumlah} item',
                            isDark: isDark,
                          ),
                          const SizedBox(height: 6),
                          _buildInfoRow(
                            label: 'Tanggal Pinjam',
                            value: borrower.tanggalPinjam,
                            isDark: isDark,
                          ),
                          const SizedBox(height: 6),
                          _buildInfoRow(
                            label: 'Tanggal Kembali',
                            value: borrower.tanggalKembali,
                            isDark: isDark,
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

  Widget _buildInfoRow({required String label, required String value, required bool isDark}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            '$label:',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white54 : Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white : Colors.black87,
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
                    'Daftar Peminjam',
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
                            isDark,
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
