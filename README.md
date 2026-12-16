# Transcendental Paintings — Handcrafted Art E-Commerce, CMS & Customer Success Platform

**Made by Drashti** · Lippan Art · Mirror Mosaic · Dot Art  
Contact: `+91 9930643066` · Instagram: `@transcendental_paintings`

## Stack
- **Frontend**: Flutter Web (`frontend/`) styled strictly per the Transcendental Paintings PPT brand guidelines (Royal Cobalt `#123985`, Warm Ivory Parchment `#F8F6F0`, Soft Cream `#F3EEDB`, double-line frames, diamond dividers, Cormorant Garamond / Lora / Dancing Script typography).
- **Backend API & SEO/AEO Server**: Golang 1.22+ (`backend/`) serving REST APIs, Razorpay Test/Staging + Sandbox payment gateway, multipart image uploads, static Flutter Web bundle, `sitemap.xml`, `robots.txt`, `llms.txt`, and Schema.org JSON-LD SSR pages.
- **Database & Serverless Functions**: Convex (`convex/`) with real-time schema, product CRUD & list/delist mutations, CRM customers, Customer Success ticket threads, orders, and SEO/AEO blog posts.
- **Staging**: Multi-stage `Dockerfile` + `railway.toml` configured for Railway `staging` environment.

## Key Features
1. **E-Commerce Storefront**: Filter by 9 catalog collections (Royal Collection, Mandala Collection, Mirror Mosaic, Jarokha, Small Pieces, T-Light Holders, Wall Clock, Wall Hanging, Religious Pieces), search, product detail modals, shopping bag, and checkout.
2. **Product CMS (`/cms`)**: View all listed and delisted products, upload new products with image upload (`/api/cms/upload`), edit product details/SEO fields/pricing/stock, and one-click **List / Delist** toggle.
3. **Customer Management & Customer Success**: Customer directory with segment badges (`VIP`, `Repeat`, `New`, `At Risk`), lifetime value, order count, health score slider, success notes, touchpoint logging, plus a full Customer Success ticket inbox linked to the public Support & Custom Commission form.
4. **Payment Gateway (Staging)**: Razorpay Orders API + HMAC-SHA256 verification (`RAZORPAY_KEY_ID` / `RAZORPAY_KEY_SECRET`), with automatic interactive **Staging Sandbox Checkout** fallback when test keys are unset.
5. **SEO & AI Engine Optimization (AEO)**: 6 seeded authoritative guides with Key Takeaways, Schema.org `Article`, `Product`, `Organization`, and `FAQPage` JSON-LD, `/sitemap.xml`, `/robots.txt` (AI-crawler friendly), and `/llms.txt`.

## Running & Deploying Staging
- **Convex Staging**:
  ```bash
  cd convex
  npm install
  npx convex deploy
  npx convex run seed:seedAll
  ```
- **Railway Staging**:
  Deploy using `Dockerfile` + `railway.toml` and set `CONVEX_URL`, `CMS_ADMIN_PASSWORD`, `INFINITY_BLIP_MCP_URL`, and optional `RAZORPAY_KEY_ID` / `RAZORPAY_KEY_SECRET`.
- **Infinity Blip MCP Setup**:
  1. Copy `.mcp.json` / `.env.example` and set `INFINITY_BLIP_MCP_URL=https://mcp.infinityblip.com/l/{your-slug}/mcp` (get your personal connector URL from https://mcp.infinityblip.com/members).
  2. In Studio CMS → **Blogs** → **Infinity Blip Brief Studio**, preview 0-Qx briefs or run live Edge/Mesh briefs using your prepaid Qx ledger (`get_usage_info` and `list_prompt_atoms` are always 0 Qx).
