# 📂 STRUCTURE DU PROJET - SYSTÈME DE COMMANDES

## 🎯 Vue d'Ensemble Rapide

```
lib/
├── models/
│   ├── order.dart                    ✨ NEW - Modèle Order & OrderProduct
│   ├── order_response.dart           ✨ NEW - Réponses API
│   ├── user.dart                     [✏️  MODIFIÉ - Ajout champ phone]
│   ├── product.dart
│   ├── cart_item.dart
│   └── auth_response.dart
│
├── services/
│   ├── order_service.dart            ✨ NEW - API des commandes
│   ├── auth_service.dart             [with JWT token support]
│   ├── cart_service.dart             [✏️  MODIFIÉ - Lien vers checkout]
│   └── product_api_service.dart
│
├── screens/
│   ├── checkout_screen.dart          ✨ NEW - Passage de commande
│   ├── my_orders_screen.dart         ✨ NEW - Historique des commandes
│   ├── order_details_screen.dart     ✨ NEW - Détails d'une commande
│   ├── cart_screen.dart              [✏️  MODIFIÉ - Bouton checkout]
│   ├── product_list_screen.dart      [✏️  MODIFIÉ - Acces mes commandes]
│   ├── profile_screen.dart
│   ├── login_screen.dart
│   ├── register_screen.dart
│   └── splash_screen.dart
│
├── widgets/
│   ├── product_card.dart
│   └── product_search_field.dart
│
├── main.dart                         [✏️  MODIFIÉ - Route /orders]
└── pubspec.yaml
```

---

## 📊 Fichiers Modifiés

### ✏️ `main.dart`
```dart
routes: <String, WidgetBuilder>{
  '/orders': (_) => const MyOrdersScreen(),  // NOUVEAU
  // ... autres routes
}
```

### ✏️ `lib/screens/cart_screen.dart`
- Import: `checkout_screen.dart`
- Bouton "Proceed to Checkout" → Navigation vers CheckoutScreen

### ✏️ `lib/screens/product_list_screen.dart`
- Ajout bouton "Mes Commandes" (shopping_bag_outlined)
- Navigue vers `/orders` (MyOrdersScreen)

### ✏️ `lib/models/user.dart`
- Ajout champ `phone`
- Modifications toJson, fromJson, copyWith, toString

---

## 🆕 Fichiers Créés

### 1. **Models** (`lib/models/`)

#### `order.dart` (180 lignes)
```dart
class Order {
  - id, userId, products, address, totalPoints, status
  - createdAt, updatedAt
  - factory Order.fromJson()
  - toJson()
  - copyWith()
}

class OrderProduct {
  - productId, productName, price, quantity
  - factory OrderProduct.fromJson()
  - toJson()
}
```

#### `order_response.dart` (120 lignes)
```dart
class OrderResponse {
  - message, order, totalPoints
  - factory OrderResponse.fromJson()
}

class OrdersListResponse {
  - orders, count, page, limit
  - factory OrdersListResponse.fromJson()
}
```

---

### 2. **Services** (`lib/services/`)

#### `order_service.dart` (180 lignes)
```dart
class OrderService {
  - createOrder(products, address) → OrderResponse
  - getMyOrders(status?, page, limit) → OrdersListResponse
  - getOrderById(orderId) → Order
  
Methods:
  ✅ JWT Authentication (Bearer token)
  ✅ Error handling (OrderException)
  ✅ JSON parsing
}

class OrderException {
  - Custom exception pour les erreurs de commandes
}
```

---

### 3. **Screens** (`lib/screens/`)

#### `checkout_screen.dart` (220 lignes)
```dart
Features:
  ✅ Résumé des produits du panier
  ✅ Champ adresse (validation minimum 10 chars)
  ✅ Calcul du total en EUR
  ✅ Bouton "Place Order" avec loader
  ✅ Gestion des erreurs
  ✅ Vide le panier après succès
  ✅ Redirection vers MyOrdersScreen
```

**Navigation :** 
- Entrant : CartScreen → CheckoutScreen (push)
- Sortant : CheckoutScreen → MyOrdersScreen (pushReplacementNamed)

#### `my_orders_screen.dart` (300 lignes)
```dart
Features:
  ✅ Liste paginée des commandes
  ✅ Filtre par statut (pending/accepted/rejected)
  ✅ Badges colorés par statut
  ✅ Affichage: ID, date, adresse, points
  ✅ Icône refresh pour reload
  ✅ Clic → OrderDetailsScreen
  ✅ Gestion loading/error/empty
  ✅ Layout avec gradient
  
Widget interne: _OrderCard
```

**Navigation :**
- Entrant : Route `/orders` ou CartScreen via CheckoutScreen
- Sortant : Clic sur order → OrderDetailsScreen (push)

#### `order_details_screen.dart` (320 lignes)
```dart
Features:
  ✅ Affichage statut avec badge
  ✅ Points gagnés
  ✅ Information commande (ID, date, adresse)
  ✅ Liste produits avec prix/quantité
  ✅ Calcul et affichage du total
  ✅ Gestion loading/error
  ✅ Bouton "Back to Orders"
  
Helper: _infoRow() pour affichage cohérent
```

**Navigation :**
- Entrant : MyOrdersScreen → OrderDetailsScreen (push)
- Sortant : Back button → MyOrdersScreen (pop)

---

## 🔐 Sécurité & Authentification

### JWT Token Flow
```
1. Login → Token sauvegardé dans SharedPreferences (AuthService)
2. OrderService.createOrder() → Récupère token via AuthService
3. Headers: "Authorization: Bearer <token>"
4. API valide le token et associe à l'utilisateur
```

### Validation
- ✅ Adresse minimum 10 caractères
- ✅ Produits et quantités validés
- ✅ Token vérifié avant chaque appel

---

## 📡 Endpoints API

```
POST /api/orders
├─ Header: Authorization: Bearer <token>
├─ Body: { products: [{product_id, quantity}], address }
└─ Response: { message, order: Order, totalPoints }

GET /api/orders/my-orders
├─ Header: Authorization: Bearer <token>
├─ Query: ?status=pending&page=1&limit=10
└─ Response: { orders: [Order,...], count, page, limit }

GET /api/orders/:id
├─ Header: Authorization: Bearer <token>
└─ Response: { order: Order } ou { ...Order }
```

---

## 🎨 Couleurs & Styles

### Statuts
- 🟠 **Pending** : Colors.orange
- 🟢 **Accepted** : Colors.green  
- 🔴 **Rejected** : Colors.red

### Composants
- **Card** : elevation: 2, borderRadius: 12-16
- **Button** : minimumSize: Size(double.infinity, 48)
- **Input** : filled: white, borderRadius: 12
- **Gradient** : Color(0xFFE7F8ED) → Color(0xFFF5FAF7)

---

## 🔄 État de l'Appli

### CartService (Existant)
```dart
getCart()              // Récupère articles du panier
addToCart(product)     // Ajoute un produit
removeFromCart(id)     // Enlève un produit
updateQuantity(id, qty)// Met à jour quantité
clearCart()            // Vide tout le panier
getCartTotal()         // Calcule total
getCartItemCount()     // Compte nombre d'articles
```

### OrderService (Nouveau)
```dart
createOrder()          // Crée une nouveau commande
getMyOrders()          // Récupère l'historique
getOrderById()         // Détails d'une commande
```

---

## 🧪 Points de Test

### Scénario 1 : Commande Normale
```
1. Ajouter produits au panier (CartScreen)
2. Cliquer "Proceed to Checkout"
3. Remplir adresse
4. Cliquer "Place Order"
5. ✅ Redirection MyOrdersScreen
6. ✅ Panier vide
7. ✅ Nouvelle commande visible
```

### Scénario 2 : Filtre Commandes
```
1. Accéder MyOrdersScreen (/orders)
2. Filtrer par "pending"
3. ✅ Affiche commandes en attente
4. Filtrer par "accepted"
5. ✅ Affiche commandes acceptées
```

### Scénario 3 : Détails Commande
```
1. MyOrdersScreen, cliquer sur commande
2. ✅ Affiche OrderDetailsScreen
3. ✅ Tous les produits visibles
4. ✅ Total correct
5. ✅ Statut avec couleur
```

---

## 🚀 Déploiement

### Checklist
- [ ] Backend API endpoints implémentés
- [ ] JWT token authentication fonctionnel
- [ ] CORS configuré côté backend
- [ ] Base de données Order collection
- [ ] Tests API avec Postman
- [ ] Logs vérifiés
- [ ] Error messages traités
- [ ] UI/UX cohérente
- [ ] Performance acceptable

---

## 📚 Ressources

- **Documentation** : `ORDERS_IMPLEMENTATION.md`
- **Exemples** : `ORDERS_EXAMPLES.dart`
- **Structure** : Ce fichier

---

## 🆘 Troubleshooting

### Erreur : "No authentication token found"
**Cause :** L'utilisateur n'est pas connecté
**Solution :** Vérifier que l'utilisateur est authentifié dans AuthService

### Erreur 401 Unauthorized
**Cause :** Token expiré ou invalide
**Solution :** Rediriger vers login, revalidate token

### Erreur : Panier ne se vide pas
**Cause :** Exception dans clearCart()
**Solution :** Vérifier SharedPreferences, logger les erreurs

### Commande apparaît dans historique
**Solution :** API répond correctement, cache réactualisé

---

**Dernière mise à jour :** 29 Mars 2026
