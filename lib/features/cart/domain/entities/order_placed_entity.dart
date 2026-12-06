class SubOrderSummaryEntity {
  final String subOrderId;
  final String restaurantId;
  final String restaurantName;
  final double totalAmount;
  final String status;

  const SubOrderSummaryEntity({
    required this.subOrderId,
    required this.restaurantId,
    required this.restaurantName,
    required this.totalAmount,
    required this.status,
  });
}

class OrderPlacedEntity {
  final String masterOrderId;
  final double grandTotal;
  final List<SubOrderSummaryEntity> subOrders;

  const OrderPlacedEntity({
    required this.masterOrderId,
    required this.grandTotal,
    required this.subOrders,
  });
}
