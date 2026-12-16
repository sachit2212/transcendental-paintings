import 'package:flutter/material.dart';

class BrandColors {
  static const Color ivory = Color(0xFFFCFBFA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color parchmentBox = Color(0xFFF6F3EB);
  static const Color cobalt = Color(0xFF123985);
  static const Color cobaltDark = Color(0xFF0B2760);
  static const Color cobaltMuted = Color(0xFF47649E);
  static const Color gold = Color(0xFFC59B3B);
  static const Color borderLight = Color(0xFFD5CEBA);
  static const Color success = Color(0xFF1E6F50);
  static const Color warning = Color(0xFFB4690E);
  static const Color danger = Color(0xFFA62639);
}

class BrandTheme {
  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: BrandColors.ivory,
      colorScheme: ColorScheme.fromSeed(
        seedColor: BrandColors.cobalt,
        primary: BrandColors.cobalt,
        secondary: BrandColors.gold,
        surface: BrandColors.surface,
      ),
      textTheme: base.textTheme.apply(
        fontFamily: 'Lora',
        bodyColor: BrandColors.cobaltDark,
        displayColor: BrandColors.cobalt,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: BrandColors.ivory,
        foregroundColor: BrandColors.cobalt,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: BrandColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: BrandColors.cobalt, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: BrandColors.cobaltMuted),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: BrandColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: BrandColors.cobalt, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: BrandColors.cobalt,
          foregroundColor: BrandColors.ivory,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: BrandColors.cobalt,
          side: const BorderSide(color: BrandColors.cobalt),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
      ),
    );
  }

  static TextStyle displaySerif({double size = 32, FontWeight weight = FontWeight.w700, Color color = BrandColors.cobalt}) {
    return TextStyle(
      fontFamily: 'Cormorant Garamond',
      fontSize: size,
      fontWeight: weight,
      letterSpacing: 1.4,
      color: color,
    );
  }

  static TextStyle scriptSignature({double size = 24, Color color = BrandColors.cobalt}) {
    return TextStyle(
      fontFamily: 'Dancing Script',
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: color,
    );
  }
}

class DiamondDivider extends StatelessWidget {
  final double width;
  const DiamondDivider({super.key, this.width = 240});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Row(
        children: [
          const Expanded(child: Divider(color: BrandColors.cobaltMuted, thickness: 1)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Transform.rotate(
              angle: 0.785398,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: BrandColors.cobalt,
                  border: Border.all(color: BrandColors.gold, width: 1),
                ),
              ),
            ),
          ),
          const Expanded(child: Divider(color: BrandColors.cobaltMuted, thickness: 1)),
        ],
      ),
    );
  }
}

class DoubleFrameBox extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;

  const DoubleFrameBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.backgroundColor = BrandColors.surface,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor.withOpacity(0.88),
        border: Border.all(color: BrandColors.cobalt, width: 1.5),
      ),
      padding: const EdgeInsets.all(4),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: BrandColors.cobaltMuted, width: 0.8),
        ),
        padding: padding,
        child: child,
      ),
    );
  }
}
