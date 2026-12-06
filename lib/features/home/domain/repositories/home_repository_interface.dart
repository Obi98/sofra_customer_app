import '../entities/restaurant_entity.dart';
import '../entities/restaurant_menu_entity.dart';

abstract class HomeRepositoryInterface {
  Future<List<RestaurantEntity>> getRestaurants({
    String? search,
    String? cuisine,
    double? minRating,
  });

  Future<RestaurantMenuEntity> getRestaurantMenu(String slug);

  Future<Map<String, dynamic>> getQrTableInfo(String token);
}
