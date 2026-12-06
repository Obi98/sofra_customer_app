enum TrackingStep {
  received,
  inKitchen,
  ready,
  onTheWay,
  delivered,
  cancelled,
}

class SubOrderTrackingEntity {
  final String subOrderId;
  final String restaurantName;
  final int status;
  final double amount;
  final List<String> itemsSummary;
  final String invoiceNumber;

  const SubOrderTrackingEntity({
    required this.subOrderId,
    required this.restaurantName,
    required this.status,
    required this.amount,
    required this.itemsSummary,
    this.invoiceNumber = '',
  });

  String get statusText {
    switch (status) {
      case 0:
      case 1:
      case 2:
        return 'تم استلام الطلب بالمطعم';
      case 3:
        return 'جاري التحضير في المطبخ';
      case 4:
        return 'الوجبة جاهزة للاستلام';
      case 7:
        return 'تم إسناد الكابتن للاستلام';
      case 5:
        return 'في الطريق إليك مع الكابتن';
      case 6:
        return 'تم التسليم بنجاح';
      case 8:
        return 'تم إلغاء الطلب';
      default:
        return 'قيد المعالجة';
    }
  }
}

class OrderTrackingEntity {
  final String masterOrderId;
  final DateTime placedAt;
  final int overallStatus;
  final int paymentStatus;
  final double totalAmount;
  final List<SubOrderTrackingEntity> restaurantDeliveries;
  final String orderNumber;

  const OrderTrackingEntity({
    required this.masterOrderId,
    required this.placedAt,
    required this.overallStatus,
    required this.paymentStatus,
    required this.totalAmount,
    required this.restaurantDeliveries,
    this.orderNumber = '',
  });

  TrackingStep get currentStep {
    if (overallStatus == 8) return TrackingStep.cancelled;
    if (overallStatus == 6) return TrackingStep.delivered;
    if (overallStatus == 5 || overallStatus == 7) return TrackingStep.onTheWay;
    if (overallStatus == 4) return TrackingStep.ready;
    if (overallStatus == 3) return TrackingStep.inKitchen;
    return TrackingStep.received;
  }

  String get overallStatusText {
    switch (currentStep) {
      case TrackingStep.received:
        return 'تم استلام طلبك وجاري إرساله للمطابخ';
      case TrackingStep.inKitchen:
        return 'وجبتك الشهية تحضر الآن بعناية';
      case TrackingStep.ready:
        return 'الوجبة جاهزة وبانتظار استلام الكابتن';
      case TrackingStep.onTheWay:
        return 'كابتن التوصيل في طريقه إلى موقعك';
      case TrackingStep.delivered:
        return 'تم تسليم الطلب بالهناء والشفاء!';
      case TrackingStep.cancelled:
        return 'تم إلغاء الطلب';
    }
  }
}
