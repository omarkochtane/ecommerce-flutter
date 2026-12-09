/// A row of the local `cart_items` table. Each authenticated user has their own cart.
class CartItem {
  final int? id;
  final int userId;
  final int productId;
  final String title;
  final double price;
  final String image;
  final int quantity;

  const CartItem({
    this.id,
    required this.userId,
    required this.productId,
    required this.title,
    required this.price,
    required this.image,
    required this.quantity,
  });

  double get subtotal => price * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      id: id,
      userId: userId,
      productId: productId,
      title: title,
      price: price,
      image: image,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'product_id': productId,
      'title': title,
      'price': price,
      'image': image,
      'quantity': quantity,
    };
  }

  factory CartItem.fromMap(Map<String, Object?> map) {
    return CartItem(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      productId: map['product_id'] as int,
      title: map['title'] as String,
      price: (map['price'] as num).toDouble(),
      image: (map['image'] as String?) ?? '',
      quantity: map['quantity'] as int,
    );
  }
}
