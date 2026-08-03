import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  /// Base URL loaded from the bundled .env file at runtime.
  static String get _baseUrl =>
      dotenv.env['FAKESTORE_BASE_URL'] ?? 'https://fakestoreapi.com';

  /// Optional API key – blank for FakeStore but ready for real APIs.
  static String get _apiKey => dotenv.env['FAKESTORE_API_KEY'] ?? '';

  /// Returns HTTP headers. Adds Authorization header when a key is present.
  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_apiKey.isNotEmpty) 'Authorization': 'Bearer $_apiKey',
      };

  /// Fetches up to [limit] products from the configured store API.
  static Future<List<Product>> fetchProducts({int limit = 20}) async {
    final uri = Uri.parse('$_baseUrl/products?limit=$limit');
    final response = await http.get(uri, headers: _headers);

    if (response.statusCode == 200) {
      final List<dynamic> jsonList =
          json.decode(response.body) as List<dynamic>;
      return jsonList
          .map((json) => Product.fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception(
        'Failed to load products (HTTP ${response.statusCode}) from $_baseUrl',
      );
    }
  }
}
