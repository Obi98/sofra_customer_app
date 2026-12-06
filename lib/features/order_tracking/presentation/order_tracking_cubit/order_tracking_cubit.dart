import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/order_tracking_repository_interface.dart';
import 'order_tracking_state.dart';

class OrderTrackingCubit extends Cubit<OrderTrackingState> {
  final OrderTrackingRepositoryInterface trackingRepository;
  Timer? _pollingTimer;

  OrderTrackingCubit({required this.trackingRepository}) : super(const OrderTrackingInitial());

  Future<void> startTracking(String orderId) async {
    emit(const OrderTrackingLoading());
    await _fetchStatus(orderId);

    // تحديث تلقائي كل 8 ثوانٍ لمتابعة جاهزية الطلب وتحرك الكابتن
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      _fetchStatus(orderId, isBackground: true);
    });
  }

  Future<void> _fetchStatus(String orderId, {bool isBackground = false}) async {
    try {
      final tracking = await trackingRepository.getOrderStatus(orderId);
      emit(OrderTrackingLoaded(tracking));
    } on Failure catch (f) {
      if (!isBackground) emit(OrderTrackingError(f.message));
    } catch (e) {
      if (!isBackground) emit(OrderTrackingError('حدث خطأ أثناء تتبع الطلب: ${e.toString()}'));
    }
  }

  Future<void> refresh(String orderId) async {
    await _fetchStatus(orderId);
  }

  @override
  Future<void> close() {
    _pollingTimer?.cancel();
    return super.close();
  }
}
