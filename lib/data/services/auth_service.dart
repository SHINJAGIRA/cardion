import 'dart:convert';
import 'package:http/http.dart' as http;
// Strategy: Creates a custom User model or just return basic map for now.
// Actually, using FirebaseAuth.User type is hard if we aren't using FirebaseAuth.
// Better to return a simple class or Map. Let's use a simple local User class or map.
// But AuthProvider expects User?. 
// Let's modify AuthService to return a simple user object or modify AuthProvider to expect a different user model.
// For least friction, I will create a simple User DTO here or usages.

import '../models/user_model.dart'; // We had a user model earlier? Let's check or create one.
import '../../core/constants/app_constants.dart';

class AuthService {
  // Simple in-memory stream for demo purposes replacing FirebaseAuth stream
  Stream<UserModel?> get authStateChanges => Stream.value(null); // Stream implementation is complex without Firebase, maybe polling or manual notify?
  // Let's stick to Future for login/register and manual state update in Provider.

  Future<UserModel> signIn(String email, String password) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/auth/login'),
      body: {'email': email, 'password': password},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return UserModel.fromJson(data['user']);
    } else {
      throw Exception(jsonDecode(response.body)['error']);
    }
  }

  Future<UserModel> signUp(String email, String password, String name) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/auth/register'),
      body: {'email': email, 'password': password, 'name': name},
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return UserModel.fromJson(data['user']);
    } else {
      throw Exception(jsonDecode(response.body)['error']);
    }
  }

  Future<void> signOut() async {
    // No-op for stateless JWT (or simple session), just clear local state in Provider
  }
}
