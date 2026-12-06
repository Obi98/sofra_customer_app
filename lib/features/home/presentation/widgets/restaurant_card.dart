import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../domain/entities/restaurant_entity.dart';

class RestaurantCard extends StatelessWidget {
  final RestaurantEntity restaurant;
  final VoidCallback onTap;

  const RestaurantCard({
    super.key,
    required this.restaurant,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 14.h),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.border, width: 1.w),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 10.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Row(
          children: [
            // صورة أو لوغو المطعم
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: AppColors.border, width: 1.w),
              ),
              child: AppNetworkImage(
                imageUrl: restaurant.logoUrl,
                width: 75.w,
                height: 75.w,
                borderRadius: BorderRadius.circular(15.r),
                fallbackIcon: Icons.restaurant_rounded,
              ),
            ),
            SizedBox(width: 14.w),

            // تفاصيل المطعم
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // اسم المطعم
                  Text(
                    restaurant.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: 'Cairo', 
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4.h),

                  // نوع المطبخ
                  Text(
                    restaurant.cuisineType ?? 'مأكولات متنوعة',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: 'Cairo', 
                      fontSize: 12.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: 6.h),

                  // الموقع والتقييم
                  Row(
                    children: [
                      // التقييم
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: AppColors.warningLight,
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.star_rounded, size: 14.sp, color: AppColors.warning),
                            SizedBox(width: 2.w),
                            Text(
                              restaurant.averageRating.toStringAsFixed(1),
                              style: TextStyle(fontFamily: 'Cairo', 
                                fontSize: 11.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),

                      // العنوان
                      Expanded(
                        child: Row(
                          children: [
                            Icon(Icons.location_on_outlined, size: 13.sp, color: AppColors.textMuted),
                            SizedBox(width: 3.w),
                            Expanded(
                              child: Text(
                                restaurant.address ?? 'الخرطوم',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontFamily: 'Cairo', 
                                  fontSize: 11.sp,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // سهم التنقل
            Icon(
              Icons.chevron_left_rounded,
              color: AppColors.textMuted,
              size: 24.sp,
            ),
          ],
        ),
      ),
    );
  }
}
