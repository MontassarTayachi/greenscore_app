// 📚 EXEMPLES D'UTILISATION - SYSTÈME DE COMMANDES GREENSCORE

// ==============================================================
// 1️⃣  CRÉER UNE COMMANDE
// ==============================================================

import 'package:greenscore_app/models/order.dart';
import 'package:greenscore_app/services/order_service.dart';

Future<void> createOrderExample() async {
  final OrderService orderService = OrderService();

  try {
    // Préparer les produits
    final List<OrderProduct> products = <OrderProduct>[
      const OrderProduct(
        productId: '507f1f77bcf86cd799439011',
        productName: 'Bouteille réutilisable',
        price: 25.00,
        quantity: 2,
      ),
      const OrderProduct(
        productId: '507f1f77bcf86cd799439012',
        productName: 'Sac écologique',
        price: 15.50,
        quantity: 1,
      ),
    ];

    // Créer la commande
    final OrderResponse response = await orderService.createOrder(
      products: products,
      address: '123 Rue de la Paix, 75000 Paris, France',
    );

    print('✅ Commande créée : ${response.order.id}');
    print('🎁 Points gagnés : ${response.totalPoints}');
  } on OrderException catch (e) {
    print('❌ Erreur : ${e.message}');
  }
}

// ==============================================================
// 2️⃣  RÉCUPÉRER MES COMMANDES
// ==============================================================

Future<void> getMyOrdersExample() async {
  final OrderService orderService = OrderService();

  try {
    // Récupérer toutes les commandes
    final response = await orderService.getMyOrders();
    print('📦 Total commandes : ${response.count}');
    print('🔄 Page actuelle : ${response.page}');

    for (final Order order in response.orders) {
      print('---');
      print('ID: ${order.id}');
      print('Status: ${order.status}');
      print('Date: ${order.createdAt}');
      print('Produits: ${order.products.length}');
      print('Points: ${order.totalPoints}');
    }
  } on OrderException catch (e) {
    print('❌ Erreur : ${e.message}');
  }
}

// ==============================================================
// 3️⃣  FILTRER LES COMMANDES PAR STATUT
// ==============================================================

Future<void> getOrdersByStatusExample() async {
  final OrderService orderService = OrderService();

  try {
    // Commandes en attente
    final pendingResponse = await orderService.getMyOrders(
      status: 'pending',
      page: 1,
      limit: 10,
    );

    print('⏳ Commandes en attente : ${pendingResponse.orders.length}');

    // Commandes acceptées
    final acceptedResponse = await orderService.getMyOrders(
      status: 'accepted',
    );

    print('✅ Commandes acceptées : ${acceptedResponse.orders.length}');

    // Commandes rejetées
    final rejectedResponse = await orderService.getMyOrders(
      status: 'rejected',
    );

    print('❌ Commandes rejetées : ${rejectedResponse.orders.length}');
  } on OrderException catch (e) {
    print('❌ Erreur : ${e.message}');
  }
}

// ==============================================================
// 4️⃣  OBTENIR LES DÉTAILS D'UNE COMMANDE
// ==============================================================

Future<void> getOrderDetailsExample() async {
  final OrderService orderService = OrderService();

  try {
    final Order order = await orderService.getOrderById('507f1f77bcf86cd799439013');

    print('📋 Commande #${order.id}');
    print('📅 Créée le : ${order.createdAt}');
    print('📍 Adresse : ${order.address}');
    print('🎯 Status : ${order.status}');
    print('\n🛍️  Produits :');

    double total = 0;
    for (final OrderProduct product in order.products) {
      final subtotal = product.price * product.quantity;
      total += subtotal;
      print('  - ${product.productName}');
      print('    Prix: ${product.price} EUR x ${product.quantity}');
      print('    Sous-total: $subtotal EUR');
    }

    print('\n💰 Total : $total EUR');
    print('🎁 Points gagnés : ${order.totalPoints}');
  } on OrderException catch (e) {
    print('❌ Erreur : ${e.message}');
  }
}

// ==============================================================
// 5️⃣  UTILISATION DANS UN STATEFULWIDGET
// ==============================================================

import 'package:flutter/material.dart';

class OrdersListScreenExample extends StatefulWidget {
  const OrdersListScreenExample({super.key});

  @override
  State<OrdersListScreenExample> createState() => _OrdersListScreenExampleState();
}

class _OrdersListScreenExampleState extends State<OrdersListScreenExample> {
  late OrderService _orderService;
  List<Order> _orders = <Order>[];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _orderService = OrderService();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);

    try {
      final response = await _orderService.getMyOrders(page: 1, limit: 10);
      setState(() {
        _orders = response.orders;
      });
    } on OrderException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : ${e.message}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const CircularProgressIndicator();
    }

    return ListView.builder(
      itemCount: _orders.length,
      itemBuilder: (context, index) {
        final order = _orders[index];
        return ListTile(
          title: Text('Order ${order.id.substring(0, 8)}'),
          subtitle: Text('${order.products.length} items • ${order.status}'),
          trailing: Text('${order.totalPoints} pts'),
          onTap: () {
            // Naviguer vers les détails de la commande
          },
        );
      },
    );
  }
}

// ==============================================================
// 6️⃣  GESTION DE LA PAGINATION
// ==============================================================

Future<void> paginationExample() async {
  final OrderService orderService = OrderService();

  try {
    // Page 1
    final page1 = await orderService.getMyOrders(page: 1, limit: 5);
    print('Page 1: ${page1.orders.length} commandes sur ${page1.count} total');

    // Page 2
    final page2 = await orderService.getMyOrders(page: 2, limit: 5);
    print('Page 2: ${page2.orders.length} commandes sur ${page2.count} total');

    // Calculer nombre total de pages
    final totalPages = (page1.count / 5).ceil();
    print('Total pages: $totalPages');
  } on OrderException catch (e) {
    print('❌ Erreur : ${e.message}');
  }
}

// ==============================================================
// 7️⃣  CONVERTIR CARTITEM EN ORDERPRODUCT
// ==============================================================

import 'package:greenscore_app/models/cart_item.dart';

List<OrderProduct> cartToOrderProducts(List<CartItem> cartItems) {
  return cartItems
      .map(
        (CartItem item) => OrderProduct(
          productId: item.product.id,
          productName: item.product.productName,
          price: item.product.price,
          quantity: item.quantity,
        ),
      )
      .toList();
}

// Utilisation
void example() {
  final List<CartItem> cart = <CartItem>[];
  final List<OrderProduct> orderProducts = cartToOrderProducts(cart);
  print('✅ Convertis ${orderProducts.length} produits du panier');
}

// ==============================================================
// 8️⃣  GESTION DES ERREURS PERSONNALISÉES
// ==============================================================

try {
  await OrderService().createOrder(
    products: <OrderProduct>[],
    address: 'Address',
  );
} on OrderException catch (e) {
  // Erreur spécifique aux commandes
  print('❌ Erreur de commande : ${e.message}');

  // Afficher alert dialog
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Erreur'),
      content: Text(e.message),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );
} catch (e) {
  // Autres erreurs
  print('❌ Erreur inconnue : $e');
}

// ==============================================================
// 9️⃣  UTILISATION AVEC FUTUREBUILDER
// ==============================================================

class OrderDetailsFutureExample extends StatelessWidget {
  final String orderId;
  final OrderService orderService;

  const OrderDetailsFutureExample({
    required this.orderId,
    required this.orderService,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Order>(
      future: orderService.getOrderById(orderId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Erreur : ${snapshot.error}'),
          );
        }

        final order = snapshot.data;
        if (order == null) {
          return const Center(child: Text('Commande non trouvée'));
        }

        return Column(
          children: <Widget>[
            Text('Commande : ${order.id}'),
            Text('Status : ${order.status}'),
            Text('Points : ${order.totalPoints}'),
            Expanded(
              child: ListView.builder(
                itemCount: order.products.length,
                itemBuilder: (context, index) {
                  final product = order.products[index];
                  return ListTile(
                    title: Text(product.productName),
                    subtitle: Text('x${product.quantity}'),
                    trailing: Text('${product.price} EUR'),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

// ==============================================================
// 🔟 CALCUL DES TOTAUX
// ==============================================================

extension OrderTotalExtension on Order {
  /// Calcule le total général de la commande
  double get totalAmount {
    return products.fold<double>(
      0,
      (double sum, OrderProduct p) => sum + (p.price * p.quantity),
    );
  }

  /// Formatte le total en EUR
  String get formattedTotal {
    return '${totalAmount.toStringAsFixed(2)} EUR';
  }
}

// Utilisation
void totalExample(Order order) {
  print('Total : ${order.totalAmount} EUR');
  print('Formaté : ${order.formattedTotal}');
}

// ==============================================================
// 📱 ACCÉDER À MES COMMANDES DEPUIS ProductListScreen
// ==============================================================

// Dans ProductListScreen, appuyer sur l'icône shopping_bag :
void goToMyOrders(BuildContext context) {
  Navigator.of(context).pushNamed('/orders');
}

// ==============================================================
// 🎯 STATUTS DES COMMANDES
// ==============================================================

enum OrderStatus {
  pending(label: 'En attente', color: Colors.orange),
  accepted(label: 'Acceptée', color: Colors.green),
  rejected(label: 'Rejetée', color: Colors.red);

  final String label;
  final Color color;

  const OrderStatus({required this.label, required this.color});
}

// Utilisation
void statusExample(Order order) {
  final status = OrderStatus.values.firstWhere(
    (s) => s.name == order.status.toLowerCase(),
    orElse: () => OrderStatus.pending,
  );
  print('Status : ${status.label} (${status.color})');
}
