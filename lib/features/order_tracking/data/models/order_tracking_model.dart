import '../../domain/entities/order_tracking_entity.dart';

class SubOrderTrackingModel extends SubOrderTrackingEntity {
  const SubOrderTrackingModel({
    required super.subOrderId,
    required super.restaurantName,
    required super.status,
    required super.amount,
    required super.itemsSummary,
    super.invoiceNumber,
  });

  factory SubOrderTrackingModel.fromJson(Map<String, dynamic> json) {
    final subId = json['subOrderId']?.toString() ?? '';
    return SubOrderTrackingModel(
      subOrderId: subId,
      restaurantName: json['restaurantName']?.toString() ?? 'المطعم',
      status: json['status'] != null ? (json['status'] as num).toInt() : 0,
      amount: json['amount'] != null ? (json['amount'] as num).toDouble() : 0.0,
      itemsSummary: (json['itemsSummary'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      invoiceNumber: json['invoiceNumber']?.toString() ??
          (subId.length >= 8 ? subId.substring(0, 8).toUpperCase() : subId.toUpperCase()),
    );
  }
}

class OrderTrackingModel extends OrderTrackingEntity {
  const OrderTrackingModel({
    required super.masterOrderId,
    required super.placedAt,
    required super.overallStatus,
    required super.paymentStatus,
    required super.totalAmount,
    required super.restaurantDeliveries,
    super.orderNumber,
  });

  factory OrderTrackingModel.fromJson(Map<String, dynamic> json) {
    final masterId = json['masterOrderId']?.toString() ?? '';
    return OrderTrackingModel(
      masterOrderId: masterId,
      placedAt: json['placedAt'] != null
          ? DateTime.tryParse(json['placedAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      overallStatus: json['overallStatus'] != null ? (json['overallStatus'] as num).toInt() : 0,
      paymentStatus: json['paymentStatus'] != null ? (json['paymentStatus'] as num).toInt() : 0,
      totalAmount: json['totalAmount'] != null ? (json['totalAmount'] as num).toDouble() : 0.0,
      restaurantDeliveries: (json['restaurantDeliveries'] as List<dynamic>?)
              ?.map((e) => SubOrderTrackingModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      orderNumber: json['orderNumber']?.toString() ??
          (masterId.length >= 8 ? masterId.substring(0, 8).toUpperCase() : masterId.toUpperCase()),
    );
  }
}
