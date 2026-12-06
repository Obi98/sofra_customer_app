import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../models/order_placed_model.dart';

abstract class CartRemoteDataSourceInterface {
  Future<OrderPlacedModel> checkout({
    required List<CartItemEntity> items,
    required String deliveryAddress,
    required int paymentMethod,
    String? customerNotes,
  });
}

class CartRemoteDataSource implements CartRemoteDataSourceInterface {
  final DioClient dioClient;

  CartRemoteDataSource({required this.dioClient});

  @override
  Future<OrderPlacedModel> checkout({
    required List<CartItemEntity> items,
    required String deliveryAddress,
    required int paymentMethod,
    String? customerNotes,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final customerId = prefs.getString(AppConstants.customerIdKey);

    final payload = {
      'customerId': (customerId != null && customerId.trim().isNotEmpty) ? customerId.trim() : null,
      'deliveryAddress': deliveryAddress.trim(),
      'paymentMethod': paymentMethod,
      'customerNotes': customerNotes,
      'items': items.map((i) => {
        'restaurantId': i.restaurantId,
        'restaurantName': i.restaurantName,
        'productId': i.productId,
        'productName': i.productName,
        'unitPrice': i.price,
        'quantity': i.quantity,
        'notes': i.notes,
      }).toList(),
    };

    final response = await dioClient.post(
      ApiConstants.checkout,
      data: payload,
    );

    return OrderPlacedModel.fromJson(response.data as Map<String, dynamic>);
  }
}
