import 'package:flutter/material.dart';
import '../models/product.dart';
import 'product_detail_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isLoading = true;
  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  String? _selectedCategory;
  final List<String> _searchHistory = [];
  bool _historyVisible = false;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(_handleSearchFocusChange);
    _loadProducts();
  }

  @override
  void dispose() {
    _searchFocusNode.removeListener(_handleSearchFocusChange);
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearchFocusChange() {
    final shouldShow = _searchFocusNode.hasFocus;
    if (shouldShow != _historyVisible) {
      setState(() {
        _historyVisible = shouldShow;
      });
    }
  }

  Future<void> _loadProducts() async {
    await Future.delayed(const Duration(milliseconds: 300));
    setState(() {
      _products = Product.getProducts();
      _filteredProducts = _applyFilters(_products);
      _isLoading = false;
    });
  }

  List<Product> _applyFilters(List<Product> source) {
    final category = _selectedCategory;
    if (category == null) {
      return source;
    }
    final categoryLower = category.toLowerCase();
    return source
        .where((product) => product.category.toLowerCase() == categoryLower)
        .toList();
  }

  void _addToSearchHistory(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    setState(() {
      _searchHistory.removeWhere((item) => item.toLowerCase() == trimmed.toLowerCase());
      _searchHistory.insert(0, trimmed);
      if (_searchHistory.length > 5) {
        _searchHistory.removeLast();
      }
    });
  }

  Future<void> _handleSearch() async {
    final rawQuery = _searchController.text.trim();
    final query = rawQuery.toLowerCase();

    if (query.isEmpty) {
      setState(() {
        _filteredProducts = _applyFilters(_products);
      });
      return;
    }

    _addToSearchHistory(rawQuery);

    final matches = _products.where((product) {
      final available = product.status == 'tersedia' && product.jumlah > 0;
      final matchesName = product.name.toLowerCase().contains(query);
      final matchesCategory = product.category.toLowerCase().contains(query);
      final categoryPass = _selectedCategory == null
          ? true
          : product.category.toLowerCase() == _selectedCategory;
      return available && categoryPass && (matchesName || matchesCategory);
    }).toList();

    if (matches.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk tidak ditemukan'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _filteredProducts = matches;
    });

    final selectedProduct = matches.first;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(product: selectedProduct),
      ),
    );

    await _loadProducts();
    _searchController.clear();
    setState(() {
      _filteredProducts = _applyFilters(_products);
    });
  }

  void _handleCategoryChanged(String? category) {
    final normalized = category;
    setState(() {
      _selectedCategory = normalized;

      final rawQuery = _searchController.text.trim();
      final query = rawQuery.toLowerCase();

      if (query.isEmpty) {
        _filteredProducts = _applyFilters(_products);
      } else {
        _filteredProducts = _products.where((product) {
          final available = product.status == 'tersedia' && product.jumlah > 0;
          final categoryPass = normalized == null
              ? true
              : product.category.toLowerCase() == normalized.toLowerCase();
          final matchesName = product.name.toLowerCase().contains(query);
          final matchesCategory = product.category.toLowerCase().contains(query);
          return available && categoryPass && (matchesName || matchesCategory);
        }).toList();
      }
    });
  }

  void _handleHistoryTap(String query) {
    _searchController.text = query;
    _handleSearch();
  }

  void _removeFromHistory(String query) {
    setState(() {
      _searchHistory.removeWhere(
        (item) => item.toLowerCase() == query.toLowerCase(),
      );
    });
  }

  Widget _buildCategoryFilter() {
    final categories = _products
        .map((product) => product.category)
        .toSet()
        .toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DropdownButtonFormField<String?>(
      initialValue: _selectedCategory,
      dropdownColor: isDark ? const Color(0xFF2C2C2C) : Colors.white,
      style: TextStyle(color: isDark ? Colors.white : Colors.black87),
      decoration: InputDecoration(
        labelText: 'Filter kategori',
        labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
        hintText: 'Semua kategori',
        hintStyle: TextStyle(color: isDark ? Colors.white54 : Colors.grey),
        filled: true,
        fillColor: isDark ? const Color(0xFF2C2C2C) : Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
            width: 1,
          ),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          borderSide: BorderSide(color: Color(0xFFFDB813), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      items: [
         DropdownMenuItem<String?>(
          value: null,
          child: Text('Semua kategori', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
        ),
        ...categories.map(
          (category) => DropdownMenuItem<String?>(
            value: category,
            child: Text(category, style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
          ),
        ),
      ],
      onChanged: _handleCategoryChanged,
    );
  }

  Widget _buildSearchHistory() {
    if (_searchHistory.isEmpty) {
      return const SizedBox.shrink();
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedCrossFade(
      firstChild: const SizedBox.shrink(),
      secondChild: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
           Text(
            'Riwayat pencarian',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _searchHistory.length,
            separatorBuilder: (_, __) => Divider(height: 1, color: isDark ? Colors.grey[800] : Colors.grey[300]),
            itemBuilder: (context, index) {
              final item = _searchHistory[index];
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: const Icon(Icons.history, color: Colors.grey),
                title: Text(
                  item,
                  style: TextStyle(fontSize: 14, color: isDark ? Colors.white : Colors.black87),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close, color: Colors.grey),
                  onPressed: () => _removeFromHistory(item),
                  tooltip: 'Hapus riwayat',
                ),
                onTap: () => _handleHistoryTap(item),
              );
            },
          ),
        ],
      ),
      crossFadeState:
          _historyVisible ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 250),
      sizeCurve: Curves.easeInOut,
    );
  }

  Widget _buildProductCard(Product product, int index) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + (index * 100)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value,
            child: InkWell(
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProductDetailScreen(product: product),
                  ),
                );
                await _loadProducts();
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Image Section
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                      child: product.image != null
                          ? Image.network(
                              product.image!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return _buildPlaceholder();
                              },
                            )
                          : _buildPlaceholder(),
                    ),
                  ),
                  // Info Section
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDB813).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            product.category,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFD4A006),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                         Row(
                          children: [
                            Flexible(
                              child: FittedBox(
                                alignment: Alignment.centerLeft,
                                fit: BoxFit.scaleDown,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: (product.status == 'tersedia'
                                            ? Colors.green
                                            : Colors.orange)
                                        .withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        product.status == 'tersedia'
                                            ? Icons.check_circle
                                            : Icons.warning,
                                        size: 12,
                                        color: product.status == 'tersedia'
                                            ? Colors.green
                                            : Colors.orange,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        product.status == 'tersedia'
                                            ? 'Tersedia'
                                            : 'Dipinjam',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: product.status == 'tersedia'
                                              ? Colors.green
                                              : Colors.orange,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: FittedBox(
                                alignment: Alignment.centerLeft,
                                fit: BoxFit.scaleDown,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.blueGrey.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Stok: ${product.jumlah}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.blueGrey,
                                    ),
                                  ),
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
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: Colors.grey[100],
      child: const Center(
        child: Icon(
          Icons.inventory_2_outlined,
          size: 60,
          color: Color(0xFFFDB813),
        ),
      ),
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
            'Memuat produk...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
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
      body: Column(
        children: [
          // Header with back button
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
                    'Daftar Produk',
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

          // Content
          Expanded(
            child: _isLoading
                ? _buildLoadingSpinner()
                : Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        TextField(
                          focusNode: _searchFocusNode,
                          controller: _searchController,
                          onSubmitted: (_) => _handleSearch(),
                          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                          decoration: InputDecoration(
                            hintText: 'Cari buku yang tersedia...',
                            hintStyle: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[500]),
                            prefixIcon: const Icon(
                              Icons.search,
                              color: Color(0xFFFDB813),
                            ),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.arrow_forward, color: Color(0xFFFDB813)),
                              onPressed: _handleSearch,
                            ),
                            filled: true,
                            fillColor: isDark ? const Color(0xFF2C2C2C) : Colors.grey[50],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                color: Color(0xFFFDB813),
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildSearchHistory(),
                        const SizedBox(height: 16),
                        _buildCategoryFilter(),
                        const SizedBox(height: 16),
                        Expanded(
                          child: _filteredProducts.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.search_off,
                                        size: 70,
                                        color: isDark ? Colors.white24 : Colors.grey[300],
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Tidak ada produk untuk ditampilkan',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : GridView.builder(
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                    childAspectRatio: 0.75,
                                  ),
                                  itemCount: _filteredProducts.length,
                                  itemBuilder: (context, index) {
                                    return _buildProductCard(
                                      _filteredProducts[index],
                                      index,
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
