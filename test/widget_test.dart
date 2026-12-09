import 'package:ecommerce_app/models/cart_item.dart';
import 'package:ecommerce_app/models/product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Product.fromJson parses API data and cleans image URLs', () {
    final p = Product.fromJson({
      'id': 4,
      'title': 'Classic Grey Hooded Sweatshirt',
      'price': 90,
      'description': 'A comfy hoodie',
      'category': {'id': 1, 'name': 'Clothes'},
      'images': ['["https://i.imgur.com/R2PN9Wq.jpeg"', 'not-a-url'],
    });
    expect(p.price, 90.0);
    expect(p.categoryName, 'Clothes');
    expect(p.images, ['https://i.imgur.com/R2PN9Wq.jpeg']);
  });

  test('CartItem subtotal and map round-trip', () {
    const item = CartItem(
      userId: 1,
      productId: 4,
      title: 'Hoodie',
      price: 12.5,
      image: '',
      quantity: 3,
    );
    expect(item.subtotal, 37.5);
    final back = CartItem.fromMap(item.toMap());
    expect(back.quantity, 3);
    expect(back.productId, 4);
  });
}
