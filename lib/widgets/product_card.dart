import 'package:flutter/material.dart';
import 'package:greenscore_app/models/product.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onViewDetails,
    this.onAddToCart,
    this.baseUrl,
  });

  final Product product;
  final VoidCallback onViewDetails;
  final VoidCallback? onAddToCart;
  final String? baseUrl;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 5,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: _ProductImage(
                  imageLink: product.imageLink,
                  baseUrl: baseUrl,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              product.productName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              '${product.price.toStringAsFixed(2)} EUR',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: const Color(0xFF0C8C4D),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text('Category: ${product.category}'),
            Text('Stock: ${product.stock}'),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: FilledButton.tonal(
                    onPressed: onViewDetails,
                    child: const Text('Details'),
                  ),
                ),
                const SizedBox(width: 8),
                if (onAddToCart != null)
                  FilledButton(
                    onPressed: product.stock > 0 ? onAddToCart : null,
                    child: const Icon(Icons.shopping_cart_outlined),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.imageLink, this.baseUrl});

  final String imageLink;
  final String? baseUrl;

  String get _fullImageUrl {
    if (imageLink.isEmpty) return '';
    if (imageLink.startsWith('http')) return imageLink;
    if (baseUrl == null || baseUrl!.isEmpty) return imageLink;
    return '$baseUrl$imageLink';
  }

  @override
  Widget build(BuildContext context) {
    if (imageLink.isEmpty) {
      return _placeholder();
    }

    return Image.network(
      _fullImageUrl,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder:
          (
            BuildContext context,
            Widget child,
            ImageChunkEvent? loadingProgress,
          ) {
            if (loadingProgress == null) return child;
            return Container(
              color: const Color(0xFFF1F6F2),
              child: const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          },
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFF1F6F2),
      alignment: Alignment.center,
      child: const Icon(Icons.image_not_supported_outlined, size: 34),
    );
  }
}
