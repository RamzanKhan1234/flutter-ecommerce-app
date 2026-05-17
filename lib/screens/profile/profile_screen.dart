import 'package:flutter/material.dart';
import '../../core/services/api_service.dart';
import '../../core/utils/token_manager.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map user = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final response = await ApiService.get("/profile", auth: true);

    setState(() {
      user = response["user"];
      loading = false;
    });
  }

  Future<void> logout() async {
    await ApiService.post("/logout", {}, auth: true);
    await TokenManager.clearToken();
    Navigator.pushReplacementNamed(context, "/");
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Text(user["name"]),
          Text(user["email"]),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: logout, child: const Text("Logout")),
        ],
      ),
    );
  }
}
