import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/home_repository_interface.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final HomeRepositoryInterface homeRepository;

  HomeCubit({required this.homeRepository}) : super(const HomeInitial());

  String _currentCuisine = 'الكل';
  String _currentSearch = '';

  Future<void> fetchRestaurants({String? search, String? cuisine}) async {
    emit(const HomeLoading());
    try {
      if (cuisine != null) _currentCuisine = cuisine;
      if (search != null) _currentSearch = search;

      final cuisineFilter = _currentCuisine == 'الكل' ? null : _currentCuisine;
      final searchFilter = _currentSearch.isEmpty ? null : _currentSearch;

      final restaurants = await homeRepository.getRestaurants(
        search: searchFilter,
        cuisine: cuisineFilter,
      );

      emit(HomeLoaded(
        restaurants: restaurants,
        selectedCuisine: _currentCuisine,
        searchQuery: _currentSearch,
      ));
    } on Failure catch (f) {
      emit(HomeError(f.message));
    } catch (e) {
      emit(HomeError('حدث خطأ أثناء تحميل المطاعم: ${e.toString()}'));
    }
  }

  void filterByCuisine(String cuisine) {
    fetchRestaurants(cuisine: cuisine);
  }

  void searchRestaurants(String query) {
    fetchRestaurants(search: query);
  }
}

class RestaurantMenuCubit extends Cubit<RestaurantMenuState> {
  final HomeRepositoryInterface homeRepository;

  RestaurantMenuCubit({required this.homeRepository}) : super(const RestaurantMenuInitial());

  Future<void> fetchMenu(String slug) async {
    emit(const RestaurantMenuLoading());
    try {
      final menu = await homeRepository.getRestaurantMenu(slug);
      emit(RestaurantMenuLoaded(menu));
    } on Failure catch (f) {
      emit(RestaurantMenuError(f.message));
    } catch (e) {
      emit(RestaurantMenuError('حدث خطأ أثناء تحميل المنيو: ${e.toString()}'));
    }
  }
}
