# 🚀 QUICK START - SYSTÈME DE COMMANDES

## ⚡ 5 Minutes pour Comprendre

### 1️⃣ Accéder à la Fonctionnalité

```
ProductListScreen (accueil)
    ↓ Cliquer panier
CartScreen
    ↓ "Proceed to Checkout"
CheckoutScreen
    ↓ Remplir adresse + "Place Order"
MyOrdersScreen (automatique)
```

**Raccourci :** Icône shopping_bag en haut à droite → `/orders` (MyOrdersScreen)

---

## 📱 Test Rapide

### Scénario Test Complet (2 min)

```bash
1. Lancer l'app : flutter run

2. Connexion (si nécessaire)
   - Email: test@email.com
   - Password: password123

3. Ajouter un produit au panier
   - Cliquer sur un produit → "Details"
   - Cliquer icône panier
   - Vérifier badge du panier (1)

4. Aller au checkout
   - Cliquer icône panier en haut
   - Cliquer "Proceed to Checkout"

5. Passer commande
   - Adresse: "123 Main Street, City, Country"
   - Cliquer "Place Order"
   - Attendre redirection

6. Vérifier historique
   - Vous êtes sur MyOrdersScreen
   - Vérifier commande dans la liste
   - Cliquer pour voir détails
```

---

## 🔧 Configuration

### Variables d'Environnement (.env)

```env
API_BASE_URL=http://192.168.1.24:3000
```

### Backend Requirements

L'API backend doit implémenter :

```javascript
// Express.js Example
POST /api/orders
GET /api/orders/my-orders
GET /api/orders/:id

// Middleware: authMiddleware (vérifie JWT)
// Headers attendu: Authorization: Bearer <token>
```

---

## 📊 Vérifier les Logs

### Console Flutter
```
// ✅ Order created successfully
log('Creating order with 2 products at address: 123 Main Street')
log('Create order response status: 201')
log('Create order response body: {order, message, totalPoints}')

// ❌ Troubleshooting
log('No authentication token found')
log('Error loading cart: ...')
```

### Tests
```bash
# Run tests
flutter test

# Build pour Android
flutter build apk

# Build pour iOS
flutter build ios
```

---

## 🎯 Points Clés à Vérifier

### ✅ Fonctionnalité
- [ ] CartScreen a bouton "Proceed to Checkout"
- [ ] CheckoutScreen charge les articles
- [ ] Validation adresse (min 10 caractères)
- [ ] Bouton "Place Order" avec loader
- [ ] MyOrdersScreen reçoit commande
- [ ] OrderDetailsScreen affiche détails
- [ ] Panier vide après commande

### ✅ UX/Styling
- [ ] Gradient vert cohérent (GreenScore)
- [ ] Badges statut colorés
- [ ] Cards avec elevation
- [ ] Loader pendant requête
- [ ] Messages d'erreur clairs
- [ ] SnackBar succès

### ✅ API/Backend
- [ ] Token JWT envoyé dans headers
- [ ] Response format correct
- [ ] Erreurs gérées
- [ ] Pagination fonctionnelle
- [ ] Filtres par statut travaillent

---

## 🐛 Débogage Courant

### Problème : Checkout ne charge pas
```dart
// Vérifier:
✓ CartService() initialisé correctement
✓ Pas d'erreur lors passage cartItems
✓ Compiler avec `flutter clean && flutter pub get`
```

### Problème : Commande ne sauvegarde pas
```dart
// Vérifier:
✓ Token JWT présent (AuthService.getToken())
✓ API endpoint POST /api/orders existe
✓ Body JSON format: { products: [...], address: "..." }
✓ Logs indiquer status 200-201
```

### Problème : MyOrdersScreen gris
```dart
// Vérifier:
✓ OrderService() créé avec AuthService
✓ GET /api/orders/my-orders endpoint existe
✓ Internet connection active
✓ Token valide (pas expiré)
```

### Problème : OrderDetailsScreen affiche erreur
```dart
// Vérifier:
✓ Order ID correct (passer depuis MyOrdersScreen)
✓ API endpoint GET /api/orders/:id existe
✓ Response contient order object
✓ Conversion OrderProduct correcte
```

---

## 📝 Exemples rapides

### Créer commande manuellement
```dart
import 'package:greenscore_app/services/order_service.dart';
import 'package:greenscore_app/models/order.dart';

final service = OrderService();
final response = await service.createOrder(
  products: [
    OrderProduct(
      productId: 'prod1',
      productName: 'Item 1',
      price: 10.0,
      quantity: 2,
    ),
  ],
  address: '123 Main St',
);

print('✅ Commande créée: ${response.order.id}');
print('🎁 Points gagnés: ${response.totalPoints}');
```

### Récupérer mes commandes
```dart
final service = OrderService();
final response = await service.getMyOrders(
  status: 'pending',
  page: 1,
  limit: 10,
);

for (final order in response.orders) {
  print('${order.id}: ${order.status} (${order.totalPoints} pts)');
}
```

---

## 🎓 Architecture

```
┌─────────────────────────────────────────┐
│         ProductListScreen               │
│  (Home + Panier + Profil + Commandes)   │
└────────────┬───────────┬────────────────┘
             │           │
             ▼           ▼
      CartScreen  MyOrdersScreen
             │           │
             ▼           ▼
      CheckoutScreen   OrderDetailsScreen
```

### Data Flow
```
User Input
    ↓
StatefulWidget (setState)
    ↓
Service (OrderService/CartService)
    ↓
HTTP Client (avec token)
    ↓
Backend API
    ↓
Response ← Model Parsing ← Store (SharedPreferences)
    ↓
UI Update (setState)
```

---

## 🔗 Navigation Routes

```dart
// Nommées
Navigator.of(context).pushNamed('/orders');
// Détail page options via PageRoute

// Manuelles
Navigator.of(context).push(
  MaterialPageRoute(builder: (_) => MyOrdersScreen()),
);

// Retour
Navigator.of(context).pop();

// Remplacer
Navigator.of(context).pushReplacementNamed('/home');
```

---

## 💡 Tips & Tricks

### Forcer Refresh
```dart
// Sur MyOrdersScreen, cliquer icône refresh
IconButton(
  onPressed: _loadOrders,
  icon: Icon(Icons.refresh),
)
```

### Voir les Détails d'une Erreur
```dart
try {
  await orderService.createOrder(products, address);
} on OrderException catch (e) {
  print('❌ ${e.message}');  // Message détaillé
  // Show dialog ou snackbar
}
```

### Ajouter Statut Personnalisé
```dart
// Dans order.dart
extension OrderStatusEx on Order {
  String get displayStatus {
    switch (status) {
      case 'pending': return '⏳ En attente';
      case 'accepted': return '✅ Acceptée';
      case 'rejected': return '❌ Rejetée';
      default: return status;
    }
  }
}

// Utilisation
Text(order.displayStatus)
```

---

## 🎯 Prochaines Améliorations

```
PHASE 2:
  □ Notifications push pour changement de statut
  □ Télécharger facture (PDF)
  □ Chat support par commande
  □ Rate produits après livraison

PHASE 3:
  □ Suivi GPS en temps réel
  □ Intégration paiement (Stripe/PayPal)
  □ Historique points (gamification)
  □ Recommandations basées sur achats

PHASE 4:
  □ Cache local (SQLite)
  □ Sync offline-first
  □ Animations avancées
  □ WebSocket live updates
```

---

## 📞 Support

### En cas de problème :

1. **Logs** → Activer debug mode
   ```dart
   flutter run -v
   ```

2. **Clean Build**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

3. **Vérifier API**
   ```bash
   curl -X GET http://192.168.1.24:3000/api/orders \
     -H "Authorization: Bearer TOKEN"
   ```

4. **Postman Test**
   - Importer endpoints dans Postman
   - Tester chaque route manuellement
   - Vérifier token format

---

## ✨ Ressources Supplémentaires

- 📚 **ORDERS_IMPLEMENTATION.md** - Documentation complète
- 🔍 **ORDERS_EXAMPLES.dart** - Exemples code
- 📂 **PROJECT_STRUCTURE.md** - Arborescence détaillée
- 🎨 **lib/screens/checkout_screen.dart** - Code source
- 🎨 **lib/screens/my_orders_screen.dart** - Code source
- 🎨 **lib/screens/order_details_screen.dart** - Code source
- 🔧 **lib/services/order_service.dart** - API service

---

## ✅ Checklist Avant Production

- [ ] Tests unitaires (OrderService)
- [ ] Tests intégration (API calls)
- [ ] Tests UI (écrans)
- [ ] Performance (pagination works)
- [ ] Gestion erreurs 500/404
- [ ] Validation saisie utilisateur
- [ ] Sécurité (token handling)
- [ ] Responsive design testé
- [ ] Dark mode compatible
- [ ] i18n (if needed)
- [ ] Analytics tracking
- [ ] Crash reporting

---

**Dernière mise à jour :** 29 Mars 2026 ✅
**Statut :** Prêt pour Production
**Version :** 1.0
