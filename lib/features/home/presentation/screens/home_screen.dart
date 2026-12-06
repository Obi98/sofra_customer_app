import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../../cart/presentation/cart_cubit/cart_cubit.dart';
import '../../../cart/presentation/cart_cubit/cart_state.dart';
import '../../../cart/presentation/screens/cart_screen.dart';
import '../../data/datasources/home_remote_datasource.dart';
import '../../data/repositories/home_repository.dart';
import '../home_cubit/home_cubit.dart';
import '../home_cubit/home_state.dart';
import '../widgets/cuisine_filter_chips.dart';
import '../widgets/restaurant_card.dart';
import 'restaurant_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeCubit(
        homeRepository: HomeRepository(
          remoteDataSource: HomeRemoteDataSource(dioClient: DioClient()),
        ),
      )..fetchRestaurants(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              // الشريط العلوي (العنوان، الترحيب، وسلة الطلب)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                color: AppColors.surface,
                child: Row(
                  children: [
                    // أيقونة المستخدم أو اللوغو
                    Container(
                      width: 44.w,
                      height: 44.w,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14.r),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            blurRadius: 8.r,
                            offset: Offset(0, 2.h),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Padding(
                        padding: EdgeInsets.all(4.r),
                        child: Image.asset(
                          AppConstants.appLogo,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),

                    // عنوان الموقع والترحيب
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.location_on_rounded, size: 14.sp, color: AppColors.primary),
                              SizedBox(width: 4.w),
                              Text(
                                '${AppConstants.defaultCity}، السودان',
                                style: TextStyle(fontFamily: 'Cairo', 
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'ماذا تحب أن تأكل اليوم؟',
                            style: TextStyle(fontFamily: 'Cairo', 
                              fontSize: 11.sp,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // زر سلة الطلبات مع العداد
                    BlocBuilder<CartCubit, CartState>(
                      builder: (context, cartState) {
                        final count = cartState is CartLoaded ? cartState.totalItemsCount : 0;
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            IconButton(
                              icon: Icon(Icons.shopping_bag_outlined, color: AppColors.textPrimary, size: 24.sp),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const CartScreen()),
                                );
                              },
                            ),
                            if (count > 0)
                              Positioned(
                                top: 4.h,
                                right: 4.w,
                                child: Container(
                                  padding: EdgeInsets.all(4.w),
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  constraints: BoxConstraints(minWidth: 18.w, minHeight: 18.w),
                                  child: Center(
                                    child: Text(
                                      '$count',
                                      style: TextStyle(fontFamily: 'Cairo', 
                                        color: Colors.white,
                                        fontSize: 10.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),

              // حقل البحث السريع
              Container(
                color: AppColors.surface,
                padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 14.h),
                child: Builder(
                  builder: (context) {
                    return TextField(
                      controller: _searchController,
                      onChanged: (val) {
                        context.read<HomeCubit>().searchRestaurants(val);
                      },
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 13.sp),
                      decoration: InputDecoration(
                        hintText: 'ابحث عن مطعم أو وجبة معينة...',
                        hintStyle: TextStyle(fontFamily: 'Cairo', 
                          fontSize: 12.sp,
                          color: AppColors.textMuted,
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                        prefixIcon: Icon(Icons.search_rounded, size: 20.sp, color: AppColors.textMuted),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: Icon(Icons.clear_rounded, size: 18.sp),
                                onPressed: () {
                                  _searchController.clear();
                                  context.read<HomeCubit>().searchRestaurants('');
                                },
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),

              // المحتوى القابل للتمرير
              Expanded(
                child: BlocBuilder<HomeCubit, HomeState>(
                  builder: (context, state) {
                    return RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () async {
                        await context.read<HomeCubit>().fetchRestaurants();
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // بانر ترويجي عصري
                            Container(
                              margin: EdgeInsets.symmetric(horizontal: 16.w),
                              padding: EdgeInsets.all(16.w),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.accent,
                                    AppColors.primary,
                                  ],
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
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(8.r),
                                          ),
                                          child: Text(
                                            'سُفرة إكسبريس',
                                            style: TextStyle(fontFamily: 'Cairo', 
                                              fontSize: 10.sp,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        SizedBox(height: 6.h),
                                        Text(
                                          'توصيل سريع من أرقى المطاعم إلى باب بيتك',
                                          style: TextStyle(fontFamily: 'Cairo', 
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                            height: 1.3,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Container(
                                    width: 52.w,
                                    height: 52.w,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.delivery_dining_rounded,
                                      color: Colors.white,
                                      size: 30.sp,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 18.h),

                            // شريط تصنيفات المطابخ
                            CuisineFilterChips(
                              selectedCuisine: state is HomeLoaded ? state.selectedCuisine : 'الكل',
                              onSelected: (cuisine) {
                                context.read<HomeCubit>().filterByCuisine(cuisine);
                              },
                            ),
                            SizedBox(height: 20.h),

                            // عنوان قائمة المطاعم
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'أفضل المطاعم القريبة منك',
                                    style: TextStyle(fontFamily: 'Cairo', 
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  if (state is HomeLoaded)
                                    Text(
                                      '${state.restaurants.length} مطعم',
                                      style: TextStyle(fontFamily: 'Cairo', 
                                        fontSize: 12.sp,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            SizedBox(height: 12.h),

                            // حالة العرض (تحميل، خطأ، أو قائمة المطاعم)
                            if (state is HomeLoading)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 40.h),
                                child: const AppLoadingIndicator(size: 32),
                              )
                            else if (state is HomeError)
                              Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 30.h),
                                  child: Column(
                                    children: [
                                      Icon(Icons.wifi_off_rounded, size: 40.sp, color: AppColors.error),
                                      SizedBox(height: 10.h),
                                      Text(
                                        state.message,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontFamily: 'Cairo', 
                                          fontSize: 13.sp,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      SizedBox(height: 12.h),
                                      ElevatedButton(
                                        onPressed: () => context.read<HomeCubit>().fetchRestaurants(),
                                        child: const Text('إعادة المحاولة'),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else if (state is HomeLoaded)
                              if (state.restaurants.isEmpty)
                                Center(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(vertical: 40.h),
                                    child: Column(
                                      children: [
                                        Icon(Icons.search_off_rounded, size: 44.sp, color: AppColors.textMuted),
                                        SizedBox(height: 10.h),
                                        Text(
                                          'لم يتم العثور على مطاعم مطابقة لبحثك.',
                                          style: TextStyle(fontFamily: 'Cairo', 
                                            fontSize: 13.sp,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                                  child: ListView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: state.restaurants.length,
                                    itemBuilder: (context, idx) {
                                      final rest = state.restaurants[idx];
                                      return RestaurantCard(
                                        restaurant: rest,
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => RestaurantDetailsScreen(restaurant: rest),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
