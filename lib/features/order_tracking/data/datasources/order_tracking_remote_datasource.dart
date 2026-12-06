import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/order_tracking_model.dart';

abstract class OrderTrackingRemoteDataSourceInterface {
  Future<OrderTrackingModel> getOrderStatus(String orderId);
}

class OrderTrackingRemoteDataSource implements OrderTrackingRemoteDataSourceInterface {
  final DioClient dioClient;

  OrderTrackingRemoteDataSource({required this.dioClient});

  @override
  Future<OrderTrackingModel> getOrderStatus(String orderId) async {
    final response = await dioClient.get(ApiConstants.orderStatus(orderId));
    return OrderTrackingModel.fromJson(response.data as Map<String, dynamic>);
  }
}
