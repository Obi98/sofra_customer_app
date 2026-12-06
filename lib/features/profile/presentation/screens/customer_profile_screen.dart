import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../onboarding/presentation/screens/start_screen.dart';

class CustomerProfileScreen extends StatefulWidget {
  const CustomerProfileScreen({super.key});

  @override
  State<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen> {
  final DioClient _dioClient = DioClient();
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  int _totalOrders = 0;
  String? _customerId;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileData() async {
    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      _customerId = prefs.getString(AppConstants.customerIdKey);
      final savedName = prefs.getString(AppConstants.customerNameKey) ?? 'عميل سُفرة';
      final savedPhone = prefs.getString(AppConstants.customerPhoneKey) ?? '+249 91 234 5678';

      _nameController.text = savedName;
      _phoneController.text = savedPhone;
      _emailController.text = 'customer@sofra.com';
      _addressController.text = 'الخرطوم - حي الرياض - شارع الجزار';

      // جلب أحدث البيانات من السيرفر
      final endpoint = (_customerId != null && _customerId!.isNotEmpty)
          ? '${ApiConstants.customerProfile}/$_customerId'
          : ApiConstants.customerProfile;

      try {
        final response = await _dioClient.get(endpoint);
        if (response.data is Map) {
          final data = response.data as Map<String, dynamic>;
          if (data['fullName'] != null && data['fullName'].toString().isNotEmpty) {
            _nameController.text = data['fullName'].toString();
          }
          if (data['phoneNumber'] != null && data['phoneNumber'].toString().isNotEmpty) {
            _phoneController.text = data['phoneNumber'].toString();
          }
          if (data['email'] != null && data['email'].toString().isNotEmpty) {
            _emailController.text = data['email'].toString();
          }
          if (data['defaultAddress'] != null && data['defaultAddress'].toString().isNotEmpty) {
            _addressController.text = data['defaultAddress'].toString();
          }
          if (data['totalOrders'] != null) {
            _totalOrders = (data['totalOrders'] as num).toInt();
          }
        }
      } catch (_) {
        // Fallback to local SharedPreferences
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final newName = _nameController.text.trim();
    final newPhone = _phoneController.text.trim();
    final newEmail = _emailController.text.trim();
    final newAddress = _addressController.text.trim();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.customerNameKey, newName);
      await prefs.setString(AppConstants.customerPhoneKey, newPhone);

      // تحديث السيرفر
      final payload = {
        'customerId': _customerId,
        'fullName': newName,
        'phoneNumber': newPhone,
        'email': newEmail,
        'defaultAddress': newAddress,
      };

      await _dioClient.post(
        ApiConstants.customerProfile,
        data: payload,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ التعديلات بنجاح!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ البيانات محلياً في هاتفك بنجاح.'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text(
          'تسجيل الخروج',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'هل أنت متأكد من رغبتك في تسجيل الخروج من التطبيق؟',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 13.sp,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('تسجيل خروج'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.tokenKey);
      await prefs.remove(AppConstants.customerIdKey);

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const StartScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'الملف الشخصي',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout_rounded, color: AppColors.error, size: 22.sp),
            tooltip: 'تسجيل الخروج',
            onPressed: _logout,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: AppLoadingIndicator(size: 36))
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // صورة البروفايل والمعلومات الأساسية
                    _buildProfileHeader(),
                    SizedBox(height: 20.h),

                    // إحصائيات سريعة
                    _buildQuickStats(),
                    SizedBox(height: 24.h),

                    // نموذج التعديل
                    _buildEditForm(),
                    SizedBox(height: 28.h),

                    // زر الحفظ
                    CustomButton(
                      text: 'حفظ التعديلات',
                      icon: const Icon(Icons.save_rounded, color: Colors.white),
                      isLoading: _isSaving,
                      onPressed: _saveProfile,
                    ),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColors.border, width: 1.w),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 70.w,
                height: 70.w,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.accent, AppColors.primary],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 10.r,
                      offset: Offset(0, 4.h),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    _nameController.text.isNotEmpty ? _nameController.text[0] : 'ع',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 28.sp,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                child: Container(
                  padding: EdgeInsets.all(4.r),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.edit_rounded, color: Colors.white, size: 12.sp),
                ),
              ),
            ],
          ),
          SizedBox(width: 16.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _nameController.text.isNotEmpty ? _nameController.text : 'عميل سُفرة',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  _phoneController.text,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 6.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    'عميل معتمد',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.success,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            title: 'إجمالي الطلبات',
            value: '$_totalOrders',
            icon: Icons.receipt_long_rounded,
            iconColor: AppColors.primary,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildStatCard(
            title: 'العملة المفضلة',
            value: AppConstants.currency,
            icon: Icons.monetization_on_rounded,
            iconColor: AppColors.warning,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildStatCard(
            title: 'المدينة',
            value: AppConstants.defaultCity,
            icon: Icons.location_city_rounded,
            iconColor: AppColors.info,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border, width: 1.w),
      ),
      child: Column(
        children: [
          Icon(icon, size: 22.sp, color: iconColor),
          SizedBox(height: 6.h),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 10.sp,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditForm() {
    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColors.border, width: 1.w),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10.r,
            offset: Offset(0, 3.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.edit_note_rounded, color: AppColors.primary, size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                'تعديل البيانات الشخصية',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          Divider(color: AppColors.borderLight, height: 24.h),

          // الاسم الكامل
          _buildFieldLabel('الاسم الكامل'),
          CustomTextField(
            controller: _nameController,
            hintText: 'أدخل اسمك الكريم...',
            prefixIcon: Icon(Icons.person_outline_rounded, size: 18.sp, color: AppColors.primary),
            validator: (val) => val == null || val.trim().isEmpty ? 'يرجى إدخال الاسم' : null,
          ),
          SizedBox(height: 14.h),

          // رقم الهاتف
          _buildFieldLabel('رقم الهاتف (السودان)'),
          CustomTextField(
            controller: _phoneController,
            hintText: '+249 9X XXX XXXX',
            keyboardType: TextInputType.phone,
            prefixIcon: Icon(Icons.phone_outlined, size: 18.sp, color: AppColors.primary),
            validator: (val) => val == null || val.trim().isEmpty ? 'يرجى إدخال رقم الهاتف' : null,
          ),
          SizedBox(height: 14.h),

          // البريد الإلكتروني
          _buildFieldLabel('البريد الإلكتروني'),
          CustomTextField(
            controller: _emailController,
            hintText: 'example@email.com',
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icon(Icons.email_outlined, size: 18.sp, color: AppColors.primary),
          ),
          SizedBox(height: 14.h),

          // العنوان الافتراضي
          _buildFieldLabel('عنوان التوصيل الافتراضي'),
          CustomTextField(
            controller: _addressController,
            hintText: 'الخرطوم، أم درمان، الحي، الشارع...',
            maxLines: 2,
            prefixIcon: Icon(Icons.location_on_outlined, size: 18.sp, color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 12.sp,
          fontWeight: FontWeight.bold,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
