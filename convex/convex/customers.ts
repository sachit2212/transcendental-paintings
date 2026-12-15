import { mutation, query } from "./_generated/server";
import { v } from "convex/values";

export const listCustomers = query({
  args: { segment: v.optional(v.string()) },
  handler: async (ctx, args) => {
    const all = await ctx.db.query("customers").collect();
    const filtered =
      args.segment && args.segment !== "all"
        ? all.filter((c) => c.segment === args.segment)
        : all;
    return filtered.sort((a, b) => b.updatedAt - a.updatedAt);
  },
});

export const upsertCustomer = mutation({
  args: {
    name: v.string(),
    email: v.string(),
    phone: v.string(),
    city: v.string(),
    state: v.string(),
    address: v.string(),
    segment: v.optional(v.string()),
    notes: v.optional(v.string()),
    successOwner: v.optional(v.string()),
    healthScore: v.optional(v.number()),
  },
  handler: async (ctx, args) => {
    const now = Date.now();
    const existing = await ctx.db
      .query("customers")
      .withIndex("by_email", (q) => q.eq("email", args.email.toLowerCase()))
      .unique();

    if (existing) {
      await ctx.db.patch(existing._id, {
        name: args.name,
        phone: args.phone,
        city: args.city,
        state: args.state,
        address: args.address,
        segment: args.segment ?? existing.segment,
        notes: args.notes ?? existing.notes,
        successOwner: args.successOwner ?? existing.successOwner,
        healthScore: args.healthScore ?? existing.healthScore,
        updatedAt: now,
      });
      return await ctx.db.get(existing._id);
    }

    const id = await ctx.db.insert("customers", {
      name: args.name,
      email: args.email.toLowerCase(),
      phone: args.phone,
      city: args.city,
      state: args.state,
      address: args.address,
      segment: args.segment ?? "new",
      lifetimeValueInr: 0,
      ordersCount: 0,
      healthScore: args.healthScore ?? 85,
      successOwner: args.successOwner ?? "Drashti Studio Concierge",
      notes: args.notes ?? "",
      lastContactedAt: now,
      createdAt: now,
      updatedAt: now,
    });
    return await ctx.db.get(id);
  },
});

export const updateCustomerSuccess = mutation({
  args: {
    id: v.id("customers"),
    segment: v.optional(v.string()),
    healthScore: v.optional(v.number()),
    notes: v.optional(v.string()),
    successOwner: v.optional(v.string()),
    markContacted: v.optional(v.boolean()),
  },
  handler: async (ctx, args) => {
    const now = Date.now();
    const existing = await ctx.db.get(args.id);
    if (!existing) throw new Error("Customer not found");
    await ctx.db.patch(args.id, {
      segment: args.segment ?? existing.segment,
      healthScore: args.healthScore ?? existing.healthScore,
      notes: args.notes ?? existing.notes,
      successOwner: args.successOwner ?? existing.successOwner,
      lastContactedAt: args.markContacted ? now : existing.lastContactedAt,
      updatedAt: now,
    });
    return await ctx.db.get(args.id);
  },
});

export const listTickets = query({
  args: { status: v.optional(v.string()) },
  handler: async (ctx, args) => {
    const all = await ctx.db.query("supportTickets").collect();
    const filtered =
      args.status && args.status !== "all"
        ? all.filter((t) => t.status === args.status)
        : all;
    return filtered.sort((a, b) => b.updatedAt - a.updatedAt);
  },
});

export const createTicket = mutation({
  args: {
    customerName: v.string(),
    customerEmail: v.string(),
    customerPhone: v.optional(v.string()),
    orderNumber: v.optional(v.string()),
    subject: v.string(),
    category: v.string(),
    priority: v.optional(v.string()),
    message: v.string(),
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
        phone: args.customerPhone ?? "",
        city: "",
        state: "",
        address: "",
        segment: "new",
        lifetimeValueInr: 0,
        ordersCount: 0,
        healthScore: 80,
        successOwner: "Drashti Studio Concierge",
        notes: `Created from support inquiry: ${args.subject}`,
        lastContactedAt: now,
        createdAt: now,
        updatedAt: now,
      });
      customer = await ctx.db.get(custId);
    }

    const ticketNumber = `TP-CS-${String(now).slice(-6)}`;
    const id = await ctx.db.insert("supportTickets", {
      ticketNumber,
      customerId: customer?._id,
      customerName: args.customerName,
      customerEmail: email,
      customerPhone: args.customerPhone,
      orderNumber: args.orderNumber,
      subject: args.subject,
      category: args.category,
      priority: args.priority ?? "medium",
      status: "open",
      assignedTo: "Drashti Studio Concierge",
      messages: [
        {
          sender: args.customerName,
          role: "customer",
          body: args.message,
          timestamp: now,
        },
      ],
      createdAt: now,
      updatedAt: now,
    });
    return await ctx.db.get(id);
  },
});

export const replyTicket = mutation({
  args: {
    id: v.id("supportTickets"),
    sender: v.string(),
    role: v.string(),
    body: v.string(),
    status: v.optional(v.string()),
    priority: v.optional(v.string()),
    satisfactionRating: v.optional(v.number()),
  },
  handler: async (ctx, args) => {
    const now = Date.now();
    const existing = await ctx.db.get(args.id);
    if (!existing) throw new Error("Ticket not found");
    const updatedMessages = [
      ...existing.messages,
      {
        sender: args.sender,
        role: args.role,
        body: args.body,
        timestamp: now,
      },
    ];
    await ctx.db.patch(args.id, {
      messages: updatedMessages,
      status: args.status ?? existing.status,
      priority: args.priority ?? existing.priority,
      satisfactionRating: args.satisfactionRating ?? existing.satisfactionRating,
      updatedAt: now,
    });
    if (existing.customerId) {
      await ctx.db.patch(existing.customerId, {
        lastContactedAt: now,
        updatedAt: now,
      });
    }
    return await ctx.db.get(args.id);
  },
});

export const updateTicketStatus = mutation({
  args: {
    id: v.id("supportTickets"),
    status: v.string(),
    priority: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    const existing = await ctx.db.get(args.id);
    if (!existing) throw new Error("Ticket not found");
    await ctx.db.patch(args.id, {
      status: args.status,
      priority: args.priority ?? existing.priority,
      updatedAt: Date.now(),
    });
    return await ctx.db.get(args.id);
  },
});
