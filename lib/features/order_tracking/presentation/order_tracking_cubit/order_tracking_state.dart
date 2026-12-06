import '../../domain/entities/order_tracking_entity.dart';

abstract class OrderTrackingState {
  const OrderTrackingState();
}

class OrderTrackingInitial extends OrderTrackingState {
  const OrderTrackingInitial();
}

class OrderTrackingLoading extends OrderTrackingState {
  const OrderTrackingLoading();
}

class OrderTrackingLoaded extends OrderTrackingState {
  final OrderTrackingEntity tracking;
  const OrderTrackingLoaded(this.tracking);
}

class OrderTrackingError extends OrderTrackingState {
  final String message;
  const OrderTrackingError(this.message);
}
