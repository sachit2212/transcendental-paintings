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
    paymentGateway: v.string(), // "razorpay" | "sandbox"
    paymentStatus: v.string(), // "pending" | "paid" | "failed" | "refunded"
    gatewayOrderId: v.string(),
    gatewayPaymentId: v.optional(v.string()),
    fulfillmentStatus: v.string(), // "placed" | "crafting" | "shipped" | "delivered" | "cancelled"
    createdAt: v.number(),
    updatedAt: v.number(),
  })
    .index("by_order_number", ["orderNumber"])
    .index("by_customer_email", ["customerEmail"])
    .index("by_gateway_order", ["gatewayOrderId"]),

  supportTickets: defineTable({
    ticketNumber: v.string(),
    customerId: v.optional(v.id("customers")),
    customerName: v.string(),
    customerEmail: v.string(),
    customerPhone: v.optional(v.string()),
    orderNumber: v.optional(v.string()),
    subject: v.string(),
    category: v.string(), // "custom_commission" | "order_tracking" | "care_guide" | "damage_replacement" | "bulk_gifting"
    priority: v.string(), // "low" | "medium" | "high" | "urgent"
    status: v.string(), // "open" | "in_progress" | "waiting_customer" | "resolved"
    assignedTo: v.string(),
    satisfactionRating: v.optional(v.number()),
    messages: v.array(
      v.object({
        sender: v.string(),
        role: v.string(), // "customer" | "success_team"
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
