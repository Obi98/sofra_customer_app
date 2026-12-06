import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSourceInterface {
  Future<UserModel> login({required String email, required String password});
  Future<UserModel> registerCustomer({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
  });
}

class AuthRemoteDataSource implements AuthRemoteDataSourceInterface {
  final DioClient dioClient;

  AuthRemoteDataSource({required this.dioClient});

  @override
  Future<UserModel> login({required String email, required String password}) async {
    final response = await dioClient.post(
      ApiConstants.login,
      data: {
        'email': email.trim(),
        'password': password,
      },
    );

    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<UserModel> registerCustomer({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    final response = await dioClient.post(
      ApiConstants.registerCustomer,
      data: {
        'fullName': fullName.trim(),
        'email': email.trim(),
        'phoneNumber': phoneNumber.trim(),
        'password': password,
      },
    );

    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }
}
