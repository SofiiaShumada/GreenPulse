import 'package:lab1_counter/domain/models/user_model.dart';

abstract class IAuthRepository {
  Future<void> registerUser(UserModel user);
  Future<UserModel?> loginUser(String email, String password);
  Future<UserModel?> getCurrentUser();
  Future<void> logout();
}
