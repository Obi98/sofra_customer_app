import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/order_tracking_entity.dart';
import '../../domain/repositories/order_tracking_repository_interface.dart';
import '../datasources/order_tracking_remote_datasource.dart';

class OrderTrackingRepository implements OrderTrackingRepositoryInterface {
  final OrderTrackingRemoteDataSourceInterface remoteDataSource;

  OrderTrackingRepository({required this.remoteDataSource});

  @override
  Future<OrderTrackingEntity> getOrderStatus(String orderId) async {
    try {
      return await remoteDataSource.getOrderStatus(orderId);
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } on NetworkException catch (e) {
      throw NetworkFailure(e.message);
    } catch (e) {
      throw ServerFailure('حدث خطأ أثناء جلب مسار الطلب: ${e.toString()}');
    }
  }
}
