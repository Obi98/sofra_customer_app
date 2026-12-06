import '../../domain/entities/restaurant_entity.dart';
import '../../domain/entities/restaurant_menu_entity.dart';

abstract class HomeState {
  const HomeState();
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  final List<RestaurantEntity> restaurants;
  final String selectedCuisine;
  final String searchQuery;

  const HomeLoaded({
    required this.restaurants,
    this.selectedCuisine = 'الكل',
    this.searchQuery = '',
  });

  HomeLoaded copyWith({
    List<RestaurantEntity>? restaurants,
    String? selectedCuisine,
    String? searchQuery,
  }) {
    return HomeLoaded(
      restaurants: restaurants ?? this.restaurants,
      selectedCuisine: selectedCuisine ?? this.selectedCuisine,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class HomeError extends HomeState {
  final String message;
  const HomeError(this.message);
}

// حالة تحميل تفاصيل المنيو للمطعم
abstract class RestaurantMenuState {
  const RestaurantMenuState();
}

class RestaurantMenuInitial extends RestaurantMenuState {
  const RestaurantMenuInitial();
}

class RestaurantMenuLoading extends RestaurantMenuState {
  const RestaurantMenuLoading();
}

class RestaurantMenuLoaded extends RestaurantMenuState {
  final RestaurantMenuEntity menu;
  const RestaurantMenuLoaded(this.menu);
}

class RestaurantMenuError extends RestaurantMenuState {
  final String message;
  const RestaurantMenuError(this.message);
}
