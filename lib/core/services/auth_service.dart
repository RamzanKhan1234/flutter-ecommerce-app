import '../utils/token_manager.dart';
import '../../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  // ================= REGISTER =================
  static Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post("/register", {
      "name": name,
      "email": email,
      "password": password,
      "password_confirmation": password, // Laravel requires confirmed
    });

    if (response["success"] == true) {
      final token = response["data"]["token"];
      final user = response["data"]["user"];

      await TokenManager.saveToken(token);

      return UserModel.fromJson(user);
    } else {
      throw Exception(response["message"] ?? "Registration failed");
    }
  }

  // ================= LOGIN =================
  static Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post("/login", {
      "email": email,
      "password": password,
    });

    if (response["success"] == true) {
      final token = response["data"]["token"];
      final user = response["data"]["user"];

      await TokenManager.saveToken(token);

      return UserModel.fromJson(user);
    } else {
      throw Exception(response["message"] ?? "Login failed");
    }
  }

  // ================= PROFILE =================
  static Future<UserModel> getProfile() async {
    final response = await ApiService.get("/profile", auth: true);

    if (response["success"] == true) {
      return UserModel.fromJson(response["data"]);
    }

    throw Exception("Failed to load profile");
  }

  // ================= LOGOUT =================
  static Future<void> logout() async {
    try {
      await ApiService.post("/logout", {}, auth: true);
    } catch (_) {}

    await TokenManager.clearToken();
  }

  // ================= CHECK LOGIN =================
  static Future<bool> isLoggedIn() async {
    final token = await TokenManager.getToken();
    return token != null && token.isNotEmpty;
  }
}
