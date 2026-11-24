import 'dart:convert';

import 'package:flutter/foundation.dart';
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
  static const _configuredBaseUrl = String.fromEnvironment('API_BASE_URL');

  late SharedPreferences _preferences;
  String? _token;
  Map<String, dynamic>? _user;
  late String _baseUrl;

  String get baseUrl => _baseUrl;
  Map<String, dynamic>? get user => _user;

  Future<void> initialize() async {
    _preferences = await SharedPreferences.getInstance();
    _token = _preferences.getString(_tokenKey);
    _baseUrl = _normalizeBaseUrl(
      _preferences.getString(_baseUrlKey) ??
          (_configuredBaseUrl.isNotEmpty
              ? _configuredBaseUrl
              : kIsWeb
              ? 'http://localhost:3001/api'
              : 'http://10.0.2.2:3001/api'),
    );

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
    final apiUri = Uri.parse(_baseUrl);
    return apiUri.replace(path: path.startsWith('/') ? path : '/$path');
  }

  Uri _uri(String path) => Uri.parse('$_baseUrl/$path');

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
        case 'POST':
          response = await http.post(
            uri,
            headers: headers,
            body: body == null ? null : jsonEncode(body),
          );
        case 'PUT':
          response = await http.put(
            uri,
            headers: headers,
            body: body == null ? null : jsonEncode(body),
          );
        case 'PATCH':
          response = await http.patch(
            uri,
            headers: headers,
            body: body == null ? null : jsonEncode(body),
          );
        case 'DELETE':
          response = await http.delete(uri, headers: headers);
        default:
          throw const ApiException('Metode API tidak didukung.');
      }
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Tidak dapat menghubungi API. Periksa server dan alamat API.',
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

  Future<void> signOut() async {
    _token = null;
    _user = null;
    await _preferences.remove(_tokenKey);
    await _preferences.remove(_userKey);
  }

  Future<List<dynamic>> getProducts() async {
    final data = await _request('GET', 'products');
    if (data is! List) {
      throw const ApiException('Format daftar menu dari API tidak valid.');
    }
    return data;
  }

  Future<List<dynamic>> getCategories() async {
    final data = await _request('GET', 'categories');
    if (data is! List) {
      throw const ApiException('Format daftar kategori dari API tidak valid.');
    }
    return data;
  }

  Future<dynamic> getMyStore() =>
      _request('GET', 'stores/my-store', authenticated: true);

  Future<dynamic> createStore({
    required String name,
    required String address,
  }) => _request(
    'POST',
    'stores',
    authenticated: true,
    body: {'nama_toko': name, 'alamat': address},
  );

  Future<dynamic> getProfile() =>
      _request('GET', 'users/profile', authenticated: true);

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

  Future<Map<String, dynamic>> createOrder({
    required int productId,
    required int quantity,
  }) async {
    final data = await _request(
      'POST',
      'orders',
      authenticated: true,
      body: {
        'items': [
          {'product_id': productId, 'jumlah': quantity},
        ],
      },
    );
    if (data is! Map) {
      throw const ApiException('Respons pesanan dari API tidak valid.');
    }
    return Map<String, dynamic>.from(data);
  }

  Future<void> createProduct({
    required Map<String, String> fields,
    XFile? image,
  }) => _uploadProduct('POST', 'products', fields, image);

  Future<void> updateProduct({
    required int id,
    required Map<String, String> fields,
    XFile? image,
  }) => _uploadProduct('PUT', 'products/$id', fields, image);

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

  Future<void> deleteProduct(int id) async {
    await _request('DELETE', 'products/$id', authenticated: true);
  }
}
