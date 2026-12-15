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
    journeyStage: v.optional(v.string()),
    acquisitionChannel: v.optional(v.string()),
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
        journeyStage: args.journeyStage ?? existing.journeyStage ?? "browsing",
        acquisitionChannel: args.acquisitionChannel ?? existing.acquisitionChannel ?? "Direct",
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
      journeyStage: args.journeyStage ?? "discovered",
      acquisitionChannel: args.acquisitionChannel ?? "Direct",
      journeyEvents: [
        {
          stage: args.journeyStage ?? "discovered",
          eventType: "profile_created",
          title: "Customer Profile Created",
          details: `Acquired via ${args.acquisitionChannel ?? "Direct"}`,
          timestamp: now,
        },
      ],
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
    journeyStage: v.optional(v.string()),
    acquisitionChannel: v.optional(v.string()),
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
      journeyStage: args.journeyStage ?? existing.journeyStage,
      acquisitionChannel: args.acquisitionChannel ?? existing.acquisitionChannel,
      lastContactedAt: args.markContacted ? now : existing.lastContactedAt,
      updatedAt: now,
    });
    return await ctx.db.get(args.id);
  },
});

export const addJourneyEvent = mutation({
  args: {
    id: v.id("customers"),
    stage: v.string(),
    eventType: v.string(),
    title: v.string(),
    details: v.string(),
  },
  handler: async (ctx, args) => {
    const now = Date.now();
    const existing = await ctx.db.get(args.id);
    if (!existing) throw new Error("Customer not found");
    const events = [
      ...(existing.journeyEvents ?? []),
      {
        stage: args.stage,
        eventType: args.eventType,
        title: args.title,
        details: args.details,
        timestamp: now,
      },
    ];
    await ctx.db.patch(args.id, {
      journeyStage: args.stage,
      journeyEvents: events,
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
        journeyStage: "engaged",
        acquisitionChannel: "Support Portal",
        journeyEvents: [
          {
            stage: "engaged",
            eventType: "support_inquiry",
            title: `Inquiry: ${args.subject}`,
            details: args.category,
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
            eventType: "support_inquiry",
            title: `Inquiry: ${args.subject}`,
            details: args.category,
            timestamp: now,
          },
        ],
        updatedAt: now,
      });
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
