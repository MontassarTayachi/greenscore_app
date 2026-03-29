import 'dart:async';

import 'package:flutter/material.dart';
import 'package:greenscore_app/models/product.dart';
import 'package:greenscore_app/models/product_response.dart';
import 'package:greenscore_app/services/product_api_service.dart';
import 'package:greenscore_app/services/cart_service.dart';
import 'package:greenscore_app/screens/cart_screen.dart';
import 'package:greenscore_app/widgets/product_card.dart';
import 'package:greenscore_app/widgets/product_search_field.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key, ProductApiService? apiService})
    : _apiService = apiService;

  final ProductApiService? _apiService;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late final ProductApiService _apiService;
  CartService? _cartService;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  Timer? _debounce;
  List<Product> _products = <Product>[];
  List<String> _categories = <String>['All'];

  String? _selectedCategory;
  bool _isInitialLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;
  int _totalCount = 0;
  int _currentPage = 1;
  int _cartCount = 0;
  static const int _pageSize = 12;

  @override
  void initState() {
    super.initState();
    _apiService = widget._apiService ?? ProductApiService();
    _cartService = CartService();
    _scrollController.addListener(_onScroll);
    _loadProducts(reset: true);
    _updateCartCount();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _loadProducts(reset: true);
    });
    setState(() {});
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _isLoadingMore || _isInitialLoading) {
      return;
    }

    final double threshold = _scrollController.position.maxScrollExtent - 260;
    if (_scrollController.position.pixels >= threshold && _hasMoreData) {
      _loadProducts(reset: false);
    }
  }

  bool get _hasMoreData => _products.length < _totalCount;

  Future<void> _updateCartCount() async {
    final int count = await _cartService?.getCartItemCount() ?? 0;
    if (mounted) {
      setState(() {
        _cartCount = count;
      });
    }
  }

  Future<void> _addToCart(Product product) async {
    await _cartService?.addToCart(product);
    await _updateCartCount();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${product.productName} added to cart'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _loadProducts({required bool reset}) async {
    if (reset) {
      setState(() {
        _errorMessage = null;
        _isInitialLoading = true;
        _currentPage = 1;
      });
    } else {
      setState(() {
        _isLoadingMore = true;
        _errorMessage = null;
      });
    }

    try {
      final ProductResponse response = await _apiService.fetchProducts(
        search: _searchController.text,
        category: _selectedCategory,
        page: _currentPage,
        limit: _pageSize,
      );

      final List<Product> mergedProducts = reset
          ? response.products
          : <Product>[..._products, ...response.products];

      final List<String> categories =
          <String>{
              'All',
              ..._categories,
              ...mergedProducts.map((Product p) => p.category),
            }.where((String category) => category.trim().isNotEmpty).toList()
            ..sort((String a, String b) {
              if (a == 'All') return -1;
              if (b == 'All') return 1;
              return a.toLowerCase().compareTo(b.toLowerCase());
            });

      setState(() {
        _products = mergedProducts;
        _categories = categories;
        _totalCount = response.count;
        _currentPage += 1;
      });
    } on ProductApiException catch (error) {
      setState(() {
        _errorMessage = error.message;
      });
    } catch (_) {
      setState(() {
        _errorMessage = 'Unable to load products. Please try again.';
      });
    } finally {
      setState(() {
        _isInitialLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  void _showProductDetails(Product product) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                product.productName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text('Price: ${product.price.toStringAsFixed(2)} EUR'),
              Text('Category: ${product.category}'),
              Text('Stock: ${product.stock}'),
              const SizedBox(height: 12),
              Text(
                product.description.isEmpty
                    ? 'No description available.'
                    : product.description,
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GreenScore'),
        actions: <Widget>[
          IconButton(
            onPressed: () async {
              await Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => CartScreen(
                    cartService: _cartService,
                    productApiService: _apiService,
                  ),
                ),
              );
              _updateCartCount();
            },
            icon: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                const Icon(Icons.shopping_cart_outlined),
                if (_cartCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '$_cartCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            tooltip: 'Shopping Cart',
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).pushNamed('/orders');
            },
            icon: const Icon(Icons.shopping_bag_outlined),
            tooltip: 'My Orders',
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).pushNamed('/profile');
            },
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profile',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[Color(0xFFE7F8ED), Color(0xFFF5FAF7)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
            child: Column(
              children: <Widget>[
                ProductSearchField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                ),
                const SizedBox(height: 10),
                _buildCategoryDropdown(),
                const SizedBox(height: 12),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: _buildBody(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: DropdownButtonFormField<String>(
        value: _selectedCategory ?? 'All',
        decoration: const InputDecoration(
          border: OutlineInputBorder(borderSide: BorderSide.none),
          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          prefixIcon: Icon(Icons.category_outlined),
          labelText: 'Category',
        ),
        items: _categories
            .map(
              (String category) => DropdownMenuItem<String>(
                value: category,
                child: Text(category),
              ),
            )
            .toList(),
        onChanged: (String? category) {
          setState(() {
            _selectedCategory = category == null || category == 'All'
                ? null
                : category;
          });
          _loadProducts(reset: true);
        },
      ),
    );
  }

  Widget _buildBody() {
    if (_isInitialLoading && _products.isEmpty) {
      return const _LoadingState();
    }

    if (_errorMessage != null && _products.isEmpty) {
      return _ErrorState(
        message: _errorMessage!,
        onRetry: () => _loadProducts(reset: true),
      );
    }

    if (_products.isEmpty) {
      return const _EmptyState();
    }

    return RefreshIndicator(
      onRefresh: () => _loadProducts(reset: true),
      child: GridView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.only(bottom: 16),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 360,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.72,
        ),
        itemCount: _products.length + (_isLoadingMore ? 1 : 0),
        itemBuilder: (BuildContext context, int index) {
          if (index >= _products.length) {
            return const Center(child: CircularProgressIndicator());
          }

          final Product product = _products[index];
          return ProductCard(
            product: product,
            onViewDetails: () => _showProductDetails(product),
            onAddToCart: () => _addToCart(product),
            baseUrl: _apiService.baseUrl,
          );
        },
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.7, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeInOut,
        builder: (BuildContext context, double value, Widget? child) {
          return Opacity(
            opacity: value,
            child: Transform.scale(scale: value, child: child),
          );
        },
        child: const CircularProgressIndicator(),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'No products found for this search.',
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(Icons.error_outline, size: 42),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
