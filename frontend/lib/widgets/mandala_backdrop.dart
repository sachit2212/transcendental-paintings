import 'dart:math' as math;
import 'package:flutter/material.dart';

class ReferenceMandalaColors {
  static const Color canvas = Color(0xFFFCFBFA);
  static const Color deepIndigo = Color(0xFF0F5284);
  static const Color cerulean = Color(0xFF5CA4C9);
}

/// Renders the uploaded blue geometric mandala reference (`/assets/catalog/bg-mandala-ref.jpg`)
/// at translucent watermark opacity with `BlendMode.multiply` so white paper melts cleanly
/// into the canvas, plus a crisp geometric vector fallback when offline or in widget tests.
class _TranslucentReferenceMandala extends StatelessWidget {
  final double size;
  final double opacity;

  const _TranslucentReferenceMandala({
    required this.size,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: SizedBox(
        width: size,
        height: size,
        child: Image.network(
          '/assets/catalog/bg-mandala-ref.jpg',
          fit: BoxFit.contain,
          color: Colors.white,
          colorBlendMode: BlendMode.multiply,
          errorBuilder: (_, __, ___) => CustomPaint(
            painter: _GeometricBlueMandalaPainter(),
            size: Size(size, size),
          ),
        ),
      ),
    );
  }
}

class _GeometricBlueMandalaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.48;
    if (radius <= 0) return;

    final indigoStroke = Paint()
      ..color = ReferenceMandalaColors.deepIndigo
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, radius * 0.012);
    final indigoFill = Paint()..color = ReferenceMandalaColors.deepIndigo;
    final ceruleanFill = Paint()..color = ReferenceMandalaColors.cerulean;

    // Outer sunburst triangle crown (36 spikes)
    const spikes = 36;
    for (int i = 0; i < spikes; i++) {
      final a1 = (i * 2 * math.pi) / spikes;
      final a2 = ((i + 0.5) * 2 * math.pi) / spikes;
      final a3 = ((i + 1) * 2 * math.pi) / spikes;
      final p1 = Offset(center.dx + math.cos(a1) * radius * 0.89, center.dy + math.sin(a1) * radius * 0.89);
      final tip = Offset(center.dx + math.cos(a2) * radius, center.dy + math.sin(a2) * radius);
      final p3 = Offset(center.dx + math.cos(a3) * radius * 0.89, center.dy + math.sin(a3) * radius * 0.89);
      final tri = Path()
        ..moveTo(p1.dx, p1.dy)
        ..lineTo(tip.dx, tip.dy)
        ..lineTo(p3.dx, p3.dy)
        ..close();
      canvas.drawPath(tri, i.isEven ? indigoFill : ceruleanFill);
    }

    // Concentric framing rings
    canvas.drawCircle(center, radius * 0.89, indigoStroke);
    canvas.drawCircle(center, radius * 0.83, indigoStroke);
    canvas.drawCircle(center, radius * 0.74, indigoStroke);

    // 8-point geometric star + cerulean corner triangles
    const points = 8;
    for (int i = 0; i < points; i++) {
      final a = (i * 2 * math.pi) / points;
      final tip = Offset(center.dx + math.cos(a) * radius * 0.73, center.dy + math.sin(a) * radius * 0.73);
      final left = Offset(center.dx + math.cos(a - 0.36) * radius * 0.42, center.dy + math.sin(a - 0.36) * radius * 0.42);
      final right = Offset(center.dx + math.cos(a + 0.36) * radius * 0.42, center.dy + math.sin(a + 0.36) * radius * 0.42);

      final starArm = Path()
        ..moveTo(left.dx, left.dy)
        ..lineTo(tip.dx, tip.dy)
        ..lineTo(right.dx, right.dy)
        ..close();
      canvas.drawPath(starArm, indigoStroke);
      canvas.drawCircle(
        Offset(center.dx + math.cos(a) * radius * 0.56, center.dy + math.sin(a) * radius * 0.56),
        radius * 0.045,
        ceruleanFill,
      );
    }

    // Inner double rings + central 8-petal lotus
    canvas.drawCircle(center, radius * 0.40, indigoStroke);
    canvas.drawCircle(center, radius * 0.32, indigoStroke);
    for (int i = 0; i < points; i++) {
      final a = (i * 2 * math.pi) / points;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(a);
      final petal = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(radius * 0.14, -radius * 0.08, radius * 0.24, 0)
        ..quadraticBezierTo(radius * 0.14, radius * 0.08, 0, 0)
        ..close();
      canvas.drawPath(petal, indigoStroke);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Full-page translucent geometric mandala backdrop over crisp ivory canvas.
class MandalaPageBackdrop extends StatelessWidget {
  final Widget child;
  const MandalaPageBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: ReferenceMandalaColors.canvas),
        IgnorePointer(
          child: LayoutBuilder(
            builder: (ctx, box) {
              final w = box.maxWidth;
              final h = box.maxHeight;
              final isMobile = w < 600;
              final heroSize = isMobile ? w * 0.92 : math.min(w, h) * 0.82;
              final cornerSize = isMobile ? w * 0.58 : 340.0;

              return Stack(
                fit: StackFit.expand,
                children: [
                  // Soft large centered translucent mandala watermark
                  Center(
                    child: _TranslucentReferenceMandala(
                      size: heroSize,
                      opacity: isMobile ? 0.075 : 0.085,
                    ),
                  ),
                  // Subtle top-left corner mandala echo
                  Positioned(
                    top: -cornerSize * 0.34,
                    left: -cornerSize * 0.34,
                    child: _TranslucentReferenceMandala(
                      size: cornerSize,
                      opacity: isMobile ? 0.09 : 0.11,
                    ),
                  ),
                  // Subtle bottom-right corner mandala echo
                  Positioned(
                    bottom: -cornerSize * 0.34,
                    right: -cornerSize * 0.34,
                    child: _TranslucentReferenceMandala(
                      size: cornerSize,
                      opacity: isMobile ? 0.09 : 0.11,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        child,
      ],
    );
  }
}

/// Translucent mandala card/banner backdrop using the blue geometric reference mandala.
class MandalaBannerBackdrop extends StatelessWidget {
  final Widget child;
  final bool doubleLeftRosette;

  const MandalaBannerBackdrop({
    super.key,
    required this.child,
    this.doubleLeftRosette = true,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Stack(
        children: [
          Positioned.fill(
            child: ColoredBox(color: Colors.white.withOpacity(0.92)),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: LayoutBuilder(
                builder: (ctx, box) {
                  final isCompact = box.maxWidth < 600;
                  final size = isCompact
                      ? math.min(box.maxWidth * 0.65, 220.0)
                      : math.min(box.maxHeight * 1.18, 360.0);
                  return Stack(
                    children: [
                      Positioned(
                        left: -size * 0.32,
                        top: (box.maxHeight - size) / 2,
                        child: _TranslucentReferenceMandala(
                          size: size,
                          opacity: isCompact ? 0.13 : 0.18,
                        ),
                      ),
                      if (doubleLeftRosette)
                        Positioned(
                          right: -size * 0.34,
                          top: (box.maxHeight - size) / 2,
                          child: _TranslucentReferenceMandala(
                            size: size,
                            opacity: isCompact ? 0.10 : 0.14,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
