import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/product_state.dart';

class ProductImage extends StatelessWidget {
  final String url;
  final double size;
  const ProductImage(this.url, {super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    const fallback = Icon(
      Icons.image_not_supported_outlined,
      color: Colors.grey,
    );
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: url.isEmpty
          ? fallback
          : Image.network(
              url,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}

class FavoriteButton extends StatelessWidget {
  final ProductState state;
  final int id;
  const FavoriteButton({super.key, required this.state, required this.id});

  @override
  Widget build(BuildContext context) {
    final saved = state.favorites.contains(id);
    return IconButton(
      tooltip: saved ? 'Убрать из избранного' : 'В избранное',
      onPressed: () => state.toggleFavorite(id),
      icon: Icon(
        saved ? Icons.favorite : Icons.favorite_border,
        color: saved ? Colors.orange : null,
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  final ProductState state;
  final VoidCallback onTap;
  const ProductCard({
    super.key,
    required this.product,
    required this.state,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
          child: Row(
            children: [
              ProductImage(product.thumbnail, size: 76),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      style: text.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(product.category, style: text.bodySmall),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 12,
                      children: [
                        Text(
                          '${product.price} ₽',
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (product.rating != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: Colors.amber,
                                size: 18,
                              ),
                              Text(product.rating!.toStringAsFixed(1)),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              FavoriteButton(state: state, id: product.id),
            ],
          ),
        ),
      ),
    );
  }
}
