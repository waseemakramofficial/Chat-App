import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chat_app/Screens/Authentication/login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? name = "";
  String? email = "";
  String? profilePic = "";
  bool _isLoggingOut = false;

  final String _updateUrl =
      "https://b51t8n56-5001.inc1.devtunnels.ms/api/auth/update-profile";
  final String _logoutUrl =
      "https://b51t8n56-5001.inc1.devtunnels.ms/api/auth/logout";

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  void loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      name = prefs.getString('fullName') ?? '';
      email = prefs.getString('userEmail') ?? '';
      profilePic = prefs.getString('profilePic') ?? '';
    });

    print("Loaded profilePic: $profilePic");
  }

  Future<void> pickAndUploadImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    final bytes = await File(image.path).readAsBytes();
    final base64Image = base64Encode(bytes);

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');

    try {
      final response = await http.put(
        Uri.parse(_updateUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'profilePic': 'data:image/jpeg;base64,$base64Image'}),
      );

      if (response.statusCode == 200) {
        final updatedUser = jsonDecode(response.body)['message'];
        final newPic = updatedUser['profilePic'];
        prefs.setString('profilePic', newPic);
        setState(() {
          profilePic = newPic;
        });
      } else {
        throw Exception("Failed to upload");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Upload failed: $e")),
      );
    }
  }

  Future<void> logout() async {
    setState(() {
      _isLoggingOut = true;
    });

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');

    try {
      await http.get(
        Uri.parse(_logoutUrl),
        headers: {'Authorization': 'Bearer $token'},
      );
    } catch (_) {}

    await prefs.clear();

    if (!mounted) return;

    setState(() {
      _isLoggingOut = false;
    });

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF1E40AF),
        elevation: 0,
        centerTitle: true,
        title: const Text("Settings", style: TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 55,
                  backgroundImage: (profilePic != null && profilePic!.isNotEmpty)
                      ? NetworkImage(profilePic!)
                      : null,
                  child: (profilePic == null || profilePic!.isEmpty)
                      ? const Icon(Icons.person, size: 40)
                      : null,
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: pickAndUploadImage,
                  child: const Text("Edit", style: TextStyle(color: Color(0xFF1E40AF))),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          buildInfoTile(Icons.person, name),
          const SizedBox(height: 20),
          buildInfoTile(Icons.email_outlined, email),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton.icon(

                onPressed: _isLoggingOut
                    ? null
                    : () async {
                  final shouldLogout = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text("Confirm Logout", style: TextStyle(color: Colors.red)),
                      content: const Text("Are you sure you want to logout?"),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text("Cancel", style: TextStyle(color: Color(0xFF1E40AF))),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text("Logout", style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  );

                  if (shouldLogout == true) {
                    logout();
                  }
                },
                icon: _isLoggingOut
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
                    : const Icon(Icons.logout, color: Colors.white),
                label: _isLoggingOut
                    ? const Text("Logging out...", style: TextStyle(color: Colors.white))
                    : const Text("Logout", style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget buildInfoTile(IconData icon, String? text) {
    return Container(
      height: 60,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF1E40AF)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text ?? '',
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
