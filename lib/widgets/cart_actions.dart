import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/product.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../screens/cart_screen.dart';
import '../screens/login_screen.dart';

/// Adds [product] to the cart, or asks the user to log in first.
Future<void> addToCartOrAskLogin(BuildContext context, Product product,
    {int quantity = 1}) async {
  final messenger = ScaffoldMessenger.of(context);
  final auth = context.read<AuthProvider>();
  messenger.hideCurrentSnackBar();

  if (!auth.isAuthenticated) {
    messenger.showSnackBar(SnackBar(
      content: Text(context.tr('loginRequired')),
      action: SnackBarAction(
        label: context.tr('login'),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        ),
      ),
    ));
    return;
  }

  final addedText = context.tr('addedToCart');
  final cartText = context.tr('cart');
  await context.read<CartProvider>().addProduct(product, quantity: quantity);
  if (!context.mounted) return;
  messenger.showSnackBar(SnackBar(
    content: Text(addedText),
    duration: const Duration(seconds: 2),
    action: SnackBarAction(
      label: cartText,
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CartScreen()),
      ),
    ),
  ));
}

/// Cart icon with a badge showing the number of items.
class CartIconButton extends StatelessWidget {
  const CartIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CartProvider>().itemCount;
    return IconButton(
      tooltip: context.tr('cart'),
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CartScreen()),
      ),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.shopping_cart_outlined),
      ),
    );
  }
}
