import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../services/api_logging_client.dart';

class ApiClient {
  static final http.Client _httpClient = ApiLoggingClient(http.Client());

  static Future<dynamic> get(String url, {String? token}) async {
    final response = await _httpClient.get(
      Uri.parse(url),
      headers: {
        "Content-Type": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("API Error ${response.statusCode}");
    }
  }
}
