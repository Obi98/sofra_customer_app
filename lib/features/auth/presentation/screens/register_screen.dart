import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../home/presentation/screens/main_navigation_screen.dart';
import '../../data/datasources/auth_local_datasource.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository.dart';
import '../auth_cubit/auth_cubit.dart';
import '../auth_cubit/auth_state.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitRegister(BuildContext context) {
    if (_formKey.currentState?.validate() ?? false) {
      String phone = _phoneController.text.trim();
      if (!phone.startsWith('+249')) {
        if (phone.startsWith('0')) {
          phone = '+249${phone.substring(1)}';
        } else if (!phone.startsWith('249')) {
          phone = '+249$phone';
        }
      }

      context.read<AuthCubit>().register(
            fullName: _nameController.text.trim(),
            email: _emailController.text.trim(),
            phoneNumber: phone,
            password: _passwordController.text,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthCubit(
        authRepository: AuthRepository(
          remoteDataSource: AuthRemoteDataSource(dioClient: DioClient()),
          localDataSource: AuthLocalDataSource(),
        ),
      ),
      child: Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is Authenticated) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('تم إنشاء الحساب بنجاح! مرحباً بك ${state.user.fullName}'),
                  backgroundColor: AppColors.success,
                ),
              );
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
                (route) => false,
              );
            } else if (state is AuthError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          },
          builder: (context, state) {
            final isLoading = state is AuthLoading;

            return SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 10.h),

                      // ترويسة الشاشة
                      Text(
                        'إنشاء حساب جديد',
                        style: TextStyle(fontFamily: 'Cairo', 
                          fontSize: 26.sp,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        'انضم إلينا واستمتع بتجربة أسرع وألذ لطلب الطعام',
                        style: TextStyle(fontFamily: 'Cairo', 
                          fontSize: 14.sp,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(height: 28.h),

                      // الاسم الكامل
                      CustomTextField(
                        controller: _nameController,
                        label: 'الاسم الكامل',
                        hintText: 'مثال: محمد أحمد علي',
                        prefixIcon: Icon(Icons.person_outline_rounded, size: 20.sp, color: AppColors.textMuted),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'يرجى كتابة اسمك الكامل';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 16.h),

                      // رقم الهاتف (السوق السوداني)
                      CustomTextField(
                        controller: _phoneController,
                        label: 'رقم الهاتف (السودان)',
                        hintText: '0912345678 أو 0123456789',
                        keyboardType: TextInputType.phone,
                        prefixIcon: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10.w),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '+249',
                                style: TextStyle(fontFamily: 'Cairo', 
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                                textDirection: TextDirection.ltr,
                              ),
                              SizedBox(width: 8.w),
                              Container(
                                width: 1.w,
                                height: 20.h,
                                color: AppColors.border,
                              ),
                            ],
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'يرجى إدخال رقم هاتفك';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 16.h),

                      // البريد الإلكتروني
                      CustomTextField(
                        controller: _emailController,
                        label: 'البريد الإلكتروني',
                        hintText: 'example@domain.com',
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: Icon(Icons.email_outlined, size: 20.sp, color: AppColors.textMuted),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'يرجى إدخال البريد الإلكتروني';
                          }
                          if (!value.contains('@')) {
                            return 'صيغة البريد الإلكتروني غير صحيحة';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 16.h),

                      // كلمة المرور
                      CustomTextField(
                        controller: _passwordController,
                        label: 'كلمة المرور',
                        hintText: '••••••••',
                        isPassword: true,
                        prefixIcon: Icon(Icons.lock_outline_rounded, size: 20.sp, color: AppColors.textMuted),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'يرجى إدخال كلمة المرور';
                          }
                          if (value.length < 6) {
                            return 'كلمة المرور يجب أن لا تقل عن 6 خانات';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 28.h),

                      // زر إنشاء الحساب
                      CustomButton(
                        text: 'إنشاء الحساب والمتابعة',
                        isLoading: isLoading,
                        onPressed: () => _submitRegister(context),
                      ),
                      SizedBox(height: 24.h),

                      // رابط الانتقال لتسجيل الدخول
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'لديك حساب بالفعل؟',
                            style: TextStyle(fontFamily: 'Cairo', 
                              fontSize: 13.sp,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (_) => const LoginScreen()),
                              );
                            },
                            child: Text(
                              'سجل دخولك',
                              style: TextStyle(fontFamily: 'Cairo', 
                                fontSize: 13.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
