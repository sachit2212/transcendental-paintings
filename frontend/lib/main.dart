import 'package:flutter/material.dart';
import 'pages/blog_page.dart';
import 'pages/checkout_sheet.dart';
import 'pages/cms_page.dart';
import 'pages/home_page.dart';
import 'pages/shop_page.dart';
import 'pages/support_page.dart';
import 'state/app_state.dart';
import 'theme/brand_theme.dart';

void main() {
  runApp(const TranscendentalPaintingsApp());
}

class TranscendentalPaintingsApp extends StatefulWidget {
  const TranscendentalPaintingsApp({super.key});

  @override
  State<TranscendentalPaintingsApp> createState() => _TranscendentalPaintingsAppState();
}

class _TranscendentalPaintingsAppState extends State<TranscendentalPaintingsApp> {
  final AppState _state = AppState();
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _state.bootstrap();
  }

  void _navigate(int tabIndex, {String? collection}) {
    if (collection != null) {
      _state.setFilter(collection: collection);
    }
    setState(() => _tab = tabIndex);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Transcendental Paintings — Made by Drashti',
      debugShowCheckedModeBanner: false,
      theme: BrandTheme.light(),
      home: AnimatedBuilder(
        animation: _state,
        builder: (context, _) {
          final isWide = MediaQuery.of(context).size.width > 820;
          return Scaffold(
            appBar: AppBar(
              toolbarHeight: 74,
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(2),
                child: Container(height: 1.5, color: BrandColors.cobalt),
              ),
              title: InkWell(
                onTap: () => _navigate(0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.network(
                        '/assets/catalog/brand-mandala-logo.jpg',
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.spa_outlined, color: BrandColors.cobalt),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('TRANSCENDENTAL PAINTINGS', style: BrandTheme.displaySerif(size: isWide ? 22 : 16)),
                        const Text(
                          'LIPPAN ART · MIRROR MOSAIC · DOT ART',
                          style: TextStyle(fontSize: 10, letterSpacing: 1.8, color: BrandColors.cobaltMuted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                if (isWide) ...[
                  _navBtn('Home', 0),
                  _navBtn('Shop', 1),
                  _navBtn('Journal & SEO', 2),
                  _navBtn('Support', 3),
                  _navBtn('Studio CMS', 4),
                  const SizedBox(width: 8),
                ],
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: ElevatedButton.icon(
                    onPressed: () => openCartCheckoutModal(context, _state),
                    icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                    label: Text('Bag (${_state.cartCount})'),
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                if (_state.error != null)
                  Container(
                    width: double.infinity,
                    color: BrandColors.parchmentBox,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text('Staging API notice: ${_state.error}',
                        style: const TextStyle(color: BrandColors.danger, fontSize: 12)),
                  ),
                Expanded(
                  child: IndexedStack(
                    index: _tab,
                    children: [
                      HomePage(state: _state, onNavigate: _navigate),
                      ShopPage(state: _state),
                      BlogPage(state: _state),
                      SupportPage(state: _state),
                      CMSPage(state: _state),
                    ],
                  ),
                ),
              ],
            ),
            bottomNavigationBar: isWide
                ? Container(
                    color: BrandColors.parchmentBox,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('TRANSCENDENTAL PAINTINGS · Made by Drashti · +91 9930643066 · @transcendental_paintings',
                            style: TextStyle(fontSize: 12)),
                        Text(
                          'Staging (${_state.health['storeMode'] ?? 'init'} · ${_state.health['paymentMode'] ?? 'sandbox'})',
                          style: const TextStyle(fontSize: 11, color: BrandColors.cobaltMuted),
                        ),
                      ],
                    ),
                  )
                : NavigationBar(
                    selectedIndex: _tab,
                    onDestinationSelected: (i) => _navigate(i),
                    backgroundColor: BrandColors.parchmentBox,
                    destinations: const [
                      NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
                      NavigationDestination(icon: Icon(Icons.storefront_outlined), label: 'Shop'),
                      NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Journal'),
                      NavigationDestination(icon: Icon(Icons.support_agent_outlined), label: 'Support'),
                      NavigationDestination(icon: Icon(Icons.dashboard_customize_outlined), label: 'CMS'),
                    ],
                  ),
          );
        },
      ),
    );
  }

  Widget _navBtn(String label, int idx) {
    final active = _tab == idx;
    return TextButton(
      onPressed: () => _navigate(idx),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          letterSpacing: 1.2,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          decoration: active ? TextDecoration.underline : TextDecoration.none,
          color: BrandColors.cobalt,
        ),
      ),
    );
  }
}
