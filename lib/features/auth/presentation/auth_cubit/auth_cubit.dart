import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/auth_repository_interface.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepositoryInterface authRepository;

  AuthCubit({required this.authRepository}) : super(const AuthInitial());

  Future<void> checkAuthStatus() async {
    final isAuth = await authRepository.isAuthenticated();
    if (isAuth) {
      final user = await authRepository.getCurrentUser();
      if (user != null) {
        emit(Authenticated(user));
        return;
      }
    }
    emit(const Unauthenticated());
  }

  Future<void> login({required String email, required String password}) async {
    emit(const AuthLoading());
    try {
      final user = await authRepository.login(email: email, password: password);
      emit(Authenticated(user));
    } on Failure catch (f) {
      emit(AuthError(f.message));
    } catch (e) {
      emit(AuthError('حدث خطأ غير متوقع: ${e.toString()}'));
    }
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      final user = await authRepository.registerCustomer(
        fullName: fullName,
        email: email,
        phoneNumber: phoneNumber,
        password: password,
      );
      emit(Authenticated(user));
    } on Failure catch (f) {
      emit(AuthError(f.message));
    } catch (e) {
      emit(AuthError('حدث خطأ غير متوقع: ${e.toString()}'));
    }
  }

  Future<void> logout() async {
    await authRepository.logout();
    emit(const Unauthenticated());
  }
}
