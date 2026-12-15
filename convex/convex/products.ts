import { mutation, query } from "./_generated/server";
import { v } from "convex/values";

export const listPublic = query({
  args: {
    collection: v.optional(v.string()),
    search: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    const items = await ctx.db
      .query("products")
      .withIndex("by_listed", (q) => q.eq("isListed", true))
      .collect();

    const filtered = items.filter((p) => {
      if (args.collection && args.collection !== "All" && p.collection !== args.collection) {
        return false;
      }
      if (args.search && args.search.trim() !== "") {
        const q = args.search.toLowerCase();
        return (
          p.title.toLowerCase().includes(q) ||
          p.collection.toLowerCase().includes(q) ||
          p.description.toLowerCase().includes(q) ||
          p.medium.toLowerCase().includes(q)
        );
      }
      return true;
    });

    return filtered.sort((a, b) => Number(b.featured) - Number(a.featured) || b.createdAt - a.createdAt);
  },
});

export const listAll = query({
  args: {},
  handler: async (ctx) => {
    const items = await ctx.db.query("products").collect();
    return items.sort((a, b) => b.updatedAt - a.updatedAt);
  },
});

export const getBySlug = query({
  args: { slug: v.string(), includeUnlisted: v.optional(v.boolean()) },
  handler: async (ctx, args) => {
    const item = await ctx.db
      .query("products")
      .withIndex("by_slug", (q) => q.eq("slug", args.slug))
      .unique();
    if (!item) return null;
    if (!item.isListed && !args.includeUnlisted) return null;
    return item;
  },
});

export const create = mutation({
  args: {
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
  },
  handler: async (ctx, args) => {
    const now = Date.now();
    const existing = await ctx.db
      .query("products")
      .withIndex("by_slug", (q) => q.eq("slug", args.slug))
      .unique();
    if (existing) {
      throw new Error(`Product with slug "${args.slug}" already exists`);
    }
    const id = await ctx.db.insert("products", {
      ...args,
      createdAt: now,
      updatedAt: now,
    });
    return await ctx.db.get(id);
  },
});

export const update = mutation({
  args: {
    id: v.id("products"),
    title: v.optional(v.string()),
    sku: v.optional(v.string()),
    collection: v.optional(v.string()),
    category: v.optional(v.string()),
    description: v.optional(v.string()),
    priceInr: v.optional(v.number()),
    compareAtInr: v.optional(v.number()),
    size: v.optional(v.string()),
    medium: v.optional(v.string()),
    stock: v.optional(v.number()),
    imageUrl: v.optional(v.string()),
    galleryUrls: v.optional(v.array(v.string())),
    isListed: v.optional(v.boolean()),
    featured: v.optional(v.boolean()),
    tags: v.optional(v.array(v.string())),
    seoTitle: v.optional(v.string()),
    seoDescription: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    const { id, ...fields } = args;
    const existing = await ctx.db.get(id);
    if (!existing) throw new Error("Product not found");
    const patch: Record<string, unknown> = { updatedAt: Date.now() };
    for (const [k, val] of Object.entries(fields)) {
      if (val !== undefined) patch[k] = val;
    }
    await ctx.db.patch(id, patch);
    return await ctx.db.get(id);
  },
});

export const toggleListing = mutation({
  args: {
    id: v.id("products"),
    isListed: v.boolean(),
  },
  handler: async (ctx, args) => {
    const existing = await ctx.db.get(args.id);
    if (!existing) throw new Error("Product not found");
    await ctx.db.patch(args.id, {
      isListed: args.isListed,
      updatedAt: Date.now(),
    });
    return await ctx.db.get(args.id);
  },
});

export const remove = mutation({
  args: { id: v.id("products") },
  handler: async (ctx, args) => {
    await ctx.db.delete(args.id);
    return { ok: true };
  },
});
