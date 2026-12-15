import { httpRouter } from "convex/server";
import { httpAction } from "./_generated/server";
import { api } from "./_generated/api";

const http = httpRouter();

http.route({
  path: "/health",
  method: "GET",
  handler: httpAction(async (ctx) => {
    const products = await ctx.runQuery(api.products.listAll, {});
    return new Response(
      JSON.stringify({
        status: "ok",
        service: "transcendental-paintings-convex",
        productsCount: products.length,
      }),
      { status: 200, headers: { "Content-Type": "application/json" } }
    );
  }),
});

export default http;
