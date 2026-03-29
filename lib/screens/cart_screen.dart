import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:greenscore_app/models/cart_item.dart';
import 'package:greenscore_app/services/cart_service.dart';
import 'package:greenscore_app/services/product_api_service.dart';
import 'package:greenscore_app/screens/checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({
    super.key,
    CartService? cartService,
    ProductApiService? productApiService,
  })
    : _cartService = cartService,
      _productApiService = productApiService;

  final CartService? _cartService;
  final ProductApiService? _productApiService;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late final CartService _cartService;
  late final ProductApiService _productApiService;
  List<CartItem> _cart = <CartItem>[];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cartService = widget._cartService ?? CartService();
    _productApiService = widget._productApiService ?? ProductApiService();
    _loadCart();
  }

  Future<void> _loadCart() async {
    final List<CartItem> cart = await _cartService.getCart();
    if (mounted) {
      setState(() {
        _cart = cart;
        _isLoading = false;
      });
    }
    log('Cart loaded: ${_cart.length} items');
  }

  Future<void> _updateQuantity(String productId, int quantity) async {
    await _cartService.updateQuantity(productId, quantity);
    await _loadCart();
  }

  Future<void> _removeItem(String productId) async {
    await _cartService.removeFromCart(productId);
    await _loadCart();
  }

  Future<void> _clearCart() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Clear Cart'),
          content: const Text('Are you sure you want to clear your cart?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Clear'),
            ),
          ],
        );
      },
    );

    if (confirm ?? false) {
      await _cartService.clearCart();
      await _loadCart();
    }
  }

  String _getFullImageUrl(String imageLink) {
    if (imageLink.isEmpty) return '';
    if (imageLink.startsWith('http')) return imageLink;
    return '${_productApiService.baseUrl}$imageLink';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping Cart'),
        actions: <Widget>[
          if (_cart.isNotEmpty)
            IconButton(
              onPressed: _clearCart,
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'Clear cart',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _cart.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Your cart is empty',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add products to get started',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Continue Shopping'),
                  ),
                ],
              ),
            )
          : Column(
              children: <Widget>[
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _cart.length,
                    itemBuilder: (BuildContext context, int index) {
                      final CartItem item = _cart[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: <Widget>[
                              // Product image
                              if (item.product.imageLink.isNotEmpty)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    _getFullImageUrl(item.product.imageLink),
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (
                                          BuildContext context,
                                          Object error,
                                          StackTrace? stackTrace,
                                        ) {
                                          return Container(
                                            width: 80,
                                            height: 80,
                                            color: Colors.grey.shade200,
                                            child: const Icon(
                                              Icons.image_not_supported,
                                            ),
                                          );
                                        },
                                  ),
                                )
                              else
                                Container(
                                  width: 80,
                                  height: 80,
                                  color: Colors.grey.shade200,
                                  child: const Icon(Icons.shopping_bag),
                                ),
                              const SizedBox(width: 12),
                              // Product info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      item.product.productName,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${item.product.price.toStringAsFixed(2)} EUR',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            color: const Color(0xFF0C8C4D),
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    // Quantity controls
                                    Row(
                                      children: <Widget>[
                                        IconButton(
                                          onPressed: item.quantity > 1
                                              ? () => _updateQuantity(
                                                  item.product.id,
                                                  item.quantity - 1,
                                                )
                                              : null,
                                          icon: const Icon(Icons.remove),
                                          iconSize: 18,
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(
                                            minWidth: 32,
                                            minHeight: 32,
                                          ),
                                        ),
                                        Text(
                                          '${item.quantity}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () => _updateQuantity(
                                            item.product.id,
                                            item.quantity + 1,
                                          ),
                                          icon: const Icon(Icons.add),
                                          iconSize: 18,
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(
                                            minWidth: 32,
                                            minHeight: 32,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              // Delete button
                              IconButton(
                                onPressed: () => _removeItem(item.product.id),
                                icon: const Icon(Icons.delete_outline),
                                color: Colors.red,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Total and checkout
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    border: Border(
                      top: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  child: Column(
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            'Total:',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          FutureBuilder<double>(
                            future: _cartService.getCartTotal(),
                            builder:
                                (
                                  BuildContext context,
                                  AsyncSnapshot<double> snapshot,
                                ) {
                                  return Text(
                                    '${snapshot.data?.toStringAsFixed(2) ?? "0.00"} EUR',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          color: const Color(0xFF0C8C4D),
                                          fontWeight: FontWeight.w700,
                                        ),
                                  );
                                },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () {
                          Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => CheckoutScreen(
                                cartItems: _cart,
                                cartService: _cartService,
                              ),
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                        ),
                        child: const Text('Proceed to Checkout'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
