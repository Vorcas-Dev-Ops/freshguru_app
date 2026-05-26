class Order {
  final String id;
  final String customerId;
  final String? routeId;
  final int? stopSequence;
  final String status;
  final String paymentType;
  final double initialTotal;
  final double? finalOrderTotal;
  final double previousBalanceCarried;
  final double? grandTotalDue;
  final DateTime orderPlacedAt;
  final List<OrderItem>? items;

  Order({
    required this.id,
    required this.customerId,
    this.routeId,
    this.stopSequence,
    required this.status,
    required this.paymentType,
    required this.initialTotal,
    this.finalOrderTotal,
    required this.previousBalanceCarried,
    this.grandTotalDue,
    required this.orderPlacedAt,
    this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      customerId: json['customer_id'],
      routeId: json['route_id'],
      stopSequence: json['stop_sequence'],
      status: json['status'],
      paymentType: json['payment_type'],
      initialTotal: double.parse(json['initial_total']?.toString() ?? '0.0'),
      finalOrderTotal: json['final_order_total'] != null ? double.parse(json['final_order_total'].toString()) : null,
      previousBalanceCarried: double.parse(json['previous_balance_carried']?.toString() ?? '0.0'),
      grandTotalDue: json['grand_total_due'] != null ? double.parse(json['grand_total_due'].toString()) : null,
      orderPlacedAt: DateTime.parse(json['order_placed_at']),
      items: json['items'] != null ? (json['items'] as List).map((i) => OrderItem.fromJson(i)).toList() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'route_id': routeId,
      'stop_sequence': stopSequence,
      'status': status,
      'payment_type': paymentType,
      'initial_total': initialTotal,
      'final_order_total': finalOrderTotal,
      'previous_balance_carried': previousBalanceCarried,
      'grand_total_due': grandTotalDue,
      'order_placed_at': orderPlacedAt.toIso8601String(),
    };
  }
}

class OrderItem {
  final String id;
  final String orderId;
  final String productId;
  final String? productName; // From JOIN
  final double priceAtOrder;
  final int qtyOrdered;
  final int? qtyDelivered;
  final String? driverAdjustmentReason;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.productId,
    this.productName,
    required this.priceAtOrder,
    required this.qtyOrdered,
    this.qtyDelivered,
    this.driverAdjustmentReason,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'],
      orderId: json['order_id'],
      productId: json['product_id'],
      productName: json['product_name'],
      priceAtOrder: double.parse(json['price_at_order']?.toString() ?? '0.0'),
      qtyOrdered: json['qty_ordered'] ?? 0,
      qtyDelivered: json['qty_delivered'],
      driverAdjustmentReason: json['driver_adjustment_reason'],
    );
  }
}
