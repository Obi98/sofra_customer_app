import '../entities/cart_item_entity.dart';
import '../entities/order_placed_entity.dart';

abstract class CartRepositoryInterface {
  Future<OrderPlacedEntity> checkout({
    required List<CartItemEntity> items,
    required String deliveryAddress,
    required int paymentMethod, // 0: Cash, 1: CreditCard
    String? customerNotes,
  });
}
