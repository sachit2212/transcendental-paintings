package api

import (
	"crypto/rand"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"time"
	"transcendental-paintings/internal/models"
	"transcendental-paintings/internal/payments"
	"transcendental-paintings/internal/seo"
	"transcendental-paintings/internal/store"
)

type Server struct {
	Store       store.Store
	Gateway     *payments.Gateway
	SEO         *seo.Engine
	StaticDir   string
	UploadDir   string
	WebDir      string
	CMSPassword string

	mu     sync.RWMutex
	tokens map[string]int64
}

func NewServer(st store.Store, gw *payments.Gateway, staticDir, uploadDir, webDir, cmsPassword string) *Server {
	if cmsPassword == "" {
		cmsPassword = "drashti-studio-2026"
	}
	return &Server{
		Store:       st,
		Gateway:     gw,
		SEO:         &seo.Engine{Store: st},
		StaticDir:   staticDir,
		UploadDir:   uploadDir,
		WebDir:      webDir,
		CMSPassword: cmsPassword,
		tokens:      map[string]int64{"staging-demo-token": time.Now().Add(365 * 24 * time.Hour).Unix()},
	}
}

func (s *Server) Router() http.Handler {
	mux := http.NewServeMux()

	// Health & Brand
	mux.HandleFunc("GET /api/health", s.handleHealth)
	mux.HandleFunc("GET /api/brand", s.handleBrand)

	// Public Storefront
	mux.HandleFunc("GET /api/products", s.handleListPublicProducts)
	mux.HandleFunc("GET /api/products/{slug}", s.handleGetPublicProduct)
	mux.HandleFunc("GET /api/collections", s.handleCollections)

	// Public SEO/AEO Blogs
	mux.HandleFunc("GET /api/blogs", s.handleListPublishedBlogs)
	mux.HandleFunc("GET /api/blogs/{slug}", s.handleGetPublishedBlog)

	// Public Support / Custom Commission Inquiry & Consignment Tracking
	mux.HandleFunc("POST /api/tickets", s.handlePublicCreateTicket)
	mux.HandleFunc("GET /api/track/{ref}", s.handleTrackConsignment)

	// Checkout & Payment Gateway (Razorpay Test / Sandbox)
	mux.HandleFunc("POST /api/checkout/create-order", s.handleCreateCheckoutOrder)
	mux.HandleFunc("POST /api/checkout/verify-payment", s.handleVerifyPayment)

	// CMS Auth
	mux.HandleFunc("POST /api/cms/login", s.handleCMSLogin)

	// Protected CMS & Customer Success endpoints
	mux.HandleFunc("GET /api/cms/products", s.requireCMS(s.handleCMSListProducts))
	mux.HandleFunc("GET /api/cms/products/{id}", s.requireCMS(s.handleCMSGetProduct))
	mux.HandleFunc("POST /api/cms/products", s.requireCMS(s.handleCMSCreateProduct))
	mux.HandleFunc("PUT /api/cms/products/{id}", s.requireCMS(s.handleCMSUpdateProduct))
	mux.HandleFunc("PATCH /api/cms/products/{id}/listing", s.requireCMS(s.handleCMSToggleListing))
	mux.HandleFunc("DELETE /api/cms/products/{id}", s.requireCMS(s.handleCMSDeleteProduct))
	mux.HandleFunc("POST /api/cms/upload", s.requireCMS(s.handleCMSUpload))

	mux.HandleFunc("GET /api/cms/customers", s.requireCMS(s.handleCMSListCustomers))
	mux.HandleFunc("POST /api/cms/customers", s.requireCMS(s.handleCMSUpsertCustomer))
	mux.HandleFunc("PATCH /api/cms/customers/{id}", s.requireCMS(s.handleCMSUpdateCustomerSuccess))
	mux.HandleFunc("POST /api/cms/customers/{id}/journey", s.requireCMS(s.handleCMSAddJourneyEvent))

	mux.HandleFunc("GET /api/cms/tickets", s.requireCMS(s.handleCMSListTickets))
	mux.HandleFunc("POST /api/cms/tickets/{id}/reply", s.requireCMS(s.handleCMSReplyTicket))
	mux.HandleFunc("PATCH /api/cms/tickets/{id}/status", s.requireCMS(s.handleCMSUpdateTicketStatus))

	mux.HandleFunc("GET /api/cms/orders", s.requireCMS(s.handleCMSListOrders))
	mux.HandleFunc("PATCH /api/cms/orders/{id}/fulfillment", s.requireCMS(s.handleCMSUpdateOrderFulfillment))
	mux.HandleFunc("PATCH /api/cms/orders/{id}/dispatch", s.requireCMS(s.handleCMSUpdateOrderDispatch))

	mux.HandleFunc("GET /api/cms/special-orders", s.requireCMS(s.handleCMSListSpecialOrders))
	mux.HandleFunc("POST /api/cms/special-orders", s.requireCMS(s.handleCMSCreateSpecialOrder))
	mux.HandleFunc("PATCH /api/cms/special-orders/{id}", s.requireCMS(s.handleCMSUpdateSpecialOrder))

	mux.HandleFunc("GET /api/cms/blogs", s.requireCMS(s.handleCMSListBlogs))
	mux.HandleFunc("POST /api/cms/blogs", s.requireCMS(s.handleCMSUpsertBlog))
	mux.HandleFunc("PATCH /api/cms/blogs/{id}/publish", s.requireCMS(s.handleCMSToggleBlogPublish))

	// Infinity Blip MCP Studio Bridge
	mux.HandleFunc("GET /api/cms/infinity-blip/status", s.requireCMS(s.handleInfinityBlipStatus))
	mux.HandleFunc("POST /api/cms/infinity-blip/brief", s.requireCMS(s.handleInfinityBlipBrief))

	// SEO & AEO Endpoints
	mux.HandleFunc("GET /robots.txt", s.SEO.HandleRobots)
	mux.HandleFunc("GET /sitemap.xml", s.SEO.HandleSitemap)
	mux.HandleFunc("GET /llms.txt", s.SEO.HandleLLMsTxt)
	mux.HandleFunc("GET /products/{slug}", s.handleProductPage)
	mux.HandleFunc("GET /blog/{slug}", s.handleBlogPage)

	// Static assets: catalog photos & CMS uploads
	if s.StaticDir != "" {
		mux.Handle("GET /assets/catalog/", http.StripPrefix("/assets/catalog/", http.FileServer(http.Dir(filepath.Join(s.StaticDir, "catalog")))))
	}
	if s.UploadDir != "" {
		mux.Handle("GET /uploads/", http.StripPrefix("/uploads/", http.FileServer(http.Dir(s.UploadDir))))
	}

	// Flutter Web SPA Fallback
	mux.HandleFunc("/", s.handleSPA)

	return withCORS(mux)
}

func withCORS(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Access-Control-Allow-Origin", "*")
		w.Header().Set("Access-Control-Allow-Methods", "GET, POST, PUT, PATCH, DELETE, OPTIONS")
		w.Header().Set("Access-Control-Allow-Headers", "Content-Type, Authorization, X-CMS-Key")
		if r.Method == http.MethodOptions {
			w.WriteHeader(http.StatusNoContent)
			return
		}
		next.ServeHTTP(w, r)
	})
}

func writeJSON(w http.ResponseWriter, status int, payload any) {
	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(payload)
}

func writeError(w http.ResponseWriter, status int, msg string) {
	writeJSON(w, status, map[string]string{"error": msg})
}

func (s *Server) requireCMS(next http.HandlerFunc) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		token := strings.TrimSpace(r.Header.Get("X-CMS-Key"))
		if token == "" {
			auth := r.Header.Get("Authorization")
			if strings.HasPrefix(auth, "Bearer ") {
				token = strings.TrimSpace(strings.TrimPrefix(auth, "Bearer "))
			}
		}
		if token == "" {
			writeError(w, http.StatusUnauthorized, "CMS authentication required")
			return
		}
		if token == s.CMSPassword {
			next(w, r)
			return
		}
		s.mu.RLock()
		exp, ok := s.tokens[token]
		s.mu.RUnlock()
		if !ok || time.Now().Unix() > exp {
			writeError(w, http.StatusUnauthorized, "Invalid or expired CMS token")
			return
		}
		next(w, r)
	}
}

func (s *Server) handleCMSLogin(w http.ResponseWriter, r *http.Request) {
	var body struct {
		Password string `json:"password"`
	}
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		writeError(w, http.StatusBadRequest, "invalid request body")
		return
	}
	if body.Password != s.CMSPassword {
		writeError(w, http.StatusUnauthorized, "incorrect studio passcode")
		return
	}
	buf := make([]byte, 24)
	_, _ = rand.Read(buf)
	tok := hex.EncodeToString(buf)
	s.mu.Lock()
	s.tokens[tok] = time.Now().Add(7 * 24 * time.Hour).Unix()
	s.mu.Unlock()
	writeJSON(w, http.StatusOK, map[string]any{
		"token":   tok,
		"role":    "studio_admin",
		"studio":  "Transcendental Paintings",
		"expires": time.Now().Add(7 * 24 * time.Hour).UTC().Format(time.RFC3339),
	})
}

func (s *Server) handleHealth(w http.ResponseWriter, r *http.Request) {
	prods, _ := s.Store.ListAllProducts(r.Context())
	listed := 0
	for _, p := range prods {
		if p.IsListed {
			listed++
		}
	}
	blogs, _ := s.Store.ListPublishedBlogs(r.Context())
	envName := os.Getenv("APP_ENV")
	if envName == "" {
		envName = "staging"
	}
	writeJSON(w, http.StatusOK, map[string]any{
		"status":         "ok",
		"service":        "transcendental-paintings-api",
		"environment":    envName,
		"storeMode":      s.Store.Mode(),
		"paymentMode":    s.Gateway.Mode(),
		"totalProducts":  len(prods),
		"listedProducts": listed,
		"publishedBlogs": len(blogs),
		"timestamp":      time.Now().UTC().Format(time.RFC3339),
	})
}

func (s *Server) handleBrand(w http.ResponseWriter, _ *http.Request) {
	writeJSON(w, http.StatusOK, map[string]any{
		"name":        "TRANSCENDENTAL PAINTINGS",
		"tagline":     "Handcrafted Art | Timeless Beauty",
		"motto":       "TRADITION · ART · TIMELESS BEAUTY",
		"artist":      "Made by Drashti",
		"mediums":     []string{"Lippan Art", "Mirror Mosaic", "Dot Art"},
		"phone":       "9930643066",
		"instagram":   "transcendental_paintings",
		"logoUrl":     "/assets/catalog/brand-mandala-logo.jpg",
		"coverLogo":   "/assets/catalog/brand-mandala-cover.jpg",
		"palette": map[string]string{
			"ivory":        "#F8F6F0",
			"parchmentBox": "#F3EEDB",
			"cobalt":       "#123985",
			"cobaltDark":   "#0D2C6B",
			"gold":         "#C59B3B",
		},
	})
}

func (s *Server) handleListPublicProducts(w http.ResponseWriter, r *http.Request) {
	col := r.URL.Query().Get("collection")
	search := r.URL.Query().Get("q")
	prods, err := s.Store.ListPublicProducts(r.Context(), col, search)
	if err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"products": prods})
}

func (s *Server) handleGetPublicProduct(w http.ResponseWriter, r *http.Request) {
	slug := r.PathValue("slug")
	p, err := s.Store.GetProductBySlug(r.Context(), slug, false)
	if err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}
	if p == nil {
		writeError(w, http.StatusNotFound, "product not found or delisted")
		return
	}
	writeJSON(w, http.StatusOK, p)
}

func (s *Server) handleCollections(w http.ResponseWriter, r *http.Request) {
	prods, err := s.Store.ListPublicProducts(r.Context(), "", "")
	if err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}
	counts := map[string]int{}
	order := make([]string, 0)
	for _, p := range prods {
		if _, exists := counts[p.Collection]; !exists {
			order = append(order, p.Collection)
		}
		counts[p.Collection]++
	}
	res := make([]map[string]any, 0, len(order))
	for _, name := range order {
		res = append(res, map[string]any{"name": name, "count": counts[name]})
	}
	writeJSON(w, http.StatusOK, map[string]any{"collections": res})
}

func (s *Server) handleListPublishedBlogs(w http.ResponseWriter, r *http.Request) {
	blogs, err := s.Store.ListPublishedBlogs(r.Context())
	if err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"blogs": blogs})
}

func (s *Server) handleGetPublishedBlog(w http.ResponseWriter, r *http.Request) {
	slug := r.PathValue("slug")
	b, err := s.Store.GetBlogBySlug(r.Context(), slug, false)
	if err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}
	if b == nil {
		writeError(w, http.StatusNotFound, "blog post not found")
		return
	}
	writeJSON(w, http.StatusOK, b)
}

func (s *Server) handlePublicCreateTicket(w http.ResponseWriter, r *http.Request) {
	var body struct {
		CustomerName  string `json:"customerName"`
		CustomerEmail string `json:"customerEmail"`
		CustomerPhone string `json:"customerPhone"`
		OrderNumber   string `json:"orderNumber"`
		Subject       string `json:"subject"`
		Category      string `json:"category"`
		Message       string `json:"message"`
	}
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		writeError(w, http.StatusBadRequest, "invalid request payload")
		return
	}
	if strings.TrimSpace(body.CustomerName) == "" || strings.TrimSpace(body.CustomerEmail) == "" || strings.TrimSpace(body.Subject) == "" || strings.TrimSpace(body.Message) == "" {
		writeError(w, http.StatusBadRequest, "name, email, subject, and message are required")
		return
	}
	if body.Category == "" {
		body.Category = "custom_commission"
	}
	t, err := s.Store.CreateTicket(r.Context(), models.SupportTicket{
		CustomerName:  body.CustomerName,
		CustomerEmail: body.CustomerEmail,
		CustomerPhone: body.CustomerPhone,
		OrderNumber:   body.OrderNumber,
		Subject:       body.Subject,
		Category:      body.Category,
		Priority:      "medium",
	}, body.Message)
	if err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}
	writeJSON(w, http.StatusCreated, t)
}

func (s *Server) handleCreateCheckoutOrder(w http.ResponseWriter, r *http.Request) {
	var req models.CheckoutCreateRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		writeError(w, http.StatusBadRequest, "invalid checkout request")
		return
	}
	if len(req.Items) == 0 || strings.TrimSpace(req.CustomerEmail) == "" || strings.TrimSpace(req.CustomerName) == "" {
		writeError(w, http.StatusBadRequest, "customer details and at least one item are required")
		return
	}

	var subtotal float64
	verifiedItems := make([]models.OrderItem, 0, len(req.Items))
	for _, it := range req.Items {
		if it.Quantity <= 0 {
			continue
		}
		prod, err := s.Store.GetProductBySlug(r.Context(), it.Slug, false)
		if err != nil || prod == nil {
			prod, _ = s.Store.GetProductByID(r.Context(), it.ProductID)
		}
		if prod == nil || !prod.IsListed {
			writeError(w, http.StatusBadRequest, fmt.Sprintf("product %q is unavailable or delisted", it.Title))
			return
		}
		subtotal += prod.PriceINR * float64(it.Quantity)
		verifiedItems = append(verifiedItems, models.OrderItem{
			ProductID: prod.ID,
			Slug:      prod.Slug,
			Title:     prod.Title,
			PriceINR:  prod.PriceINR,
			Quantity:  it.Quantity,
			ImageURL:  prod.ImageURL,
		})
	}
	if len(verifiedItems) == 0 {
		writeError(w, http.StatusBadRequest, "no valid items in order")
		return
	}

	var shipping float64
	if subtotal < 999 {
		shipping = 79
	}
	total := subtotal + shipping
	orderNum := fmt.Sprintf("TP-ORD-%d", time.Now().UnixMilli()%10000000)

	gwOrder, err := s.Gateway.CreateOrder(r.Context(), orderNum, total)
	if err != nil {
		writeError(w, http.StatusBadGateway, err.Error())
		return
	}

	created, err := s.Store.CreateOrder(r.Context(), models.Order{
		OrderNumber:     orderNum,
		CustomerName:    req.CustomerName,
		CustomerEmail:   req.CustomerEmail,
		CustomerPhone:   req.CustomerPhone,
		ShippingAddress: req.ShippingAddress,
		City:            req.City,
		State:           req.State,
		Pincode:         req.Pincode,
		Items:           verifiedItems,
		SubtotalINR:     subtotal,
		ShippingINR:     shipping,
		TotalINR:        total,
		Currency:        "INR",
		PaymentGateway:  gwOrder.Gateway,
		GatewayOrderID:  gwOrder.GatewayOrderID,
	})
	if err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}

	writeJSON(w, http.StatusCreated, map[string]any{
		"order":   created,
		"payment": gwOrder,
	})
}

func (s *Server) handleVerifyPayment(w http.ResponseWriter, r *http.Request) {
	var req models.CheckoutVerifyRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		writeError(w, http.StatusBadRequest, "invalid payment verification payload")
		return
	}
	if !s.Gateway.VerifySignature(req.GatewayOrderID, req.GatewayPaymentID, req.Signature) {
		writeError(w, http.StatusBadRequest, "payment signature verification failed")
		return
	}
	order, err := s.Store.MarkOrderPaid(r.Context(), req.GatewayOrderID, req.GatewayPaymentID)
	if err != nil {
		writeError(w, http.StatusNotFound, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{
		"verified": true,
		"order":    order,
	})
}

func (s *Server) handleCMSListProducts(w http.ResponseWriter, r *http.Request) {
	prods, err := s.Store.ListAllProducts(r.Context())
	if err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"products": prods})
}

func (s *Server) handleCMSGetProduct(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("id")
	p, err := s.Store.GetProductByID(r.Context(), id)
	if err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}
	if p == nil {
		writeError(w, http.StatusNotFound, "product not found")
		return
	}
	writeJSON(w, http.StatusOK, p)
}

func slugify(s string) string {
	s = strings.ToLower(strings.TrimSpace(s))
	var b strings.Builder
	prevDash := false
	for _, r := range s {
		if (r >= 'a' && r <= 'z') || (r >= '0' && r <= '9') {
			b.WriteRune(r)
			prevDash = false
		} else if !prevDash {
			b.WriteRune('-')
			prevDash = true
		}
	}
	return strings.Trim(b.String(), "-")
}

func (s *Server) handleCMSCreateProduct(w http.ResponseWriter, r *http.Request) {
	var p models.Product
	if err := json.NewDecoder(r.Body).Decode(&p); err != nil {
		writeError(w, http.StatusBadRequest, "invalid product payload")
		return
	}
	if strings.TrimSpace(p.Title) == "" || p.PriceINR <= 0 {
		writeError(w, http.StatusBadRequest, "title and positive priceInr are required")
		return
	}
	if p.Slug == "" {
		p.Slug = fmt.Sprintf("%s-%d", slugify(p.Title), time.Now().Unix()%10000)
	}
	if p.SKU == "" {
		p.SKU = fmt.Sprintf("TP-CMS-%d", time.Now().Unix()%100000)
	}
	if p.Medium == "" {
		p.Medium = "Lippan art, mirror mosaic, dot art"
	}
	if p.Size == "" {
		p.Size = "8 inches (diameter)"
	}
	if p.ImageURL == "" {
		p.ImageURL = "/assets/catalog/brand-mandala-logo.jpg"
	}
	created, err := s.Store.CreateProduct(r.Context(), p)
	if err != nil {
		writeError(w, http.StatusBadRequest, err.Error())
		return
	}
	writeJSON(w, http.StatusCreated, created)
}

func (s *Server) handleCMSUpdateProduct(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("id")
	var patch map[string]any
	if err := json.NewDecoder(r.Body).Decode(&patch); err != nil {
		writeError(w, http.StatusBadRequest, "invalid update payload")
		return
	}
	updated, err := s.Store.UpdateProduct(r.Context(), id, patch)
	if err != nil {
		writeError(w, http.StatusNotFound, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, updated)
}

func (s *Server) handleCMSToggleListing(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("id")
	var body struct {
		IsListed bool `json:"isListed"`
	}
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		writeError(w, http.StatusBadRequest, "invalid listing payload")
		return
	}
	updated, err := s.Store.ToggleProductListing(r.Context(), id, body.IsListed)
	if err != nil {
		writeError(w, http.StatusNotFound, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, updated)
}

func (s *Server) handleCMSDeleteProduct(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("id")
	if err := s.Store.DeleteProduct(r.Context(), id); err != nil {
		writeError(w, http.StatusNotFound, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, map[string]bool{"deleted": true})
}

func (s *Server) handleCMSUpload(w http.ResponseWriter, r *http.Request) {
	if err := r.ParseMultipartForm(10 << 20); err != nil {
		writeError(w, http.StatusBadRequest, "failed to parse multipart upload (max 10MB)")
		return
	}
	file, header, err := r.FormFile("file")
	if err != nil {
		writeError(w, http.StatusBadRequest, "missing 'file' form field")
		return
	}
	defer file.Close()

	if err := os.MkdirAll(s.UploadDir, 0o755); err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}
	ext := strings.ToLower(filepath.Ext(header.Filename))
	if ext == "" {
		ext = ".jpg"
	}
	safeName := fmt.Sprintf("art_%d_%s%s", time.Now().UnixMilli(), slugify(strings.TrimSuffix(header.Filename, ext)), ext)
	dstPath := filepath.Join(s.UploadDir, safeName)
	dst, err := os.Create(dstPath)
	if err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}
	defer dst.Close()
	if _, err := io.Copy(dst, file); err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}
	writeJSON(w, http.StatusCreated, map[string]string{
		"url":      "/uploads/" + safeName,
		"filename": safeName,
	})
}

func (s *Server) handleCMSListCustomers(w http.ResponseWriter, r *http.Request) {
	seg := r.URL.Query().Get("segment")
	custs, err := s.Store.ListCustomers(r.Context(), seg)
	if err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"customers": custs})
}

func (s *Server) handleCMSUpsertCustomer(w http.ResponseWriter, r *http.Request) {
	var c models.Customer
	if err := json.NewDecoder(r.Body).Decode(&c); err != nil {
		writeError(w, http.StatusBadRequest, "invalid customer payload")
		return
	}
	if strings.TrimSpace(c.Email) == "" || strings.TrimSpace(c.Name) == "" {
		writeError(w, http.StatusBadRequest, "name and email are required")
		return
	}
	saved, err := s.Store.UpsertCustomer(r.Context(), c)
	if err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, saved)
}

func (s *Server) handleCMSUpdateCustomerSuccess(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("id")
	var body struct {
		Segment            string  `json:"segment"`
		HealthScore        *int    `json:"healthScore"`
		Notes              *string `json:"notes"`
		SuccessOwner       *string `json:"successOwner"`
		JourneyStage       *string `json:"journeyStage"`
		AcquisitionChannel *string `json:"acquisitionChannel"`
		MarkContacted      bool    `json:"markContacted"`
	}
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		writeError(w, http.StatusBadRequest, "invalid update payload")
		return
	}
	updated, err := s.Store.UpdateCustomerSuccess(
		r.Context(),
		id,
		body.Segment,
		body.HealthScore,
		body.Notes,
		body.SuccessOwner,
		body.JourneyStage,
		body.AcquisitionChannel,
		body.MarkContacted,
	)
	if err != nil {
		writeError(w, http.StatusNotFound, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, updated)
}

func (s *Server) handleCMSAddJourneyEvent(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("id")
	var ev models.JourneyEvent
	if err := json.NewDecoder(r.Body).Decode(&ev); err != nil {
		writeError(w, http.StatusBadRequest, "invalid journey event payload")
		return
	}
	if strings.TrimSpace(ev.Title) == "" {
		writeError(w, http.StatusBadRequest, "title is required")
		return
	}
	if ev.EventType == "" {
		ev.EventType = "manual_touchpoint"
	}
	updated, err := s.Store.AddCustomerJourneyEvent(r.Context(), id, ev)
	if err != nil {
		writeError(w, http.StatusNotFound, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, updated)
}

func (s *Server) handleCMSListTickets(w http.ResponseWriter, r *http.Request) {
	status := r.URL.Query().Get("status")
	tickets, err := s.Store.ListTickets(r.Context(), status)
	if err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"tickets": tickets})
}

func (s *Server) handleCMSReplyTicket(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("id")
	var body struct {
		Sender   string `json:"sender"`
		Role     string `json:"role"`
		Body     string `json:"body"`
		Status   string `json:"status"`
		Priority string `json:"priority"`
		Rating   *int   `json:"satisfactionRating"`
	}
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		writeError(w, http.StatusBadRequest, "invalid reply payload")
		return
	}
	if body.Sender == "" {
		body.Sender = "Drashti Studio Concierge"
	}
	if body.Role == "" {
		body.Role = "success_team"
	}
	updated, err := s.Store.ReplyTicket(r.Context(), id, body.Sender, body.Role, body.Body, body.Status, body.Priority, body.Rating)
	if err != nil {
		writeError(w, http.StatusNotFound, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, updated)
}

func (s *Server) handleCMSUpdateTicketStatus(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("id")
	var body struct {
		Status   string `json:"status"`
		Priority string `json:"priority"`
	}
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		writeError(w, http.StatusBadRequest, "invalid status payload")
		return
	}
	updated, err := s.Store.UpdateTicketStatus(r.Context(), id, body.Status, body.Priority)
	if err != nil {
		writeError(w, http.StatusNotFound, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, updated)
}

func (s *Server) handleCMSListOrders(w http.ResponseWriter, r *http.Request) {
	orders, err := s.Store.ListOrders(r.Context())
	if err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"orders": orders})
}

func (s *Server) handleCMSUpdateOrderFulfillment(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("id")
	var body struct {
		FulfillmentStatus string `json:"fulfillmentStatus"`
	}
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		writeError(w, http.StatusBadRequest, "invalid payload")
		return
	}
	updated, err := s.Store.UpdateOrderFulfillment(r.Context(), id, body.FulfillmentStatus)
	if err != nil {
		writeError(w, http.StatusNotFound, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, updated)
}

func (s *Server) handleCMSUpdateOrderDispatch(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("id")
	var req models.DispatchUpdateRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		writeError(w, http.StatusBadRequest, "invalid dispatch payload")
		return
	}
	updated, err := s.Store.UpdateOrderDispatch(r.Context(), id, req)
	if err != nil {
		writeError(w, http.StatusNotFound, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, updated)
}

func (s *Server) handleCMSListSpecialOrders(w http.ResponseWriter, r *http.Request) {
	orderType := r.URL.Query().Get("type")
	items, err := s.Store.ListSpecialOrders(r.Context(), orderType)
	if err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"specialOrders": items})
}

func (s *Server) handleCMSCreateSpecialOrder(w http.ResponseWriter, r *http.Request) {
	var sp models.SpecialOrder
	if err := json.NewDecoder(r.Body).Decode(&sp); err != nil {
		writeError(w, http.StatusBadRequest, "invalid special order payload")
		return
	}
	if strings.TrimSpace(sp.Title) == "" || strings.TrimSpace(sp.CustomerName) == "" || strings.TrimSpace(sp.CustomerEmail) == "" {
		writeError(w, http.StatusBadRequest, "title, customerName, and customerEmail are required")
		return
	}
	if sp.Quantity <= 0 {
		sp.Quantity = 1
	}
	created, err := s.Store.CreateSpecialOrder(r.Context(), sp)
	if err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}
	writeJSON(w, http.StatusCreated, created)
}

func (s *Server) handleCMSUpdateSpecialOrder(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("id")
	var patch map[string]any
	if err := json.NewDecoder(r.Body).Decode(&patch); err != nil {
		writeError(w, http.StatusBadRequest, "invalid update payload")
		return
	}
	updated, err := s.Store.UpdateSpecialOrder(r.Context(), id, patch)
	if err != nil {
		writeError(w, http.StatusNotFound, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, updated)
}

func (s *Server) handleTrackConsignment(w http.ResponseWriter, r *http.Request) {
	ref := strings.TrimSpace(r.PathValue("ref"))
	if ref == "" {
		writeError(w, http.StatusBadRequest, "reference number required")
		return
	}
	orders, _ := s.Store.ListOrders(r.Context())
	for _, o := range orders {
		if strings.EqualFold(o.OrderNumber, ref) || strings.EqualFold(o.TrackingNumber, ref) {
			writeJSON(w, http.StatusOK, map[string]any{
				"kind":              "standard_order",
				"reference":         o.OrderNumber,
				"customerName":      o.CustomerName,
				"fulfillmentStatus": o.FulfillmentStatus,
				"dispatchStatus":    o.DispatchStatus,
				"courierProvider":   o.CourierProvider,
				"trackingNumber":    o.TrackingNumber,
				"trackingUrl":       o.TrackingURL,
				"estimatedDelivery": o.EstimatedDelivery,
			})
			return
		}
	}
	specials, _ := s.Store.ListSpecialOrders(r.Context(), "all")
	for _, sp := range specials {
		if strings.EqualFold(sp.ReferenceNumber, ref) || strings.EqualFold(sp.TrackingNumber, ref) {
			writeJSON(w, http.StatusOK, map[string]any{
				"kind":              sp.OrderType,
				"reference":         sp.ReferenceNumber,
				"title":             sp.Title,
				"customerName":      sp.CustomerName,
				"stage":             sp.Stage,
				"fulfillmentStatus": sp.FulfillmentStatus,
				"dispatchStatus":    sp.DispatchStatus,
				"courierProvider":   sp.CourierProvider,
				"trackingNumber":    sp.TrackingNumber,
				"trackingUrl":       sp.TrackingURL,
				"estimatedDelivery": sp.EstimatedDelivery,
			})
			return
		}
	}
	writeError(w, http.StatusNotFound, "consignment not found")
}

func (s *Server) handleCMSListBlogs(w http.ResponseWriter, r *http.Request) {
	blogs, err := s.Store.ListAllBlogs(r.Context())
	if err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"blogs": blogs})
}

func (s *Server) handleCMSUpsertBlog(w http.ResponseWriter, r *http.Request) {
	var b models.BlogPost
	if err := json.NewDecoder(r.Body).Decode(&b); err != nil {
		writeError(w, http.StatusBadRequest, "invalid blog payload")
		return
	}
	if strings.TrimSpace(b.Title) == "" {
		writeError(w, http.StatusBadRequest, "title is required")
		return
	}
	if b.Slug == "" {
		b.Slug = slugify(b.Title)
	}
	if b.Author == "" {
		b.Author = "Drashti · Transcendental Paintings"
	}
	if b.ReadingMinutes == 0 {
		b.ReadingMinutes = 4
	}
	saved, err := s.Store.UpsertBlog(r.Context(), b)
	if err != nil {
		writeError(w, http.StatusInternalServerError, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, saved)
}

func (s *Server) handleCMSToggleBlogPublish(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("id")
	var body struct {
		Published bool `json:"published"`
	}
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		writeError(w, http.StatusBadRequest, "invalid payload")
		return
	}
	updated, err := s.Store.ToggleBlogPublish(r.Context(), id, body.Published)
	if err != nil {
		writeError(w, http.StatusNotFound, err.Error())
		return
	}
	writeJSON(w, http.StatusOK, updated)
}

func (s *Server) handleProductPage(w http.ResponseWriter, r *http.Request) {
	slug := r.PathValue("slug")
	if seo.IsCrawler(r) {
		p, _ := s.Store.GetProductBySlug(r.Context(), slug, false)
		if p != nil {
			s.SEO.RenderSSRProduct(w, r, p)
			return
		}
	}
	s.handleSPA(w, r)
}

func (s *Server) handleBlogPage(w http.ResponseWriter, r *http.Request) {
	slug := r.PathValue("slug")
	if seo.IsCrawler(r) {
		b, _ := s.Store.GetBlogBySlug(r.Context(), slug, false)
		if b != nil {
			s.SEO.RenderSSRBlog(w, r, b)
			return
		}
	}
	s.handleSPA(w, r)
}

func (s *Server) handleSPA(w http.ResponseWriter, r *http.Request) {
	if s.WebDir != "" {
		clean := filepath.Clean(r.URL.Path)
		if clean == "/" {
			clean = "/index.html"
		}
		target := filepath.Join(s.WebDir, clean)
		if info, err := os.Stat(target); err == nil && !info.IsDir() {
			http.ServeFile(w, r, target)
			return
		}
		indexFile := filepath.Join(s.WebDir, "index.html")
		if _, err := os.Stat(indexFile); err == nil {
			http.ServeFile(w, r, indexFile)
			return
		}
	}
	w.Header().Set("Content-Type", "text/html; charset=utf-8")
	w.WriteHeader(http.StatusOK)
	_, _ = w.Write([]byte(`<!doctype html><html><body style="background:#F8F6F0;color:#123985;font-family:Georgia,serif;padding:40px"><h1>Transcendental Paintings API</h1><p>Backend staging server is online. Build Flutter web assets into <code>web_build/</code> or use <code>/api/health</code>, <code>/sitemap.xml</code>, <code>/llms.txt</code>.</p></body></html>`))
}
