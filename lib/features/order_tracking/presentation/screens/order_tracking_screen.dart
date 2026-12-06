import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../data/datasources/order_tracking_remote_datasource.dart';
import '../../data/repositories/order_tracking_repository.dart';
import '../order_tracking_cubit/order_tracking_cubit.dart';
import '../order_tracking_cubit/order_tracking_state.dart';
import '../widgets/order_timeline_stepper.dart';

class OrderTrackingScreen extends StatelessWidget {
  final String orderId;

  const OrderTrackingScreen({
    super.key,
    required this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => OrderTrackingCubit(
        trackingRepository: OrderTrackingRepository(
          remoteDataSource: OrderTrackingRemoteDataSource(dioClient: DioClient()),
        ),
      )..startTracking(orderId),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(
            'تتبع مسار الطلب',
            style: TextStyle(fontFamily: 'Cairo', 
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            Builder(
              builder: (context) {
                return IconButton(
                  icon: Icon(Icons.refresh_rounded, size: 22.sp),
                  onPressed: () {
                    context.read<OrderTrackingCubit>().refresh(orderId);
                  },
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<OrderTrackingCubit, OrderTrackingState>(
          builder: (context, state) {
            if (state is OrderTrackingLoading) {
              return const Center(child: AppLoadingIndicator(size: 32));
            } else if (state is OrderTrackingError) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.wifi_off_rounded, size: 48.sp, color: AppColors.error),
                      SizedBox(height: 14.h),
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: 'Cairo', 
                          fontSize: 14.sp,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      CustomButton(
                        width: 160.w,
                        text: 'إعادة المحاولة',
                        onPressed: () {
                          context.read<OrderTrackingCubit>().startTracking(orderId);
                        },
                      ),
                    ],
                  ),
                ),
              );
            } else if (state is OrderTrackingLoaded) {
              final tracking = state.tracking;

              return SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // بطاقة الحالة الرئيسية العلوية
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.accent, AppColors.primary],
                        ),
                        borderRadius: BorderRadius.circular(22.r),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.25),
                            blurRadius: 16.r,
                            offset: Offset(0, 6.h),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Text(
                                  'رقم الطلب: #${tracking.orderNumber.isNotEmpty ? tracking.orderNumber : tracking.masterOrderId.substring(0, 8)}',
                                  style: TextStyle(fontFamily: 'Cairo', 
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  Icon(Icons.access_time_rounded, size: 14.sp, color: Colors.white),
                                  SizedBox(width: 4.w),
                                  Text(
                                    'تحديث مباشر',
                                    style: TextStyle(fontFamily: 'Cairo', 
                                      fontSize: 11.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 14.h),
                          Text(
                            tracking.overallStatusText,
                            style: TextStyle(fontFamily: 'Cairo', 
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.4,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            'المجموع الكلي المدفوع: ${CurrencyFormatter.format(tracking.totalAmount)}',
                            style: TextStyle(fontFamily: 'Cairo', 
                              fontSize: 12.sp,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 18.h),

                    // مخطط مراحل التوصيل التفاعلي
                    OrderTimelineStepper(currentStep: tracking.currentStep),
                    SizedBox(height: 18.h),

                    // تفاصيل وجبات المطابخ المرتبطة بالطلب
                    Container(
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
                            'المطابخ والوجبات (${tracking.restaurantDeliveries.length})',
                            style: TextStyle(fontFamily: 'Cairo', 
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: tracking.restaurantDeliveries.length,
                            separatorBuilder: (_, _) => Divider(color: AppColors.borderLight, height: 16.h),
                            itemBuilder: (context, idx) {
                              final subOrder = tracking.restaurantDeliveries[idx];
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              subOrder.restaurantName,
                                              style: TextStyle(fontFamily: 'Cairo', 
                                                fontSize: 13.sp,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                            if (subOrder.invoiceNumber.isNotEmpty)
                                              Text(
                                                'فاتورة: #${subOrder.invoiceNumber}',
                                                style: TextStyle(fontFamily: 'Cairo', 
                                                  fontSize: 10.sp,
                                                  color: AppColors.textSecondary,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryLight,
                                          borderRadius: BorderRadius.circular(6.r),
                                        ),
                                        child: Text(
                                          subOrder.statusText,
                                          style: TextStyle(fontFamily: 'Cairo', 
                                            fontSize: 10.sp,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 6.h),
                                  Text(
                                    subOrder.itemsSummary.join('، '),
                                    style: TextStyle(fontFamily: 'Cairo', 
                                      fontSize: 12.sp,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.h),

                    // زر العودة للرئيسية
                    CustomButton(
                      text: 'العودة للرئيسية واستكشاف المزيد',
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const HomeScreen()),
                          (route) => false,
                        );
                      },
                    ),
                    SizedBox(height: 16.h),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
