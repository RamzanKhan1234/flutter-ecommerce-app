import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../utils/token_manager.dart';

class ApiService {
  static const Duration timeoutDuration = Duration(seconds: 30);

  // =========================
  // GET
  // =========================
  static Future<Map<String, dynamic>> get(
    String endpoint, {
    bool auth = false,
  }) async {
    try {
      final token = await TokenManager.getToken();

      final response = await http
          .get(
            Uri.parse("${AppConfig.baseUrl}$endpoint"),
            headers: {
              "Accept": "application/json",
              if (auth && token != null) "Authorization": "Bearer $token",
            },
          )
          .timeout(timeoutDuration);

      return _handleResponse(response);
    } on TimeoutException {
      throw Exception("Request Timeout");
    } catch (e) {
      throw Exception("GET Error: $e");
    }
  }

  // =========================
  // POST
  // =========================
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> data, {
    bool auth = false,
  }) async {
    try {
      final token = await TokenManager.getToken();

      final response = await http
          .post(
            Uri.parse("${AppConfig.baseUrl}$endpoint"),
            headers: {
              "Accept": "application/json",
              "Content-Type": "application/json",
              if (auth && token != null) "Authorization": "Bearer $token",
            },
            body: jsonEncode(data),
          )
          .timeout(timeoutDuration);

      return _handleResponse(response);
    } on TimeoutException {
      throw Exception("Request Timeout");
    } catch (e) {
      throw Exception("POST Error: $e");
    }
  }

  // =========================
  // PUT
  // =========================
  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> data, {
    bool auth = false,
  }) async {
    try {
      final token = await TokenManager.getToken();

      final response = await http
          .put(
            Uri.parse("${AppConfig.baseUrl}$endpoint"),
            headers: {
              "Accept": "application/json",
              "Content-Type": "application/json",
              if (auth && token != null) "Authorization": "Bearer $token",
            },
            body: jsonEncode(data),
          )
          .timeout(timeoutDuration);

      return _handleResponse(response);
    } on TimeoutException {
      throw Exception("Request Timeout");
    } catch (e) {
      throw Exception("PUT Error: $e");
    }
  }

  // =========================
  // DELETE
  // =========================
  static Future<Map<String, dynamic>> delete(
    String endpoint, {
    bool auth = false,
  }) async {
    try {
      final token = await TokenManager.getToken();

      final response = await http
          .delete(
            Uri.parse("${AppConfig.baseUrl}$endpoint"),
            headers: {
              "Accept": "application/json",
              if (auth && token != null) "Authorization": "Bearer $token",
            },
          )
          .timeout(timeoutDuration);

      return _handleResponse(response);
    } on TimeoutException {
      throw Exception("Request Timeout");
    } catch (e) {
      throw Exception("DELETE Error: $e");
    }
  }

  // =========================
  // RESPONSE HANDLER
  // =========================
  static Map<String, dynamic> _handleResponse(http.Response response) {
    final decoded = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    } else {
      throw Exception(
        decoded["message"] ?? "Server Error (${response.statusCode})",
      );
    }
  }
}
