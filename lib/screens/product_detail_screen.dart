import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/product_state.dart';
import '../widgets/product_card.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  final ProductState state;
  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('О продукте'),
        actions: [
          ListenableBuilder(
            listenable: state,
            builder: (_, _) => FavoriteButton(state: state, id: product.id),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ProductImage(product.image, size: 240),
          const SizedBox(height: 20),
          Text(
            product.category,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          Text(product.title, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 20,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${product.price} ₽',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (product.rating != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded, color: Colors.amber),
                    Text('${product.rating} / 5'),
                  ],
                ),
            ],
          ),
          if (product.stock != null)
            Text(
              product.stock == 0
                  ? 'Нет в наличии'
                  : 'В наличии: ${product.stock} шт.',
            ),
          if (product.description.isNotEmpty) ...[
            const Divider(height: 36),
            Text('Описание', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(product.description, style: theme.textTheme.bodyLarge),
          ],
        ],
      ),
    );
  }
}
