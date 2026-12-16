import 'package:flutter/material.dart';
import '../services/whatsapp.dart';
import '../state/app_state.dart';
import '../theme/brand_theme.dart';
import '../widgets/mandala_backdrop.dart';
import '../widgets/product_card.dart';

class ShopPage extends StatelessWidget {
  final AppState state;
  final VoidCallback? onRequestCommission;

  const ShopPage({super.key, required this.state, this.onRequestCommission});

  @override
  Widget build(BuildContext context) {
    final products = state.filteredProducts;
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;
    final cols = width > 1050 ? 4 : (width > 740 ? 3 : (width > 480 ? 2 : 1));

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 20, vertical: isMobile ? 16 : 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1220),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isMobile) ...[
                Text('ART CATALOGUE', style: BrandTheme.displaySerif(size: 25)),
                const SizedBox(height: 4),
                Text(
                  'Showing ${products.length} handcrafted listed pieces',
                  style: const TextStyle(color: BrandColors.cobaltMuted, fontSize: 13),
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search Lippan, Jarokha, Elephant...',
                    prefixIcon: Icon(Icons.search, color: BrandColors.cobalt),
                    isDense: true,
                  ),
                  onChanged: (val) => state.setFilter(search: val),
                ),
              ] else
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ART CATALOGUE', style: BrandTheme.displaySerif(size: 32)),
                        const SizedBox(height: 4),
                        Text(
                          'Showing ${products.length} handcrafted listed pieces',
                          style: const TextStyle(color: BrandColors.cobaltMuted),
                        ),
                      ],
                    ),
                    SizedBox(
                      width: 300,
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Search Lippan, Jarokha, Elephant...',
                          prefixIcon: Icon(Icons.search, color: BrandColors.cobalt),
                          isDense: true,
                        ),
                        onChanged: (val) => state.setFilter(search: val),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: state.collections.map((col) {
                    final selected = state.activeCollection == col;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(col),
                        selected: selected,
                        selectedColor: BrandColors.cobalt,
                        backgroundColor: BrandColors.parchmentBox,
                        labelStyle: TextStyle(
                          color: selected ? BrandColors.ivory : BrandColors.cobalt,
                          fontWeight: FontWeight.w600,
                          fontSize: isMobile ? 12 : 13,
                        ),
                        onSelected: (_) => state.setFilter(collection: col),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              _CommissionsAndBulkBanner(
                isMobile: isMobile,
                onRequestCommission: onRequestCommission,
              ),
              const SizedBox(height: 18),
              if (products.isEmpty)
                DoubleFrameBox(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          const Text('No listed pieces match your filter.', style: TextStyle(fontSize: 16)),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () => state.setFilter(collection: 'All', search: ''),
                            child: const Text('Reset Filters'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: isMobile ? 12 : 16,
                    mainAxisSpacing: isMobile ? 12 : 16,
                    childAspectRatio: cols == 1 ? 0.90 : (cols == 2 ? 0.72 : 0.75),
                  ),
                  itemCount: products.length,
                  itemBuilder: (ctx, idx) {
                    final p = products[idx];
                    return ProductCard(
                      product: p,
                      onAddToCart: () {
                        state.addToCart(p);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${p.title} added to bag')),
                        );
                      },
                      onTap: () => showProductDetailDialog(ctx, p, () => state.addToCart(p)),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CommissionsAndBulkBanner extends StatelessWidget {
  final bool isMobile;
  final VoidCallback? onRequestCommission;

  const _CommissionsAndBulkBanner({
    required this.isMobile,
    this.onRequestCommission,
  });

  @override
  Widget build(BuildContext context) {
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              color: BrandColors.cobalt,
              child: const Text(
                'BESPOKE & BULK STUDIO',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                  color: BrandColors.ivory,
                ),
              ),
            ),
            const Text(
              'WEDDINGS · DIWALI HAMPERS · CUSTOM WALL ART',
              style: TextStyle(
                fontSize: 10.5,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w700,
                color: BrandColors.cobaltMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Special Commissions & Bulk Orders',
          style: BrandTheme.displaySerif(size: isMobile ? 21 : 26),
        ),
        const SizedBox(height: 4),
        const Text(
          'Commission custom-sized Lippan mandalas in your interior palette, or order 15–200+ handcrafted Mirror Mosaic return gifts, coasters & T-light hampers starting at ₹130/piece with keepsake packaging.',
          style: TextStyle(fontSize: 13.5, height: 1.5),
        ),
      ],
    );

    final actions = Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        if (onRequestCommission != null)
          ElevatedButton.icon(
            onPressed: onRequestCommission,
            icon: const Icon(Icons.auto_awesome_outlined, size: 17),
            label: const Text('Request Quote / Commission'),
          ),
        OutlinedButton.icon(
          onPressed: () => openWhatsAppSupport(
            message:
                'Namaste Drashti! I would like to inquire about a Special Commission or Bulk Order from the Art Catalogue.',
          ),
          icon: const Icon(Icons.chat, size: 17),
          label: const Text('WhatsApp Bulk Desk'),
        ),
      ],
    );

    return DoubleFrameBox(
      backgroundColor: Colors.white.withOpacity(0.90),
      padding: EdgeInsets.zero,
      child: MandalaBannerBackdrop(
        doubleLeftRosette: true,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 26,
            vertical: isMobile ? 16 : 22,
          ),
          child: LayoutBuilder(
            builder: (ctx, box) {
              if (box.maxWidth < 700) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    copy,
                    const SizedBox(height: 12),
                    actions,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: copy),
                  const SizedBox(width: 24),
                  actions,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
