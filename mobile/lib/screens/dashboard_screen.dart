import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/api_client.dart';
import 'product_form_screen.dart';

const _orange = Color(0xFFE64A0A);
const _ink = Color(0xFF38271E);
const _muted = Color(0xFF927F72);

enum _ProductDetailAction { updated, deleted, ordered }

const _menuCatalog = <String, List<String>>{
  'Dessert': ['Es Krim', 'Kue', 'Buah-buahan'],
  'Minuman': [
    'Es Teh',
    'Teh Manis',
    'Teh Tawar',
    'Es Jeruk Peras',
    'Teh Hangat',
  ],
  'Makanan': ['Nasi Goreng', 'Mi Goreng', 'Soto', 'Ayam Goreng', 'Ayam Bakar'],
  'Snack': ['Chuba', 'Taro', 'Sari Gandum', 'Beng Beng'],
};

String _canonicalCategory(String name) {
  switch (name.trim().toLowerCase()) {
    case 'desert':
    case 'dessert':
      return 'Dessert';
    case 'minuman':
      return 'Minuman';
    case 'jajanan tradisional':
    case 'fast food':
    case 'makanan ringan':
    case 'makanan':
      return 'Makanan';
    case 'makanan berat':
    case 'snack':
      return 'Snack';
    default:
      return name.trim();
  }
}

String _menuEmoji(String name) {
  final normalizedName = name.trim().toLowerCase();
  if (normalizedName.contains('es krim')) return '🍦';
  if (normalizedName.contains('kue')) return '🍰';
  if (normalizedName.contains('buah')) return '🍉';
  if (normalizedName.contains('jeruk')) return '🍊';
  if (normalizedName.contains('teh')) return '🍵';
  if (normalizedName.contains('kopi')) return '☕';
  if (normalizedName.contains('nasi goreng')) return '🍛';
  if (normalizedName.contains('mie goreng') ||
      normalizedName.contains('mi goreng')) {
    return '🍜';
  }
  if (normalizedName.contains('soto')) return '🍲';
  if (normalizedName.contains('ayam')) return '🍗';
  if (normalizedName.contains('chuba') ||
      normalizedName.contains('taro') ||
      normalizedName.contains('beng beng')) {
    return '🍿';
  }
  if (normalizedName.contains('gandum')) return '🍪';
  return '🍽️';
}

String? _menuImageAsset(String name) {
  final normalizedName = name.trim().toLowerCase();
  if (normalizedName.contains('puding cokelat')) {
    return 'assets/menu/puding_cokelat.png';
  }
  if (normalizedName.contains('es jeruk peras')) {
    return 'assets/menu/es_jeruk_peras.png';
  }
  if (normalizedName.contains('teh tawar')) {
    return 'assets/menu/teh_tawar.png';
  }
  if (normalizedName.contains('teh manis')) {
    return 'assets/menu/teh_manis.png';
  }
  if (normalizedName.contains('teh hangat') ||
      normalizedName.contains('teh anget')) {
    return 'assets/menu/teh_hangat.png';
  }
  if (normalizedName.contains('es teh')) {
    return 'assets/menu/es_teh.png';
  }
  if (normalizedName.contains('nasi goreng')) {
    return 'assets/menu/nasi_goreng.png';
  }
  if (normalizedName.contains('mie goreng') ||
      normalizedName.contains('mi goreng')) {
    return 'assets/menu/mi_goreng.png';
  }
  if (normalizedName.contains('soto')) {
    return 'assets/menu/soto.png';
  }
  if (normalizedName.contains('ayam goreng')) {
    return 'assets/menu/ayam_goreng.png';
  }
  if (normalizedName.contains('ayam bakar')) {
    return 'assets/menu/ayam_bakar.png';
  }
  if (normalizedName.contains('chuba')) {
    return 'assets/menu/chuba.png';
  }
  if (normalizedName.contains('taro')) {
    return 'assets/menu/taro.png';
  }
  if (normalizedName.contains('sari gandum')) {
    return 'assets/menu/sari_gandum.png';
  }
  if (normalizedName.contains('beng beng')) {
    return 'assets/menu/beng_beng.png';
  }
  if (normalizedName.contains('es krim')) {
    return 'assets/menu/es_krim.png';
  }
  if (normalizedName == 'kue') {
    return 'assets/menu/kue.png';
  }
  if (normalizedName.contains('buah')) {
    return 'assets/menu/buah_buahan.png';
  }
  if (normalizedName.contains('kentang goreng')) {
    return 'assets/menu/kentang_goreng.png';
  }
  if (normalizedName.contains('kopi susu')) {
    return 'assets/menu/kopi_susu.png';
  }
  if (normalizedName.contains('es teh jumbo')) {
    return 'assets/menu/es_teh_jumbo.png';
  }
  return null;
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.user,
    required this.onSignOut,
  });

  final Map<String, dynamic> user;
  final Future<void> Function() onSignOut;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _tab = 0;
  bool _loading = true;
  bool _ordersLoading = false;
  int? _updatingOrderId;
  bool _syncingDessertMenus = false;
  String? _error;
  List<Product> _products = [];
  List<MenuCategory> _categories = [];
  List<dynamic> _orders = [];
  Map<String, dynamic>? _store;
  String _query = '';
  String _categoryFilter = 'Semua';

  bool get _isSeller => widget.user['role'] == 'penjual';
  String get _displayName =>
      widget.user['nama']?.toString().trim().isNotEmpty == true
      ? widget.user['nama'].toString()
      : 'Pengguna';

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final categories = await ApiClient.instance.getCategories();
      dynamic store;
      if (_isSeller) store = await ApiClient.instance.getMyStore();
      final products = await ApiClient.instance.getProducts();
      final storeId = store is Map ? _asInt(store['id']) : null;
      if (!mounted) return;
      setState(() {
        final allProducts = products
            .whereType<Map>()
            .map((item) => Product.fromJson(Map<String, dynamic>.from(item)))
            .toList();
        _products = _isSeller
            ? allProducts
                  .where((product) => product.storeId == storeId)
                  .toList()
            : allProducts;
        _categories = categories
            .whereType<Map>()
            .map(
              (item) => MenuCategory.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList();
        _store = store is Map ? Map<String, dynamic>.from(store) : null;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _loading = false;
        });
      }
    }
  }

  Future<void> _loadOrders() async {
    setState(() {
      _ordersLoading = true;
      _error = null;
    });
    try {
      final orders = await ApiClient.instance.getOrders(
        widget.user['role']?.toString() ?? 'pembeli',
      );
      if (!mounted) return;
      setState(() {
        _orders = orders;
        _ordersLoading = false;
      });
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _ordersLoading = false;
        });
      }
    }
  }

  Future<void> _acceptOrder(int orderId) async {
    if (_updatingOrderId != null) return;
    setState(() => _updatingOrderId = orderId);
    try {
      await ApiClient.instance.updateOrderStatus(
        orderId: orderId,
        status: 'diproses',
      );
      if (!mounted) return;
      setState(() {
        _orders = _orders.map((rawOrder) {
          if (rawOrder is Map && _asInt(rawOrder['id']) == orderId) {
            return {
              ...Map<String, dynamic>.from(rawOrder),
              'status': 'diproses',
            };
          }
          return rawOrder;
        }).toList();
      });
      _showMessage('Pesanan #$orderId diterima dan sedang diproses.');
    } on ApiException catch (error) {
      if (mounted) _showMessage(error.message);
    } finally {
      if (mounted) setState(() => _updatingOrderId = null);
    }
  }

  List<Product> get _filteredProducts {
    return _products.where((product) {
      final matchesQuery = product.name.toLowerCase().contains(
        _query.toLowerCase().trim(),
      );
      final matchesCategory =
          _categoryFilter == 'Semua' ||
          _canonicalCategory(product.categoryName) == _categoryFilter;
      return matchesQuery && matchesCategory;
    }).toList();
  }

  void _selectTab(int index) {
    setState(() {
      _tab = index;
      _error = null;
    });
    if (index == 2) _loadOrders();
  }

  Future<bool> _ensureStore() async {
    if (_store != null) return true;
    final name = TextEditingController();
    final address = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final created = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Buat toko terlebih dahulu'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'API membutuhkan toko penjual sebelum menu bisa ditambahkan.',
                style: TextStyle(color: Colors.brown.shade400),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Nama toko'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Nama toko wajib diisi.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: address,
                decoration: const InputDecoration(labelText: 'Alamat toko'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Alamat toko wajib diisi.'
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Nanti'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              try {
                final result = await ApiClient.instance.createStore(
                  name: name.text.trim(),
                  address: address.text.trim(),
                );
                if (!context.mounted) return;
                setState(() {
                  _store = result is Map
                      ? Map<String, dynamic>.from(result)
                      : {};
                });
                Navigator.pop(context, true);
              } on ApiException catch (error) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(error.message)));
                }
              }
            },
            child: const Text('Buat toko'),
          ),
        ],
      ),
    );
    name.dispose();
    address.dispose();
    return created == true;
  }

  Future<void> _addProduct() async {
    if (!_isSeller) {
      _showMessage('Akun pembeli hanya dapat melihat daftar menu.');
      return;
    }
    if (_categories.isEmpty) {
      _showMessage('Belum ada kategori menu di API. Tambahkan kategori dulu.');
      return;
    }
    if (!await _ensureStore()) return;
    if (!mounted) return;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(categories: _categories),
      ),
    );
    if (saved == true) {
      await _loadDashboard();
      if (mounted) _showMessage('Menu berhasil ditambahkan.');
    }
  }

  Future<void> _syncDessertMenus() async {
    if (!_isSeller || _syncingDessertMenus) return;
    final dessertCategory = _categories.cast<MenuCategory?>().firstWhere(
      (category) =>
          category != null && _canonicalCategory(category.name) == 'Dessert',
      orElse: () => null,
    );
    if (dessertCategory == null) {
      _showMessage('Kategori Dessert belum tersedia di API.');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Siapkan menu dessert?'),
        content: const Text(
          'Es Krim Rp 5.000, Kue Rp 2.000, dan Buah-buahan Rp 15.000 '
          'akan dibuat atau diperbarui dengan stok 10. Perubahan disimpan '
          'ke data toko dan stok produk yang sudah ada akan diatur menjadi 10.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Lanjutkan'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    if (!await _ensureStore() || !mounted) return;

    setState(() => _syncingDessertMenus = true);
    const dessertMenus = <(String, double)>[
      ('Es Krim', 5000),
      ('Kue', 2000),
      ('Buah-buahan', 15000),
    ];
    var succeeded = 0;
    final failures = <String>[];
    try {
      for (final (name, price) in dessertMenus) {
        final existing = _findCatalogProduct(name);
        final fields = <String, String>{
          'category_id': (existing?.categoryId ?? dessertCategory.id)
              .toString(),
          'nama_produk': existing?.name ?? name,
          'deskripsi': existing?.description ?? '',
          'harga': price.toStringAsFixed(0),
          'stok': '10',
        };
        try {
          if (existing == null) {
            await ApiClient.instance.createProduct(fields: fields);
          } else {
            await ApiClient.instance.updateProduct(
              id: existing.id,
              fields: fields,
            );
          }
          succeeded++;
        } on ApiException catch (error) {
          failures.add('$name: ${error.message}');
        }
      }

      await _loadDashboard();
      if (!mounted) return;
      final message = failures.isEmpty
          ? '$succeeded menu dessert berhasil disimpan ke toko.'
          : '$succeeded menu berhasil disimpan. Gagal: ${failures.join(' · ')}';
      _showMessage(message);
    } finally {
      if (mounted) setState(() => _syncingDessertMenus = false);
    }
  }

  Future<void> _openProduct(Product product) async {
    final action = await Navigator.push<_ProductDetailAction>(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          product: product,
          categories: _categories,
          canOrder:
              widget.user['role'] == 'pembeli' ||
              widget.user['role'] == 'penjual',
          canManage:
              _isSeller &&
              _store != null &&
              product.storeId == _asInt(_store!['id']),
        ),
      ),
    );
    if (action == null) return;
    await _loadDashboard();
    if (mounted) {
      _showMessage(switch (action) {
        _ProductDetailAction.updated => 'Menu berhasil diperbarui.',
        _ProductDetailAction.deleted => 'Menu berhasil dihapus.',
        _ProductDetailAction.ordered => 'Pesanan berhasil dibuat.',
      });
    }
  }

  String _normalizeMenuName(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim()
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll('es krim', 'eskrim')
      .replaceFirst(RegExp(r'^mi goreng'), 'mie goreng');

  Product? _findCatalogProduct(String name, {bool allowVariant = false}) {
    final normalizedName = _normalizeMenuName(name);
    for (final product in _products) {
      if (_normalizeMenuName(product.name) == normalizedName) return product;
    }
    if (allowVariant) {
      final matches = _products
          .where(
            (product) =>
                _normalizeMenuName(product.name).startsWith('$normalizedName '),
          )
          .toList();
      if (matches.length == 1) return matches.single;
    }
    return null;
  }

  Future<void> _openCatalogMenu(String name, String category) async {
    final matchingProduct = _findCatalogProduct(name, allowVariant: true);
    if (matchingProduct != null) {
      await _openProduct(matchingProduct);
      return;
    }

    if (!mounted) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CatalogMenuDetailScreen(name: name, category: category),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final page = switch (_tab) {
      0 => _homePage(),
      1 => _menuPage(),
      2 => _ordersPage(),
      _ => _profilePage(),
    };

    return Scaffold(
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? _errorView(_error!, _tab == 2 ? _loadOrders : _loadDashboard)
            : page,
      ),
      floatingActionButton: _tab == 1 && _isSeller
          ? FloatingActionButton(
              onPressed: _addProduct,
              backgroundColor: _orange,
              foregroundColor: Colors.white,
              tooltip: 'Tambah menu',
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Pesanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _errorView(String message, Future<void> Function() retry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 48, color: _orange),
            const SizedBox(height: 12),
            const Text(
              'Tidak bisa memuat data',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: retry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _homePage() {
    final firstName = _displayName.split(' ').first;
    return RefreshIndicator(
      onRefresh: _loadDashboard,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, $firstName 👋',
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _store?['nama_toko']?.toString() ??
                          (_isSeller
                              ? 'Kelola usaha kulinermu'
                              : 'Jelajahi menu'),
                      style: const TextStyle(color: _muted),
                    ),
                  ],
                ),
              ),
              CircleAvatar(
                backgroundColor: const Color(0xFFFFE9D7),
                foregroundColor: _orange,
                child: Text(
                  firstName.isEmpty ? 'K' : firstName[0].toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF06413), Color(0xFFCC3D09)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isSeller ? 'MENU TOKO AKTIF' : 'PILIHAN HARI INI',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_products.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const Text(
                        'menu tersedia',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.restaurant, color: Colors.white, size: 54),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _statCard(
                  icon: Icons.category_outlined,
                  label: 'Kategori',
                  value: '4',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statCard(
                  icon: Icons.inventory_2_outlined,
                  label: 'Total stok',
                  value: '50',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Menu terbaru',
                style: TextStyle(
                  fontSize: 18,
                  color: _ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextButton(
                onPressed: () => _selectTab(1),
                child: const Text('Lihat semua'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (_products.isEmpty)
            _emptyState(
              icon: Icons.restaurant_menu,
              title: 'Belum ada menu',
              subtitle: _isSeller
                  ? 'Tambahkan menu pertamamu dari tab Menu.'
                  : 'Menu yang tersedia akan muncul di sini.',
            )
          else
            ..._products.take(4).map(_productTile),
        ],
      ),
    );
  }

  Widget _statCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0E3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: _orange, size: 21),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuPage() {
    final categories = <String>{
      'Semua',
      ..._menuCatalog.keys,
      ..._categories.map((category) => _canonicalCategory(category.name)),
      ..._products.map((product) => _canonicalCategory(product.categoryName)),
    }.toList();
    final query = _query.trim().toLowerCase();
    final visibleCatalog = _menuCatalog.entries.where((entry) {
      return (_categoryFilter == 'Semua' || entry.key == _categoryFilter) &&
          entry.value.any((item) => item.toLowerCase().contains(query));
    }).toList();
    const hiddenStoreMenuNames = {
      'kentang goreng',
      'kopi susu',
      'es teh jumbo',
      'mie goreng',
    };
    final visibleProducts = _filteredProducts.where((product) {
      final normalizedName = product.name.trim().toLowerCase().replaceAll(
        RegExp(r'\s+'),
        ' ',
      );
      final isNasiGorengSpecial =
          normalizedName == 'nasi goreng special' ||
          normalizedName == 'nasi goreng spesial';
      return !hiddenStoreMenuNames.contains(normalizedName) &&
          !isNasiGorengSpecial;
    }).toList();
    final catalogMenuNames = _menuCatalog.values
        .expand((items) => items)
        .map(_normalizeMenuName)
        .toSet();
    visibleProducts.removeWhere(
      (product) => catalogMenuNames.contains(_normalizeMenuName(product.name)),
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Daftar Menu',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(
              hintText: 'Cari menu...',
              prefixIcon: Icon(Icons.search),
              isDense: true,
            ),
          ),
        ),
        SizedBox(
          height: 54,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = categories[index];
              final selected = category == _categoryFilter;
              return ChoiceChip(
                label: Text(category),
                selected: selected,
                onSelected: (_) => setState(() => _categoryFilter = category),
                selectedColor: const Color(0xFFFFE2CF),
                checkmarkColor: _orange,
                labelStyle: TextStyle(
                  color: selected ? _orange : _muted,
                  fontWeight: FontWeight.w700,
                ),
                side: BorderSide.none,
              );
            },
          ),
        ),
        if (_isSeller)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: OutlinedButton.icon(
              onPressed: _syncingDessertMenus ? null : _syncDessertMenus,
              icon: _syncingDessertMenus
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.icecream_outlined),
              label: Text(
                _syncingDessertMenus
                    ? 'Menyimpan menu dessert...'
                    : 'Atur harga & stok dessert',
              ),
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadDashboard,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
              children: [
                if (visibleCatalog.isEmpty && visibleProducts.isEmpty) ...[
                  const SizedBox(height: 70),
                  _emptyState(
                    icon: Icons.search_off,
                    title:
                        _products.isEmpty &&
                            _query.trim().isEmpty &&
                            _categoryFilter == 'Semua'
                        ? 'Menu belum tersedia'
                        : 'Menu tidak ditemukan',
                    subtitle: _isSeller
                        ? 'Coba kata kunci lain atau tambahkan menu baru.'
                        : 'Coba gunakan kata kunci atau kategori lain.',
                  ),
                ],
                ...visibleCatalog.expand(
                  (entry) => entry.value
                      .where((item) => item.toLowerCase().contains(query))
                      .map(
                        (item) => _catalogMenuTile(
                          item,
                          entry.key,
                          product: _findCatalogProduct(
                            item,
                            allowVariant: true,
                          ),
                          onTap: () => _openCatalogMenu(item, entry.key),
                        ),
                      ),
                ),
                if (visibleProducts.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.only(top: 8, bottom: 8),
                    child: Text(
                      'Menu dari toko',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  ...visibleProducts.map(_productTile),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _catalogMenuTile(
    String name,
    String category, {
    Product? product,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              _ProductImage(path: product?.imagePath, name: name, size: 66),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product == null
                          ? '$category · Harga/stok belum tersedia'
                          : '$category · Stok ${product.stock}',
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                    if (product != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        _rupiah(product.price),
                        style: const TextStyle(
                          color: _orange,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: _muted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _productTile(Product product) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openProduct(product),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              _ProductImage(
                path: product.imagePath,
                name: product.name,
                size: 66,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${_canonicalCategory(product.categoryName)} · Stok ${product.stock}',
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _rupiah(product.price),
                      style: const TextStyle(
                        color: _orange,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: _muted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ordersPage() {
    if (_ordersLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: _loadOrders,
      child: _orders.isEmpty
          ? ListView(
              children: [
                const SizedBox(height: 100),
                _emptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'Belum ada pesanan',
                  subtitle: 'Pesanan yang tercatat akan muncul di halaman ini.',
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Pesanan',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                ..._orders.whereType<Map>().map((rawOrder) {
                  final order = Map<String, dynamic>.from(rawOrder);
                  final orderId = _asInt(order['id']);
                  final status = order['status']?.toString() ?? 'menunggu';
                  final buyerName = order['nama_pembeli']?.toString();
                  final menuNames = order['daftar_menu']?.toString();
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFFFF0E3),
                            child: Icon(Icons.receipt_long, color: _orange),
                          ),
                          title: Text('Pesanan #${order['id'] ?? '-'}'),
                          subtitle: Text(
                            '${_isSeller && buyerName != null ? '$buyerName · ' : ''}'
                            '$status · ${order['jumlah_item'] ?? 0} item'
                            '${menuNames != null && menuNames.isNotEmpty ? '\nMenu: $menuNames' : ''}',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text(
                            _rupiah(_asDouble(order['total_harga'])),
                            style: const TextStyle(
                              color: _orange,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (_isSeller && status == 'menunggu')
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton.icon(
                                onPressed: _updatingOrderId == null
                                    ? () => _acceptOrder(orderId)
                                    : null,
                                icon: _updatingOrderId == orderId
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.check),
                                label: Text(
                                  _updatingOrderId == orderId
                                      ? 'Memproses...'
                                      : 'Terima pesanan',
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                }),
              ],
            ),
    );
  }

  Widget _profilePage() {
    return _ProfilePage(user: widget.user, onSignOut: widget.onSignOut);
  }

  Widget _emptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 44, color: const Color(0xFFE7B99A)),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: _ink,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted),
          ),
        ],
      ),
    );
  }
}

class CatalogMenuDetailScreen extends StatelessWidget {
  const CatalogMenuDetailScreen({
    super.key,
    required this.name,
    required this.category,
  });

  final String name;
  final String category;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail menu')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: _ProductImage(
              path: null,
              name: name,
              size: 250,
              fullWidth: true,
            ),
          ),
          const SizedBox(height: 18),
          Chip(
            label: Text(category),
            backgroundColor: const Color(0xFFFFE9D6),
            labelStyle: const TextStyle(
              color: _orange,
              fontWeight: FontWeight.w700,
            ),
            side: BorderSide.none,
          ),
          const SizedBox(height: 12),
          Text(
            name,
            style: const TextStyle(
              color: _ink,
              fontSize: 23,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Deskripsi',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 7),
          const Text(
            'Menu ini belum terdaftar sebagai produk toko, jadi belum bisa dipesan. '
            'Penjual dapat menambahkannya melalui tombol + di halaman Menu, '
            'lalu mengisi harga dan stok.',
            style: TextStyle(color: _muted, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.categories,
    required this.canOrder,
    required this.canManage,
  });

  final Product product;
  final List<MenuCategory> categories;
  final bool canOrder;
  final bool canManage;

  Future<void> _edit(BuildContext context) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ProductFormScreen(categories: categories, product: product),
      ),
    );
    if (saved == true && context.mounted) {
      Navigator.pop(context, _ProductDetailAction.updated);
    }
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus menu?'),
        content: Text('Menu "${product.name}" akan dihapus dari toko.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ApiClient.instance.deleteProduct(product.id);
      if (context.mounted) {
        Navigator.pop(context, _ProductDetailAction.deleted);
      }
    } on ApiException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail menu')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: _ProductImage(
              path: product.imagePath,
              name: product.name,
              size: 250,
              fullWidth: true,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            children: [
              _tag(product.categoryName, const Color(0xFFFFE9D6), _orange),
              _tag(
                product.stock > 0 ? 'Tersedia' : 'Stok habis',
                product.stock > 0
                    ? const Color(0xFFE3F6E9)
                    : const Color(0xFFFFE5E5),
                product.stock > 0 ? Colors.green.shade700 : Colors.red,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            product.name,
            style: const TextStyle(
              color: _ink,
              fontSize: 23,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            _rupiah(product.price),
            style: const TextStyle(
              color: _orange,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _detailBox('STOK', '${product.stock} porsi')),
              const SizedBox(width: 10),
              Expanded(child: _detailBox('KATEGORI', product.categoryName)),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Deskripsi',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 7),
          Text(
            product.description?.trim().isNotEmpty == true
                ? product.description!
                : 'Belum ada deskripsi untuk menu ini.',
            style: const TextStyle(color: _muted, height: 1.5),
          ),
          if (canOrder) ...[
            const SizedBox(height: 24),
            _OrderMenuSection(
              product: product,
              onOrdered: () {
                Navigator.pop(context, _ProductDetailAction.ordered);
              },
            ),
          ],
          if (canManage) ...[
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _edit(context),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit menu'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      foregroundColor: _orange,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _delete(context),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.red.shade600,
                      minimumSize: const Size.fromHeight(50),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _tag(String label, Color background, Color foreground) {
    return Chip(
      label: Text(label),
      backgroundColor: background,
      labelStyle: TextStyle(
        color: foreground,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _detailBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFF1E5DA)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: _orange,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _OrderMenuSection extends StatefulWidget {
  const _OrderMenuSection({required this.product, required this.onOrdered});

  final Product product;
  final VoidCallback onOrdered;

  @override
  State<_OrderMenuSection> createState() => _OrderMenuSectionState();
}

class _OrderMenuSectionState extends State<_OrderMenuSection> {
  int _quantity = 1;
  bool _submitting = false;

  Future<void> _placeOrder() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi pesanan'),
        content: Text(
          '${widget.product.name} × $_quantity\n'
          'Total: ${_rupiah(widget.product.price * _quantity)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Pesan sekarang'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _submitting = true);
    try {
      await ApiClient.instance.createOrder(
        productId: widget.product.id,
        quantity: _quantity,
      );
      if (mounted) widget.onOrdered();
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final outOfStock = widget.product.stock <= 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Jumlah pesanan',
          style: TextStyle(color: _ink, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton.outlined(
              onPressed: _submitting || _quantity <= 1
                  ? null
                  : () => setState(() => _quantity--),
              icon: const Icon(Icons.remove),
              tooltip: 'Kurangi jumlah',
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '$_quantity',
                style: const TextStyle(
                  color: _ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton.outlined(
              onPressed: _submitting || _quantity >= widget.product.stock
                  ? null
                  : () => setState(() => _quantity++),
              icon: const Icon(Icons.add),
              tooltip: 'Tambah jumlah',
            ),
            const Spacer(),
            Text(
              _rupiah(widget.product.price * _quantity),
              style: const TextStyle(
                color: _orange,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _submitting || outOfStock ? null : _placeOrder,
          icon: _submitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.shopping_bag_outlined),
          label: Text(
            _submitting
                ? 'Memproses pesanan...'
                : outOfStock
                ? 'Stok habis'
                : 'Pesan sekarang',
          ),
          style: FilledButton.styleFrom(
            backgroundColor: _orange,
            minimumSize: const Size.fromHeight(50),
          ),
        ),
        if (!outOfStock) ...[
          const SizedBox(height: 8),
          const Text(
            'Pesanan langsung dibuat setelah dikonfirmasi.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, fontSize: 12),
          ),
        ],
      ],
    );
  }
}

class _ProfilePage extends StatefulWidget {
  const _ProfilePage({required this.user, required this.onSignOut});

  final Map<String, dynamic> user;
  final Future<void> Function() onSignOut;

  @override
  State<_ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<_ProfilePage> {
  late final TextEditingController _apiController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _apiController = TextEditingController(text: ApiClient.instance.baseUrl);
  }

  @override
  void dispose() {
    _apiController.dispose();
    super.dispose();
  }

  Future<void> _saveApiUrl() async {
    setState(() => _saving = true);
    try {
      await ApiClient.instance.setBaseUrl(_apiController.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Alamat API berhasil disimpan.')),
        );
      }
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.user['nama']?.toString() ?? 'Pengguna';
    final email = widget.user['email']?.toString() ?? '';
    final role = widget.user['role']?.toString() ?? 'pembeli';
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Profil',
          style: TextStyle(
            color: _ink,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 27,
                  backgroundColor: Color(0xFFFFE9D7),
                  child: Icon(Icons.person, color: _orange, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      Text(email, style: const TextStyle(color: _muted)),
                      const SizedBox(height: 5),
                      Text(
                        role == 'penjual' ? 'Akun penjual' : 'Akun pembeli',
                        style: const TextStyle(
                          color: _orange,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Koneksi API',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Emulator Android memakai 10.0.2.2 untuk mengakses komputer host. '
          'Untuk HP fisik, masukkan IP lokal komputer yang menjalankan backend.',
          style: TextStyle(color: _muted, height: 1.45),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _apiController,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'Alamat API',
            hintText: 'http://192.168.1.10:3000/api',
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: _saving ? null : _saveApiUrl,
          child: _saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Simpan alamat API'),
        ),
        const SizedBox(height: 18),
        FilledButton.tonalIcon(
          onPressed: widget.onSignOut,
          icon: const Icon(Icons.logout),
          label: const Text('Keluar dari akun'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            foregroundColor: Colors.red.shade700,
          ),
        ),
      ],
    );
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({
    required this.path,
    required this.size,
    this.name,
    this.fullWidth = false,
  });

  final String? path;
  final double size;
  final String? name;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final imageUri = ApiClient.instance.imageUri(path);
    final fallback = Container(
      width: fullWidth ? double.infinity : size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFD294), Color(0xFFF26C35)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      alignment: Alignment.center,
      child: Text(
        _menuEmoji(name ?? ''),
        style: TextStyle(fontSize: fullWidth ? 96 : 34),
      ),
    );
    final menuAsset = name == null ? null : _menuImageAsset(name!);
    final menuFallback = menuAsset != null
        ? ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              menuAsset,
              width: fullWidth ? double.infinity : size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallback,
            ),
          )
        : fallback;
    if (path == null || path!.isEmpty) return menuFallback;
    return Image.network(
      imageUri.toString(),
      width: fullWidth ? double.infinity : size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => menuFallback,
    );
  }
}

String _rupiah(double value) =>
    'Rp ${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')}';

double _asDouble(dynamic value) => value is num
    ? value.toDouble()
    : double.tryParse(value?.toString() ?? '') ?? 0;

int _asInt(dynamic value) =>
    value is int ? value : int.tryParse(value?.toString() ?? '') ?? 0;
