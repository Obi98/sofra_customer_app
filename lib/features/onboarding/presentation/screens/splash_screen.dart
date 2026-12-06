import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../home/presentation/screens/main_navigation_screen.dart';
import 'onboarding_screen.dart';
import 'start_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    // تبدأ الحركة من حجم متناسق وتتلاشى بسرعة لضمان ظهور المحتوى فوراً دون أي شاشة بيضاء
    _scaleAnimation = Tween<double>(
      begin: 0.92,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _fadeAnimation = Tween<double>(
      begin: 0.7,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    // إتاحة وقت كافٍ للمستخدم لرؤية اللوقو واسم التطبيق بوضوح
    await Future.delayed(const Duration(seconds: 5));
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final isFirstTime = prefs.getBool(AppConstants.isFirstTimeKey) ?? true;
    final token = prefs.getString(AppConstants.tokenKey);

    Widget targetScreen;
    if (token != null && token.isNotEmpty) {
      targetScreen = const MainNavigationScreen();
    } else if (isFirstTime) {
      targetScreen = const OnboardingScreen();
    } else {
      targetScreen = const StartScreen();
    }

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (context, _, _) => targetScreen,
        transitionsBuilder: (context, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFBF7), Color(0xFFFFFFFF), Color(0xFFFFF7ED)],
          ),
        ),
        child: Stack(
          children: [
            // دوائر جمالية ناعمة في الخلفية
            Positioned(
              top: -60.h,
              right: -60.w,
              child: Container(
                width: 240.w,
                height: 240.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primarySoft.withValues(alpha: 0.35),
                ),
              ),
            ),
            Positioned(
              bottom: -80.h,
              left: -80.w,
              child: Container(
                width: 260.w,
                height: 260.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryLight.withValues(alpha: 0.7),
                ),
              ),
            ),

            // محتوى الشاشة الأساسي (اللوقو + الاسم + السلوجان)
            Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // بطاقة اللوقو المميزة
                      Container(
                        width: 130.w,
                        height: 130.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(36.r),
                          border: Border.all(
                            color: AppColors.primarySoft,
                            width: 1.5.w,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.16),
                              blurRadius: 28.r,
                              offset: Offset(0, 10.h),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        padding: EdgeInsets.all(14.r),
                        child: Image.asset(
                          AppConstants.appLogo,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.restaurant_rounded,
                              size: 60.sp,
                              color: AppColors.primary,
                            );
                          },
                        ),
                      ),
                      SizedBox(height: 26.h),

                      // اسم التطبيق بالخط العربي الواضح
                      Text(
                        AppConstants.appName,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 38.sp,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                          letterSpacing: 1.2,
                        ),
                      ),
                      SizedBox(height: 8.h),

                      // السلوجان ببادج أنيق
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: AppColors.primarySoft.withValues(alpha: 0.6),
                            width: 1.w,
                          ),
                        ),
                        child: Text(
                          AppConstants.appSlogan,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // مؤشر التحميل البسيط في الأسفل
            Positioned(
              bottom: 45.h,
              left: 0,
              right: 0,
              child: Center(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 24.w,
                        height: 24.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5.w,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        'منصة سُفرة - السودان',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
