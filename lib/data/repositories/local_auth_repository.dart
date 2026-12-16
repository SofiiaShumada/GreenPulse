import 'dart:convert';

import 'package:lab1_counter/domain/models/user_model.dart';
import 'package:lab1_counter/domain/repositories/i_auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalAuthRepository implements IAuthRepository {
  static const String _registeredUserKey = 'registered_user_data';
  static const String _isLoggedInKey = 'is_user_logged_in';

  @override
  Future<void> registerUser(UserModel user) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String encodedUser = jsonEncode(user.toJson());
    await prefs.setString(_registeredUserKey, encodedUser);
    await prefs.setBool(_isLoggedInKey, true);
  }

  @override
  Future<UserModel?> loginUser(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? rawData = prefs.getString(_registeredUserKey);

    if (rawData == null) {
      return null;
    }

    final Map<String, dynamic> decoded =
        jsonDecode(rawData) as Map<String, dynamic>;
    final UserModel savedUser = UserModel.fromJson(decoded);

    if (savedUser.email.toLowerCase() == email.trim().toLowerCase() &&
        savedUser.password == password) {
      await prefs.setBool(_isLoggedInKey, true);
      return savedUser;
    }

    return null;
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;
    final String? rawData = prefs.getString(_registeredUserKey);

    if (!isLoggedIn || rawData == null) {
      return null;
    }

    final Map<String, dynamic> decoded =
        jsonDecode(rawData) as Map<String, dynamic>;
    return UserModel.fromJson(decoded);
  }

  @override
  Future<void> logout() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, false);
  }
}
