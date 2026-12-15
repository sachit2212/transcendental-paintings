import { mutation, query } from "./_generated/server";
import { v } from "convex/values";

export const listSpecialOrders = query({
  args: { orderType: v.optional(v.string()) },
  handler: async (ctx, args) => {
    const all = await ctx.db.query("specialOrders").collect();
    const filtered =
      args.orderType && args.orderType !== "all"
        ? all.filter((s) => s.orderType === args.orderType)
        : all;
    return filtered.sort((a, b) => b.updatedAt - a.updatedAt);
  },
});

export const createSpecialOrder = mutation({
  args: {
    orderType: v.string(),
    customerName: v.string(),
    customerEmail: v.string(),
    customerPhone: v.string(),
    title: v.string(),
    quantity: v.number(),
    customSpecs: v.string(),
    quotedAmountInr: v.number(),
    advancePaidInr: v.optional(v.number()),
    targetDate: v.string(),
    courierProvider: v.optional(v.string()),
    notes: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    const now = Date.now();
    const email = args.customerEmail.toLowerCase();
    let customer = await ctx.db
      .query("customers")
      .withIndex("by_email", (q) => q.eq("email", email))
      .unique();

    const refNum = `${args.orderType === "bulk_order" ? "TP-BLK" : "TP-COM"}-${String(now).slice(-6)}`;

    if (!customer) {
      const custId = await ctx.db.insert("customers", {
        name: args.customerName,
        email,
        phone: args.customerPhone,
        city: "",
        state: "",
        address: "",
        segment: args.orderType === "bulk_order" ? "vip" : "new",
        lifetimeValueInr: args.advancePaidInr ?? 0,
        ordersCount: 0,
        healthScore: 90,
        successOwner: "Drashti Studio Concierge",
        notes: `Created from ${args.orderType}: ${args.title}`,
        journeyStage: "engaged",
        acquisitionChannel: "Bespoke / Bulk Desk",
        journeyEvents: [
          {
            stage: "engaged",
            eventType: "special_order_created",
            title: `${refNum}: ${args.title}`,
            details: `Qty ${args.quantity} · Quoted ₹${args.quotedAmountInr}`,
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
        journeyEvents: [
          ...(customer.journeyEvents ?? []),
          {
            stage: customer.journeyStage ?? "engaged",
            eventType: "special_order_created",
            title: `${refNum}: ${args.title}`,
            details: `Qty ${args.quantity} · Quoted ₹${args.quotedAmountInr}`,
            timestamp: now,
          },
        ],
        updatedAt: now,
      });
    }

    const id = await ctx.db.insert("specialOrders", {
      referenceNumber: refNum,
      orderType: args.orderType,
      customerId: customer?._id,
      customerName: args.customerName,
      customerEmail: email,
      customerPhone: args.customerPhone,
      title: args.title,
      quantity: args.quantity,
      customSpecs: args.customSpecs,
      quotedAmountInr: args.quotedAmountInr,
      advancePaidInr: args.advancePaidInr ?? 0,
      targetDate: args.targetDate,
      stage: "inquiry",
      fulfillmentStatus: "pending",
      dispatchStatus: "pending_dispatch",
      courierProvider: args.courierProvider ?? "Unassigned",
      trackingNumber: "",
      trackingUrl: "",
      estimatedDelivery: args.targetDate,
      notes: args.notes ?? "",
      createdAt: now,
      updatedAt: now,
    });
    return await ctx.db.get(id);
  },
});

export const updateSpecialOrder = mutation({
  args: {
    id: v.id("specialOrders"),
    stage: v.optional(v.string()),
    fulfillmentStatus: v.optional(v.string()),
    dispatchStatus: v.optional(v.string()),
    courierProvider: v.optional(v.string()),
    trackingNumber: v.optional(v.string()),
    trackingUrl: v.optional(v.string()),
    estimatedDelivery: v.optional(v.string()),
    advancePaidInr: v.optional(v.number()),
    quotedAmountInr: v.optional(v.number()),
    notes: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    const now = Date.now();
    const existing = await ctx.db.get(args.id);
    if (!existing) throw new Error("Special order not found");
    const nextStage = args.stage ?? existing.stage;
    const nextFulfillment = args.fulfillmentStatus ?? existing.fulfillmentStatus;
    const nextDispatch = args.dispatchStatus ?? existing.dispatchStatus;
    const nextCourier = args.courierProvider ?? existing.courierProvider;
    const nextTracking = args.trackingNumber ?? existing.trackingNumber;

    await ctx.db.patch(args.id, {
      stage: nextStage,
      fulfillmentStatus: nextFulfillment,
      dispatchStatus: nextDispatch,
      courierProvider: nextCourier,
      trackingNumber: nextTracking,
      trackingUrl: args.trackingUrl ?? existing.trackingUrl,
      estimatedDelivery: args.estimatedDelivery ?? existing.estimatedDelivery,
      advancePaidInr: args.advancePaidInr ?? existing.advancePaidInr,
      quotedAmountInr: args.quotedAmountInr ?? existing.quotedAmountInr,
      notes: args.notes ?? existing.notes,
      updatedAt: now,
    });

    if (existing.customerId) {
      const cust = await ctx.db.get(existing.customerId);
      if (cust) {
        await ctx.db.patch(cust._id, {
          journeyEvents: [
            ...(cust.journeyEvents ?? []),
            {
              stage: cust.journeyStage ?? "engaged",
              eventType: "special_order_update",
              title: `${existing.referenceNumber} → ${nextStage.replaceAll("_", " ")}`,
              details: `Fulfillment: ${nextFulfillment} · Courier: ${nextCourier}${nextTracking ? ` (${nextTracking})` : ""}`,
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
