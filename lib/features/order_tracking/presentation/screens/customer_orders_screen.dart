import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import 'order_tracking_screen.dart';

class CustomerOrderSummaryItem {
  final String orderId;
  final double totalAmount;
  final int status;
  final String statusText;
  final int paymentStatus;
  final DateTime date;
  final String restaurantsSummary;
  final int itemsCount;
  final String itemsSummary;
  final String orderNumber;
  final String invoiceNumber;

  CustomerOrderSummaryItem({
    required this.orderId,
    required this.totalAmount,
    required this.status,
    required this.statusText,
    required this.paymentStatus,
    required this.date,
    required this.restaurantsSummary,
    required this.itemsCount,
    required this.itemsSummary,
    this.orderNumber = '',
    this.invoiceNumber = '',
  });

  factory CustomerOrderSummaryItem.fromJson(Map<String, dynamic> json) {
    final id = json['orderId']?.toString() ?? '';
    return CustomerOrderSummaryItem(
      orderId: id,
      totalAmount: json['totalAmount'] != null ? (json['totalAmount'] as num).toDouble() : 0.0,
      status: json['status'] != null ? (json['status'] as num).toInt() : 1,
      statusText: json['statusText']?.toString() ?? 'جديد',
      paymentStatus: json['paymentStatus'] != null ? (json['paymentStatus'] as num).toInt() : 1,
      date: json['date'] != null ? DateTime.tryParse(json['date'].toString()) ?? DateTime.now() : DateTime.now(),
      restaurantsSummary: json['restaurantsSummary']?.toString() ?? 'مطاعم سُفرة',
      itemsCount: json['itemsCount'] != null ? (json['itemsCount'] as num).toInt() : 1,
      itemsSummary: json['itemsSummary']?.toString() ?? 'وجبات مختارة',
      orderNumber: json['orderNumber']?.toString() ??
          (id.length >= 8 ? id.substring(0, 8).toUpperCase() : id.toUpperCase()),
      invoiceNumber: json['invoiceNumber']?.toString() ?? '',
    );
  }

  String get arabicStatus {
    switch (status) {
      case 1:
        return 'طلب جديد';
      case 2:
        return 'قيد التحضير في المطبخ';
      case 3:
        return 'جاهز للاستلام';
      case 4:
        return 'في الطريق للتوصيل';
      case 5:
        return 'تم التوصيل بنجاح';
      case 6:
        return 'ملغي';
      case 7:
        return 'تم تعيين كابتن التوصيل';
      default:
        return 'جاري المتابعة';
    }
  }

  Color get statusColor {
    switch (status) {
      case 1:
      case 2:
        return AppColors.warning;
      case 3:
      case 4:
      case 7:
        return AppColors.info;
      case 5:
        return AppColors.success;
      case 6:
        return AppColors.error;
      default:
        return AppColors.primary;
    }
  }
}

class CustomerOrdersScreen extends StatefulWidget {
  final VoidCallback? onBrowseRestaurants;

  const CustomerOrdersScreen({super.key, this.onBrowseRestaurants});

  @override
  State<CustomerOrdersScreen> createState() => _CustomerOrdersScreenState();
}

class _CustomerOrdersScreenState extends State<CustomerOrdersScreen> {
  final DioClient _dioClient = DioClient();
  bool _isLoading = true;
  String? _errorMessage;
  List<CustomerOrderSummaryItem> _orders = [];

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final customerId = prefs.getString(AppConstants.customerIdKey);

      final endpoint = (customerId != null && customerId.isNotEmpty)
          ? '${ApiConstants.myOrders}/$customerId'
          : ApiConstants.myOrders;

      final response = await _dioClient.get(endpoint);

      if (response.data is List) {
        final list = (response.data as List)
            .map((e) => CustomerOrderSummaryItem.fromJson(e as Map<String, dynamic>))
            .toList();

        setState(() {
          _orders = list;
          _isLoading = false;
        });
      } else {
        setState(() {
          _orders = [];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'تعذر تحميل سجل الطلبات، اسحب للأسفل لإعادة المحاولة.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'طلباتي',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: AppColors.primary, size: 22.sp),
            onPressed: _fetchOrders,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _fetchOrders,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: AppLoadingIndicator(size: 36));
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.wifi_off_rounded, size: 54.sp, color: AppColors.error),
              SizedBox(height: 12.h),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13.sp,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 16.h),
              ElevatedButton.icon(
                onPressed: _fetchOrders,
                icon: const Icon(Icons.refresh),
                label: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }

    if (_orders.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 32.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 90.w,
                height: 90.w,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.receipt_long_rounded,
                  size: 44.sp,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(height: 18.h),
              Text(
                'لا توجد طلبات سابقة بعد',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'استكشف أشهى المطابخ والوجبات واطلب الآن لتصلك ساخنة إلى باب بيتك',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12.sp,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 20.h),
              ElevatedButton.icon(
                onPressed: widget.onBrowseRestaurants,
                icon: const Icon(Icons.restaurant_menu_rounded),
                label: const Text('استكشف المطاعم الآن'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.all(16.w),
      itemCount: _orders.length,
      separatorBuilder: (_, _) => SizedBox(height: 14.h),
      itemBuilder: (context, index) {
        final order = _orders[index];
        return _buildOrderCard(order);
      },
    );
  }

  Widget _buildOrderCard(CustomerOrderSummaryItem order) {
    final shortId = order.orderNumber.isNotEmpty
        ? order.orderNumber
        : (order.orderId.length > 8 ? order.orderId.substring(0, 8) : order.orderId);
    final dateStr = '${order.date.year}/${order.date.month}/${order.date.day} - ${order.date.hour}:${order.date.minute.toString().padLeft(2, '0')}';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.border, width: 1.w),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10.r,
            offset: Offset(0, 3.h),
          ),
        ],
      ),
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // رأس البطاقة
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      '#$shortId',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    dateStr,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11.sp,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: order.statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(radius: 4.r, backgroundColor: order.statusColor),
                    SizedBox(width: 6.w),
                    Text(
                      order.arabicStatus,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                        color: order.statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Divider(color: AppColors.borderLight, height: 20.h),

          // اسم المطعم وتفاصيل الوجبات
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42.w,
                height: 42.w,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(Icons.restaurant_rounded, size: 22.sp, color: AppColors.primary),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.restaurantsSummary.isNotEmpty ? order.restaurantsSummary : 'مطعم سُفرة',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (order.invoiceNumber.isNotEmpty)
                      Text(
                        'فاتورة المطعم: #${order.invoiceNumber}',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 10.sp,
                          color: AppColors.textMuted,
                        ),
                      ),
                    SizedBox(height: 2.h),
                    Text(
                      order.itemsSummary.isNotEmpty ? order.itemsSummary : '${order.itemsCount} وجبات مختارة',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),

          // السعر وزر التتبع
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الإجمالي:',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10.sp,
                      color: AppColors.textMuted,
                    ),
                  ),
                  Text(
                    CurrencyFormatter.format(order.totalAmount),
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OrderTrackingScreen(orderId: order.orderId),
                    ),
                  );
                },
                icon: Icon(Icons.navigation_rounded, size: 16.sp),
                label: Text(
                  'تتبع الطلب',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
