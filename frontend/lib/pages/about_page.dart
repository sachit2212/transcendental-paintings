import 'package:flutter/material.dart';
import '../services/whatsapp.dart';
import '../theme/brand_theme.dart';

class AboutPage extends StatelessWidget {
  final void Function(int tabIndex)? onNavigate;

  const AboutPage({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 20,
        vertical: isMobile ? 16 : 28,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: DoubleFrameBox(
            backgroundColor: BrandColors.surface,
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 18 : 44,
              vertical: isMobile ? 22 : 40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(60),
                  child: Image.network(
                    '/assets/catalog/brand-mandala-logo.jpg',
                    width: isMobile ? 76 : 96,
                    height: isMobile ? 76 : 96,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.spa_outlined,
                      size: 64,
                      color: BrandColors.cobalt,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'ABOUT THE ARTIST & STUDIO',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    letterSpacing: 2.2,
                    fontWeight: FontWeight.w700,
                    color: BrandColors.cobaltMuted,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Made by Drashti',
                  textAlign: TextAlign.center,
                  style: BrandTheme.scriptSignature(size: isMobile ? 34 : 42),
                ),
                const SizedBox(height: 12),
                DiamondDivider(width: isMobile ? 170 : 240),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(isMobile ? 16 : 24),
                  decoration: BoxDecoration(
                    color: BrandColors.parchmentBox,
                    border: Border.all(color: BrandColors.cobaltMuted),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FROM FILM & TELEVISION PRODUCTION TO HANDCRAFTED ART',
                        style: TextStyle(
                          fontSize: isMobile ? 11.5 : 12.5,
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w700,
                          color: BrandColors.cobalt,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Drashti is a seasoned media professional with hands-on experience as a producer across the Indian film and television industry.',
                        style: TextStyle(fontSize: 15.5, height: 1.7, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Her refined taste in art, visual framing, light, and colour harmony took shape through years of creative exposure in film and television—working closely and interacting with actors, singers, and performers at the peak of their profession.',
                        style: TextStyle(fontSize: 15, height: 1.75),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Today, Transcendental Paintings channels that studio-grade eye for detail into timeless handcrafted Lippan Art, Mirror Mosaic, and Dot Art—designed to bring warmth, reflection, and artisanal elegance into modern homes.',
                        style: TextStyle(fontSize: 15, height: 1.75),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 14,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    _pillarCard(
                      title: 'MEDIUMS',
                      detail: 'Lippan Art · Mirror Mosaic · Dot Art',
                    ),
                    _pillarCard(
                      title: 'CRAFT ETHOS',
                      detail: 'Tradition · Art · Timeless Beauty',
                    ),
                    _pillarCard(
                      title: 'STUDIO DESK',
                      detail: 'WhatsApp +91 9930643066 · @transcendental_paintings',
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    if (onNavigate != null)
                      ElevatedButton(
                        onPressed: () => onNavigate!(1),
                        child: const Text('Explore Art Catalogue'),
                      ),
                    if (onNavigate != null)
                      OutlinedButton(
                        onPressed: () => onNavigate!(4),
                        child: const Text('Request Custom Commission'),
                      ),
                    OutlinedButton.icon(
                      onPressed: () => openWhatsAppSupport(
                        message:
                            'Namaste Drashti! I read about your studio and would love to discuss an artwork.',
                      ),
                      icon: const Icon(Icons.chat, size: 17),
                      label: const Text('WhatsApp Studio'),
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

  Widget _pillarCard({required String title, required String detail}) {
    return Container(
      constraints: const BoxConstraints(minWidth: 220, maxWidth: 270),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: BrandColors.surface,
        border: Border.all(color: BrandColors.cobalt, width: 1),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 10.5,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w700,
              color: BrandColors.cobaltMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
