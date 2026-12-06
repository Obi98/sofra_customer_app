import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../order_tracking/presentation/screens/order_tracking_screen.dart';
import '../cart_cubit/cart_cubit.dart';
import '../cart_cubit/cart_state.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _addressController = TextEditingController(text: 'الخرطوم - حي الرياض - شارع الجزار');
  final _notesController = TextEditingController();
  int _selectedPaymentMethod = 1; // 1: Electronic/Bankak, 0: Cash

  @override
  void dispose() {
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submitCheckout(BuildContext context) {
    final address = _addressController.text.trim();
    if (address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال عنوان التوصيل بالتفصيل.')),
      );
      return;
    }

    context.read<CartCubit>().checkout(
          deliveryAddress: address,
          paymentMethod: _selectedPaymentMethod,
          customerNotes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'سلة الطلبات',
          style: TextStyle(fontFamily: 'Cairo', 
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.delete_sweep_outlined, size: 22.sp, color: AppColors.error),
            onPressed: () {
              context.read<CartCubit>().clearCart();
            },
          ),
        ],
      ),
      body: BlocConsumer<CartCubit, CartState>(
        listener: (context, state) {
          if (state is CartCheckoutSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تم إرسال طلبك بنجاح للمطبخ!'),
                backgroundColor: AppColors.success,
              ),
            );

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => OrderTrackingScreen(
                  orderId: state.order.masterOrderId,
                ),
              ),
            );
          } else if (state is CartError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is CartCheckoutLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 36.w,
                    height: 36.w,
                    child: CircularProgressIndicator(
                      strokeWidth: 3.w,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'جاري إرسال الطلب للمطبخ...',
                    style: TextStyle(fontFamily: 'Cairo', 
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            );
          }

          if (state is! CartLoaded || state.items.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 100.w,
                      height: 100.w,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryLight,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.shopping_bag_outlined,
                        size: 48.sp,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      'سلة التسوق فارغة',
                      style: TextStyle(fontFamily: 'Cairo', 
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'تصفح المطابخ وأضف وجباتك الشهية لإكمال الطلب.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: 'Cairo', 
                        fontSize: 13.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    CustomButton(
                      width: 180.w,
                      text: 'استكشف المطاعم',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            );
          }

          final cart = state;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // قائمة الوجبات بالسلة
                      Container(
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: AppColors.border, width: 1.w),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'وجباتك المختارة (${cart.totalItemsCount})',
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
                              itemCount: cart.items.length,
                              separatorBuilder: (_, _) => Divider(color: AppColors.borderLight, height: 16.h),
                              itemBuilder: (context, idx) {
                                final item = cart.items[idx];
                                return Row(
                                  children: [
                                    AppNetworkImage(
                                      imageUrl: item.imageUrl,
                                      width: 48.w,
                                      height: 48.w,
                                      borderRadius: BorderRadius.circular(12.r),
                                      fallbackIcon: Icons.fastfood_rounded,
                                    ),
                                    SizedBox(width: 12.w),

                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.productName,
                                            style: TextStyle(fontFamily: 'Cairo', 
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            CurrencyFormatter.format(item.price),
                                            style: TextStyle(fontFamily: 'Cairo', 
                                              fontSize: 11.sp,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // عداد الكمية
                                    Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceMuted,
                                        borderRadius: BorderRadius.circular(10.r),
                                      ),
                                      child: Row(
                                        children: [
                                          IconButton(
                                            icon: Icon(Icons.remove, size: 16.sp),
                                            visualDensity: VisualDensity.compact,
                                            onPressed: () {
                                              context.read<CartCubit>().updateQuantity(item.productId, -1);
                                            },
                                          ),
                                          Text(
                                            '${item.quantity}',
                                            style: TextStyle(fontFamily: 'Cairo', 
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          IconButton(
                                            icon: Icon(Icons.add, size: 16.sp),
                                            visualDensity: VisualDensity.compact,
                                            onPressed: () {
                                              context.read<CartCubit>().updateQuantity(item.productId, 1);
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),

                      // تفاصيل التوصيل
                      Container(
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: AppColors.border, width: 1.w),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'عنوان التوصيل (السودان)',
                              style: TextStyle(fontFamily: 'Cairo', 
                                fontSize: 13.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            CustomTextField(
                              controller: _addressController,
                              hintText: 'الخرطوم، أم درمان، الحي، الشارع...',
                              prefixIcon: Icon(Icons.location_on_outlined, size: 18.sp, color: AppColors.primary),
                            ),
                            SizedBox(height: 12.h),
                            CustomTextField(
                              controller: _notesController,
                              hintText: 'ملاحظات إضافية للمطعم أو كابتن التوصيل...',
                              maxLines: 2,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),

                      // طريقة الدفع
                      Container(
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: AppColors.border, width: 1.w),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'طريقة الدفع',
                              style: TextStyle(fontFamily: 'Cairo', 
                                fontSize: 13.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            // خيار الدفع عند الاستلام (كاش)
                            InkWell(
                              onTap: () => setState(() => _selectedPaymentMethod = 1),
                              borderRadius: BorderRadius.circular(14.r),
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                                decoration: BoxDecoration(
                                  color: _selectedPaymentMethod == 1 ? AppColors.primaryLight : AppColors.surfaceMuted,
                                  borderRadius: BorderRadius.circular(14.r),
                                  border: Border.all(
                                    color: _selectedPaymentMethod == 1 ? AppColors.primary : AppColors.border,
                                    width: 1.5.w,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      _selectedPaymentMethod == 1 ? Icons.radio_button_checked : Icons.radio_button_off,
                                      color: _selectedPaymentMethod == 1 ? AppColors.primary : AppColors.textMuted,
                                      size: 20.sp,
                                    ),
                                    SizedBox(width: 10.w),
                                    Icon(Icons.payments_rounded, size: 20.sp, color: AppColors.success),
                                    SizedBox(width: 8.w),
                                    Expanded(
                                      child: Text(
                                        'الدفع عند الاستلام (كاش)',
                                        style: TextStyle(fontFamily: 'Cairo', 
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 10.h),

                            // خيار الدفع الإلكتروني (بنكك)
                            InkWell(
                              onTap: () => setState(() => _selectedPaymentMethod = 3),
                              borderRadius: BorderRadius.circular(14.r),
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                                decoration: BoxDecoration(
                                  color: _selectedPaymentMethod == 3 ? AppColors.primaryLight : AppColors.surfaceMuted,
                                  borderRadius: BorderRadius.circular(14.r),
                                  border: Border.all(
                                    color: _selectedPaymentMethod == 3 ? AppColors.primary : AppColors.border,
                                    width: 1.5.w,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      _selectedPaymentMethod == 3 ? Icons.radio_button_checked : Icons.radio_button_off,
                                      color: _selectedPaymentMethod == 3 ? AppColors.primary : AppColors.textMuted,
                                      size: 20.sp,
                                    ),
                                    SizedBox(width: 10.w),
                                    Icon(Icons.account_balance_wallet_rounded, size: 20.sp, color: AppColors.primary),
                                    SizedBox(width: 8.w),
                                    Expanded(
                                      child: Text(
                                        'دفع إلكتروني (تطبيق بنكك / بطاقة مصرفية)',
                                        style: TextStyle(fontFamily: 'Cairo', 
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),

                      // ملخص الفاتورة
                      Container(
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: AppColors.border, width: 1.w),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('مجموع الوجبات:', style: TextStyle(fontFamily: 'Cairo', fontSize: 12.sp, color: AppColors.textSecondary)),
                                Text(CurrencyFormatter.format(cart.subtotal), style: TextStyle(fontFamily: 'Cairo', fontSize: 12.sp, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            SizedBox(height: 6.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('رسوم التوصيل:', style: TextStyle(fontFamily: 'Cairo', fontSize: 12.sp, color: AppColors.textSecondary)),
                                Text(CurrencyFormatter.format(cart.deliveryFee), style: TextStyle(fontFamily: 'Cairo', fontSize: 12.sp, fontWeight: FontWeight.bold, color: AppColors.success)),
                              ],
                            ),
                            Divider(color: AppColors.borderLight, height: 18.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('الإجمالي الكلي:', style: TextStyle(fontFamily: 'Cairo', fontSize: 14.sp, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
                                Text(
                                  CurrencyFormatter.format(cart.grandTotal),
                                  style: TextStyle(fontFamily: 'Cairo', fontSize: 16.sp, fontWeight: FontWeight.w900, color: AppColors.primary),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),

              // الشريط السفلي لتأكيد الطلب
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 10.r,
                      offset: Offset(0, -3.h),
                    ),
                  ],
                ),
                child: CustomButton(
                  text: 'تأكيد وإرسال الطلب (${CurrencyFormatter.format(cart.grandTotal)})',
                  onPressed: () => _submitCheckout(context),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
