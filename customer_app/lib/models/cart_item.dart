class CartItem {
  final String id;
  final String name;
  final double price;          // Price per unit (e.g., 1200.0 for 10kg)
  final double? originalPrice; // Original price for strikethrough (e.g., 2000.0)
  final String imageUrl;
  final String perKg;          // Subtitle price label (e.g., "₹120/kg")
  final int unitWeight;        // Weight of one unit in kg (e.g., 10 for "10kg")
  final int quantity;          // Number of units in cart (e.g., 1, 2, 3...)

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    this.originalPrice,
    required this.imageUrl,
    required this.perKg,
    required this.unitWeight,
    required this.quantity,
  });

  // Helper to compute total price for this item
  double get totalPrice => price * quantity;
  
  // Helper to compute total original price for savings display
  double get totalOriginalPrice => (originalPrice ?? price) * quantity;

  // Helper to compute weight label (e.g., "10kg", "20kg")
  String get weightLabel => '${quantity * unitWeight}kg';

  CartItem copyWith({
    String? id,
    String? name,
    double? price,
    double? originalPrice,
    String? imageUrl,
    String? perKg,
    int? unitWeight,
    int? quantity,
  }) {
    return CartItem(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      imageUrl: imageUrl ?? this.imageUrl,
      perKg: perKg ?? this.perKg,
      unitWeight: unitWeight ?? this.unitWeight,
      quantity: quantity ?? this.quantity,
    );
  }
}
