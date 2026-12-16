import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/models.dart';

class ApiClient {
  final String baseUrl;
  String cmsToken = '';

  ApiClient({String? baseUrl})
      : baseUrl = baseUrl ??
            const String.fromEnvironment('API_BASE_URL', defaultValue: '');

  Uri _uri(String path, [Map<String, String>? query]) {
    final full = '$baseUrl$path';
    final u = Uri.parse(full);
    return query == null ? u : u.replace(queryParameters: query);
  }

  Map<String, String> _headers({bool auth = false}) {
    final h = <String, String>{'Content-Type': 'application/json'};
    if (auth && cmsToken.isNotEmpty) {
      h['X-CMS-Key'] = cmsToken;
    }
    return h;
  }

  dynamic _decode(http.Response r) {
    final body = r.body.isEmpty ? '{}' : r.body;
    final parsed = jsonDecode(body);
    if (r.statusCode >= 400) {
      final msg = parsed is Map && parsed['error'] != null
          ? parsed['error'].toString()
          : 'Request failed (${r.statusCode})';
      throw Exception(msg);
    }
    return parsed;
  }

  Future<Map<String, dynamic>> getHealth() async {
    final r = await http.get(_uri('/api/health'));
    return Map<String, dynamic>.from(_decode(r));
  }

  Future<List<Product>> listPublicProducts({String collection = '', String q = ''}) async {
    final query = <String, String>{};
    if (collection.isNotEmpty && collection != 'All') query['collection'] = collection;
    if (q.isNotEmpty) query['q'] = q;
    final r = await http.get(_uri('/api/products', query.isEmpty ? null : query));
    final data = _decode(r);
    return ((data['products'] ?? []) as List).map((e) => Product.fromJson(e)).toList();
  }

  Future<List<BlogPost>> listPublishedBlogs() async {
    final r = await http.get(_uri('/api/blogs'));
    final data = _decode(r);
    return ((data['blogs'] ?? []) as List).map((e) => BlogPost.fromJson(e)).toList();
  }

  Future<SupportTicket> submitPublicTicket({
    required String customerName,
    required String customerEmail,
    required String customerPhone,
    required String orderNumber,
    required String subject,
    required String category,
    required String message,
  }) async {
    final r = await http.post(
      _uri('/api/tickets'),
      headers: _headers(),
      body: jsonEncode({
        'customerName': customerName,
        'customerEmail': customerEmail,
        'customerPhone': customerPhone,
        'orderNumber': orderNumber,
        'subject': subject,
        'category': category,
        'message': message,
      }),
    );
    return SupportTicket.fromJson(_decode(r));
  }

  Future<Map<String, dynamic>> createCheckoutOrder({
    required String customerName,
    required String customerEmail,
    required String customerPhone,
    required String shippingAddress,
    required String city,
    required String state,
    required String pincode,
    required List<CartItem> items,
  }) async {
    final r = await http.post(
      _uri('/api/checkout/create-order'),
      headers: _headers(),
      body: jsonEncode({
        'customerName': customerName,
        'customerEmail': customerEmail,
        'customerPhone': customerPhone,
        'shippingAddress': shippingAddress,
        'city': city,
        'state': state,
        'pincode': pincode,
        'items': items
            .map((e) => {
                  'productId': e.product.id,
                  'slug': e.product.slug,
                  'title': e.product.title,
                  'priceInr': e.product.priceInr,
                  'quantity': e.quantity,
                  'imageUrl': e.product.imageUrl,
                })
            .toList(),
      }),
    );
    return Map<String, dynamic>.from(_decode(r));
  }

  Future<OrderRecord> verifyPayment({
    required String gatewayOrderId,
    required String gatewayPaymentId,
    required String signature,
  }) async {
    final r = await http.post(
      _uri('/api/checkout/verify-payment'),
      headers: _headers(),
      body: jsonEncode({
        'gatewayOrderId': gatewayOrderId,
        'gatewayPaymentId': gatewayPaymentId,
        'signature': signature,
      }),
    );
    final data = _decode(r);
    return OrderRecord.fromJson(data['order']);
  }

  Future<String> cmsLogin(String password) async {
    final r = await http.post(
      _uri('/api/cms/login'),
      headers: _headers(),
      body: jsonEncode({'password': password}),
    );
    final data = _decode(r);
    cmsToken = (data['token'] ?? '').toString();
    return cmsToken;
  }

  Future<List<Product>> cmsListProducts() async {
    final r = await http.get(_uri('/api/cms/products'), headers: _headers(auth: true));
    final data = _decode(r);
    return ((data['products'] ?? []) as List).map((e) => Product.fromJson(e)).toList();
  }

  Future<Product> cmsCreateProduct(Map<String, dynamic> payload) async {
    final r = await http.post(
      _uri('/api/cms/products'),
      headers: _headers(auth: true),
      body: jsonEncode(payload),
    );
    return Product.fromJson(_decode(r));
  }

  Future<Product> cmsUpdateProduct(String id, Map<String, dynamic> patch) async {
    final r = await http.put(
      _uri('/api/cms/products/$id'),
      headers: _headers(auth: true),
      body: jsonEncode(patch),
    );
    return Product.fromJson(_decode(r));
  }

  Future<Product> cmsToggleListing(String id, bool isListed) async {
    final r = await http.patch(
      _uri('/api/cms/products/$id/listing'),
      headers: _headers(auth: true),
      body: jsonEncode({'isListed': isListed}),
    );
    return Product.fromJson(_decode(r));
  }

  Future<void> cmsDeleteProduct(String id) async {
    final r = await http.delete(_uri('/api/cms/products/$id'), headers: _headers(auth: true));
    _decode(r);
  }

  Future<String> cmsUploadImage(String filename, Uint8List bytes) async {
    final req = http.MultipartRequest('POST', _uri('/api/cms/upload'));
    req.headers['X-CMS-Key'] = cmsToken;
    req.files.add(http.MultipartFile.fromBytes('file', bytes, filename: filename));
    final streamed = await req.send();
    final resp = await http.Response.fromStream(streamed);
    final data = _decode(resp);
    return (data['url'] ?? '').toString();
  }

  Future<List<Customer>> cmsListCustomers() async {
    final r = await http.get(_uri('/api/cms/customers'), headers: _headers(auth: true));
    final data = _decode(r);
    return ((data['customers'] ?? []) as List).map((e) => Customer.fromJson(e)).toList();
  }

  Future<Customer> cmsUpdateCustomerSuccess(String id, Map<String, dynamic> patch) async {
    final r = await http.patch(
      _uri('/api/cms/customers/$id'),
      headers: _headers(auth: true),
      body: jsonEncode(patch),
    );
    return Customer.fromJson(_decode(r));
  }

  Future<Customer> cmsAddJourneyEvent(String id, Map<String, dynamic> ev) async {
    final r = await http.post(
      _uri('/api/cms/customers/$id/journey'),
      headers: _headers(auth: true),
      body: jsonEncode(ev),
    );
    return Customer.fromJson(_decode(r));
  }

  Future<List<SupportTicket>> cmsListTickets() async {
    final r = await http.get(_uri('/api/cms/tickets'), headers: _headers(auth: true));
    final data = _decode(r);
    return ((data['tickets'] ?? []) as List).map((e) => SupportTicket.fromJson(e)).toList();
  }

  Future<SupportTicket> cmsReplyTicket(String id, String body, String status) async {
    final r = await http.post(
      _uri('/api/cms/tickets/$id/reply'),
      headers: _headers(auth: true),
      body: jsonEncode({
        'sender': 'Drashti Studio Concierge',
        'role': 'success_team',
        'body': body,
        'status': status,
      }),
    );
    return SupportTicket.fromJson(_decode(r));
  }

  Future<List<OrderRecord>> cmsListOrders() async {
    final r = await http.get(_uri('/api/cms/orders'), headers: _headers(auth: true));
    final data = _decode(r);
    return ((data['orders'] ?? []) as List).map((e) => OrderRecord.fromJson(e)).toList();
  }

  Future<OrderRecord> cmsUpdateOrderFulfillment(String id, String status) async {
    final r = await http.patch(
      _uri('/api/cms/orders/$id/fulfillment'),
      headers: _headers(auth: true),
      body: jsonEncode({'fulfillmentStatus': status}),
    );
    return OrderRecord.fromJson(_decode(r));
  }

  Future<OrderRecord> cmsUpdateOrderDispatch(String id, Map<String, dynamic> patch) async {
    final r = await http.patch(
      _uri('/api/cms/orders/$id/dispatch'),
      headers: _headers(auth: true),
      body: jsonEncode(patch),
    );
    return OrderRecord.fromJson(_decode(r));
  }

  Future<List<SpecialOrder>> cmsListSpecialOrders({String type = ''}) async {
    final q = type.isNotEmpty && type != 'all' ? {'type': type} : null;
    final r = await http.get(_uri('/api/cms/special-orders', q), headers: _headers(auth: true));
    final data = _decode(r);
    return ((data['specialOrders'] ?? []) as List).map((e) => SpecialOrder.fromJson(e)).toList();
  }

  Future<SpecialOrder> cmsCreateSpecialOrder(Map<String, dynamic> payload) async {
    final r = await http.post(
      _uri('/api/cms/special-orders'),
      headers: _headers(auth: true),
      body: jsonEncode(payload),
    );
    return SpecialOrder.fromJson(_decode(r));
  }

  Future<SpecialOrder> cmsUpdateSpecialOrder(String id, Map<String, dynamic> patch) async {
    final r = await http.patch(
      _uri('/api/cms/special-orders/$id'),
      headers: _headers(auth: true),
      body: jsonEncode(patch),
    );
    return SpecialOrder.fromJson(_decode(r));
  }

  Future<List<BlogPost>> cmsListBlogs() async {
    final r = await http.get(_uri('/api/cms/blogs'), headers: _headers(auth: true));
    final data = _decode(r);
    return ((data['blogs'] ?? []) as List).map((e) => BlogPost.fromJson(e)).toList();
  }

  Future<BlogPost> cmsUpsertBlog(Map<String, dynamic> payload) async {
    final r = await http.post(
      _uri('/api/cms/blogs'),
      headers: _headers(auth: true),
      body: jsonEncode(payload),
    );
    return BlogPost.fromJson(_decode(r));
  }

  Future<BlogPost> cmsToggleBlogPublish(String id, bool published) async {
    final r = await http.patch(
      _uri('/api/cms/blogs/$id/publish'),
      headers: _headers(auth: true),
      body: jsonEncode({'published': published}),
    );
    return BlogPost.fromJson(_decode(r));
  }

  Future<Map<String, dynamic>> cmsInfinityBlipStatus() async {
    final r = await http.get(_uri('/api/cms/infinity-blip/status'), headers: _headers(auth: true));
    return Map<String, dynamic>.from(_decode(r));
  }

  Future<Map<String, dynamic>> cmsInfinityBlipBrief({
    required String goal,
    required String role,
    String crazy = 'A',
    int confirmQx = 0,
  }) async {
    final r = await http.post(
      _uri('/api/cms/infinity-blip/brief'),
      headers: _headers(auth: true),
      body: jsonEncode({
        'goal': goal,
        'role': role,
        'crazy': crazy,
        'confirmQx': confirmQx,
      }),
    );
    return Map<String, dynamic>.from(_decode(r));
  }
}
