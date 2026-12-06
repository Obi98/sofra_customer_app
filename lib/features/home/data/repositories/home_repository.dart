import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/restaurant_entity.dart';
import '../../domain/entities/restaurant_menu_entity.dart';
import '../../domain/repositories/home_repository_interface.dart';
import '../datasources/home_remote_datasource.dart';

class HomeRepository implements HomeRepositoryInterface {
  final HomeRemoteDataSourceInterface remoteDataSource;

  HomeRepository({required this.remoteDataSource});

  @override
  Future<List<RestaurantEntity>> getRestaurants({
    String? search,
    String? cuisine,
    double? minRating,
  }) async {
    try {
      return await remoteDataSource.getRestaurants(
        search: search,
        cuisine: cuisine,
        minRating: minRating,
      );
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } on NetworkException catch (e) {
      throw NetworkFailure(e.message);
    } catch (e) {
      throw ServerFailure('حدث خطأ أثناء تحميل المطاعم: ${e.toString()}');
    }
  }

  @override
  Future<RestaurantMenuEntity> getRestaurantMenu(String slug) async {
    try {
      return await remoteDataSource.getRestaurantMenu(slug);
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } on NetworkException catch (e) {
      throw NetworkFailure(e.message);
    } catch (e) {
      throw ServerFailure('حدث خطأ أثناء تحميل المنيو: ${e.toString()}');
    }
  }

  @override
  Future<Map<String, dynamic>> getQrTableInfo(String token) async {
    try {
      return await remoteDataSource.getQrTableInfo(token);
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } on NetworkException catch (e) {
      throw NetworkFailure(e.message);
    } catch (e) {
      throw ServerFailure('رمز الطاولة غير صالح أو تعذر الوصول للمنيو: ${e.toString()}');
    }
  }
}
