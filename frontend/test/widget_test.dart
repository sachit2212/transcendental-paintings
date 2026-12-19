import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:transcendental_paintings_web/models/models.dart';
import 'package:transcendental_paintings_web/pages/about_page.dart';
import 'package:transcendental_paintings_web/pages/cms_crm_tabs.dart';
import 'package:transcendental_paintings_web/pages/home_page.dart';
import 'package:transcendental_paintings_web/pages/shop_page.dart';
import 'package:transcendental_paintings_web/state/app_state.dart';
import 'package:transcendental_paintings_web/theme/brand_theme.dart';
import 'package:transcendental_paintings_web/widgets/mandala_backdrop.dart';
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
          body: MandalaPageBackdrop(
            child: HomePage(state: state, onNavigate: (_, {collection}) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('TRANSCENDENTAL'), findsOneWidget);
    expect(find.byType(MandalaPageBackdrop), findsOneWidget);
    expect(find.byType(MandalaBannerBackdrop), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: BrandTheme.light(),
        home: Scaffold(
          body: ShopPage(state: state, onRequestCommission: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ART CATALOGUE'), findsOneWidget);
    expect(find.text('Special Commissions & Bulk Orders'), findsOneWidget);
  });

  testWidgets('CRM Journeys, Orders Dispatch, and Special Commissions tabs render cleanly', (tester) async {
    final state = AppState();
    state.cmsCustomers = [
      Customer(
        id: 'cust_1',
        name: 'Ananya Mehta',
        email: 'ananya@example.com',
        phone: '9820112233',
        city: 'Mumbai',
        state: 'Maharashtra',
        address: 'Bandra',
        segment: 'vip',
        lifetimeValueInr: 5650,
        ordersCount: 3,
        healthScore: 95,
        successOwner: 'Drashti',
        notes: 'VIP collector',
        journeyStage: 'advocate',
        acquisitionChannel: 'Instagram',
        journeyEvents: [
          JourneyEvent(
            stage: 'purchased',
            eventType: 'order_paid',
            title: 'Placed Order TP-ORD-1',
            details: 'Paid ₹3200',
            timestamp: 1000,
          ),
        ],
        lastContactedAt: 1000,
      ),
    ];
    state.cmsOrders = [
      OrderRecord(
        id: 'ord_1',
        orderNumber: 'TP-ORD-202601',
        customerName: 'Ananya Mehta',
        customerEmail: 'ananya@example.com',
        totalInr: 3200,
        paymentGateway: 'emulated',
        paymentStatus: 'paid',
        gatewayOrderId: 'order_emu_1',
        gatewayPaymentId: 'pay_emu_1',
        fulfillmentStatus: 'shipped',
        dispatchStatus: 'in_transit',
        courierProvider: 'BlueDart',
        trackingNumber: 'BD88492011IN',
        trackingUrl: 'https://www.bluedart.com/tracking?trackNo=BD88492011IN',
        estimatedDelivery: '2026-12-20',
        dispatchNotes: 'Fragile',
        itemsCount: 2,
      ),
    ];
    state.cmsSpecialOrders = [
      SpecialOrder(
        id: 'spl_1',
        referenceNumber: 'TP-BLK-1001',
        orderType: 'bulk_order',
        customerName: 'Ananya Mehta',
        customerEmail: 'ananya@example.com',
        customerPhone: '9820112233',
        title: '25 Sangeet Return Gifts',
        quantity: 25,
        customSpecs: 'Cobalt & Gold',
        quotedAmountInr: 4250,
        advancePaidInr: 2000,
        targetDate: '2026-12-28',
        stage: 'crafting',
        fulfillmentStatus: 'in_production',
        dispatchStatus: 'pending_dispatch',
        courierProvider: 'BlueDart',
        trackingNumber: '',
        trackingUrl: '',
        estimatedDelivery: '2026-12-27',
        notes: 'Approved',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: BrandTheme.light(),
        home: Scaffold(body: CRMJourneysTab(state: state, isMobile: false)),
      ),
    );
    expect(find.text('INTEGRATED CRM & USER JOURNEYS'), findsOneWidget);
    expect(find.textContaining('Placed Order TP-ORD-1'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: BrandTheme.light(),
        home: Scaffold(body: OrdersDispatchTab(state: state, isMobile: false)),
      ),
    );
    expect(find.textContaining('BD88492011IN'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: BrandTheme.light(),
        home: Scaffold(body: SpecialCommissionsTab(state: state, isMobile: false)),
      ),
    );
    expect(find.text('SPECIAL COMMISSIONS & BULK ORDERS'), findsOneWidget);
    expect(find.textContaining('TP-BLK-1001'), findsOneWidget);
  });

  testWidgets('AboutPage renders brand-guidelines layout and Drashti brief on mobile', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: BrandTheme.light(),
        home: Scaffold(body: AboutPage(onNavigate: (_) {})),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Made by Drashti'), findsOneWidget);
    expect(find.textContaining('film and television industry'), findsOneWidget);
    expect(find.textContaining('actors, singers, and performers'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
