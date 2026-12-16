import 'package:flutter/material.dart';
import '../services/whatsapp.dart';
import '../state/app_state.dart';
import '../theme/brand_theme.dart';
import '../widgets/mandala_backdrop.dart';
import '../widgets/product_card.dart';

class HomePage extends StatelessWidget {
  final AppState state;
  final void Function(int tabIndex, {String? collection}) onNavigate;
  final bool showStudioLogin;
  final VoidCallback? onToggleStudioLogin;

  const HomePage({
    super.key,
    required this.state,
    required this.onNavigate,
    this.showStudioLogin = false,
    this.onToggleStudioLogin,
  });

  @override
  Widget build(BuildContext context) {
    final featured = state.publicProducts.where((p) => p.featured).take(6).toList();
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 860;
    final isMobile = width < 560;
    final cols = isWide ? 3 : (width > 560 ? 2 : 1);

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 20, vertical: isMobile ? 14 : 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cover Frame matching PPT Slide 1 + Translucent Reference Mandala Backdrop
              DoubleFrameBox(
                padding: EdgeInsets.zero,
                backgroundColor: Colors.white.withOpacity(0.90),
                child: MandalaBannerBackdrop(
                  doubleLeftRosette: true,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 48 : (isMobile ? 16 : 24),
                      vertical: isWide ? 42 : (isMobile ? 22 : 28),
                    ),
                    child: isWide
                        ? Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(180),
                                child: Image.network(
                                  '/assets/catalog/brand-mandala-cover.jpg',
                                  width: 265,
                                  height: 265,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(Icons.flare, size: 140, color: BrandColors.cobalt),
                                ),
                              ),
                              const SizedBox(width: 44),
                              Expanded(child: _heroTextColumn(isMobile: false)),
                            ],
                          )
                        : Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(120),
                                child: Image.network(
                                  '/assets/catalog/brand-mandala-cover.jpg',
                                  width: isMobile ? 150 : 190,
                                  height: isMobile ? 150 : 190,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _heroTextColumn(isMobile: isMobile),
                            ],
                          ),
                  ),
                ),
              ),
              SizedBox(height: isMobile ? 24 : 36),

              // Collections Ribbon
              Center(
                child: Column(
                  children: [
                    Text('CURATED COLLECTIONS',
                        textAlign: TextAlign.center,
                        style: BrandTheme.displaySerif(size: isMobile ? 22 : 28)),
                    const SizedBox(height: 8),
                    DiamondDivider(width: isMobile ? 170 : 240),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: isMobile ? 8 : 12,
                runSpacing: isMobile ? 8 : 12,
                alignment: WrapAlignment.center,
                children: state.collections.where((c) => c != 'All').map((col) {
                  return InkWell(
                    onTap: () => onNavigate(1, collection: col),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 12 : 18,
                        vertical: isMobile ? 9 : 12,
                      ),
                      decoration: BoxDecoration(
                        color: BrandColors.parchmentBox,
                        border: Border.all(color: BrandColors.cobalt, width: 1),
                      ),
                      child: Text(
                        col.toUpperCase(),
                        style: TextStyle(
                          fontSize: isMobile ? 11 : 12,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w700,
                          color: BrandColors.cobalt,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: isMobile ? 28 : 40),

              // Featured Pieces
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text('SIGNATURE HANDCRAFTED PIECES', style: BrandTheme.displaySerif(size: isMobile ? 20 : 26)),
                  TextButton(
                    onPressed: () => onNavigate(1),
                    child: const Text('Explore All Artworks →'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (state.loading)
                const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: cols == 1 ? 0.92 : 0.78,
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
              SizedBox(height: isMobile ? 28 : 44),

              // Studio Story & Editorial CTA
              DoubleFrameBox(
                backgroundColor: BrandColors.parchmentBox,
                padding: EdgeInsets.all(isMobile ? 18 : 28),
                child: Column(
                  children: [
                    const Text(
                      'TRADITION · ART · TIMELESS BEAUTY',
                      textAlign: TextAlign.center,
                      style: TextStyle(letterSpacing: 2.0, fontWeight: FontWeight.w700, fontSize: 11.5),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Crafted by Hand, Inspired by Heritage',
                      textAlign: TextAlign.center,
                      style: BrandTheme.displaySerif(size: isMobile ? 22 : 28),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Each mandala, mirror mosaic, illuminated Jarokha, coaster, T-light holder, and wall clock is thoughtfully handmade in India using Lippan clay relief, hand-placed mirrors, and precision dot artistry.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14.5, height: 1.6),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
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
              const SizedBox(height: 22),
              Center(
                child: Column(
                  children: [
                    Text('Made by Drashti', style: BrandTheme.scriptSignature(size: 25)),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () => openWhatsAppSupport(),
                      child: const Text(
                        '💬 WhatsApp Support: +91 9930643066  ·  Instagram: @transcendental_paintings',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: BrandColors.cobalt,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    if (onToggleStudioLogin != null) ...[
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: onToggleStudioLogin,
                        icon: Icon(
                          showStudioLogin ? Icons.visibility_off_outlined : Icons.lock_outline,
                          size: 14,
                          color: BrandColors.cobaltMuted,
                        ),
                        label: Text(
                          showStudioLogin ? 'Hide Studio Login' : 'Studio Login',
                          style: const TextStyle(fontSize: 11.5, color: BrandColors.cobaltMuted),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heroTextColumn({required bool isMobile}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'TRANSCENDENTAL',
          textAlign: TextAlign.center,
          style: BrandTheme.displaySerif(size: isMobile ? 26 : 40, weight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'P  A  I  N  T  I  N  G  S',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isMobile ? 12.5 : 16,
            letterSpacing: isMobile ? 2.8 : 4.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'LIPPAN ART  ·  MIRROR MOSAIC  ·  DOT ART',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11.5, letterSpacing: 1.6, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          'Handcrafted Art | Timeless Beauty',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: isMobile ? 15.5 : 18, fontStyle: FontStyle.italic),
        ),
        const SizedBox(height: 12),
        DiamondDivider(width: isMobile ? 170 : 240),
        const SizedBox(height: 10),
        Text('Made by Drashti', style: BrandTheme.scriptSignature(size: isMobile ? 23 : 26)),
        const SizedBox(height: 16),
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
