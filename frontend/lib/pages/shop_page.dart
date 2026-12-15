import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/brand_theme.dart';
import '../widgets/product_card.dart';

class ShopPage extends StatelessWidget {
  final AppState state;
  const ShopPage({super.key, required this.state});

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
