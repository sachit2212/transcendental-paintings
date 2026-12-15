import { defineSchema, defineTable } from "convex/server";
import { v } from "convex/values";

export default defineSchema({
  products: defineTable({
    slug: v.string(),
    sku: v.string(),
    title: v.string(),
    collection: v.string(),
    category: v.string(),
    description: v.string(),
    priceInr: v.number(),
    compareAtInr: v.optional(v.number()),
    size: v.string(),
    medium: v.string(),
    stock: v.number(),
    imageUrl: v.string(),
    galleryUrls: v.array(v.string()),
    isListed: v.boolean(),
    featured: v.boolean(),
    tags: v.array(v.string()),
    seoTitle: v.optional(v.string()),
    seoDescription: v.optional(v.string()),
    createdAt: v.number(),
    updatedAt: v.number(),
  })
    .index("by_slug", ["slug"])
    .index("by_collection", ["collection"])
    .index("by_listed", ["isListed"]),

  customers: defineTable({
    name: v.string(),
    email: v.string(),
    phone: v.string(),
    city: v.string(),
    state: v.string(),
    address: v.string(),
    segment: v.string(), // "vip" | "repeat" | "new" | "at_risk"
    lifetimeValueInr: v.number(),
    ordersCount: v.number(),
    healthScore: v.number(), // 0-100 customer success health metric
    successOwner: v.string(),
    notes: v.string(),
    journeyStage: v.optional(v.string()), // "discovered" | "browsing" | "cart_active" | "purchased" | "repeat_collector" | "advocate"
    acquisitionChannel: v.optional(v.string()),
    journeyEvents: v.optional(
      v.array(
        v.object({
          stage: v.string(),
          eventType: v.string(),
          title: v.string(),
          details: v.string(),
          timestamp: v.number(),
        })
      )
    ),
    lastContactedAt: v.number(),
    createdAt: v.number(),
    updatedAt: v.number(),
  })
    .index("by_email", ["email"])
    .index("by_segment", ["segment"]),

  orders: defineTable({
    orderNumber: v.string(),
    customerId: v.optional(v.id("customers")),
    customerName: v.string(),
    customerEmail: v.string(),
    customerPhone: v.string(),
    shippingAddress: v.string(),
    city: v.string(),
    state: v.string(),
    pincode: v.string(),
    items: v.array(
      v.object({
        productId: v.string(),
        slug: v.string(),
        title: v.string(),
        priceInr: v.number(),
        quantity: v.number(),
        imageUrl: v.string(),
      })
    ),
    subtotalInr: v.number(),
    shippingInr: v.number(),
    totalInr: v.number(),
    currency: v.string(),
    paymentGateway: v.string(), // "emulated" | "razorpay" | "sandbox"
    paymentStatus: v.string(), // "pending" | "paid" | "failed" | "refunded"
    gatewayOrderId: v.string(),
    gatewayPaymentId: v.optional(v.string()),
    fulfillmentStatus: v.string(), // "placed" | "crafting" | "shipped" | "delivered" | "cancelled"
    dispatchStatus: v.optional(v.string()), // "pending_dispatch" | "packed" | "handed_over" | "in_transit" | "out_for_delivery" | "delivered" | "rto_exception"
    courierProvider: v.optional(v.string()), // "Delhivery" | "BlueDart" | "DTDC" | "India Post" | "Porter" | "Self Delivery"
    trackingNumber: v.optional(v.string()),
    trackingUrl: v.optional(v.string()),
    estimatedDelivery: v.optional(v.string()),
    dispatchNotes: v.optional(v.string()),
    dispatchedAt: v.optional(v.number()),
    createdAt: v.number(),
    updatedAt: v.number(),
  })
    .index("by_order_number", ["orderNumber"])
    .index("by_customer_email", ["customerEmail"])
    .index("by_gateway_order", ["gatewayOrderId"]),

  specialOrders: defineTable({
    referenceNumber: v.string(),
    orderType: v.string(), // "special_commission" | "bulk_order"
    customerId: v.optional(v.id("customers")),
    customerName: v.string(),
    customerEmail: v.string(),
    customerPhone: v.string(),
    title: v.string(),
    quantity: v.number(),
    customSpecs: v.string(),
    quotedAmountInr: v.number(),
    advancePaidInr: v.number(),
    targetDate: v.string(),
    stage: v.string(), // "inquiry" | "quoted" | "approved_deposit" | "crafting" | "quality_check" | "ready_to_ship" | "dispatched" | "delivered"
    fulfillmentStatus: v.string(), // "pending" | "in_production" | "packed" | "dispatched" | "delivered"
    dispatchStatus: v.string(), // "pending_dispatch" | "packed" | "in_transit" | "delivered"
    courierProvider: v.string(),
    trackingNumber: v.string(),
    trackingUrl: v.string(),
    estimatedDelivery: v.string(),
    notes: v.string(),
    createdAt: v.number(),
    updatedAt: v.number(),
  })
    .index("by_reference", ["referenceNumber"])
    .index("by_type", ["orderType"])
    .index("by_stage", ["stage"]),

  supportTickets: defineTable({
    ticketNumber: v.string(),
    customerId: v.optional(v.id("customers")),
    customerName: v.string(),
    customerEmail: v.string(),
    customerPhone: v.optional(v.string()),
    orderNumber: v.optional(v.string()),
    subject: v.string(),
    category: v.string(),
    priority: v.string(),
    status: v.string(),
    assignedTo: v.string(),
    satisfactionRating: v.optional(v.number()),
    messages: v.array(
      v.object({
        sender: v.string(),
        role: v.string(),
        body: v.string(),
        timestamp: v.number(),
      })
    ),
    createdAt: v.number(),
    updatedAt: v.number(),
  })
    .index("by_status", ["status"])
    .index("by_email", ["customerEmail"]),

  blogPosts: defineTable({
    slug: v.string(),
    title: v.string(),
    subtitle: v.string(),
    excerpt: v.string(),
    contentMarkdown: v.string(),
    author: v.string(),
    category: v.string(),
    tags: v.array(v.string()),
    coverImageUrl: v.string(),
    seoTitle: v.string(),
    seoDescription: v.string(),
    targetKeywords: v.array(v.string()),
    keyTakeaways: v.array(v.string()),
    faqItems: v.array(
      v.object({
        question: v.string(),
        answer: v.string(),
      })
    ),
    readingMinutes: v.number(),
    published: v.boolean(),
    publishedAt: v.number(),
    updatedAt: v.number(),
  })
    .index("by_slug", ["slug"])
    .index("by_published", ["published"]),
});
