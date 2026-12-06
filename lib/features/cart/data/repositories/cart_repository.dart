import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/order_placed_entity.dart';
import '../../domain/repositories/cart_repository_interface.dart';
import '../datasources/cart_remote_datasource.dart';

class CartRepository implements CartRepositoryInterface {
  final CartRemoteDataSourceInterface remoteDataSource;

  CartRepository({required this.remoteDataSource});

  @override
  Future<OrderPlacedEntity> checkout({
    required List<CartItemEntity> items,
    required String deliveryAddress,
    required int paymentMethod,
    String? customerNotes,
  }) async {
    try {
      return await remoteDataSource.checkout(
        items: items,
        deliveryAddress: deliveryAddress,
        paymentMethod: paymentMethod,
        customerNotes: customerNotes,
      );
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } on NetworkException catch (e) {
      throw NetworkFailure(e.message);
    } catch (e) {
      throw ServerFailure('حدث خطأ أثناء إرسال الطلب: ${e.toString()}');
    }
  }
}
