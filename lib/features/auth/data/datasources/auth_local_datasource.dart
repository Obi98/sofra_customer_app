import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSourceInterface {
  Future<void> saveUser(UserModel user);
  Future<UserModel?> getUser();
  Future<void> clearUser();
  Future<bool> hasToken();
}

class AuthLocalDataSource implements AuthLocalDataSourceInterface {
  @override
  Future<void> saveUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.tokenKey, user.token);
    await prefs.setString(AppConstants.customerIdKey, user.id);
    await prefs.setString(AppConstants.customerNameKey, user.fullName);
    if (user.phoneNumber != null) {
      await prefs.setString(AppConstants.customerPhoneKey, user.phoneNumber!);
    }
  }

  @override
  Future<UserModel?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.tokenKey);
    final id = prefs.getString(AppConstants.customerIdKey);
    final name = prefs.getString(AppConstants.customerNameKey);
    final phone = prefs.getString(AppConstants.customerPhoneKey);

    if (token == null || id == null || name == null) return null;

    return UserModel(
      id: id,
      fullName: name,
      email: '',
      phoneNumber: phone,
      role: 'Customer',
      token: token,
    );
  }

  @override
  Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.customerIdKey);
    await prefs.remove(AppConstants.customerNameKey);
    await prefs.remove(AppConstants.customerPhoneKey);
  }

  @override
  Future<bool> hasToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.tokenKey);
    return token != null && token.isNotEmpty;
  }
}
