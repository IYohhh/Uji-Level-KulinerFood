class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    required this.storeId,
    required this.categoryId,
    required this.categoryName,
    this.description,
    this.imagePath,
    this.storeName,
  });

  final int id;
  final String name;
  final double price;
  final int stock;
  final int storeId;
  final int categoryId;
  final String categoryName;
  final String? description;
  final String? imagePath;
  final String? storeName;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: _toInt(json['id']),
      name: json['nama_produk']?.toString() ?? 'Menu tanpa nama',
      price: _toDouble(json['harga']),
      stock: _toInt(json['stok']),
      storeId: _toInt(json['store_id']),
      categoryId: _toInt(json['category_id']),
      categoryName: json['nama_kategori']?.toString() ?? 'Tanpa kategori',
      description: json['deskripsi']?.toString(),
      imagePath: json['foto_produk']?.toString(),
      storeName: json['nama_toko']?.toString(),
    );
  }

  static int _toInt(dynamic value) =>
      value is int ? value : int.tryParse(value?.toString() ?? '') ?? 0;

  static double _toDouble(dynamic value) =>
      value is num ? value.toDouble() : double.tryParse(value?.toString() ?? '') ?? 0;
}

class MenuCategory {
  const MenuCategory({required this.id, required this.name});

  final int id;
  final String name;

  factory MenuCategory.fromJson(Map<String, dynamic> json) => MenuCategory(
        id: json['id'] is int
            ? json['id'] as int
            : int.tryParse(json['id']?.toString() ?? '') ?? 0,
        name: json['nama_kategori']?.toString() ?? 'Kategori',
      );
}
