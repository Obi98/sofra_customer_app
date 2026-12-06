import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../cart/domain/entities/cart_item_entity.dart';
import '../../../cart/presentation/cart_cubit/cart_cubit.dart';
import '../../../cart/presentation/cart_cubit/cart_state.dart';
import '../../../cart/presentation/screens/cart_screen.dart';
import '../../data/datasources/home_remote_datasource.dart';
import '../../data/repositories/home_repository.dart';
import '../../domain/entities/restaurant_entity.dart';
import '../../domain/entities/restaurant_menu_entity.dart';
import '../home_cubit/home_cubit.dart';
import '../home_cubit/home_state.dart';

class RestaurantDetailsScreen extends StatelessWidget {
  final RestaurantEntity restaurant;

  const RestaurantDetailsScreen({
    super.key,
    required this.restaurant,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RestaurantMenuCubit(
        homeRepository: HomeRepository(
          remoteDataSource: HomeRemoteDataSource(dioClient: DioClient()),
        ),
      )..fetchMenu(restaurant.slug),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(
            restaurant.name,
            style: TextStyle(fontFamily: 'Cairo', 
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            BlocBuilder<CartCubit, CartState>(
              builder: (context, cartState) {
                final count = cartState is CartLoaded ? cartState.totalItemsCount : 0;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      icon: Icon(Icons.shopping_bag_outlined, size: 22.sp),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CartScreen()),
                        );
                      },
                    ),
                    if (count > 0)
                      Positioned(
                        top: 6.h,
                        right: 6.w,
                        child: Container(
                          padding: EdgeInsets.all(4.w),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          constraints: BoxConstraints(minWidth: 16.w, minHeight: 16.w),
                          child: Center(
                            child: Text(
                              '$count',
                              style: TextStyle(fontFamily: 'Cairo', 
                                color: Colors.white,
                                fontSize: 9.sp,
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
            SizedBox(width: 4.w),
          ],
        ),
        bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
          builder: (context, cartState) {
            if (cartState is! CartLoaded || cartState.items.isEmpty) {
              return const SizedBox.shrink();
            }

            return Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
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
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${cartState.totalItemsCount} وجبات في السلة',
                          style: TextStyle(fontFamily: 'Cairo', 
                            fontSize: 12.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(cartState.subtotal),
                          style: TextStyle(fontFamily: 'Cairo', 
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
                          MaterialPageRoute(builder: (_) => const CartScreen()),
                        );
                      },
                      icon: Icon(Icons.arrow_back_rounded, size: 16.sp, color: Colors.white),
                      label: Text(
                        'عرض السلة وإتمام الطلب',
                        style: TextStyle(fontFamily: 'Cairo', 
                          fontSize: 13.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        body: BlocBuilder<RestaurantMenuCubit, RestaurantMenuState>(
          builder: (context, state) {
            if (state is RestaurantMenuLoading) {
              return const Center(child: AppLoadingIndicator(size: 32));
            } else if (state is RestaurantMenuError) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline_rounded, size: 48.sp, color: AppColors.error),
                      SizedBox(height: 12.h),
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: 'Cairo', 
                          fontSize: 14.sp,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      ElevatedButton(
                        onPressed: () {
                          context.read<RestaurantMenuCubit>().fetchMenu(restaurant.slug);
                        },
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              );
            } else if (state is RestaurantMenuLoaded) {
              final menu = state.menu;

              return CustomScrollView(
                slivers: [
                  // بطاقة معلومات المطعم العلوية
                  SliverToBoxAdapter(
                    child: Container(
                      margin: EdgeInsets.all(16.w),
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(24.r),
                        border: Border.all(color: AppColors.border, width: 1.w),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              AppNetworkImage(
                                imageUrl: menu.logoUrl ?? restaurant.logoUrl,
                                width: 56.w,
                                height: 56.w,
                                borderRadius: BorderRadius.circular(16.r),
                                fallbackIcon: Icons.restaurant_rounded,
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      restaurant.name,
                                      style: TextStyle(fontFamily: 'Cairo', 
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      restaurant.cuisineType ?? 'مشويات ومأكولات شرقية',
                                      style: TextStyle(fontFamily: 'Cairo', 
                                        fontSize: 12.sp,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          const Divider(color: AppColors.divider),
                          SizedBox(height: 8.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.location_on_outlined, size: 14.sp, color: AppColors.primary),
                                  SizedBox(width: 4.w),
                                  Text(
                                    restaurant.address ?? 'الخرطوم - السودان',
                                    style: TextStyle(fontFamily: 'Cairo', 
                                      fontSize: 11.sp,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Icon(Icons.star_rounded, size: 16.sp, color: AppColors.warning),
                                  SizedBox(width: 2.w),
                                  Text(
                                    restaurant.averageRating.toStringAsFixed(1),
                                    style: TextStyle(fontFamily: 'Cairo', 
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // قائمة أقسام المنيو والوجبات
                  if (menu.categories.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          'لا توجد وجبات مضافة لهذا المطعم حالياً.',
                          style: TextStyle(fontFamily: 'Cairo', 
                            fontSize: 14.sp,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final category = menu.categories[index];
                          return _buildCategorySection(context, category);
                        },
                        childCount: menu.categories.length,
                      ),
                    ),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildCategorySection(BuildContext context, CategoryEntity category) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ترويسة القسم
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
          child: Row(
            children: [
              Container(
                width: 4.w,
                height: 16.h,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                category.name,
                style: TextStyle(fontFamily: 'Cairo', 
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),

        // وجبات القسم
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
          itemCount: category.products.length,
          separatorBuilder: (_, _) => SizedBox(height: 10.h),
          itemBuilder: (context, idx) {
            final product = category.products[idx];
            return _buildProductCard(context, product);
          },
        ),
        SizedBox(height: 12.h),
      ],
    );
  }

  Widget _buildProductCard(BuildContext context, ProductEntity product) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border, width: 1.w),
      ),
      child: Row(
        children: [
          // صورة أو أيقونة الوجبة
          AppNetworkImage(
            imageUrl: product.imageUrl,
            width: 70.w,
            height: 70.w,
            borderRadius: BorderRadius.circular(14.r),
            fallbackIcon: Icons.fastfood_rounded,
          ),
          SizedBox(width: 14.w),

          // اسم الوجبة وتفاصيلها وسعرها
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: 'Cairo', 
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  product.description ?? 'محضرة طازجة من أطيب المكونات',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: 'Cairo', 
                    fontSize: 11.sp,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 8.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      CurrencyFormatter.format(product.price),
                      style: TextStyle(fontFamily: 'Cairo', 
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                      ),
                    ),

                    // زر الإضافة
                    GestureDetector(
                      onTap: () {
                        context.read<CartCubit>().addToCart(
                              CartItemEntity(
                                productId: product.id,
                                productName: product.name,
                                restaurantId: restaurant.id,
                                restaurantName: restaurant.name,
                                price: product.price,
                                imageUrl: product.imageUrl,
                              ),
                            );

                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('تمت إضافة ${product.name} إلى السلة'),
                            duration: const Duration(seconds: 1),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(color: AppColors.primarySoft, width: 1.w),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add_rounded, size: 14.sp, color: AppColors.primary),
                            SizedBox(width: 2.w),
                            Text(
                              'إضافة',
                              style: TextStyle(fontFamily: 'Cairo', 
                                fontSize: 11.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
