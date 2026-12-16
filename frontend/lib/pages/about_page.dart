import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Full-page About view displaying only the portrait image with an interactive
/// optical fisheye lens distortion that zooms in and out smoothly on scroll.
class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  final ScrollController _scrollCtrl = ScrollController();
  ui.Image? _image;
  double _scrollProgress = 0.0; // 0.0 .. 1.0

  @override
  void initState() {
    super.initState();
    _loadImage();
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final max = _scrollCtrl.position.maxScrollExtent;
    final next = max > 0 ? (_scrollCtrl.offset / max).clamp(0.0, 1.0) : 0.0;
    if ((next - _scrollProgress).abs() > 0.001) {
      setState(() => _scrollProgress = next);
    }
  }

  void _loadImage() {
    const provider = NetworkImage('/assets/catalog/about-portrait.jpg');
    final stream = provider.resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (ImageInfo info, bool _) {
        if (mounted) {
          setState(() => _image = info.image);
        }
        stream.removeListener(listener);
      },
      onError: (Object _, StackTrace? __) {
        stream.removeListener(listener);
      },
    );
    stream.addListener(listener);
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Smooth continuous zoom-in then zoom-out curve across scroll travel
    // (peaks at mid-scroll and cycles cleanly as user scrolls up/down)
    final wave = 0.5 - 0.5 * math.cos(_scrollProgress * math.pi * 2.0);
    final zoom = 1.0 + wave * 1.45; // 1.0x -> 2.45x -> 1.0x
    final fisheyeStrength = 0.42 + wave * 0.44; // stronger barrel bulge as it zooms in

    return ColoredBox(
      color: Colors.black,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final viewW = constraints.maxWidth;
          final viewH = constraints.maxHeight;
          final scrollTrackHeight = viewH * 3.2;

          return Stack(
            fit: StackFit.expand,
            children: [
              // Sticky full-viewport fisheye canvas
              Positioned.fill(
                child: _image != null
                    ? CustomPaint(
                        painter: _FisheyeImagePainter(
                          image: _image!,
                          zoom: zoom,
                          fisheyeStrength: fisheyeStrength,
                        ),
                        size: Size(viewW, viewH),
                      )
                    : Transform.scale(
                        scale: zoom,
                        child: Image.network(
                          '/assets/catalog/about-portrait.jpg',
                          fit: BoxFit.cover,
                          width: viewW,
                          height: viewH,
                          errorBuilder: (_, __, ___) => const SizedBox.expand(),
                        ),
                      ),
              ),
              // Subtle optical fisheye lens vignette
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 0.92,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.18),
                        Colors.black.withOpacity(0.68),
                      ],
                      stops: const [0.55, 0.82, 1.0],
                    ),
                  ),
                ),
              ),
              // Transparent scroll surface driving zoom in & out on wheel/touch scroll
              Positioned.fill(
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
                  child: SingleChildScrollView(
                    controller: _scrollCtrl,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    child: SizedBox(
                      width: viewW,
                      height: scrollTrackHeight,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FisheyeImagePainter extends CustomPainter {
  final ui.Image image;
  final double zoom;
  final double fisheyeStrength;

  _FisheyeImagePainter({
    required this.image,
    required this.zoom,
    required this.fisheyeStrength,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    const int cols = 36;
    const int rows = 36;
    final imgW = image.width.toDouble();
    final imgH = image.height.toDouble();
    if (imgW <= 0 || imgH <= 0) return;

    // Cover-fit base crop mapping
    final viewAspect = size.width / size.height;
    final imgAspect = imgW / imgH;
    double baseW = imgW;
    double baseH = imgH;
    double offX = 0;
    double offY = 0;
    if (imgAspect > viewAspect) {
      baseW = imgH * viewAspect;
      offX = (imgW - baseW) / 2.0;
    } else {
      baseH = imgW / viewAspect;
      offY = (imgH - baseH) / 2.0;
    }

    final vertexCount = (cols + 1) * (rows + 1);
    final positions = Float32List(vertexCount * 2);
    final texCoords = Float32List(vertexCount * 2);

    int ptr = 0;
    for (int j = 0; j <= rows; j++) {
      final ny = (j / rows) * 2.0 - 1.0; // -1 .. 1
      final sy = (j / rows) * size.height;
      for (int i = 0; i <= cols; i++) {
        final nx = (i / cols) * 2.0 - 1.0; // -1 .. 1
        final sx = (i / cols) * size.width;

        final r = math.sqrt(nx * nx + ny * ny);
        // Fisheye barrel warp: magnifies center smoothly and curves periphery inward
        final rNorm = (r / 1.41421356).clamp(0.0, 1.0);
        final warp = (1.0 - fisheyeStrength) + fisheyeStrength * math.pow(rNorm, 1.85);
        final sampleScale = warp / zoom;

        final tx = offX + (0.5 + 0.5 * nx * sampleScale) * baseW;
        final ty = offY + (0.5 + 0.5 * ny * sampleScale) * baseH;

        positions[ptr] = sx;
        positions[ptr + 1] = sy;
        texCoords[ptr] = tx.clamp(0.0, imgW);
        texCoords[ptr + 1] = ty.clamp(0.0, imgH);
        ptr += 2;
      }
    }

    final indices = Uint16List(cols * rows * 6);
    int idx = 0;
    for (int j = 0; j < rows; j++) {
      for (int i = 0; i < cols; i++) {
        final tl = j * (cols + 1) + i;
        final tr = tl + 1;
        final bl = tl + (cols + 1);
        final br = bl + 1;

        indices[idx++] = tl;
        indices[idx++] = tr;
        indices[idx++] = bl;
        indices[idx++] = tr;
        indices[idx++] = br;
        indices[idx++] = bl;
      }
    }

    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      positions,
      textureCoordinates: texCoords,
      indices: indices,
    );

    final shader = ui.ImageShader(
      image,
      ui.TileMode.clamp,
      ui.TileMode.clamp,
      Matrix4.identity().storage,
    );

    canvas.drawVertices(
      vertices,
      ui.BlendMode.srcOver,
      Paint()
        ..shader = shader
        ..filterQuality = FilterQuality.high,
    );
  }

  @override
  bool shouldRepaint(covariant _FisheyeImagePainter oldDelegate) =>
      oldDelegate.image != image ||
      oldDelegate.zoom != zoom ||
      oldDelegate.fisheyeStrength != fisheyeStrength;
}
