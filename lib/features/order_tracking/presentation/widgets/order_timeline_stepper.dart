import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/order_tracking_entity.dart';

class OrderTimelineStepper extends StatelessWidget {
  final TrackingStep currentStep;

  const OrderTimelineStepper({
    super.key,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    final steps = [
      _StepInfo(
        step: TrackingStep.received,
        title: 'تم استلام الطلب',
        icon: Icons.receipt_long_rounded,
      ),
      _StepInfo(
        step: TrackingStep.inKitchen,
        title: 'جاري التحضير في المطبخ',
        icon: Icons.soup_kitchen_rounded,
      ),
      _StepInfo(
        step: TrackingStep.ready,
        title: 'الوجبة جاهزة',
        icon: Icons.check_circle_outline_rounded,
      ),
      _StepInfo(
        step: TrackingStep.onTheWay,
        title: 'الكابتن في الطريق إليك',
        icon: Icons.delivery_dining_rounded,
      ),
      _StepInfo(
        step: TrackingStep.delivered,
        title: 'تم التسليم بنجاح',
        icon: Icons.home_rounded,
      ),
    ];

    final currentIndex = steps.indexWhere((s) => s.step == currentStep);
    final activeIndex = currentIndex >= 0 ? currentIndex : 0;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: AppColors.border, width: 1.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'مراحل تحضير وتوصيل الوجبة',
            style: TextStyle(fontFamily: 'Cairo', 
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 16.h),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: steps.length,
            itemBuilder: (context, index) {
              final step = steps[index];
              final isCompleted = index < activeIndex;
              final isCurrent = index == activeIndex;
              final isLast = index == steps.length - 1;

              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // أيقونة ومؤشر المرحلة
                    Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 36.w,
                          height: 36.w,
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? AppColors.success
                                : (isCurrent ? AppColors.primary : AppColors.surfaceMuted),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isCompleted
                                  ? AppColors.success
                                  : (isCurrent ? AppColors.primary : AppColors.border),
                              width: 2.w,
                            ),
                            boxShadow: isCurrent
                                ? [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(alpha: 0.35),
                                      blurRadius: 10.r,
                                      offset: Offset(0, 3.h),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: Icon(
                              isCompleted ? Icons.check : step.icon,
                              size: 18.sp,
                              color: (isCompleted || isCurrent) ? Colors.white : AppColors.textMuted,
                            ),
                          ),
                        ),
                        if (!isLast)
                          Expanded(
                            child: Container(
                              width: 2.w,
                              margin: EdgeInsets.symmetric(vertical: 4.h),
                              color: isCompleted ? AppColors.success : AppColors.border,
                            ),
                          ),
                      ],
                    ),
                    SizedBox(width: 14.w),

                    // عنوان المرحلة وتفاصيلها
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: isLast ? 0 : 20.h, top: 4.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              step.title,
                              style: TextStyle(fontFamily: 'Cairo', 
                                fontSize: 13.sp,
                                fontWeight: isCurrent ? FontWeight.w900 : FontWeight.bold,
                                color: isCurrent
                                    ? AppColors.primary
                                    : (isCompleted ? AppColors.textPrimary : AppColors.textMuted),
                              ),
                            ),
                            if (isCurrent)
                              Text(
                                'يجري العمل على هذه المرحلة الآن...',
                                style: TextStyle(fontFamily: 'Cairo', 
                                  fontSize: 11.sp,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StepInfo {
  final TrackingStep step;
  final String title;
  final IconData icon;

  const _StepInfo({
    required this.step,
    required this.title,
    required this.icon,
  });
}
