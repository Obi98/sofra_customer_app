import '../entities/order_tracking_entity.dart';

abstract class OrderTrackingRepositoryInterface {
  Future<OrderTrackingEntity> getOrderStatus(String orderId);
}
