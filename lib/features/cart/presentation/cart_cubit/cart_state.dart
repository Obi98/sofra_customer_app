import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/order_placed_entity.dart';

abstract class CartState {
  const CartState();
}

class CartInitial extends CartState {
  const CartInitial();
}

class CartLoaded extends CartState {
  final List<CartItemEntity> items;
  final double deliveryFee;

  const CartLoaded({
    this.items = const [],
    this.deliveryFee = 15.0,
  });

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.totalPrice);
  double get grandTotal => items.isEmpty ? 0.0 : subtotal + deliveryFee;
  int get totalItemsCount => items.fold(0, (sum, item) => sum + item.quantity);

  CartLoaded copyWith({
    List<CartItemEntity>? items,
    double? deliveryFee,
  }) {
    return CartLoaded(
      items: items ?? this.items,
      deliveryFee: deliveryFee ?? this.deliveryFee,
    );
  }
}

class CartCheckoutLoading extends CartState {
  const CartCheckoutLoading();
}

class CartCheckoutSuccess extends CartState {
  final OrderPlacedEntity order;
  const CartCheckoutSuccess(this.order);
}

class CartError extends CartState {
  final String message;
  const CartError(this.message);
}
