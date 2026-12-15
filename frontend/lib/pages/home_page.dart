import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/brand_theme.dart';
import '../widgets/product_card.dart';

class HomePage extends StatelessWidget {
  final AppState state;
  final void Function(int tabIndex, {String? collection}) onNavigate;

  const HomePage({
    super.key,
    required this.state,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final featured = state.publicProducts.where((p) => p.featured).take(6).toList();
    final isWide = MediaQuery.of(context).size.width > 860;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cover Frame matching PPT Slide 1
              DoubleFrameBox(
                padding: EdgeInsets.symmetric(horizontal: isWide ? 48 : 20, vertical: isWide ? 42 : 24),
                child: isWide
                    ? Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(180),
                            child: Image.network(
                              '/assets/catalog/brand-mandala-cover.jpg',
                              width: 280,
                              height: 280,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(Icons.flare, size: 140, color: BrandColors.cobalt),
                            ),
                          ),
                          const SizedBox(width: 48),
                          Expanded(child: _heroTextColumn()),
                        ],
                      )
                    : Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(120),
                            child: Image.network(
                              '/assets/catalog/brand-mandala-cover.jpg',
                              width: 190,
                              height: 190,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _heroTextColumn(),
                        ],
                      ),
              ),
              const SizedBox(height: 36),

              // Collections Ribbon
              Center(
                child: Column(
                  children: [
                    Text('CURATED COLLECTIONS', style: BrandTheme.displaySerif(size: 28)),
                    const SizedBox(height: 8),
                    const DiamondDivider(),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: state.collections.where((c) => c != 'All').map((col) {
                  return InkWell(
                    onTap: () => onNavigate(1, collection: col),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      decoration: BoxDecoration(
                        color: BrandColors.parchmentBox,
                        border: Border.all(color: BrandColors.cobalt, width: 1),
                      ),
                      child: Text(
                        col.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 12,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                          color: BrandColors.cobalt,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 40),

              // Featured Pieces
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('SIGNATURE HANDCRAFTED PIECES', style: BrandTheme.displaySerif(size: 26)),
                  TextButton(
                    onPressed: () => onNavigate(1),
                    child: const Text('Explore All Artworks →'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (state.loading)
                const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isWide ? 3 : (MediaQuery.of(context).size.width > 560 ? 2 : 1),
                    crossAxisSpacing: 18,
                    mainAxisSpacing: 18,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: featured.length,
                  itemBuilder: (ctx, idx) {
                    final p = featured[idx];
                    return ProductCard(
                      product: p,
                      onAddToCart: () {
                        state.addToCart(p);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${p.title} added to your bag')),
                        );
                      },
                      onTap: () => showProductDetailDialog(ctx, p, () => state.addToCart(p)),
                    );
                  },
                ),
              const SizedBox(height: 44),

              // Studio Story & Editorial CTA
              DoubleFrameBox(
                backgroundColor: BrandColors.parchmentBox,
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    Text('TRADITION · ART · TIMELESS BEAUTY',
                        style: const TextStyle(letterSpacing: 2.2, fontWeight: FontWeight.w700, fontSize: 12)),
                    const SizedBox(height: 12),
                    Text('Crafted by Hand, Inspired by Heritage', style: BrandTheme.displaySerif(size: 28)),
                    const SizedBox(height: 12),
                    const Text(
                      'Each mandala, mirror mosaic, illuminated Jarokha, coaster, T-light holder, and wall clock is thoughtfully handmade in India using Lippan clay relief, hand-placed mirrors, and precision dot artistry.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, height: 1.6),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 16,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: () => onNavigate(2),
                          child: const Text('Read Art & Styling Journal'),
                        ),
                        OutlinedButton(
                          onPressed: () => onNavigate(3),
                          child: const Text('Request Custom Commission'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Center(
                child: Column(
                  children: [
                    Text('Made by Drashti', style: BrandTheme.scriptSignature(size: 26)),
                    const SizedBox(height: 6),
                    const Text('📞 +91 9930643066   |   Instagram: @transcendental_paintings',
                        style: TextStyle(fontSize: 13, color: BrandColors.cobaltMuted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heroTextColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'TRANSCENDENTAL',
          textAlign: TextAlign.center,
          style: BrandTheme.displaySerif(size: 40, weight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'P  A  I  N  T  I  N  G  S',
          style: TextStyle(fontSize: 16, letterSpacing: 4.5, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        const Text(
          'LIPPAN ART   ·   MIRROR MOSAIC   ·   DOT ART',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, letterSpacing: 2.0, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        const Text(
          'Handcrafted Art | Timeless Beauty',
          style: TextStyle(fontSize: 18, fontStyle: FontStyle.italic),
        ),
        const SizedBox(height: 14),
        const DiamondDivider(width: 240),
        const SizedBox(height: 12),
        Text('Made by Drashti', style: BrandTheme.scriptSignature(size: 26)),
        const SizedBox(height: 18),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => onNavigate(1),
              child: const Text('SHOP ART CATALOGUE'),
            ),
            OutlinedButton(
              onPressed: () => onNavigate(2),
              child: const Text('EXPLORE BLOG GUIDES'),
            ),
          ],
        ),
      ],
    );
  }
}
