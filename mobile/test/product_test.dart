import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/models/product.dart';

void main() {
  group('Product.fromJson', () {
    test('maps the API product fields', () {
      final product = Product.fromJson({
        'id': 7,
        'store_id': 3,
        'category_id': 2,
        'nama_produk': 'Nasi Goreng',
        'nama_kategori': 'Makanan',
        'harga': '25000.00',
        'stok': 12,
        'deskripsi': 'Nasi goreng spesial',
        'foto_produk': '/uploads/products/menu.jpg',
        'nama_toko': 'Warung Enak',
      });

      expect(product.id, 7);
      expect(product.storeId, 3);
      expect(product.categoryId, 2);
      expect(product.name, 'Nasi Goreng');
      expect(product.categoryName, 'Makanan');
      expect(product.price, 25000);
      expect(product.stock, 12);
      expect(product.description, 'Nasi goreng spesial');
      expect(product.imagePath, '/uploads/products/menu.jpg');
      expect(product.storeName, 'Warung Enak');
    });

    test('uses safe defaults for missing or invalid values', () {
      final product = Product.fromJson({
        'id': 'not-an-id',
        'harga': 'not-a-price',
      });

      expect(product.id, 0);
      expect(product.storeId, 0);
      expect(product.price, 0);
      expect(product.stock, 0);
      expect(product.name, 'Menu tanpa nama');
      expect(product.categoryName, 'Tanpa kategori');
    });
  });
}
