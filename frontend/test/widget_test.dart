import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:transcendental_paintings_web/models/models.dart';
import 'package:transcendental_paintings_web/theme/brand_theme.dart';
import 'package:transcendental_paintings_web/widgets/product_card.dart';

void main() {
  testWidgets('ProductCard renders title, collection, size, and INR price', (tester) async {
    final sample = Product(
      id: 'prod_1',
      slug: 'mirror-mosaic-mini-4in',
      sku: 'TP-MOS-008',
      title: 'Mirror Mosaic Mini Edition (4")',
      collection: 'Mirror Mosaic',
      category: 'Mirror Mosaic Art',
      description: 'Compact 4-inch piece',
      priceInr: 130,
      compareAtInr: 180,
      size: '4 inches (diameter)',
      medium: 'Lippan art, mirror mosaic, dot art',
      stock: 10,
      imageUrl: '/assets/catalog/mosaic-emerald-green.jpg',
      galleryUrls: const ['/assets/catalog/mosaic-emerald-green.jpg'],
      isListed: true,
      featured: true,
      tags: const ['mirror-mosaic'],
      seoTitle: '',
      seoDescription: '',
    );

    var added = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: BrandTheme.light(),
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 360,
            child: ProductCard(
              product: sample,
              onAddToCart: () => added = true,
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Mirror Mosaic Mini Edition (4")'), findsOneWidget);
    expect(find.text('MIRROR MOSAIC'), findsOneWidget);
    expect(find.text('₹130'), findsOneWidget);
    await tester.tap(find.text('Add'));
    expect(added, isTrue);
  });
}
