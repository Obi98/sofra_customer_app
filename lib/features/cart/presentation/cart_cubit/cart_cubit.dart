import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/repositories/cart_repository_interface.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final CartRepositoryInterface cartRepository;

  CartCubit({required this.cartRepository}) : super(const CartLoaded());

  final List<CartItemEntity> _currentItems = [];

  void addToCart(CartItemEntity newItem) {
    final existingIndex = _currentItems.indexWhere((i) => i.productId == newItem.productId);

    if (existingIndex >= 0) {
      final existing = _currentItems[existingIndex];
      _currentItems[existingIndex] = existing.copyWith(
        quantity: existing.quantity + newItem.quantity,
      );
    } else {
      _currentItems.add(newItem);
    }

    emit(CartLoaded(items: List.from(_currentItems)));
  }

  void updateQuantity(String productId, int delta) {
    final index = _currentItems.indexWhere((i) => i.productId == productId);
    if (index >= 0) {
      final newQty = _currentItems[index].quantity + delta;
      if (newQty <= 0) {
        _currentItems.removeAt(index);
      } else {
        _currentItems[index] = _currentItems[index].copyWith(quantity: newQty);
      }
      emit(CartLoaded(items: List.from(_currentItems)));
    }
  }

  void removeItem(String productId) {
    _currentItems.removeWhere((i) => i.productId == productId);
    emit(CartLoaded(items: List.from(_currentItems)));
  }

  void clearCart() {
    _currentItems.clear();
    emit(const CartLoaded(items: []));
  }

  Future<void> checkout({
    required String deliveryAddress,
    required int paymentMethod,
    String? customerNotes,
  }) async {
    if (_currentItems.isEmpty) {
      emit(const CartError('سلة المشتريات فارغة.'));
      return;
    }

    emit(const CartCheckoutLoading());
    try {
      final orderResult = await cartRepository.checkout(
        items: _currentItems,
        deliveryAddress: deliveryAddress,
        paymentMethod: paymentMethod,
        customerNotes: customerNotes,
      );

      _currentItems.clear();
      emit(CartCheckoutSuccess(orderResult));
    } on Failure catch (f) {
      emit(CartError(f.message));
    } catch (e) {
      emit(CartError('فشل إتمام الطلب: ${e.toString()}'));
    }
  }
}
