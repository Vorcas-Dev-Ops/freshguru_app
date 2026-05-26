import 'cart_item.dart';

class PastOrder {
  final String id;
  final DateTime deliveryDate;
  final double totalPaid;
  final List<CartItem> items;

  PastOrder({
    required this.id,
    required this.deliveryDate,
    required this.totalPaid,
    required this.items,
  });
}
