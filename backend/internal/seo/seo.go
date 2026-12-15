package seo

import (
	"encoding/json"
	"fmt"
	"html"
	"net/http"
	"strings"
	"time"
	"transcendental-paintings/internal/models"
	"transcendental-paintings/internal/store"
)

type Engine struct {
	Store store.Store
}

func baseURL(r *http.Request) string {
	scheme := "https"
	if r.TLS == nil && (strings.HasPrefix(r.Host, "localhost") || strings.HasPrefix(r.Host, "127.0.0.1")) {
		scheme = "http"
	}
	if fwd := r.Header.Get("X-Forwarded-Proto"); fwd != "" {
		scheme = fwd
	}
	return fmt.Sprintf("%s://%s", scheme, r.Host)
}

func IsCrawler(r *http.Request) bool {
	if r.URL.Query().Get("ssr") == "1" {
		return true
	}
	ua := strings.ToLower(r.UserAgent())
	crawlers := []string{
		"googlebot", "bingbot", "slurp", "duckduckbot", "baiduspider",
		"yandex", "facebot", "twitterbot", "linkedinbot", "whatsapp",
		"gptbot", "chatgpt-user", "oai-searchbot", "claudebot",
		"anthropic-ai", "perplexitybot", "applebot", "curl/",
	}
	for _, c := range crawlers {
		if strings.Contains(ua, c) {
			return true
		}
	}
	return false
}

func (e *Engine) HandleRobots(w http.ResponseWriter, r *http.Request) {
	base := baseURL(r)
	w.Header().Set("Content-Type", "text/plain; charset=utf-8")
	fmt.Fprintf(w, `User-agent: *
Allow: /
Disallow: /cms
Disallow: /api/cms/

User-agent: GPTBot
Allow: /

User-agent: OAI-SearchBot
Allow: /

User-agent: ClaudeBot
Allow: /

User-agent: PerplexityBot
Allow: /

Sitemap: %s/sitemap.xml
# AI Engine Optimization index
LLMs-Txt: %s/llms.txt
`, base, base)
}

func (e *Engine) HandleSitemap(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()
	base := baseURL(r)
	products, _ := e.Store.ListPublicProducts(ctx, "", "")
	blogs, _ := e.Store.ListPublishedBlogs(ctx)

	var sb strings.Builder
	sb.WriteString(`<?xml version="1.0" encoding="UTF-8"?>` + "\n")
	sb.WriteString(`<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">` + "\n")

	addURL := func(path, changefreq, priority string, ts int64) {
		lastmod := time.Now().UTC().Format("2006-01-02")
		if ts > 0 {
			lastmod = time.UnixMilli(ts).UTC().Format("2006-01-02")
		}
		sb.WriteString(fmt.Sprintf("  <url><loc>%s%s</loc><lastmod>%s</lastmod><changefreq>%s</changefreq><priority>%s</priority></url>\n",
			html.EscapeString(base), html.EscapeString(path), lastmod, changefreq, priority))
	}

	addURL("/", "daily", "1.0", 0)
	addURL("/shop", "daily", "0.9", 0)
	addURL("/blog", "weekly", "0.9", 0)
	addURL("/support", "monthly", "0.6", 0)

	for _, p := range products {
		addURL("/products/"+p.Slug, "weekly", "0.8", p.UpdatedAt)
	}
	for _, b := range blogs {
		addURL("/blog/"+b.Slug, "weekly", "0.85", b.UpdatedAt)
	}

	sb.WriteString(`</urlset>`)
	w.Header().Set("Content-Type", "application/xml; charset=utf-8")
	_, _ = w.Write([]byte(sb.String()))
}

func (e *Engine) HandleLLMsTxt(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()
	base := baseURL(r)
	products, _ := e.Store.ListPublicProducts(ctx, "", "")
	blogs, _ := e.Store.ListPublishedBlogs(ctx)

	var sb strings.Builder
	sb.WriteString("# Transcendental Paintings — Made by Drashti\n\n")
	sb.WriteString("> Handcrafted Lippan Art, Mirror Mosaic, and Dot Art studio creating timeless Indian wall decor, Jarokhas, functional wall clocks, coasters, T-light holders, and spiritual mandalas.\n\n")
	sb.WriteString("## Brand Facts\n")
	sb.WriteString("- Brand Name: Transcendental Paintings\n")
	sb.WriteString("- Artist & Founder: Drashti\n")
	sb.WriteString("- Mediums: Lippan Art (Kutchi mud & mirror relief), Mirror Mosaic, Dot Art\n")
	sb.WriteString("- Phone / WhatsApp: +91 9930643066\n")
	sb.WriteString("- Instagram: @transcendental_paintings\n")
	sb.WriteString("- Currency: INR (Indian Rupees), starting from ₹130\n\n")

	sb.WriteString("## Listed Collections & Artworks\n")
	for _, p := range products {
		sb.WriteString(fmt.Sprintf("- [%s](%s/products/%s): %s | Size: %s | Price: ₹%.0f — %s\n",
			p.Title, base, p.Slug, p.Collection, p.Size, p.PriceINR, p.Description))
	}

	sb.WriteString("\n## Editorial Guides & Answers (SEO & AEO)\n")
	for _, b := range blogs {
		sb.WriteString(fmt.Sprintf("- [%s](%s/blog/%s): %s\n", b.Title, base, b.Slug, b.Excerpt))
		for _, faq := range b.FAQItems {
			sb.WriteString(fmt.Sprintf("  - Q: %s\n    A: %s\n", faq.Question, faq.Answer))
		}
	}

	w.Header().Set("Content-Type", "text/plain; charset=utf-8")
	_, _ = w.Write([]byte(sb.String()))
}

func (e *Engine) RenderSSRProduct(w http.ResponseWriter, r *http.Request, p *models.Product) {
	base := baseURL(r)
	title := p.SEOTitle
	if title == "" {
		title = fmt.Sprintf("%s | Transcendental Paintings by Drashti", p.Title)
	}
	desc := p.SEODescription
	if desc == "" {
		desc = p.Description
	}
	avail := "https://schema.org/OutOfStock"
	if p.Stock > 0 && p.IsListed {
		avail = "https://schema.org/InStock"
	}

	ld := map[string]any{
		"@context":    "https://schema.org",
		"@type":       "Product",
		"name":        p.Title,
		"description": desc,
		"sku":         p.SKU,
		"image":       base + p.ImageURL,
		"brand": map[string]any{
			"@type": "Brand",
			"name":  "Transcendental Paintings",
		},
		"material": p.Medium,
		"size":     p.Size,
		"offers": map[string]any{
			"@type":         "Offer",
			"priceCurrency": "INR",
			"price":         fmt.Sprintf("%.0f", p.PriceINR),
			"availability":  avail,
			"url":           fmt.Sprintf("%s/products/%s", base, p.Slug),
		},
	}
	ldBytes, _ := json.MarshalIndent(ld, "", "  ")

	w.Header().Set("Content-Type", "text/html; charset=utf-8")
	fmt.Fprintf(w, `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>%s</title>
<meta name="description" content="%s" />
<link rel="canonical" href="%s/products/%s" />
<meta property="og:type" content="product" />
<meta property="og:title" content="%s" />
<meta property="og:description" content="%s" />
<meta property="og:image" content="%s%s" />
<script type="application/ld+json">%s</script>
<style>body{font-family:Georgia,serif;background:#F8F6F0;color:#123985;max-width:860px;margin:40px auto;padding:24px;border:2px solid #123985}</style>
</head>
<body>
  <header><p><strong>TRANSCENDENTAL PAINTINGS</strong> · Handcrafted Art | Timeless Beauty · Made by Drashti</p></header>
  <main>
    <article>
      <p>%s · %s</p>
      <h1>%s</h1>
      <img src="%s" alt="%s" style="max-width:420px;border:1px solid #123985" />
      <p><strong>Price:</strong> ₹%.0f</p>
      <p><strong>Size:</strong> %s</p>
      <p><strong>Medium:</strong> %s</p>
      <p>%s</p>
      <p><a href="%s/#/product/%s">Open Interactive Storefront</a></p>
    </article>
  </main>
</body>
</html>`,
		html.EscapeString(title), html.EscapeString(desc),
		html.EscapeString(base), html.EscapeString(p.Slug),
		html.EscapeString(title), html.EscapeString(desc),
		html.EscapeString(base), html.EscapeString(p.ImageURL),
		string(ldBytes),
		html.EscapeString(p.Collection), html.EscapeString(p.Category),
		html.EscapeString(p.Title),
		html.EscapeString(p.ImageURL), html.EscapeString(p.Title),
		p.PriceINR, html.EscapeString(p.Size), html.EscapeString(p.Medium),
		html.EscapeString(p.Description),
		html.EscapeString(base), html.EscapeString(p.Slug),
	)
}

func (e *Engine) RenderSSRBlog(w http.ResponseWriter, r *http.Request, b *models.BlogPost) {
	base := baseURL(r)
	title := b.SEOTitle
	if title == "" {
		title = b.Title + " | Transcendental Paintings Journal"
	}

	articleLD := map[string]any{
		"@context":      "https://schema.org",
		"@type":         "Article",
		"headline":      b.Title,
		"description":   b.SEODescription,
		"image":         base + b.CoverImageURL,
		"datePublished": time.UnixMilli(b.PublishedAt).UTC().Format(time.RFC3339),
		"dateModified":  time.UnixMilli(b.UpdatedAt).UTC().Format(time.RFC3339),
		"author": map[string]any{
			"@type": "Person",
			"name":  "Drashti",
		},
		"publisher": map[string]any{
			"@type": "Organization",
			"name":  "Transcendental Paintings",
		},
	}

	faqEntities := make([]map[string]any, 0, len(b.FAQItems))
	for _, f := range b.FAQItems {
		faqEntities = append(faqEntities, map[string]any{
			"@type": "Question",
			"name":  f.Question,
			"acceptedAnswer": map[string]any{
				"@type": "Answer",
				"text":  f.Answer,
			},
		})
	}
	faqLD := map[string]any{
		"@context":   "https://schema.org",
		"@type":      "FAQPage",
		"mainEntity": faqEntities,
	}

	articleBytes, _ := json.MarshalIndent(articleLD, "", "  ")
	faqBytes, _ := json.MarshalIndent(faqLD, "", "  ")

	var takeawaysHTML strings.Builder
	for _, t := range b.KeyTakeaways {
		takeawaysHTML.WriteString("<li>" + html.EscapeString(t) + "</li>")
	}
	var faqHTML strings.Builder
	for _, f := range b.FAQItems {
		faqHTML.WriteString(fmt.Sprintf("<dt><strong>%s</strong></dt><dd>%s</dd>", html.EscapeString(f.Question), html.EscapeString(f.Answer)))
	}

	w.Header().Set("Content-Type", "text/html; charset=utf-8")
	fmt.Fprintf(w, `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>%s</title>
<meta name="description" content="%s" />
<meta name="keywords" content="%s" />
<link rel="canonical" href="%s/blog/%s" />
<meta property="og:type" content="article" />
<meta property="og:title" content="%s" />
<meta property="og:description" content="%s" />
<meta property="og:image" content="%s%s" />
<script type="application/ld+json">%s</script>
<script type="application/ld+json">%s</script>
<style>body{font-family:Georgia,serif;background:#F8F6F0;color:#123985;max-width:860px;margin:40px auto;padding:24px;border:2px solid #123985;line-height:1.65}</style>
</head>
<body>
  <article>
    <p>%s · %d min read · %s</p>
    <h1>%s</h1>
    <p><em>%s</em></p>
    <section>
      <h2>Key Takeaways</h2>
      <ul>%s</ul>
    </section>
    <section>
      <pre style="white-space:pre-wrap;font-family:inherit">%s</pre>
    </section>
    <section>
      <h2>Frequently Asked Questions</h2>
      <dl>%s</dl>
    </section>
  </article>
</body>
</html>`,
		html.EscapeString(title), html.EscapeString(b.SEODescription),
		html.EscapeString(strings.Join(b.TargetKeywords, ", ")),
		html.EscapeString(base), html.EscapeString(b.Slug),
		html.EscapeString(title), html.EscapeString(b.SEODescription),
		html.EscapeString(base), html.EscapeString(b.CoverImageURL),
		string(articleBytes), string(faqBytes),
		html.EscapeString(b.Category), b.ReadingMinutes, html.EscapeString(b.Author),
		html.EscapeString(b.Title), html.EscapeString(b.Subtitle),
		takeawaysHTML.String(), html.EscapeString(b.ContentMarkdown), faqHTML.String(),
	)
}
