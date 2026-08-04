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
    final response = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 10));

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

  /// Sends a POST request to login the user. Returns the JWT token on success.
  static Future<String> login(String username, String password) async {
    final uri = Uri.parse('$_baseUrl/auth/login');
    final response = await http
        .post(
          uri,
          headers: _headers,
          body: json.encode({
            'username': username,
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      final token = data['token'] as String?;
      if (token != null) {
        return token;
      }
      throw Exception('Invalid response format: token not found');
    } else {
      throw Exception(
        'Authentication failed (HTTP ${response.statusCode}): ${response.body}',
      );
    }
  }

  /// Sends a POST request to register a new user. Returns the registered user details.
  static Future<Map<String, dynamic>> register({
    required String email,
    required String username,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    final uri = Uri.parse('$_baseUrl/users');
    final response = await http.post(
      uri,
      headers: _headers,
      body: json.encode({
        'email': email,
        'username': username,
        'password': password,
        'name': {
          'firstname': firstName,
          'lastname': lastName,
        },
        'address': {
          'city': 'Denver',
          'street': '95 nelson st',
          'number': 56,
          'zipcode': '129-114',
          'geolocation': {
            'lat': '-37.3159',
            'long': '81.1496',
          },
        },
        'phone': '1-570-236-7033',
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception(
        'Registration failed (HTTP ${response.statusCode}): ${response.body}',
      );
    }
  }
}
