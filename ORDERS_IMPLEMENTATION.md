# 🛍️ GreenScore - Système de Commandes

## 📋 Résumé de l'Implémentation

Fonctionnalité complète de gestion des commandes pour l'application GreenScore, permettant aux utilisateurs de passer des commandes et de suivre l'historique.

---

## 📦 Modèles Créés

### 1. **Order** (`lib/models/order.dart`)
- Classe principale représentant une commande
- Propriétés :
  - `id`, `userId`, `products`, `address`, `totalPoints`, `status`, `createdAt`, `updatedAt`
  - Status: `pending`, `accepted`, `rejected`

### 2. **OrderProduct** 
- Classe représentant un produit dans une commande
- Propriétés : `productId`, `productName`, `price`, `quantity`

### 3. **OrderResponse** (`lib/models/order_response.dart`)
- Réponse API lors de la création d'une commande
- Contient : message, order, totalPoints

### 4. **OrdersListResponse**
- Réponse API pour la liste des commandes
- Support pagination : `orders`, `count`, `page`, `limit`

---

## 🔧 Services

### **OrderService** (`lib/services/order_service.dart`)

#### Méthodes :

```dart
// Créer une nouvelle commande
Future<OrderResponse> createOrder({
  required List<OrderProduct> products,
  required String address,
})

// Récupérer les commandes de l'utilisateur
Future<OrdersListResponse> getMyOrders({
  String? status,
  int page = 1,
  int limit = 10,
})

// Obtenir une commande par ID
Future<Order> getOrderById(String orderId)
```

**Authentification :** Tous les appels incluent le JWT token dans les headers :
```
Authorization: Bearer <token>
```

---

## 📱 Écrans Créés

### 1. **CheckoutScreen** (`lib/screens/checkout_screen.dart`)
- **Localisation :** Navigation depuis CartScreen
- **Fonctionnalités :**
  - Résumé de la commande avec les produits
  - Champ de saisie pour l'adresse de livraison
  - Validation du formulaire
  - Affichage du total en EUR
  - Bouton "Place Order" avec loader
  - Gestion des erreurs avec messages
  - Redirection vers MyOrdersScreen après succès
  - Vide le panier après commande

### 2. **MyOrdersScreen** (`lib/screens/my_orders_screen.dart`)
- **Localisation :** Accessible via menu ProductListScreen ou route `/orders`
- **Fonctionnalités :**
  - Liste des commandes de l'utilisateur
  - Filtre par statut (All, pending, accepted, rejected)
  - Affichage :
    - ID de commande
    - Date/heure
    - Statut avec badge coloré
    - Adresse de livraison
    - Nombre de produits
    - Points gagnés
  - Couleurs par statut :
    - 🟠 Pending (orange)
    - 🟢 Accepted (vert)
    - 🔴 Rejected (rouge)
  - Clic sur une commande → OrderDetailsScreen
  - Bouton refresh avec icône
  - États de chargement et erreur
  - Message vide si aucune commande

### 3. **OrderDetailsScreen** (`lib/screens/order_details_screen.dart`)
- **Affichage :**
  - Statut de la commande avec badge coloré
  - Points gagnés
  - Informations de commande :
    - Order ID
    - Date et heure
    - Adresse de livraison
  - Liste des produits :
    - Nom du produit
    - Prix unitaire et quantité
    - Sous-total par produit
  - Total général
  - Gestion des états (chargement, erreur)

---

## 🔄 Flux Utilisateur

```
ProductListScreen
    ↓ (Panier)
CartScreen
    ↓ (Proceed to Checkout)
CheckoutScreen
    ↓ (Place Order)
    → Panier vidé
    → Redirection vers MyOrdersScreen
    ↓
MyOrdersScreen
    ↓ (Clic sur commande)
OrderDetailsScreen
```

---

## 🎨 UI/UX

### Badges de Statut
- Couleur + texte uppercase
- Border et background semi-transparent

### Cards
- Elevation 2
- BorderRadius 12-16 px
- Padding 16 px

### Gradient Background
- Gradient vert (GreenScore theme)
- De haut en bas

### Buttons
- FilledButton primaire
- OutlinedButton secondaire
- Loader sur les actions async

---

## 📡 Intégration API

### Endpoints Utilisés

```
POST /api/orders
- Headers: Authorization: Bearer <token>
- Body: { products: [{product, quantity}], address }
- Response: { message, order, totalPoints }

GET /api/orders/my-orders
- Headers: Authorization: Bearer <token>
- Query: ?status=...&page=...&limit=...
- Response: { orders: [...], count, page, limit }

GET /api/orders/:id
- Headers: Authorization: Bearer <token>
- Response: { order } ou { ...order }
```

---

## ✅ Gestion des Erreurs

- **Messages d'erreur :** Affichés dans des containers rouges
- **Retry buttons :** Sur MyOrdersScreen et OrderDetailsScreen
- **SnackBars :** Pour succès/confirmation
- **Validations :** Adresse minimum 10 caractères
- **Authentification :** Vérification du token avant chaque appel

---

## 🔐 Sécurité

- ✅ JWT token obligatoire pour toutes les commandes
- ✅ Token récupéré de SharedPreferences via AuthService
- ✅ Headers propres avec Content-Type application/json
- ✅ Validation côté client des adresses

---

## 🎯 Améliorations Possibles

- ⚡ Pagination supplémentaire sur MyOrdersScreen
- 📧 Notifications push pour changement de statut
- 🗂️ Téléchargement de facture (PDF)
- 💬 Chat client support par commande
- ⭐ Avis/notation des produits après livraison
- 📍 Suivi en temps réel (GPS)

---

## 📝 Notes Techniques

- **State Management :** StatefulWidget avec setState
- **HTTP Client :** Réutilise http.Client
- **JSON Serialization :** toJson/fromJson sur tous les modèles
- **Async/await :** Pour toutes les opérations réseau
- **Error Handling :** Custom OrderException
- **Navigation :** Navigator.push + pushNamed + pushReplacementNamed

---

## 🚀 Prochaines Étapes

1. Afficher "Mes Commandes" dans le menu de ProfileScreen (optionnel)
2. Ajouter des animations de transition
3. Implémenter la pagination scrollable sur MyOrdersScreen
4. Ajouter un système de cache local avec SQLite (optionnel)
5. Implémenter WebSocket pour updates en temps réel

---

**Date :** 29 Mars 2026
**Statut :** ✅ Implémentation Complète
