class Product {
  final String id;
  final String slug;
  final String sku;
  final String title;
  final String collection;
  final String category;
  final String description;
  final double priceInr;
  final double compareAtInr;
  final String size;
  final String medium;
  final int stock;
  final String imageUrl;
  final List<String> galleryUrls;
  final bool isListed;
  final bool featured;
  final List<String> tags;
  final String seoTitle;
  final String seoDescription;

  Product({
    required this.id,
    required this.slug,
    required this.sku,
    required this.title,
    required this.collection,
    required this.category,
    required this.description,
    required this.priceInr,
    required this.compareAtInr,
    required this.size,
    required this.medium,
    required this.stock,
    required this.imageUrl,
    required this.galleryUrls,
    required this.isListed,
    required this.featured,
    required this.tags,
    required this.seoTitle,
    required this.seoDescription,
  });

  factory Product.fromJson(Map<String, dynamic> j) {
    return Product(
      id: (j['id'] ?? '').toString(),
      slug: (j['slug'] ?? '').toString(),
      sku: (j['sku'] ?? '').toString(),
      title: (j['title'] ?? '').toString(),
      collection: (j['collection'] ?? '').toString(),
      category: (j['category'] ?? '').toString(),
      description: (j['description'] ?? '').toString(),
      priceInr: (j['priceInr'] ?? 0).toDouble(),
      compareAtInr: (j['compareAtInr'] ?? 0).toDouble(),
      size: (j['size'] ?? '').toString(),
      medium: (j['medium'] ?? '').toString(),
      stock: (j['stock'] ?? 0).toInt(),
      imageUrl: (j['imageUrl'] ?? '').toString(),
      galleryUrls: ((j['galleryUrls'] ?? []) as List).map((e) => e.toString()).toList(),
      isListed: j['isListed'] == true,
      featured: j['featured'] == true,
      tags: ((j['tags'] ?? []) as List).map((e) => e.toString()).toList(),
      seoTitle: (j['seoTitle'] ?? '').toString(),
      seoDescription: (j['seoDescription'] ?? '').toString(),
    );
  }
}

class CartItem {
  final Product product;
  int quantity;
  CartItem({required this.product, this.quantity = 1});
  double get lineTotal => product.priceInr * quantity;
}

class JourneyEvent {
  final String stage;
  final String eventType;
  final String title;
  final String details;
  final int timestamp;

  JourneyEvent({
    required this.stage,
    required this.eventType,
    required this.title,
    required this.details,
    required this.timestamp,
  });

  factory JourneyEvent.fromJson(Map<String, dynamic> j) => JourneyEvent(
        stage: (j['stage'] ?? '').toString(),
        eventType: (j['eventType'] ?? '').toString(),
        title: (j['title'] ?? '').toString(),
        details: (j['details'] ?? '').toString(),
        timestamp: (j['timestamp'] ?? 0).toInt(),
      );
}

class Customer {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String city;
  final String state;
  final String address;
  final String segment;
  final double lifetimeValueInr;
  final int ordersCount;
  final int healthScore;
  final String successOwner;
  final String notes;
  final String journeyStage;
  final String acquisitionChannel;
  final List<JourneyEvent> journeyEvents;
  final int lastContactedAt;

  Customer({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.city,
    required this.state,
    required this.address,
    required this.segment,
    required this.lifetimeValueInr,
    required this.ordersCount,
    required this.healthScore,
    required this.successOwner,
    required this.notes,
    required this.journeyStage,
    required this.acquisitionChannel,
    required this.journeyEvents,
    required this.lastContactedAt,
  });

  factory Customer.fromJson(Map<String, dynamic> j) => Customer(
        id: (j['id'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        email: (j['email'] ?? '').toString(),
        phone: (j['phone'] ?? '').toString(),
        city: (j['city'] ?? '').toString(),
        state: (j['state'] ?? '').toString(),
        address: (j['address'] ?? '').toString(),
        segment: (j['segment'] ?? 'new').toString(),
        lifetimeValueInr: (j['lifetimeValueInr'] ?? 0).toDouble(),
        ordersCount: (j['ordersCount'] ?? 0).toInt(),
        healthScore: (j['healthScore'] ?? 80).toInt(),
        successOwner: (j['successOwner'] ?? '').toString(),
        notes: (j['notes'] ?? '').toString(),
        journeyStage: (j['journeyStage'] ?? 'discovered').toString(),
        acquisitionChannel: (j['acquisitionChannel'] ?? 'Direct').toString(),
        journeyEvents: ((j['journeyEvents'] ?? []) as List).map((e) => JourneyEvent.fromJson(e)).toList(),
        lastContactedAt: (j['lastContactedAt'] ?? 0).toInt(),
      );
}

class TicketMessage {
  final String sender;
  final String role;
  final String body;
  final int timestamp;

  TicketMessage({
    required this.sender,
    required this.role,
    required this.body,
    required this.timestamp,
  });

  factory TicketMessage.fromJson(Map<String, dynamic> j) => TicketMessage(
        sender: (j['sender'] ?? '').toString(),
        role: (j['role'] ?? 'customer').toString(),
        body: (j['body'] ?? '').toString(),
        timestamp: (j['timestamp'] ?? 0).toInt(),
      );
}

class SupportTicket {
  final String id;
  final String ticketNumber;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String orderNumber;
  final String subject;
  final String category;
  final String priority;
  final String status;
  final String assignedTo;
  final List<TicketMessage> messages;

  SupportTicket({
    required this.id,
    required this.ticketNumber,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.orderNumber,
    required this.subject,
    required this.category,
    required this.priority,
    required this.status,
    required this.assignedTo,
    required this.messages,
  });

  factory SupportTicket.fromJson(Map<String, dynamic> j) => SupportTicket(
        id: (j['id'] ?? '').toString(),
        ticketNumber: (j['ticketNumber'] ?? '').toString(),
        customerName: (j['customerName'] ?? '').toString(),
        customerEmail: (j['customerEmail'] ?? '').toString(),
        customerPhone: (j['customerPhone'] ?? '').toString(),
        orderNumber: (j['orderNumber'] ?? '').toString(),
        subject: (j['subject'] ?? '').toString(),
        category: (j['category'] ?? '').toString(),
        priority: (j['priority'] ?? 'medium').toString(),
        status: (j['status'] ?? 'open').toString(),
        assignedTo: (j['assignedTo'] ?? '').toString(),
        messages: ((j['messages'] ?? []) as List).map((e) => TicketMessage.fromJson(e)).toList(),
      );
}

class OrderRecord {
  final String id;
  final String orderNumber;
  final String customerName;
  final String customerEmail;
  final double totalInr;
  final String paymentGateway;
  final String paymentStatus;
  final String gatewayOrderId;
  final String gatewayPaymentId;
  final String fulfillmentStatus;
  final String dispatchStatus;
  final String courierProvider;
  final String trackingNumber;
  final String trackingUrl;
  final String estimatedDelivery;
  final String dispatchNotes;
  final int itemsCount;

  OrderRecord({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.customerEmail,
    required this.totalInr,
    required this.paymentGateway,
    required this.paymentStatus,
    required this.gatewayOrderId,
    required this.gatewayPaymentId,
    required this.fulfillmentStatus,
    required this.dispatchStatus,
    required this.courierProvider,
    required this.trackingNumber,
    required this.trackingUrl,
    required this.estimatedDelivery,
    required this.dispatchNotes,
    required this.itemsCount,
  });

  factory OrderRecord.fromJson(Map<String, dynamic> j) => OrderRecord(
        id: (j['id'] ?? '').toString(),
        orderNumber: (j['orderNumber'] ?? '').toString(),
        customerName: (j['customerName'] ?? '').toString(),
        customerEmail: (j['customerEmail'] ?? '').toString(),
        totalInr: (j['totalInr'] ?? 0).toDouble(),
        paymentGateway: (j['paymentGateway'] ?? 'emulated').toString(),
        paymentStatus: (j['paymentStatus'] ?? 'pending').toString(),
        gatewayOrderId: (j['gatewayOrderId'] ?? '').toString(),
        gatewayPaymentId: (j['gatewayPaymentId'] ?? '').toString(),
        fulfillmentStatus: (j['fulfillmentStatus'] ?? 'placed').toString(),
        dispatchStatus: (j['dispatchStatus'] ?? 'pending_dispatch').toString(),
        courierProvider: (j['courierProvider'] ?? 'Unassigned').toString(),
        trackingNumber: (j['trackingNumber'] ?? '').toString(),
        trackingUrl: (j['trackingUrl'] ?? '').toString(),
        estimatedDelivery: (j['estimatedDelivery'] ?? '').toString(),
        dispatchNotes: (j['dispatchNotes'] ?? '').toString(),
        itemsCount: ((j['items'] ?? []) as List).length,
      );
}

class SpecialOrder {
  final String id;
  final String referenceNumber;
  final String orderType;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String title;
  final int quantity;
  final String customSpecs;
  final double quotedAmountInr;
  final double advancePaidInr;
  final String targetDate;
  final String stage;
  final String fulfillmentStatus;
  final String dispatchStatus;
  final String courierProvider;
  final String trackingNumber;
  final String trackingUrl;
  final String estimatedDelivery;
  final String notes;

  SpecialOrder({
    required this.id,
    required this.referenceNumber,
    required this.orderType,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.title,
    required this.quantity,
    required this.customSpecs,
    required this.quotedAmountInr,
    required this.advancePaidInr,
    required this.targetDate,
    required this.stage,
    required this.fulfillmentStatus,
    required this.dispatchStatus,
    required this.courierProvider,
    required this.trackingNumber,
    required this.trackingUrl,
    required this.estimatedDelivery,
    required this.notes,
  });

  factory SpecialOrder.fromJson(Map<String, dynamic> j) => SpecialOrder(
        id: (j['id'] ?? '').toString(),
        referenceNumber: (j['referenceNumber'] ?? '').toString(),
        orderType: (j['orderType'] ?? 'special_commission').toString(),
        customerName: (j['customerName'] ?? '').toString(),
        customerEmail: (j['customerEmail'] ?? '').toString(),
        customerPhone: (j['customerPhone'] ?? '').toString(),
        title: (j['title'] ?? '').toString(),
        quantity: (j['quantity'] ?? 1).toInt(),
        customSpecs: (j['customSpecs'] ?? '').toString(),
        quotedAmountInr: (j['quotedAmountInr'] ?? 0).toDouble(),
        advancePaidInr: (j['advancePaidInr'] ?? 0).toDouble(),
        targetDate: (j['targetDate'] ?? '').toString(),
        stage: (j['stage'] ?? 'inquiry').toString(),
        fulfillmentStatus: (j['fulfillmentStatus'] ?? 'pending').toString(),
        dispatchStatus: (j['dispatchStatus'] ?? 'pending_dispatch').toString(),
        courierProvider: (j['courierProvider'] ?? 'Unassigned').toString(),
        trackingNumber: (j['trackingNumber'] ?? '').toString(),
        trackingUrl: (j['trackingUrl'] ?? '').toString(),
        estimatedDelivery: (j['estimatedDelivery'] ?? '').toString(),
        notes: (j['notes'] ?? '').toString(),
      );
}

class FAQItem {
  final String question;
  final String answer;
  FAQItem({required this.question, required this.answer});
  factory FAQItem.fromJson(Map<String, dynamic> j) => FAQItem(
        question: (j['question'] ?? '').toString(),
        answer: (j['answer'] ?? '').toString(),
      );
}

class BlogPost {
  final String id;
  final String slug;
  final String title;
  final String subtitle;
  final String excerpt;
  final String contentMarkdown;
  final String author;
  final String category;
  final List<String> tags;
  final String coverImageUrl;
  final String seoTitle;
  final String seoDescription;
  final List<String> targetKeywords;
  final List<String> keyTakeaways;
  final List<FAQItem> faqItems;
  final int readingMinutes;
  final bool published;

  BlogPost({
    required this.id,
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.excerpt,
    required this.contentMarkdown,
    required this.author,
    required this.category,
    required this.tags,
    required this.coverImageUrl,
    required this.seoTitle,
    required this.seoDescription,
    required this.targetKeywords,
    required this.keyTakeaways,
    required this.faqItems,
    required this.readingMinutes,
    required this.published,
  });

  factory BlogPost.fromJson(Map<String, dynamic> j) => BlogPost(
        id: (j['id'] ?? '').toString(),
        slug: (j['slug'] ?? '').toString(),
        title: (j['title'] ?? '').toString(),
        subtitle: (j['subtitle'] ?? '').toString(),
        excerpt: (j['excerpt'] ?? '').toString(),
        contentMarkdown: (j['contentMarkdown'] ?? '').toString(),
        author: (j['author'] ?? '').toString(),
        category: (j['category'] ?? '').toString(),
        tags: ((j['tags'] ?? []) as List).map((e) => e.toString()).toList(),
        coverImageUrl: (j['coverImageUrl'] ?? '').toString(),
        seoTitle: (j['seoTitle'] ?? '').toString(),
        seoDescription: (j['seoDescription'] ?? '').toString(),
        targetKeywords: ((j['targetKeywords'] ?? []) as List).map((e) => e.toString()).toList(),
        keyTakeaways: ((j['keyTakeaways'] ?? []) as List).map((e) => e.toString()).toList(),
        faqItems: ((j['faqItems'] ?? []) as List).map((e) => FAQItem.fromJson(e)).toList(),
        readingMinutes: (j['readingMinutes'] ?? 4).toInt(),
        published: j['published'] == true,
      );
}
