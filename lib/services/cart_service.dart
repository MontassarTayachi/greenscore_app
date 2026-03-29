import 'dart:convert';
import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:greenscore_app/models/cart_item.dart';
import 'package:greenscore_app/models/product.dart';

class CartService {
  static const String _cartKey = 'shopping_cart';

  Future<List<CartItem>> getCart() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? cartJson = prefs.getString(_cartKey);

    if (cartJson == null) return <CartItem>[];

    try {
      final dynamic decoded = jsonDecode(cartJson);
      if (decoded is List) {
        return (decoded as List<dynamic>)
            .map(
              (dynamic item) => CartItem.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }
    } catch (e) {
      log('Error loading cart: $e');
    }
    return <CartItem>[];
  }

  Future<void> addToCart(Product product, {int quantity = 1}) async {
    final List<CartItem> cart = await getCart();

    // Vérifier si le produit est déjà dans le panier
    final int existingIndex = cart.indexWhere(
      (CartItem item) => item.product.id == product.id,
    );

    if (existingIndex >= 0) {
      // Augmenter la quantité
      cart[existingIndex] = cart[existingIndex].copyWith(
        quantity: cart[existingIndex].quantity + quantity,
      );
    } else {
      // Ajouter un nouvel article
      cart.add(CartItem(product: product, quantity: quantity));
    }

    await _saveCart(cart);
    log('Added to cart: ${product.productName} (qty: $quantity)');
  }

  Future<void> removeFromCart(String productId) async {
    final List<CartItem> cart = await getCart();
    cart.removeWhere((CartItem item) => item.product.id == productId);
    await _saveCart(cart);
    log('Removed from cart: $productId');
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    final List<CartItem> cart = await getCart();
    final int index = cart.indexWhere(
      (CartItem item) => item.product.id == productId,
    );

    if (index >= 0) {
      if (quantity <= 0) {
        cart.removeAt(index);
      } else {
        cart[index] = cart[index].copyWith(quantity: quantity);
      }
      await _saveCart(cart);
      log('Updated quantity for $productId: $quantity');
    }
  }

  Future<void> clearCart() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
    log('Cart cleared');
  }

  Future<int> getCartItemCount() async {
    final List<CartItem> cart = await getCart();
    return cart.fold<int>(0, (int sum, CartItem item) => sum + item.quantity);
  }

  Future<double> getCartTotal() async {
    final List<CartItem> cart = await getCart();
    return cart.fold<double>(
      0,
      (double sum, CartItem item) => sum + item.subtotal,
    );
  }

  Future<void> _saveCart(List<CartItem> cart) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String cartJson = jsonEncode(cart);
    await prefs.setString(_cartKey, cartJson);
  }
}
