import 'package:flutter/material.dart';
import 'pages/about_page.dart';
import 'pages/blog_page.dart';
import 'pages/checkout_sheet.dart';
import 'pages/cms_page.dart';
import 'pages/home_page.dart';
import 'pages/shop_page.dart';
import 'pages/support_page.dart';
import 'services/web_bridge.dart';
import 'services/whatsapp.dart';
import 'state/app_state.dart';
import 'theme/brand_theme.dart';
import 'widgets/mandala_backdrop.dart';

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
  bool _showStudioLogin = false;

  static const int _aboutTab = 3;
  static const int _supportTab = 4;
  static const int _cmsTab = 5;

  @override
  void initState() {
    super.initState();
    final href = currentBrowserHref().toLowerCase();
    if (href.contains('cms=1') || href.endsWith('/cms') || href.contains('#/cms')) {
      _showStudioLogin = true;
      _tab = _cmsTab;
    } else if (href.contains('about=1') || href.endsWith('/about') || href.contains('#/about')) {
      _tab = _aboutTab;
    }
    _state.bootstrap();
  }

  void _navigate(int tabIndex, {String? collection}) {
    if (collection != null) {
      _state.setFilter(collection: collection);
    }
    setState(() => _tab = tabIndex);
  }

  void _toggleStudioLogin() {
    setState(() {
      _showStudioLogin = !_showStudioLogin;
      if (!_showStudioLogin && _tab == _cmsTab && !_state.cmsAuthenticated) {
        _tab = 0;
      } else if (_showStudioLogin) {
        _tab = _cmsTab;
      }
    });
  }

  void _hideAndLogoutCMS() {
    _state.logoutCMS();
    setState(() {
      _showStudioLogin = false;
      _tab = 0;
    });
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
          final width = MediaQuery.of(context).size.width;
          final isWide = width > 860;
          final isCompact = width < 480;
          final cmsVisible = _showStudioLogin || _state.cmsAuthenticated;
          final activeTab = (!cmsVisible && _tab == _cmsTab) ? 0 : _tab;
          final isAbout = activeTab == _aboutTab;

          final content = Column(
            children: [
              if (_state.error != null && !isAbout)
                Container(
                  width: double.infinity,
                  color: BrandColors.parchmentBox,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text('Staging API notice: ${_state.error}',
                      style: const TextStyle(color: BrandColors.danger, fontSize: 12)),
                ),
              Expanded(
                child: IndexedStack(
                  index: activeTab,
                  children: [
                    HomePage(
                      state: _state,
                      onNavigate: _navigate,
                      showStudioLogin: cmsVisible,
                      onToggleStudioLogin: _toggleStudioLogin,
                    ),
                    ShopPage(
                      state: _state,
                      onRequestCommission: () => _navigate(_supportTab),
                    ),
                    BlogPage(state: _state),
                    const AboutPage(),
                    SupportPage(state: _state),
                    CMSPage(
                      state: _state,
                      onHideCMS: _hideAndLogoutCMS,
                    ),
                  ],
                ),
              ),
            ],
          );

          return Scaffold(
            backgroundColor: isAbout ? Colors.black : BrandColors.ivory,
            appBar: AppBar(
              backgroundColor: isAbout ? Colors.black : BrandColors.ivory,
              foregroundColor: isAbout ? Colors.white : BrandColors.cobalt,
              toolbarHeight: isCompact ? 64 : 74,
              titleSpacing: isCompact ? 10 : 16,
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(2),
                child: Container(
                  height: 1.5,
                  color: isAbout ? Colors.white24 : BrandColors.cobalt,
                ),
              ),
              title: InkWell(
                onTap: () => _navigate(0),
                onLongPress: _toggleStudioLogin,
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.network(
                        '/assets/catalog/brand-mandala-logo.jpg',
                        width: isCompact ? 34 : 44,
                        height: isCompact ? 34 : 44,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.spa_outlined,
                          color: isAbout ? Colors.white : BrandColors.cobalt,
                        ),
                      ),
                    ),
                    SizedBox(width: isCompact ? 8 : 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'TRANSCENDENTAL PAINTINGS',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BrandTheme.displaySerif(
                              size: isWide ? 22 : (isCompact ? 13.5 : 16),
                              color: isAbout ? Colors.white : BrandColors.cobalt,
                            ),
                          ),
                          if (!isCompact)
                            Text(
                              'LIPPAN ART · MIRROR MOSAIC · DOT ART',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                letterSpacing: 1.6,
                                color: isAbout ? Colors.white60 : BrandColors.cobaltMuted,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                if (isWide) ...[
                  _navBtn('Home', 0, activeTab, isAbout),
                  _navBtn('Shop', 1, activeTab, isAbout),
                  _navBtn('Journal', 2, activeTab, isAbout),
                  _navBtn('About', _aboutTab, activeTab, isAbout),
                  _navBtn('Support', _supportTab, activeTab, isAbout),
                  if (cmsVisible) _navBtn('Studio Login', _cmsTab, activeTab, isAbout),
                  const SizedBox(width: 8),
                ],
                if (!isAbout)
                  Padding(
                    padding: EdgeInsets.only(right: isCompact ? 8 : 14),
                    child: ElevatedButton.icon(
                      onPressed: () => openCartCheckoutModal(context, _state),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: isCompact ? 10 : 16,
                          vertical: isCompact ? 8 : 12,
                        ),
                      ),
                      icon: const Icon(Icons.shopping_bag_outlined, size: 17),
                      label: Text(isCompact ? '(${_state.cartCount})' : 'Bag (${_state.cartCount})'),
                    ),
                  ),
              ],
            ),
            body: isAbout ? content : MandalaPageBackdrop(child: content),
            floatingActionButton: isAbout
                ? null
                : (isCompact
                    ? FloatingActionButton(
                        tooltip: 'WhatsApp Support ($studioWhatsAppDisplay)',
                        backgroundColor: const Color(0xFF25D366),
                        foregroundColor: Colors.white,
                        onPressed: () => openWhatsAppSupport(),
                        child: const Icon(Icons.chat),
                      )
                    : FloatingActionButton.extended(
                        tooltip: 'WhatsApp Support ($studioWhatsAppDisplay)',
                        backgroundColor: const Color(0xFF25D366),
                        foregroundColor: Colors.white,
                        onPressed: () => openWhatsAppSupport(),
                        icon: const Icon(Icons.chat),
                        label: const Text('WhatsApp Support', style: TextStyle(fontWeight: FontWeight.w700)),
                      )),
            bottomNavigationBar: isWide
                ? (isAbout
                    ? null
                    : Container(
                        color: BrandColors.parchmentBox,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: InkWell(
                                onTap: () => openWhatsAppSupport(),
                                child: const Text(
                                  'TRANSCENDENTAL PAINTINGS · Made by Drashti · WhatsApp $studioWhatsAppDisplay · @transcendental_paintings',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            TextButton.icon(
                              onPressed: _toggleStudioLogin,
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              icon: Icon(
                                cmsVisible ? Icons.visibility_off_outlined : Icons.lock_outline,
                                size: 14,
                                color: BrandColors.cobaltMuted,
                              ),
                              label: Text(
                                cmsVisible ? 'Hide Studio Login' : 'Studio Login',
                                style: const TextStyle(fontSize: 11.5, color: BrandColors.cobaltMuted),
                              ),
                            ),
                          ],
                        ),
                      ))
                : NavigationBarTheme(
                    data: NavigationBarThemeData(
                      labelTextStyle: WidgetStateProperty.all(
                        TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: isAbout ? Colors.white : BrandColors.cobaltDark,
                        ),
                      ),
                    ),
                    child: NavigationBar(
                      selectedIndex: activeTab,
                      onDestinationSelected: (i) => _navigate(i),
                      backgroundColor: isAbout ? const Color(0xFF111111) : BrandColors.parchmentBox,
                      indicatorColor: isAbout ? Colors.white24 : null,
                      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                      destinations: [
                        NavigationDestination(
                          icon: Icon(Icons.home_outlined, color: isAbout ? Colors.white70 : null),
                          label: 'Home',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.storefront_outlined, color: isAbout ? Colors.white70 : null),
                          label: 'Shop',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.menu_book_outlined, color: isAbout ? Colors.white70 : null),
                          label: 'Journal',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.lens_blur_outlined, color: isAbout ? Colors.white : null),
                          label: 'About',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.support_agent_outlined, color: isAbout ? Colors.white70 : null),
                          label: 'Support',
                        ),
                        if (cmsVisible)
                          NavigationDestination(
                            icon: Icon(Icons.dashboard_customize_outlined, color: isAbout ? Colors.white70 : null),
                            label: 'CMS',
                          ),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }

  Widget _navBtn(String label, int idx, int activeTab, bool isAbout) {
    final active = activeTab == idx;
    return TextButton(
      onPressed: () => _navigate(idx),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          letterSpacing: 1.2,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          decoration: active ? TextDecoration.underline : TextDecoration.none,
          color: isAbout ? Colors.white : BrandColors.cobalt,
        ),
      ),
    );
  }
}
