import { mutation, query } from "./_generated/server";
import { v } from "convex/values";

export const listPublished = query({
  args: {},
  handler: async (ctx) => {
    const posts = await ctx.db
      .query("blogPosts")
      .withIndex("by_published", (q) => q.eq("published", true))
      .collect();
    return posts.sort((a, b) => b.publishedAt - a.publishedAt);
  },
});

export const listAll = query({
  args: {},
  handler: async (ctx) => {
    const posts = await ctx.db.query("blogPosts").collect();
    return posts.sort((a, b) => b.updatedAt - a.updatedAt);
  },
});

export const getBySlug = query({
  args: { slug: v.string(), includeDrafts: v.optional(v.boolean()) },
  handler: async (ctx, args) => {
    const post = await ctx.db
      .query("blogPosts")
      .withIndex("by_slug", (q) => q.eq("slug", args.slug))
      .unique();
    if (!post) return null;
    if (!post.published && !args.includeDrafts) return null;
    return post;
  },
});

export const upsert = mutation({
  args: {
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
    faqItems: v.array(v.object({ question: v.string(), answer: v.string() })),
    readingMinutes: v.number(),
    published: v.boolean(),
  },
  handler: async (ctx, args) => {
    const now = Date.now();
    const existing = await ctx.db
      .query("blogPosts")
      .withIndex("by_slug", (q) => q.eq("slug", args.slug))
      .unique();

    if (existing) {
      await ctx.db.patch(existing._id, {
        ...args,
        publishedAt: existing.publishedAt || now,
        updatedAt: now,
      });
      return await ctx.db.get(existing._id);
    }

    const id = await ctx.db.insert("blogPosts", {
      ...args,
      publishedAt: now,
      updatedAt: now,
    });
    return await ctx.db.get(id);
  },
});

export const togglePublish = mutation({
  args: { id: v.id("blogPosts"), published: v.boolean() },
  handler: async (ctx, args) => {
    const existing = await ctx.db.get(args.id);
    if (!existing) throw new Error("Blog post not found");
    await ctx.db.patch(args.id, {
      published: args.published,
      updatedAt: Date.now(),
    });
    return await ctx.db.get(args.id);
  },
});
