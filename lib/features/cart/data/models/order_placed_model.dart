import '../../domain/entities/order_placed_entity.dart';

class SubOrderSummaryModel extends SubOrderSummaryEntity {
  const SubOrderSummaryModel({
    required super.subOrderId,
    required super.restaurantId,
    required super.restaurantName,
    required super.totalAmount,
    required super.status,
  });

  factory SubOrderSummaryModel.fromJson(Map<String, dynamic> json) {
    final amount = json['totalAmount'] ?? json['subTotal'] ?? 0.0;
    return SubOrderSummaryModel(
      subOrderId: json['subOrderId']?.toString() ?? '',
      restaurantId: json['restaurantId']?.toString() ?? '',
      restaurantName: json['restaurantName']?.toString() ?? '',
      totalAmount: (amount as num).toDouble(),
      status: json['status']?.toString() ?? '',
    );
  }
}

class OrderPlacedModel extends OrderPlacedEntity {
  const OrderPlacedModel({
    required super.masterOrderId,
    required super.grandTotal,
    required super.subOrders,
  });

  factory OrderPlacedModel.fromJson(Map<String, dynamic> json) {
    final total = json['totalAmount'] ?? json['grandTotal'] ?? 0.0;
    return OrderPlacedModel(
      masterOrderId: json['masterOrderId']?.toString() ?? '',
      grandTotal: (total as num).toDouble(),
      subOrders: (json['subOrders'] as List<dynamic>?)
              ?.map((s) => SubOrderSummaryModel.fromJson(s as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}
