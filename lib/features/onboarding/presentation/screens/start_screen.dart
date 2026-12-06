import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../auth/presentation/screens/login_screen.dart';
import '../../../auth/presentation/screens/register_screen.dart';
import '../../../home/presentation/screens/main_navigation_screen.dart';

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            children: [
              const Spacer(),

              // اللوجو والعنصر الجمالي
              Container(
                width: 110.w,
                height: 110.w,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      blurRadius: 20.r,
                      offset: Offset(0, 8.h),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: EdgeInsets.all(10.r),
                  child: Image.asset(
                    AppConstants.appLogo,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              SizedBox(height: 28.h),

              // العنوان والترحيب
              Text(
                'مرحباً بك في ${AppConstants.appName}',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Cairo', 
                  fontSize: 26.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 12.h),

              Text(
                'منصتك الأولى للطلب من المطاعم المفضلة لديك وتوصيلها بكل سهولة وسرعة.',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Cairo', 
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),

              const Spacer(),

              // أزرار البداية
              Column(
                children: [
                  // زر تسجيل الدخول
                  CustomButton(
                    text: 'تسجيل الدخول',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                  ),
                  SizedBox(height: 14.h),

                  // زر إنشاء حساب جديد
                  CustomButton(
                    text: 'إنشاء حساب جديد',
                    isOutlined: true,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RegisterScreen()),
                      );
                    },
                  ),
                  SizedBox(height: 18.h),

                  // خيار المتابعة كزائر
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
                      );
                    },
                    child: Text(
                      'المتابعة كزائر وتصفح المطاعم',
                      style: TextStyle(fontFamily: 'Cairo', 
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
