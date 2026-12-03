import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/api_client.dart';
import 'product_form_screen.dart';

const _orange = Color(0xFFE76F51);
const _ink = Color(0xFF432818);
const _muted = Color(0xFF8B5E3C);

enum _ProductDetailAction { updated, deleted, ordered }

class _CartItem {
  const _CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  _CartItem withQuantity(int value) =>
      _CartItem(product: product, quantity: value);
}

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

const _categoryDescriptions = <String, String>{
  'Dessert': 'Pilihan makanan manis dan sajian dingin seperti es krim, kue, dan buah-buahan.',
  'Minuman':
      'Berbagai minuman hangat maupun dingin untuk menemani hidangan Anda.',
  'Makanan': 'Menu makanan utama yang mengenyangkan, mulai dari nasi, mie, soto, hingga ayam.',
  'Snack': 'Camilan ringan yang praktis untuk dinikmati kapan saja.',
};

String _categoryDescription(String category) {
  final canonical = _canonicalCategory(category);
  return _categoryDescriptions[canonical] ??
      'Kategori $canonical berisi pilihan menu kuliner yang tersedia.';
}

const _menuDescriptions = <String, String>{
  'Es Krim': 'Es krim lembut dengan rasa manis, teksturnya dingin dan creamy, cocok dinikmati saat cuaca panas, memberikan sensasi segar dan menyenangkan.',
  'Kue': 'Kue manis dengan tekstur lembut, rasa manisnya seimbang dan nikmat, memiliki aroma harum dari bahan-bahannya, cocok untuk camilan maupun hidangan penutup.',
  'Buah-buahan': 'Buah segar dengan rasa manis alami, teksturnya lembut dan berair, memberikan rasa segar saat dimakan, cocok sebagai camilan sehat harian.',
  'Es Teh': 'Teh dingin dengan rasa ringan, sedikit manis dan sangat menyegarkan, aromanya khas dan menenangkan, cocok dinikmati bersama berbagai menu.',
  'Teh Manis': 'Teh manis dengan rasa lembut, aromanya harum dan menenangkan, dapat dinikmati hangat atau dingin, cocok sebagai teman makan atau istirahat.',
  'Teh Tawar': 'Teh tawar tanpa tambahan gula, memiliki aroma teh yang khas, rasanya ringan tetapi tetap pekat, cocok bagi penyuka minuman tanpa manis.',
  'Es Jeruk Peras': 'Jeruk segar diperas tanpa dipanaskan, rasanya manis-asam dan menyegarkan, disajikan dingin dengan aroma khas jeruk, cocok diminum saat cuaca panas.',
  'Teh Hangat': 'Teh hangat dengan aroma menenangkan, rasanya ringan dan nyaman diminum, menghangatkan tubuh saat cuaca dingin, cocok dinikmati bersama camilan.',
  'Nasi Goreng': 'Nasi gurih dengan bumbu bawang, rasa manis-asin berpadu dengan aroma smoky, memiliki cita rasa khas yang menggugah selera, cocok disantap hangat untuk makanan utama.',
  'Mi Goreng': 'Mi gurih dengan bumbu manis-asin, rasa umami terasa kuat dan aromatik, teksturnya kenyal dan menggugah selera, cocok disantap sebagai menu utama atau camilan.',
  'Soto': 'Soto hangat berkuah gurih, diperkaya aroma rempah yang sedap, rasa kaldunya hangat dan menenangkan, cocok dinikmati dengan nasi hangat.',
  'Ayam Goreng': 'Ayam berbumbu gurih dengan rasa khas, kulitnya renyah dan aromanya menggoda, dagingnya lembut serta juicy, cocok dinikmati dengan nasi dan sambal.',
  'Ayam Bakar': 'Ayam dipanggang dengan bumbu manis-gurih, memiliki aroma smoky yang khas, dagingnya lembut dan tetap juicy, cocok disantap dengan nasi dan sambal.',
  'Chuba': 'Camilan gurih dengan tekstur renyah, rasanya ringan dan tidak terlalu berat, praktis dinikmati kapan saja, cocok sebagai teman minum atau istirahat.',
  'Taro': 'Camilan beraroma taro yang khas, rasanya manis dengan sentuhan gurih, teksturnya renyah dan lembut saat dimakan, cocok untuk camilan sehari-hari.',
  'Sari Gandum': 'Camilan gandum dengan rasa gurih-manis, teksturnya renyah dan mudah dinikmati, memiliki aroma gandum yang khas, cocok untuk camilan ringan kapan saja.',
  'Beng Beng': 'Camilan cokelat dengan tekstur renyah, rasanya manis, gurih, dan cokelatnya pekat, ada perpaduan wafer yang nikmat, cocok dinikmati sebagai camilan energik.',
};

String _menuDescription(String name, String category) {
  return _menuDescriptions[name] ?? _categoryDescription(category);
}

const _dessertMenuDefaults = <String, (double?, int)>{
  'Es Krim': (5000, 15),
  'Kue': (3000, 10),
  'Buah-buahan': (5000, 15),
};

const _beverageMenuDefaults = <String, (double?, int)>{
  'Es Teh': (7000, 20),
  'Teh Manis': (4000, 10),
  'Teh Tawar': (4000, 10),
  'Es Jeruk Peras': (7000, 15),
  'Teh Hangat': (3000, 10),
};

const _foodMenuDefaults = <String, (double?, int)>{
  'Nasi Goreng': (12000, 20),
  'Mi Goreng': (8000, 20),
  'Soto': (10000, 15),
  'Ayam Goreng': (8000, 15),
  'Ayam Bakar': (15000, 18),
};

const _snackMenuDefaults = <String, (double?, int)>{
  'Chuba': (2500, 20),
  'Taro': (2000, 20),
  'Sari Gandum': (5000, 20),
  'Beng Beng': (2000, 20),
};

const _sellerCatalogMenuDefaults = <String, Map<String, (double?, int)>>{
  'Dessert': _dessertMenuDefaults,
  'Minuman': _beverageMenuDefaults,
  'Snack': _snackMenuDefaults,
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

(double?, int)? _menuDefaults(String category, String name) {
  return switch (_canonicalCategory(category)) {
    'Dessert' => _dessertMenuDefaults[name],
    'Minuman' => _beverageMenuDefaults[name],
    'Makanan' => _foodMenuDefaults[name],
    'Snack' => _snackMenuDefaults[name],
    _ => null,
  };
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
  int _totalStock = 216;
  bool _hasLoadedProducts = false;
  bool _registeringCatalogMenus = false;
  bool _hasRegisteredCatalogMenus = false;
  bool _loading = true;
  bool _ordersLoading = false;
  int? _updatingOrderId;
  String? _error;
  List<Product> _products = [];
  List<MenuCategory> _categories = [];
  List<dynamic> _orders = [];
  List<_CartItem> _cart = [];
  Map<String, dynamic>? _store;
  String _query = '';
  String _categoryFilter = 'Semua';

  bool get _isSeller => widget.user['role'] == 'penjual';
  int get _cartCount => _cart.fold(0, (total, item) => total + item.quantity);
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
      final allProducts = products
          .whereType<Map>()
          .map((item) => Product.fromJson(Map<String, dynamic>.from(item)))
          .toList();
      var loadedProducts = _isSeller
          ? allProducts.where((product) => product.storeId == storeId).toList()
          : allProducts;
      final catalogRegistrationFailures = <String>[];
      if (_isSeller &&
          storeId != null &&
          !_registeringCatalogMenus &&
          !_hasRegisteredCatalogMenus) {
        final availableCategories = categories
            .whereType<Map>()
            .map(
              (item) => MenuCategory.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList();
        _registeringCatalogMenus = true;
        var createdCatalogMenu = false;
        try {
          for (final categoryEntry in _sellerCatalogMenuDefaults.entries) {
            final category = availableCategories
                .where(
                  (item) => _canonicalCategory(item.name) == categoryEntry.key,
                )
                .firstOrNull;
            if (category == null) {
              catalogRegistrationFailures.add(
                'Kategori ${categoryEntry.key} belum tersedia',
              );
              continue;
            }

            for (final entry in categoryEntry.value.entries) {
              final normalizedName = _normalizeMenuName(entry.key);
              final alreadyRegistered = loadedProducts.any((product) {
                final productName = _normalizeMenuName(product.name);
                return productName == normalizedName ||
                    productName.startsWith('$normalizedName ');
              });
              if (alreadyRegistered) continue;

              final (price, stock) = entry.value;
              try {
                await ApiClient.instance.createProduct(
                  fields: {
                    'category_id': category.id.toString(),
                    'nama_produk': entry.key,
                    'deskripsi': '',
                    'harga': price!.toStringAsFixed(0),
                    'stok': stock.toString(),
                  },
                );
                createdCatalogMenu = true;
              } on ApiException catch (error) {
                catalogRegistrationFailures.add(
                  '${entry.key}: ${error.message}',
                );
              }
            }
          }
        } finally {
          _registeringCatalogMenus = false;
        }

        _hasRegisteredCatalogMenus = catalogRegistrationFailures.isEmpty;
        if (createdCatalogMenu) {
          final refreshedProducts = await ApiClient.instance.getProducts();
          final refreshedAllProducts = refreshedProducts
              .whereType<Map>()
              .map((item) => Product.fromJson(Map<String, dynamic>.from(item)))
              .toList();
          loadedProducts = refreshedAllProducts
              .where((product) => product.storeId == storeId)
              .toList();
        }
      }
      if (!mounted) return;
      setState(() {
        if (_hasLoadedProducts) {
          _totalStock += _stockCount(_products) - _stockCount(loadedProducts);
        }
        _products = loadedProducts;
        _hasLoadedProducts = true;
        _categories = categories
            .whereType<Map>()
            .map(
              (item) => MenuCategory.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList();
        _store = store is Map ? Map<String, dynamic>.from(store) : null;
        _loading = false;
      });
      if (catalogRegistrationFailures.isNotEmpty && mounted) {
        _showMessage(
          'Sebagian menu belum terdaftar: ${catalogRegistrationFailures.join(' · ')}',
        );
      }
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

  Future<void> _markPaymentPaid(int orderId) async {
    if (_updatingOrderId != null) return;
    setState(() => _updatingOrderId = orderId);
    try {
      await ApiClient.instance.updatePaymentStatus(
        orderId: orderId,
        status: 'berhasil',
      );
      await _loadOrders();
      if (!mounted) return;
      _showMessage('Pembayaran pesanan #$orderId telah dikonfirmasi.');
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

  int _stockCount(List<Product> products) =>
      products.fold(0, (total, product) => total + product.stock);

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

  Future<void> _openProduct(Product product) async {
    final action = await Navigator.push<_ProductDetailAction>(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          product: product,
          categories: _categories,
          canOrder: widget.user['role'] == 'pembeli',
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

  Product? _findCatalogProduct(
    String name, {
    bool allowVariant = false,
    String? category,
  }) {
    final normalizedName = _normalizeMenuName(name);
    final normalizedCategory = category == null
        ? null
        : _canonicalCategory(category);
    final matches = _products.where((product) {
      final productName = _normalizeMenuName(product.name);
      return productName == normalizedName ||
          (allowVariant &&
              (productName.startsWith('$normalizedName ') ||
                  normalizedName.startsWith('$productName ')));
    }).toList();
    matches.sort((first, second) {
      final firstName = _normalizeMenuName(first.name);
      final secondName = _normalizeMenuName(second.name);
      final firstExact = firstName == normalizedName;
      final secondExact = secondName == normalizedName;
      if (firstExact != secondExact) return firstExact ? -1 : 1;
      final firstCategoryMatches =
          normalizedCategory == null ||
          _canonicalCategory(first.categoryName) == normalizedCategory;
      final secondCategoryMatches =
          normalizedCategory == null ||
          _canonicalCategory(second.categoryName) == normalizedCategory;
      if (firstCategoryMatches != secondCategoryMatches) {
        return firstCategoryMatches ? -1 : 1;
      }
      final firstAvailable = first.stock > 0;
      final secondAvailable = second.stock > 0;
      if (firstAvailable != secondAvailable) return firstAvailable ? -1 : 1;
      return 0;
    });
    return matches.firstOrNull;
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

  void _addToCart(Product product) {
    if (_isSeller) return;
    if (product.stock <= 0) {
      _showMessage('Menu ini sedang habis.');
      return;
    }

    if (_cart.isNotEmpty && _cart.first.product.storeId != product.storeId) {
      _showMessage('Keranjang hanya bisa berisi menu dari satu toko.');
      return;
    }

    final existingIndex = _cart.indexWhere(
      (item) => item.product.id == product.id,
    );
    if (existingIndex >= 0 && _cart[existingIndex].quantity >= product.stock) {
      _showMessage('Jumlah di keranjang sudah mencapai batas stok.');
      return;
    }

    setState(() {
      if (existingIndex < 0) {
        _cart = [..._cart, _CartItem(product: product, quantity: 1)];
      } else {
        final updated = [..._cart];
        updated[existingIndex] = updated[existingIndex].withQuantity(
          updated[existingIndex].quantity + 1,
        );
        _cart = updated;
      }
    });
    _showMessage('${product.name} ditambahkan ke keranjang.');
  }

  Future<void> _openCart() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => _CartPage(
          items: _cart,
          onChanged: (items) {
            if (mounted) setState(() => _cart = items);
          },
          onCheckout: _checkoutCart,
        ),
      ),
    );
  }

  Future<bool> _checkoutCart(List<_CartItem> items) async {
    if (items.isEmpty) return false;
    try {
      await ApiClient.instance.createOrderWithItems(
        items: items
            .map(
              (item) => {
                'product_id': item.product.id,
                'jumlah': item.quantity,
              },
            )
            .toList(),
      );
      if (!mounted) return false;
      setState(() => _cart = []);
      _showMessage('Pesanan berhasil dibuat.');
      await _loadDashboard();
      return true;
    } on ApiException catch (error) {
      if (mounted) _showMessage(error.message);
      return false;
    }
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
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _selectTab,
        animationDuration: const Duration(milliseconds: 280),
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
                colors: [Color(0xFFE76F51), Color(0xFFC44D2C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFC44D2C).withValues(alpha: 0.16),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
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
                if (!_isSeller)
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
                  value: '$_totalStock',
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
    final visibleProducts = _filteredProducts.toList();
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
              if (!_isSeller)
                IconButton.filledTonal(
                  onPressed: _openCart,
                  tooltip: 'Buka keranjang',
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFFFE2CF),
                    foregroundColor: _orange,
                  ),
                  icon: Badge(
                    isLabelVisible: _cartCount > 0,
                    label: Text('$_cartCount'),
                    child: const Icon(Icons.shopping_basket_outlined),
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
        if (_categoryFilter != 'Semua')
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4EC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFE1CE)),
              ),
              child: Text(
                _categoryDescriptions[_categoryFilter] ??
                    'Kategori $_categoryFilter berisi pilihan menu yang tersedia.',
                style: const TextStyle(
                  color: _muted,
                  height: 1.4,
                  fontSize: 12,
                ),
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
                      .map((item) {
                        final product = _findCatalogProduct(
                          item,
                          allowVariant: true,
                          category: entry.key,
                        );
                        return _catalogMenuTile(
                          item,
                          entry.key,
                          product: product,
                          onTap: product == null
                              ? () => _openCatalogMenu(item, entry.key)
                              : () => _openProduct(product),
                        );
                      }),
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
    final menuDefaults = _menuDefaults(category, name);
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
                      product != null
                          ? '$category · ${product.storeName ?? 'Toko'} · Stok ${product.stock}'
                          : menuDefaults != null
                          ? '$category · Stok ${menuDefaults.$2}'
                          : '$category · Harga/stok belum tersedia',
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                    if (product != null || menuDefaults?.$1 != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        _rupiah(product?.price ?? menuDefaults!.$1!),
                        style: const TextStyle(
                          color: _orange,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ] else if (menuDefaults != null) ...[
                      const SizedBox(height: 4),
                      const Text(
                        'Harga belum tersedia',
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
              if (!_isSeller)
                TextButton.icon(
                  onPressed: product != null && product.stock > 0
                      ? () => _addToCart(product)
                      : () => _showMessage(
                          product == null
                              ? 'Menu ini belum didaftarkan ke toko penjual, jadi belum bisa dipesan.'
                              : 'Menu ini sedang habis.',
                        ),
                  icon: Icon(
                    product != null && product.stock > 0
                        ? Icons.add_shopping_cart
                        : Icons.info_outline,
                    size: 18,
                  ),
                  label: Text(
                    product == null
                        ? 'Belum ada'
                        : product.stock > 0
                        ? 'Tambah'
                        : 'Habis',
                  ),
                )
              else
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
              if (!_isSeller)
                TextButton.icon(
                  onPressed: product.stock > 0
                      ? () => _addToCart(product)
                      : null,
                  icon: const Icon(Icons.add_shopping_cart, size: 18),
                  label: Text(product.stock > 0 ? 'Tambah' : 'Habis'),
                )
              else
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
                  subtitle: _isSeller
                      ? 'Pesanan pembeli untuk menu di toko ini akan muncul di sini.'
                      : 'Pesanan yang kamu buat akan muncul di halaman ini.',
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  _isSeller ? 'Pesanan Masuk' : 'Pesanan',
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
                  final paymentStatus =
                      order['status_pembayaran']?.toString() ?? 'belum_bayar';
                  final paymentMethod =
                      order['metode_pembayaran']?.toString() ?? 'cash';
                  final paymentPaid = paymentStatus == 'berhasil';
                  final paymentLabel = switch (paymentStatus) {
                    'berhasil' => 'Sudah bayar',
                    'menunggu_konfirmasi' => 'Menunggu konfirmasi',
                    'gagal' => 'Pembayaran gagal',
                    _ => 'Belum bayar',
                  };
                  final buyerName = order['nama_pembeli']?.toString();
                  final orderItems = order['items'] is List
                      ? (order['items'] as List)
                            .whereType<Map>()
                            .map((item) => Map<String, dynamic>.from(item))
                            .toList()
                      : <Map<String, dynamic>>[];
                  final firstItem = orderItems.firstOrNull;
                  final menuNames = order['daftar_menu']?.toString() ?? '';
                  final firstMenuName =
                      firstItem?['nama_produk']?.toString() ??
                      (menuNames.isEmpty
                          ? null
                          : menuNames
                                .split(',')
                                .first
                                .trim()
                                .replaceFirst(RegExp(r'\s+x\s+\d+$'), ''));
                  final firstProduct = firstItem == null
                      ? firstMenuName == null
                            ? null
                            : _findCatalogProduct(
                                firstMenuName,
                                allowVariant: true,
                              )
                      : _products.where((product) {
                          return product.id == _asInt(firstItem['product_id']);
                        }).firstOrNull;
                  final menuSummary = orderItems.isNotEmpty
                      ? orderItems
                            .map(
                              (item) =>
                                  '${item['nama_produk'] ?? 'Menu'} × ${item['jumlah'] ?? 0}',
                            )
                            .join(', ')
                      : menuNames;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      children: [
                        ListTile(
                          leading: _ProductImage(
                            path:
                                firstProduct?.imagePath ??
                                firstItem?['foto_produk']?.toString(),
                            name: firstProduct?.name ?? firstMenuName,
                            size: 52,
                          ),
                          title: Text('Pesanan #${order['id'] ?? '-'}'),
                          subtitle: Text(
                            '${_isSeller && buyerName != null ? '$buyerName · ' : ''}'
                            '$status · ${order['jumlah_item'] ?? 0} item'
                            '${menuSummary.isNotEmpty ? '\n$menuSummary' : ''}',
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
                        if (_isSeller && orderItems.isNotEmpty)
                          const Padding(
                            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Menu yang dipesan',
                                style: TextStyle(
                                  color: _muted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ...orderItems.map(
                          (item) => Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item['nama_produk'] ?? 'Menu'} × ${item['jumlah'] ?? 0}',
                                    style: const TextStyle(
                                      color: _ink,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  _rupiah(_asDouble(item['subtotal'])),
                                  style: const TextStyle(
                                    color: _muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFE9D6),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  paymentMethod == 'cash'
                                      ? 'Cash'
                                      : paymentMethod.toUpperCase(),
                                  style: const TextStyle(
                                    color: _orange,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: paymentPaid
                                      ? const Color(0xFFE3F6E9)
                                      : const Color(0xFFFFE5E5),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  paymentLabel,
                                  style: TextStyle(
                                    color: paymentPaid
                                        ? Colors.green.shade700
                                        : Colors.red.shade700,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              if (_isSeller && !paymentPaid) ...[
                                const Spacer(),
                                TextButton(
                                  onPressed: _updatingOrderId == null
                                      ? () => _markPaymentPaid(orderId)
                                      : null,
                                  child: const Text('Sudah dibayar'),
                                ),
                              ],
                            ],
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
                                      ? 'Mengonfirmasi...'
                                      : 'Konfirmasi pesanan',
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
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE2CF),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 36, color: _orange),
          ),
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
    final menuDefaults = _menuDefaults(category, name);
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
          if (menuDefaults != null) ...[
            const SizedBox(height: 5),
            if (menuDefaults.$1 != null)
              Text(
                _rupiah(menuDefaults.$1!),
                style: const TextStyle(
                  color: _orange,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              )
            else
              const Text(
                'Harga belum tersedia',
                style: TextStyle(color: _muted, fontWeight: FontWeight.w700),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _catalogDetailBox('STOK', '${menuDefaults.$2} porsi'),
                ),
                const SizedBox(width: 10),
                Expanded(child: _catalogDetailBox('KATEGORI', category)),
              ],
            ),
          ],
          const SizedBox(height: 20),
          const Text(
            'Deskripsi',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 7),
          Text(
            menuDefaults != null
                ? '${_menuDescription(name, category)}\n\n'
                      'Informasi harga dan stok ini berasal dari katalog. Menu belum '
                      'terdaftar sebagai produk toko, jadi belum bisa dipesan.'
                : '${_menuDescription(name, category)}\n\n'
                      'Menu ini belum terdaftar sebagai produk toko, jadi belum bisa dipesan. '
                      'Penjual dapat menambahkannya melalui tombol + di halaman Menu, '
                      'lalu mengisi harga dan stok.',
            style: TextStyle(color: _muted, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _catalogDetailBox(String label, String value) {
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
          if (product.storeName?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 4),
            Text(
              'Toko: ${product.storeName}',
              style: const TextStyle(color: _muted, fontSize: 13),
            ),
          ],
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
                : _menuDescription(product.name, product.categoryName),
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
          'Total: ${_rupiah(widget.product.price * _quantity)}\n'
          'Metode pembayaran: Cash\n'
          'Status pembayaran: Belum bayar',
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
  Map<String, dynamic>? _profile;
  Map<String, dynamic>? _store;

  @override
  void initState() {
    super.initState();
    _apiController = TextEditingController(text: ApiClient.instance.baseUrl);
    _loadProfileDetails();
  }

  @override
  void dispose() {
    _apiController.dispose();
    super.dispose();
  }

  String get _currentRole =>
      (_profile?['role'] ?? widget.user['role'] ?? 'pembeli').toString();

  Future<void> _loadProfileDetails() async {
    try {
      final profile = await ApiClient.instance.getProfile();
      if (profile is Map<String, dynamic>) {
        _profile = profile;
      }

      if (_currentRole == 'penjual') {
        final store = await ApiClient.instance.getMyStore();
        if (store is Map<String, dynamic>) {
          _store = store;
        }
      }
    } catch (_) {
      // Gunakan data dari sesi login jika profil atau toko belum tersedia.
    } finally {
      if (mounted) {
        setState(() {});
      }
    }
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

  Future<void> _showApiDialog() async {
    _apiController.text = ApiClient.instance.baseUrl;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Alamat API'),
        content: TextField(
          controller: _apiController,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(labelText: 'Alamat API'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: _saving
                ? null
                : () async {
                    await _saveApiUrl();
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                  },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Widget _profileDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      indent: 16,
      endIndent: 16,
      color: Color(0xFFE8D9C9),
    );
  }

  Widget _profileInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: _orange),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: _ink, fontSize: 13),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(color: _muted, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileActionRow(
    IconData icon,
    String title,
    String subtitle, {
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 21, color: _orange),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 20, color: _muted),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loginName =
        (widget.user['nama']?.toString().trim().isNotEmpty == true
                ? widget.user['nama']
                : _profile?['nama'])
            ?.toString() ??
        'Pengguna';
    final loginEmail =
        (widget.user['email']?.toString().trim().isNotEmpty == true
                ? widget.user['email']
                : _profile?['email'])
            ?.toString() ??
        '';
    final role = _currentRole;
    final name = role == 'penjual'
        ? 'Seller'
        : role == 'pembeli'
        ? 'Buyer'
        : loginName;
    final email = loginEmail.isNotEmpty
        ? loginEmail
        : (_profile?['email'] ?? '').toString();
    final roleLabel = role == 'penjual' ? 'Seller' : 'Buyer';
    final address = role == 'penjual'
        ? (_store?['alamat'] ?? 'Alamat toko belum tersedia').toString()
        : (_profile?['alamat'] ?? 'Depok, Jawa Barat').toString();
    final id = (_profile?['id'] ?? widget.user['id'] ?? '-').toString();
    final createdAt = _profile?['created_at']?.toString();
    final profileImage = role == 'penjual'
        ? 'assets/profiles/seller.png'
        : 'assets/profiles/buyer.png';

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Text(
            'Profil',
            style: TextStyle(
              color: _ink,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFF0E3), Color(0xFFFFE2CF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE8D0BC)),
          ),
          child: Column(
            children: [
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFC44D2C).withValues(alpha: 0.14),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: ClipOval(
                  child: Image.asset(
                    profileImage,
                    width: 76,
                    height: 76,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                name,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(email, style: const TextStyle(color: _muted, fontSize: 14)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.auto_awesome_outlined,
                      size: 16,
                      color: _orange,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      name,
                      style: const TextStyle(
                        color: _orange,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Text(
            'Informasi akun',
            style: TextStyle(
              color: _ink,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFF1E5DC)),
          ),
          child: Column(
            children: [
              _profileInfoRow(Icons.person_outline, 'Nama lengkap', name),
              _profileDivider(),
              _profileInfoRow(Icons.mail_outline, 'Email', email),
              _profileDivider(),
              _profileInfoRow(Icons.storefront_outlined, 'Role', roleLabel),
              _profileDivider(),
              _profileInfoRow(Icons.tag, 'ID pengguna', '#$id'),
              _profileDivider(),
              _profileInfoRow(Icons.location_on_outlined, 'Alamat', address),
              if (createdAt != null) ...[
                _profileDivider(),
                _profileInfoRow(
                  Icons.calendar_month_outlined,
                  'Terdaftar',
                  createdAt,
                ),
              ],
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 18, 16, 8),
          child: Text(
            'Aplikasi',
            style: TextStyle(
              color: _ink,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFF1E5DC)),
          ),
          child: Column(
            children: [
              _profileActionRow(
                Icons.info_outline,
                'Tentang KulinerFood',
                'KulinerFood',
                onTap: () {
                  showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Tentang KulinerFood'),
                      content: const Text(
                        'KulinerFood adalah aplikasi kuliner untuk menemukan '
                        'dan membeli menu makanan dari berbagai penjual.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: const Text('Tutup'),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _profileDivider(),
              _profileActionRow(
                Icons.api_outlined,
                'Alamat API',
                ApiClient.instance.baseUrl,
                onTap: _showApiDialog,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: FilledButton.tonalIcon(
            onPressed: widget.onSignOut,
            icon: const Icon(Icons.logout),
            label: const Text('Keluar dari akun'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: Colors.white,
              foregroundColor: Colors.red.shade700,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Color(0xFFF1E5DC)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CartPage extends StatefulWidget {
  const _CartPage({
    required this.items,
    required this.onChanged,
    required this.onCheckout,
  });

  final List<_CartItem> items;
  final ValueChanged<List<_CartItem>> onChanged;
  final Future<bool> Function(List<_CartItem>) onCheckout;

  @override
  State<_CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<_CartPage> {
  late List<_CartItem> _items;
  bool _checkingOut = false;

  @override
  void initState() {
    super.initState();
    _items = [...widget.items];
  }

  double get _total => _items.fold(
    0,
    (total, item) => total + item.product.price * item.quantity,
  );

  void _updateItems(List<_CartItem> items) {
    setState(() => _items = items);
    widget.onChanged(items);
  }

  void _changeQuantity(int index, int delta) {
    final item = _items[index];
    final quantity = item.quantity + delta;
    if (quantity < 1 || quantity > item.product.stock) return;
    final updated = [..._items];
    updated[index] = item.withQuantity(quantity);
    _updateItems(updated);
  }

  Future<void> _checkout() async {
    if (_items.isEmpty || _checkingOut) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi pesanan'),
        content: Text(
          '${_items.length} jenis menu\n'
          'Total: ${_rupiah(_total)}\n'
          'Metode pembayaran: Cash',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Periksa lagi'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Buat pesanan'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _checkingOut = true);
    try {
      final success = await widget.onCheckout([..._items]);
      if (success && mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _checkingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Keranjang',
          style: TextStyle(color: _ink, fontWeight: FontWeight.w800),
        ),
      ),
      body: _items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 82,
                      height: 82,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFE2CF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.shopping_basket_outlined,
                        color: _orange,
                        size: 38,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Keranjang masih kosong',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Tambahkan menu favoritmu dari halaman Menu.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _muted),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.tonal(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Jelajahi menu'),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              children: [
                Text(
                  '${_items.fold(0, (count, item) => count + item.quantity)} item di keranjang',
                  style: const TextStyle(
                    color: _muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                ..._items.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    clipBehavior: Clip.antiAlias,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          _ProductImage(
                            path: item.product.imagePath,
                            name: item.product.name,
                            size: 70,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.product.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: _ink,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  _rupiah(item.product.price),
                                  style: const TextStyle(
                                    color: _orange,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    _QuantityButton(
                                      icon: Icons.remove,
                                      tooltip: 'Kurangi jumlah',
                                      onPressed:
                                          _checkingOut || item.quantity <= 1
                                          ? null
                                          : () => _changeQuantity(index, -1),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: Text(
                                        '${item.quantity}',
                                        style: const TextStyle(
                                          color: _ink,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    _QuantityButton(
                                      icon: Icons.add,
                                      tooltip: 'Tambah jumlah',
                                      onPressed:
                                          _checkingOut ||
                                              item.quantity >=
                                                  item.product.stock
                                          ? null
                                          : () => _changeQuantity(index, 1),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      onPressed: _checkingOut
                                          ? null
                                          : () => _updateItems(
                                              [..._items]..removeAt(index),
                                            ),
                                      tooltip: 'Hapus dari keranjang',
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Color(0xFFB44A32),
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
                }),
              ],
            ),
      bottomNavigationBar: _items.isEmpty
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE8D9C9))),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total pesanan',
                          style: TextStyle(color: _muted),
                        ),
                        Text(
                          _rupiah(_total),
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _checkingOut ? null : _checkout,
                      icon: _checkingOut
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.receipt_long_outlined),
                      label: Text(_checkingOut ? 'Memproses...' : 'Checkout'),
                      style: FilledButton.styleFrom(
                        backgroundColor: _orange,
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      height: 32,
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        style: IconButton.styleFrom(
          foregroundColor: _orange,
          backgroundColor: const Color(0xFFFFF0E3),
        ),
        icon: Icon(icon, size: 18),
      ),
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
