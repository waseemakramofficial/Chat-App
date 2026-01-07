import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
class ApiService{
  static const String _baseUrl = 'https://b51t8n56-5001.inc1.devtunnels.ms/api/auth/';
  static const String _baseUrl1 = 'https://b51t8n56-5001.inc1.devtunnels.ms/api/message/';


  Future<Map<String, dynamic>> signupUser({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$_baseUrl/signup');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'fullName': fullName,
          'email': email,
          'password': password,
        }),
      );

      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data,
        };
      } else {
        try {
          final data = jsonDecode(response.body);
          return {
            'success': false,
            'message': data['message'] ?? 'Signup failed',
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Unexpected response format: ${response.statusCode}',
          };
        }
      }
    } catch (e) {
      print('Exception occurred: $e');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }


  Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$_baseUrl/login');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      print('Status: ${response.statusCode}');
      print('Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final prefs = await SharedPreferences.getInstance();

        // ✅ Save user ID
        final userId = data['_id'];
        if (userId != null) {
          await prefs.setString('userId', userId);
          print('User ID saved: $userId');
        }

        // ✅ Save token
        final token = data['token'];
        if (token != null) {
          await prefs.setString('authToken', token);
          print('Token saved: $token');
        }

        // ✅ Save profilePic
        final profilePic = data['profilePic'];
        if (profilePic != null) {
          await prefs.setString('profilePic', profilePic);
          print('Profile pic saved: $profilePic');
        }

        // ✅ Save full name and email
        final fullName = data['fullName'];
        final userEmail = data['email'];
        if (fullName != null) {
          await prefs.setString('fullName', fullName);
          print('Full name saved: $fullName');
        }
        if (userEmail != null) {
          await prefs.setString('userEmail', userEmail);
          print('Email saved: $userEmail');
        }

        return {
          'success': true,
          'data': data,
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Login failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }



  Future<List<Map<String, dynamic>>> getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');
    final userId = prefs.getString('userId');
    if (token == null) {
      print('No token found');
      return [];
    }

    final url = Uri.parse('$_baseUrl1/users');

    try {
      final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

      print('Status: ${response.statusCode}');
      if (response.statusCode != 200) {
        final err = jsonDecode(response.body);
        print("Error message from server: ${err['message']}");
      }


      if (response.statusCode == 200) {
        final users = jsonDecode(response.body) as List<dynamic>;
        return users.cast<Map<String, dynamic>>();
      } else {
        print('Failed to fetch users: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error fetching users: $e');
      return [];
    }
  }


  Future<List<Map<String, dynamic>>> getMessages(String receiverId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');

    if (token == null) {
      print('❌ No token found');
      return [];
    }

    final url = Uri.parse('$_baseUrl1/messages/$receiverId');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📥 Get Messages Status: ${response.statusCode}');
      print('📥 Response: ${response.body}');

      if (response.statusCode == 200) {
        final messages = jsonDecode(response.body) as List<dynamic>;
        return messages.cast<Map<String, dynamic>>();
      } else {
        print('❌ Failed to get messages: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ Exception while getting messages: $e');
      return [];
    }
  }










}