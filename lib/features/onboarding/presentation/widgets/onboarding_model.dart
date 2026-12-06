import 'package:flutter/material.dart';

class OnboardingModel {
  final String title;
  final String description;
  final IconData icon;

  const OnboardingModel({
    required this.title,
    required this.description,
    required this.icon,
  });

  static const List<OnboardingModel> items = [
    OnboardingModel(
      title: 'استكشف أشهى المطاعم',
      description: 'تصفح تشكيلة واسعة من أرقى المطاعم والمطابخ السودانية والشرقية والعالمية في مكان واحد.',
      icon: Icons.restaurant_rounded,
    ),
    OnboardingModel(
      title: 'سلة موحدة وسهولة في الطلب',
      description: 'اختر وجباتك المفضلة، خصص مكوناتك، وأكمل طلبك في ثوانٍ مع خيارات دفع إلكتروني (بنكك) أو كاش.',
      icon: Icons.shopping_bag_rounded,
    ),
    OnboardingModel(
      title: 'تتبع لحظي لوصول الوجبة',
      description: 'شاهد طلبك وهو يجهز في المطبخ وتابع مسار كابتن التوصيل على الخريطة حتى باب منزلك.',
      icon: Icons.delivery_dining_rounded,
    ),
  ];
}
