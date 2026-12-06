class CartItemEntity {
  final String productId;
  final String productName;
  final String restaurantId;
  final String restaurantName;
  final double price;
  final int quantity;
  final String? imageUrl;
  final String? notes;

  const CartItemEntity({
    required this.productId,
    required this.productName,
    required this.restaurantId,
    required this.restaurantName,
    required this.price,
    this.quantity = 1,
    this.imageUrl,
    this.notes,
  });

  double get totalPrice => price * quantity;

  CartItemEntity copyWith({
    int? quantity,
    String? notes,
  }) {
    return CartItemEntity(
      productId: productId,
      productName: productName,
      restaurantId: restaurantId,
      restaurantName: restaurantName,
      price: price,
      quantity: quantity ?? this.quantity,
      imageUrl: imageUrl,
      notes: notes ?? this.notes,
    );
  }
}
