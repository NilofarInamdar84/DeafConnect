
import 'dart:convert';

import 'package:http/http.dart' as http;

class IslApiService {
  // Android emulator uses 10.0.2.2 to access
  // the development server running on your PC.
  // For Flutter Web or Windows desktop, use 127.0.0.1.
  static const String baseUrl = 'http://127.0.0.1:8000/api/isl';

  static Future<List<dynamic>> fetchCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/categories/'),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load categories: ${response.statusCode}',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['categories'] as List<dynamic>;
  }

  static Future<List<dynamic>> fetchPhrases({
    int? categoryId,
  }) async {
    final uri = Uri.parse('$baseUrl/phrases/').replace(
      queryParameters: categoryId == null
          ? null
          : {'category_id': categoryId.toString()},
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load phrases: ${response.statusCode}',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['phrases'] as List<dynamic>;
  }
}
