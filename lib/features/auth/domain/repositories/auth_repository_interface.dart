import '../entities/user_entity.dart';

abstract class AuthRepositoryInterface {
  Future<UserEntity> login({
    required String email,
    required String password,
  });

  Future<UserEntity> registerCustomer({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
  });

  Future<void> logout();

  Future<UserEntity?> getCurrentUser();

  Future<bool> isAuthenticated();
}
