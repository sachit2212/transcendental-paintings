import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/brand_theme.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onAddToCart;
  final VoidCallback onTap;

  const ProductCard({
    super.key,
    required this.product,
    required this.onAddToCart,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: BrandColors.surface,
          border: Border.all(color: BrandColors.cobalt, width: 1.1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: BrandColors.parchmentBox,
                    child: Image.network(
                      product.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(Icons.palette_outlined, size: 48, color: BrandColors.cobaltMuted),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: BrandColors.ivory.withOpacity(0.92),
                        border: Border.all(color: BrandColors.cobalt, width: 0.8),
                      ),
                      child: Text(
                        product.collection.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.9,
                          color: BrandColors.cobalt,
                        ),
                      ),
                    ),
                  ),
                  if (product.featured)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        color: BrandColors.cobalt,
                        child: const Text(
                          'SIGNATURE',
                          style: TextStyle(
                            fontSize: 9,
                            color: BrandColors.ivory,
                            letterSpacing: 1.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: BrandTheme.displaySerif(size: 18, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Size: ${product.size}',
                    style: const TextStyle(fontSize: 12, color: BrandColors.cobaltMuted),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            '₹${product.priceInr.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: BrandColors.cobalt,
                            ),
                          ),
                          if (product.compareAtInr > product.priceInr) ...[
                            const SizedBox(width: 6),
                            Text(
                              '₹${product.compareAtInr.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 12,
                                decoration: TextDecoration.lineThrough,
                                color: BrandColors.cobaltMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                      ElevatedButton(
                        onPressed: product.stock > 0 ? onAddToCart : null,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        child: Text(product.stock > 0 ? 'Add' : 'Sold Out'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void showProductDetailDialog(BuildContext context, Product product, VoidCallback onAdd) {
  showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: BrandColors.ivory,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: BrandColors.cobalt, width: 2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    product.collection.toUpperCase(),
                    style: const TextStyle(letterSpacing: 1.5, fontWeight: FontWeight.w600, color: BrandColors.cobaltMuted),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close, color: BrandColors.cobalt),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 24,
                runSpacing: 20,
                children: [
                  SizedBox(
                    width: 300,
                    height: 320,
                    child: DoubleFrameBox(
                      padding: const EdgeInsets.all(6),
                      child: Image.network(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 64),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 380,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.title, style: BrandTheme.displaySerif(size: 28)),
                        const SizedBox(height: 10),
                        const DiamondDivider(width: 200),
                        const SizedBox(height: 12),
                        Text(product.description, style: const TextStyle(fontSize: 15, height: 1.6)),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: BrandColors.parchmentBox,
                            border: Border.all(color: BrandColors.cobaltMuted),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(product.collection.toUpperCase(),
                                  style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.1)),
                              const SizedBox(height: 4),
                              Text('Size: ${product.size}'),
                              Text('Medium: ${product.medium}'),
                              Text('SKU: ${product.sku}  •  In Stock: ${product.stock}'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Text(
                              '₹${product.priceInr.toStringAsFixed(0)}',
                              style: BrandTheme.displaySerif(size: 30),
                            ),
                            if (product.compareAtInr > product.priceInr) ...[
                              const SizedBox(width: 10),
                              Text(
                                '₹${product.compareAtInr.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  decoration: TextDecoration.lineThrough,
                                  color: BrandColors.cobaltMuted,
                                ),
                              ),
                            ],
                            const Spacer(),
                            ElevatedButton.icon(
                              onPressed: product.stock > 0
                                  ? () {
                                      onAdd();
                                      Navigator.of(ctx).pop();
                                    }
                                  : null,
                              icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                              label: const Text('Add to Bag'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
