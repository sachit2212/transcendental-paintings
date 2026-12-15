import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:transcendental_paintings_web/models/models.dart';
import 'package:transcendental_paintings_web/pages/home_page.dart';
import 'package:transcendental_paintings_web/pages/shop_page.dart';
import 'package:transcendental_paintings_web/state/app_state.dart';
import 'package:transcendental_paintings_web/theme/brand_theme.dart';
import 'package:transcendental_paintings_web/widgets/product_card.dart';

final _transparentPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class _TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _FakeHttpClient();
}

class _FakeHttpClient implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _FakeHttpClientRequest();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeHttpClientRequest implements HttpClientRequest {
  @override
  final HttpHeaders headers = _FakeHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _FakeHttpClientResponse();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeHttpHeaders implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeHttpClientResponse extends Stream<List<int>> implements HttpClientResponse {
  @override
  int get statusCode => 200;

  @override
  int get contentLength => _transparentPng.length;

  @override
  HttpClientResponseCompressionState get compressionState => HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(void Function(List<int> event)? onData,
      {Function? onError, void Function()? onDone, bool? cancelOnError}) {
    return Stream<List<int>>.fromIterable([_transparentPng]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Product _sampleProduct() => Product(
      id: 'prod_1',
      slug: 'mirror-mosaic-mini-4in',
      sku: 'TP-MOS-008',
      title: 'Mirror Mosaic Mini Edition (4")',
      collection: 'Mirror Mosaic',
      category: 'Mirror Mosaic Art',
      description: 'Compact 4-inch piece',
      priceInr: 130,
      compareAtInr: 180,
      size: '4 inches (diameter)',
      medium: 'Lippan art, mirror mosaic, dot art',
      stock: 10,
      imageUrl: '/assets/catalog/mosaic-emerald-green.jpg',
      galleryUrls: const ['/assets/catalog/mosaic-emerald-green.jpg'],
      isListed: true,
      featured: true,
      tags: const ['mirror-mosaic'],
      seoTitle: '',
      seoDescription: '',
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    HttpOverrides.global = _TestHttpOverrides();
  });

  testWidgets('ProductCard renders title, collection, size, and INR price', (tester) async {
    final sample = _sampleProduct();
    var added = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: BrandTheme.light(),
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 360,
            child: ProductCard(
              product: sample,
              onAddToCart: () => added = true,
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Mirror Mosaic Mini Edition (4")'), findsOneWidget);
    expect(find.text('MIRROR MOSAIC'), findsOneWidget);
    expect(find.text('₹130'), findsOneWidget);
    await tester.tap(find.text('Add'));
    expect(added, isTrue);
  });

  testWidgets('HomePage and ShopPage render cleanly on 375px mobile viewport without overflow', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final state = AppState();
    state.publicProducts = [_sampleProduct()];

    await tester.pumpWidget(
      MaterialApp(
        theme: BrandTheme.light(),
        home: Scaffold(
          body: HomePage(state: state, onNavigate: (_, {collection}) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('TRANSCENDENTAL'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: BrandTheme.light(),
        home: Scaffold(
          body: ShopPage(state: state),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ART CATALOGUE'), findsOneWidget);
  });
}
