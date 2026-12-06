import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/restaurant_menu_model.dart';
import '../models/restaurant_model.dart';

abstract class HomeRemoteDataSourceInterface {
  Future<List<RestaurantModel>> getRestaurants({
    String? search,
    String? cuisine,
    double? minRating,
  });

  Future<RestaurantMenuModel> getRestaurantMenu(String slug);

  Future<Map<String, dynamic>> getQrTableInfo(String token);
}

class HomeRemoteDataSource implements HomeRemoteDataSourceInterface {
  final DioClient dioClient;

  HomeRemoteDataSource({required this.dioClient});

  @override
  Future<List<RestaurantModel>> getRestaurants({
    String? search,
    String? cuisine,
    double? minRating,
  }) async {
    final queryParams = <String, dynamic>{};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (cuisine != null && cuisine.isNotEmpty) queryParams['cuisine'] = cuisine;
    if (minRating != null) queryParams['minRating'] = minRating;

    final response = await dioClient.get(
      ApiConstants.restaurants,
      queryParameters: queryParams,
    );

    final list = response.data as List<dynamic>;
    return list.map((e) => RestaurantModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<RestaurantMenuModel> getRestaurantMenu(String slug) async {
    final response = await dioClient.get(ApiConstants.restaurantMenu(slug));
    return RestaurantMenuModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Map<String, dynamic>> getQrTableInfo(String token) async {
    final response = await dioClient.get(ApiConstants.qrTableMenu(token));
    return response.data as Map<String, dynamic>;
  }
}
