import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  static const _tokenKey = 'kulinerhub_token';
  static const _userKey = 'kulinerhub_user';
  static const _baseUrlKey = 'kulinerhub_api_base_url';

 static const _defaultBaseUrl =
    'https://uji-level-kulinerfood-mobile-henna.vercel.app/api';

  late SharedPreferences _preferences;
  String? _token;
  Map<String, dynamic>? _user;
  late String _baseUrl;

  String get baseUrl => _baseUrl;
  Map<String, dynamic>? get user => _user;

  Future<void> initialize() async {
    _preferences = await SharedPreferences.getInstance();

    _token = _preferences.getString(_tokenKey);

    // Gunakan URL Vercel sebagai alamat API default.
    // Jika sebelumnya tersimpan localhost, otomatis diganti.
    _baseUrl = _normalizeBaseUrl(_defaultBaseUrl);
    await _preferences.setString(_baseUrlKey, _baseUrl);

    final userJson = _preferences.getString(_userKey);

    if (userJson != null) {
      try {
        _user = Map<String, dynamic>.from(jsonDecode(userJson) as Map);
      } on FormatException {
        await _preferences.remove(_userKey);
      } on TypeError {
        await _preferences.remove(_userKey);
      }
    }

    if (_token == null || _user == null) {
      await signOut();
    }
  }

  String _normalizeBaseUrl(String value) {
    final normalized = value.trim().replaceAll(RegExp(r'/+$'), '');

    if (normalized.isEmpty) {
      throw const ApiException('Alamat API tidak boleh kosong.');
    }

    final uri = Uri.tryParse(normalized);

    if (uri == null ||
        !uri.hasScheme ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw const ApiException(
        'Alamat API harus berupa URL HTTP atau HTTPS yang valid.',
      );
    }

    return normalized;
  }

  Future<void> setBaseUrl(String value) async {
    _baseUrl = _normalizeBaseUrl(value);
    await _preferences.setString(_baseUrlKey, _baseUrl);
  }

  Uri imageUri(String? path) {
    if (path == null || path.isEmpty) {
      return Uri();
    }

    final imageUri = Uri.tryParse(path);
    if (imageUri != null && imageUri.hasScheme && imageUri.host.isNotEmpty) {
      return imageUri;
    }

    final apiUri = Uri.parse(_baseUrl);

    return apiUri.replace(path: path.startsWith('/') ? path : '/$path');
  }

  Uri _uri(String path) {
    return Uri.parse('$_baseUrl/$path');
  }

  Map<String, String> _headers({bool authenticated = false}) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (authenticated && _token != null) 'Authorization': 'Bearer $_token',
    };
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = false,
  }) async {
    final uri = _uri(path);
    final headers = _headers(authenticated: authenticated);

    late http.Response response;

    try {
      switch (method) {
        case 'GET':
          response = await http.get(uri, headers: headers);
          break;

        case 'POST':
          response = await http.post(
            uri,
            headers: headers,
            body: body == null ? null : jsonEncode(body),
          );
          break;

        case 'PUT':
          response = await http.put(
            uri,
            headers: headers,
            body: body == null ? null : jsonEncode(body),
          );
          break;

        case 'PATCH':
          response = await http.patch(
            uri,
            headers: headers,
            body: body == null ? null : jsonEncode(body),
          );
          break;

        case 'DELETE':
          response = await http.delete(uri, headers: headers);
          break;

        default:
          throw const ApiException('Metode API tidak didukung.');
      }
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Tidak dapat menghubungi API. Periksa koneksi dan alamat API.',
      );
    }

    return _decodeResponse(response);
  }

  dynamic _decodeResponse(http.Response response) {
    dynamic payload;

    try {
      payload = jsonDecode(response.body);
    } on FormatException {
      throw ApiException('Respons API tidak valid (${response.statusCode}).');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = payload is Map && payload['message'] is String
          ? payload['message'] as String
          : 'Permintaan gagal (${response.statusCode}).';

      throw ApiException(message);
    }

    if (payload is Map && payload['success'] == false) {
      throw ApiException(
        payload['message'] is String
            ? payload['message'] as String
            : 'Permintaan gagal.',
      );
    }

    return payload is Map ? payload['data'] : payload;
  }

  // LOGIN
  Future<Map<String, dynamic>> login(String email, String password) async {
    final data = await _request(
      'POST',
      'auth/login',
      body: {'email': email, 'password': password},
    );

    if (data is! Map || data['token'] is! String || data['user'] is! Map) {
      throw const ApiException('Respons login API tidak lengkap.');
    }

    _token = data['token'] as String;
    _user = Map<String, dynamic>.from(data['user'] as Map);

    await _preferences.setString(_tokenKey, _token!);

    await _preferences.setString(_userKey, jsonEncode(_user));

    return _user!;
  }

  // REGISTER
  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    await _request(
      'POST',
      'auth/register',
      body: {'nama': name, 'email': email, 'password': password, 'role': role},
    );
  }

  // LOGOUT
  Future<void> signOut() async {
    _token = null;
    _user = null;

    await _preferences.remove(_tokenKey);
    await _preferences.remove(_userKey);
  }

  // PRODUCTS
  Future<List<dynamic>> getProducts() async {
    final data = await _request('GET', 'products');

    if (data is! List) {
      throw const ApiException('Format daftar menu dari API tidak valid.');
    }

    return data;
  }

  // CATEGORIES
  Future<List<dynamic>> getCategories() async {
    final data = await _request('GET', 'categories');

    if (data is! List) {
      throw const ApiException('Format daftar kategori dari API tidak valid.');
    }

    return data;
  }

  // STORE
  Future<dynamic> getMyStore() {
    return _request('GET', 'stores/my-store', authenticated: true);
  }

  Future<dynamic> createStore({required String name, required String address}) {
    return _request(
      'POST',
      'stores',
      authenticated: true,
      body: {'nama_toko': name, 'alamat': address},
    );
  }

  // PROFILE
  Future<dynamic> getProfile() {
    return _request('GET', 'users/profile', authenticated: true);
  }

  Future<void> updateProfile({
    required String name,
    required String address,
  }) async {
    await _request(
      'PUT',
      'users/profile',
      authenticated: true,
      body: {'nama': name, 'alamat': address},
    );
  }

  // ORDERS
  Future<List<dynamic>> getOrders(String role) async {
    final endpoint = role == 'penjual'
        ? 'orders/seller-orders'
        : 'orders/my-orders';

    final data = await _request('GET', endpoint, authenticated: true);

    if (data is! List) {
      throw const ApiException('Format daftar pesanan dari API tidak valid.');
    }

    return data;
  }

  Future<void> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    await _request(
      'PATCH',
      'orders/$orderId/status',
      authenticated: true,
      body: {'status': status},
    );
  }

  Future<void> updatePaymentStatus({
    required int orderId,
    required String status,
  }) async {
    await _request(
      'PATCH',
      'orders/$orderId/payment',
      authenticated: true,
      body: {'status': status},
    );
  }

  Future<Map<String, dynamic>> createOrder({
    required int productId,
    required int quantity,
  }) {
    return createOrderWithItems(
      items: [
        {'product_id': productId, 'jumlah': quantity},
      ],
    );
  }

  Future<Map<String, dynamic>> createOrderWithItems({
    required List<Map<String, int>> items,
  }) async {
    final data = await _request(
      'POST',
      'orders',
      authenticated: true,
      body: {'metode_pembayaran': 'cash', 'items': items},
    );

    if (data is! Map) {
      throw const ApiException('Respons pesanan dari API tidak valid.');
    }

    return Map<String, dynamic>.from(data);
  }

  // CREATE PRODUCT
  Future<void> createProduct({
    required Map<String, String> fields,
    XFile? image,
  }) {
    return _uploadProduct('POST', 'products', fields, image);
  }

  // UPDATE PRODUCT
  Future<void> updateProduct({
    required int id,
    required Map<String, String> fields,
    XFile? image,
  }) {
    return _uploadProduct('PUT', 'products/$id', fields, image);
  }

  // UPLOAD PRODUCT IMAGE
  Future<void> _uploadProduct(
    String method,
    String path,
    Map<String, String> fields,
    XFile? image,
  ) async {
    final request = http.MultipartRequest(method, _uri(path));

    request.headers['Accept'] = 'application/json';

    if (_token != null) {
      request.headers['Authorization'] = 'Bearer $_token';
    }

    request.fields.addAll(fields);

    if (image != null) {
      final extension = image.name.split('.').last.toLowerCase();

      final subtype = extension == 'jpg' ? 'jpeg' : extension;

      request.files.add(
        http.MultipartFile.fromBytes(
          'foto_produk',
          await image.readAsBytes(),
          filename: image.name,
          contentType: MediaType('image', subtype),
        ),
      );
    }

    try {
      final streamed = await request.send();

      final response = await http.Response.fromStream(streamed);

      _decodeResponse(response);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Upload gagal. Periksa koneksi dan ukuran gambar (maksimal 2 MB).',
      );
    }
  }

  // DELETE PRODUCT
  Future<void> deleteProduct(int id) async {
    await _request('DELETE', 'products/$id', authenticated: true);
  }
}
