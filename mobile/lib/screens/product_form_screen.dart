import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/product.dart';
import '../services/api_client.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, required this.categories, this.product});

  final List<MenuCategory> categories;
  final Product? product;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _stock = TextEditingController();
  final _description = TextEditingController();
  final _picker = ImagePicker();
  int? _categoryId;
  XFile? _image;
  bool _saving = false;

  bool get _editing => widget.product != null;

  List<MenuCategory> get _orderedCategories {
    final grouped = <String, List<MenuCategory>>{};
    for (final category in widget.categories) {
      final key = category.name.trim().toLowerCase();
      grouped.putIfAbsent(key, () => []).add(category);
    }

    final preferredOrder = ['dessert', 'minuman', 'makanan', 'snack'];
    final categories = grouped.values.map((duplicates) {
      final selectedCategory = widget.product == null
          ? null
          : duplicates
                .where((category) => category.id == widget.product!.categoryId)
                .firstOrNull;
      return selectedCategory ?? duplicates.first;
    }).toList();

    categories.sort((first, second) {
      final firstName = first.name.trim().toLowerCase();
      final secondName = second.name.trim().toLowerCase();
      final firstOrder = preferredOrder.indexOf(firstName);
      final secondOrder = preferredOrder.indexOf(secondName);
      final firstRank = firstOrder < 0 ? preferredOrder.length : firstOrder;
      final secondRank = secondOrder < 0 ? preferredOrder.length : secondOrder;
      if (firstRank != secondRank) return firstRank.compareTo(secondRank);
      return firstName.compareTo(secondName);
    });

    return categories;
  }

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    if (product != null) {
      _name.text = product.name;
      _price.text = product.price.toStringAsFixed(0);
      _stock.text = product.stock.toString();
      _description.text = product.description ?? '';
      if (_orderedCategories.any(
        (category) => category.id == product.categoryId,
      )) {
        _categoryId = product.categoryId;
      }
    } else if (_orderedCategories.isNotEmpty) {
      _categoryId = _orderedCategories.first.id;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _stock.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari galeri'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Ambil foto dengan kamera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1400,
      );
      if (picked != null && mounted) setState(() => _image = picked);
    } on PlatformException catch (error) {
      if (mounted) {
        final message = error.message;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message == null || message.isEmpty
                  ? 'Gambar tidak dapat dipilih.'
                  : 'Gambar tidak dapat dipilih: $message',
            ),
          ),
        );
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final fields = <String, String>{
      'category_id': _categoryId.toString(),
      'nama_produk': _name.text.trim(),
      'deskripsi': _description.text.trim(),
      'harga': _price.text.trim(),
      'stok': _stock.text.trim(),
    };
    try {
      if (_editing) {
        await ApiClient.instance.updateProduct(
          id: widget.product!.id,
          fields: fields,
          image: _image,
        );
      } else {
        await ApiClient.instance.createProduct(fields: fields, image: _image);
      }
      if (mounted) Navigator.pop(context, true);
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
    final categories = _orderedCategories;
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit Menu' : 'Tambah Menu')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama menu'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Nama menu wajib diisi.'
                  : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Harga (Rp)',
                      prefixText: 'Rp ',
                    ),
                    validator: (value) {
                      final price = double.tryParse(value ?? '');
                      if (price == null || price < 0) {
                        return 'Masukkan harga yang valid.';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _stock,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Stok'),
                    validator: (value) {
                      final stock = int.tryParse(value ?? '');
                      if (stock == null || stock < 0) {
                        return 'Masukkan stok yang valid.';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _categoryId,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: categories
                  .map(
                    (category) => DropdownMenuItem(
                      value: category.id,
                      child: Text(category.name),
                    ),
                  )
                  .toList(),
              onChanged: _saving
                  ? null
                  : (value) => setState(() => _categoryId = value),
              validator: (value) =>
                  value == null ? 'Pilih kategori menu.' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              maxLines: 4,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                alignLabelWithHint: true,
                hintText: 'Ceritakan bahan atau keistimewaan menu...',
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _saving ? null : _pickImage,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 150,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF5EA),
                  border: Border.all(
                    color: const Color(0xFFFFBF8E),
                    style: BorderStyle.solid,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: _imagePreview(),
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Foto opsional · JPG, PNG, atau WEBP · Maksimal 2 MB',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF8B5E3C), fontSize: 12),
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFE76F51),
                minimumSize: const Size.fromHeight(52),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(_editing ? 'SIMPAN PERUBAHAN' : 'SIMPAN MENU'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePreview() {
    if (_image != null) {
      return FutureBuilder(
        future: _image!.readAsBytes(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.memory(
              snapshot.data!,
              width: double.infinity,
              height: 150,
              fit: BoxFit.cover,
            ),
          );
        },
      );
    }
    final oldImage = widget.product?.imagePath;
    if (oldImage != null && oldImage.isNotEmpty) {
      return Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.network(
              ApiClient.instance.imageUri(oldImage).toString(),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _imagePlaceholder(),
            ),
          ),
          Positioned(
            right: 9,
            bottom: 9,
            child: FilledButton.tonalIcon(
              onPressed: _pickImage,
              icon: const Icon(Icons.edit, size: 17),
              label: const Text('Ganti foto'),
            ),
          ),
        ],
      );
    }
    return _imagePlaceholder();
  }

  Widget _imagePlaceholder() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate_outlined, color: Color(0xFFE76F51)),
        SizedBox(height: 7),
        Text(
          'Pilih dari galeri / kamera',
          style: TextStyle(
            color: Color(0xFFE76F51),
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 3),
        Text('Ketuk untuk memilih foto', style: TextStyle(fontSize: 12)),
      ],
    );
  }
}
