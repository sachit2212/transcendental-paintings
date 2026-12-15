import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/whatsapp.dart';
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
    final isCompact = MediaQuery.of(context).size.width < 520;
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
                    right: product.featured ? 78 : 8,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: BrandColors.ivory.withOpacity(0.92),
                          border: Border.all(color: BrandColors.cobalt, width: 0.8),
                        ),
                        child: Text(
                          product.collection.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                            color: BrandColors.cobalt,
                          ),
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
              padding: EdgeInsets.all(isCompact ? 10 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: BrandTheme.displaySerif(size: isCompact ? 16 : 18, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Size: ${product.size}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: BrandColors.cobaltMuted),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Wrap(
                          spacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              '₹${product.priceInr.toStringAsFixed(0)}',
                              style: TextStyle(
                                fontSize: isCompact ? 16 : 18,
                                fontWeight: FontWeight.w700,
                                color: BrandColors.cobalt,
                              ),
                            ),
                            if (product.compareAtInr > product.priceInr)
                              Text(
                                '₹${product.compareAtInr.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  decoration: TextDecoration.lineThrough,
                                  color: BrandColors.cobaltMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      ElevatedButton(
                        onPressed: product.stock > 0 ? onAddToCart : null,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: isCompact ? 10 : 12,
                            vertical: isCompact ? 6 : 8,
                          ),
                          minimumSize: const Size(52, 34),
                          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        child: Text(product.stock > 0 ? 'Add' : 'Sold'),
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
  final screenW = MediaQuery.of(context).size.width;
  final isMobile = screenW < 640;

  showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: BrandColors.ivory,
      insetPadding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 40, vertical: 20),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: BrandColors.cobalt, width: 2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: LayoutBuilder(
            builder: (ctx, box) {
              final stackVertically = box.maxWidth < 600;
              final imageWidget = SizedBox(
                width: stackVertically ? box.maxWidth : 280,
                height: stackVertically ? 240 : 300,
                child: DoubleFrameBox(
                  padding: const EdgeInsets.all(6),
                  child: Image.network(
                    product.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 64),
                  ),
                ),
              );
              final detailsWidget = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.title, style: BrandTheme.displaySerif(size: isMobile ? 23 : 28)),
                  const SizedBox(height: 8),
                  const DiamondDivider(width: 180),
                  const SizedBox(height: 10),
                  Text(product.description, style: const TextStyle(fontSize: 14.5, height: 1.55)),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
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
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '₹${product.priceInr.toStringAsFixed(0)}',
                            style: BrandTheme.displaySerif(size: 28),
                          ),
                          if (product.compareAtInr > product.priceInr) ...[
                            const SizedBox(width: 10),
                            Text(
                              '₹${product.compareAtInr.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 15,
                                decoration: TextDecoration.lineThrough,
                                color: BrandColors.cobaltMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => openWhatsAppSupport(
                              message:
                                  'Namaste Drashti! I am interested in "${product.title}" (SKU: ${product.sku}, ₹${product.priceInr.toStringAsFixed(0)}).',
                            ),
                            icon: const Icon(Icons.chat, size: 17),
                            label: const Text('WhatsApp'),
                          ),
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
                ],
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          product.collection.toUpperCase(),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w600,
                            color: BrandColors.cobaltMuted,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close, color: BrandColors.cobalt),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (stackVertically) ...[
                    imageWidget,
                    const SizedBox(height: 16),
                    detailsWidget,
                  ] else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        imageWidget,
                        const SizedBox(width: 24),
                        Expanded(child: detailsWidget),
                      ],
                    ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}
