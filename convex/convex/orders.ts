import { mutation, query } from "./_generated/server";
import { v } from "convex/values";

export const listOrders = query({
  args: {},
  handler: async (ctx) => {
    const orders = await ctx.db.query("orders").collect();
    return orders.sort((a, b) => b.createdAt - a.createdAt);
  },
});

export const createOrder = mutation({
  args: {
    orderNumber: v.string(),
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
    paymentGateway: v.string(),
    gatewayOrderId: v.string(),
  },
  handler: async (ctx, args) => {
    const now = Date.now();
    const email = args.customerEmail.toLowerCase();
    let customer = await ctx.db
      .query("customers")
      .withIndex("by_email", (q) => q.eq("email", email))
      .unique();

    if (!customer) {
      const custId = await ctx.db.insert("customers", {
        name: args.customerName,
        email,
        phone: args.customerPhone,
        city: args.city,
        state: args.state,
        address: args.shippingAddress,
        segment: "new",
        lifetimeValueInr: 0,
        ordersCount: 0,
        healthScore: 90,
        successOwner: "Drashti Studio Concierge",
        notes: "Created during checkout",
        journeyStage: "cart_active",
        acquisitionChannel: "Storefront",
        journeyEvents: [
          {
            stage: "cart_active",
            eventType: "checkout_started",
            title: `Checkout Initiated (${args.orderNumber})`,
            details: `${args.items.length} item(s) · ₹${args.totalInr}`,
            timestamp: now,
          },
        ],
        lastContactedAt: now,
        createdAt: now,
        updatedAt: now,
      });
      customer = await ctx.db.get(custId);
    } else {
      await ctx.db.patch(customer._id, {
        journeyStage: "cart_active",
        journeyEvents: [
          ...(customer.journeyEvents ?? []),
          {
            stage: "cart_active",
            eventType: "checkout_started",
            title: `Checkout Initiated (${args.orderNumber})`,
            details: `${args.items.length} item(s) · ₹${args.totalInr}`,
            timestamp: now,
          },
        ],
        updatedAt: now,
      });
    }

    const id = await ctx.db.insert("orders", {
      ...args,
      customerId: customer?._id,
      customerEmail: email,
      paymentStatus: "pending",
      fulfillmentStatus: "placed",
      dispatchStatus: "pending_dispatch",
      courierProvider: "Unassigned",
      trackingNumber: "",
      trackingUrl: "",
      estimatedDelivery: "",
      dispatchNotes: "",
      createdAt: now,
      updatedAt: now,
    });
    return await ctx.db.get(id);
  },
});

export const markPaid = mutation({
  args: {
    gatewayOrderId: v.string(),
    gatewayPaymentId: v.string(),
  },
  handler: async (ctx, args) => {
    const now = Date.now();
    const order = await ctx.db
      .query("orders")
      .withIndex("by_gateway_order", (q) => q.eq("gatewayOrderId", args.gatewayOrderId))
      .unique();
    if (!order) throw new Error("Order not found");

    if (order.paymentStatus === "paid") return order;

    await ctx.db.patch(order._id, {
      paymentStatus: "paid",
      gatewayPaymentId: args.gatewayPaymentId,
      fulfillmentStatus: "crafting",
      dispatchStatus: "pending_dispatch",
      updatedAt: now,
    });

    if (order.customerId) {
      const cust = await ctx.db.get(order.customerId);
      if (cust) {
        const nextOrders = cust.ordersCount + 1;
        const nextLtv = cust.lifetimeValueInr + order.totalInr;
        const nextSegment = nextLtv >= 5000 ? "vip" : nextOrders >= 2 ? "repeat" : "new";
        const nextStage = nextOrders >= 2 ? "repeat_collector" : "purchased";
        await ctx.db.patch(cust._id, {
          ordersCount: nextOrders,
          lifetimeValueInr: nextLtv,
          segment: nextSegment,
          journeyStage: nextStage,
          journeyEvents: [
            ...(cust.journeyEvents ?? []),
            {
              stage: nextStage,
              eventType: "order_paid",
              title: `Payment Verified (${order.orderNumber})`,
              details: `Paid ₹${order.totalInr} via ${order.paymentGateway}`,
              timestamp: now,
            },
          ],
          healthScore: Math.min(100, cust.healthScore + 5),
          updatedAt: now,
        });
      }
    }

    return await ctx.db.get(order._id);
  },
});

export const updateFulfillment = mutation({
  args: {
    id: v.id("orders"),
    fulfillmentStatus: v.string(),
  },
  handler: async (ctx, args) => {
    const existing = await ctx.db.get(args.id);
    if (!existing) throw new Error("Order not found");
    await ctx.db.patch(args.id, {
      fulfillmentStatus: args.fulfillmentStatus,
      updatedAt: Date.now(),
    });
    return await ctx.db.get(args.id);
  },
});

export const updateDispatch = mutation({
  args: {
    id: v.id("orders"),
    fulfillmentStatus: v.optional(v.string()),
    dispatchStatus: v.optional(v.string()),
    courierProvider: v.optional(v.string()),
    trackingNumber: v.optional(v.string()),
    trackingUrl: v.optional(v.string()),
    estimatedDelivery: v.optional(v.string()),
    dispatchNotes: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    const now = Date.now();
    const existing = await ctx.db.get(args.id);
    if (!existing) throw new Error("Order not found");

    const nextDispatch = args.dispatchStatus ?? existing.dispatchStatus ?? "pending_dispatch";
    const nextCourier = args.courierProvider ?? existing.courierProvider ?? "Unassigned";
    const nextTracking = args.trackingNumber ?? existing.trackingNumber ?? "";

    await ctx.db.patch(args.id, {
      fulfillmentStatus: args.fulfillmentStatus ?? existing.fulfillmentStatus,
      dispatchStatus: nextDispatch,
      courierProvider: nextCourier,
      trackingNumber: nextTracking,
      trackingUrl: args.trackingUrl ?? existing.trackingUrl ?? "",
      estimatedDelivery: args.estimatedDelivery ?? existing.estimatedDelivery ?? "",
      dispatchNotes: args.dispatchNotes ?? existing.dispatchNotes ?? "",
      dispatchedAt:
        nextDispatch === "in_transit" || nextDispatch === "handed_over"
          ? existing.dispatchedAt ?? now
          : existing.dispatchedAt,
      updatedAt: now,
    });

    if (existing.customerId) {
      const cust = await ctx.db.get(existing.customerId);
      if (cust) {
        await ctx.db.patch(cust._id, {
          journeyEvents: [
            ...(cust.journeyEvents ?? []),
            {
              stage: cust.journeyStage ?? "purchased",
              eventType: "dispatch_update",
              title: `Consignment ${nextDispatch.replaceAll("_", " ")} (${existing.orderNumber})`,
              details: `Courier: ${nextCourier}${nextTracking ? ` · Tracking: ${nextTracking}` : ""}`,
              timestamp: now,
            },
          ],
          updatedAt: now,
        });
      }
    }

    return await ctx.db.get(args.id);
  },
});
