package store

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"strings"
	"time"
	"transcendental-paintings/internal/models"
)

type ConvexStore struct {
	baseURL  string
	adminKey string
	client   *http.Client
}

func NewConvexStore(convexURL, adminKey string) *ConvexStore {
	return &ConvexStore{
		baseURL:  strings.TrimRight(convexURL, "/"),
		adminKey: strings.TrimSpace(adminKey),
		client:   &http.Client{Timeout: 15 * time.Second},
	}
}

func (c *ConvexStore) Mode() string { return "convex" }

type convexReq struct {
	Path   string         `json:"path"`
	Args   map[string]any `json:"args"`
	Format string         `json:"format,omitempty"`
}

type convexResp struct {
	Status       string          `json:"status"`
	Value        json.RawMessage `json:"value"`
	ErrorMessage string          `json:"errorMessage"`
}

func (c *ConvexStore) call(ctx context.Context, kind, fnPath string, args map[string]any, out any) error {
	if args == nil {
		args = map[string]any{}
	}
	payload, err := json.Marshal(convexReq{
		Path:   fnPath,
		Args:   args,
		Format: "json",
	})
	if err != nil {
		return err
	}
	endpoint := fmt.Sprintf("%s/api/%s", c.baseURL, kind)
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, endpoint, bytes.NewReader(payload))
	if err != nil {
		return err
	}
	req.Header.Set("Content-Type", "application/json")
	if c.adminKey != "" {
		req.Header.Set("Authorization", "Convex "+c.adminKey)
	}
	resp, err := c.client.Do(req)
	if err != nil {
		return err
	}
	defer resp.Body.Close()

	body, err := io.ReadAll(resp.Body)
	if err != nil {
		return err
	}
	if resp.StatusCode >= 400 {
		return fmt.Errorf("convex %s %s failed (%d): %s", kind, fnPath, resp.StatusCode, string(body))
	}

	var parsed convexResp
	if err := json.Unmarshal(body, &parsed); err != nil {
		return err
	}
	if parsed.Status != "success" {
		if parsed.ErrorMessage == "" {
			parsed.ErrorMessage = string(body)
		}
		return errors.New(parsed.ErrorMessage)
	}
	if out != nil && len(parsed.Value) > 0 && string(parsed.Value) != "null" {
		return json.Unmarshal(parsed.Value, out)
	}
	return nil
}

// Helper to normalize Convex `_id` and `_creationTime` into our `id` JSON field
type rawConvexProduct struct {
	ConvexID       string   `json:"_id"`
	ID             string   `json:"id"`
	Slug           string   `json:"slug"`
	SKU            string   `json:"sku"`
	Title          string   `json:"title"`
	Collection     string   `json:"collection"`
	Category       string   `json:"category"`
	Description    string   `json:"description"`
	PriceINR       float64  `json:"priceInr"`
	CompareAtINR   float64  `json:"compareAtInr"`
	Size           string   `json:"size"`
	Medium         string   `json:"medium"`
	Stock          int      `json:"stock"`
	ImageURL       string   `json:"imageUrl"`
	GalleryURLs    []string `json:"galleryUrls"`
	IsListed       bool     `json:"isListed"`
	Featured       bool     `json:"featured"`
	Tags           []string `json:"tags"`
	SEOTitle       string   `json:"seoTitle"`
	SEODescription string   `json:"seoDescription"`
	CreatedAt      int64    `json:"createdAt"`
	UpdatedAt      int64    `json:"updatedAt"`
}

func (r rawConvexProduct) toModel() models.Product {
	id := r.ID
	if id == "" {
		id = r.ConvexID
	}
	return models.Product{
		ID:             id,
		Slug:           r.Slug,
		SKU:            r.SKU,
		Title:          r.Title,
		Collection:     r.Collection,
		Category:       r.Category,
		Description:    r.Description,
		PriceINR:       r.PriceINR,
		CompareAtINR:   r.CompareAtINR,
		Size:           r.Size,
		Medium:         r.Medium,
		Stock:          r.Stock,
		ImageURL:       r.ImageURL,
		GalleryURLs:    r.GalleryURLs,
		IsListed:       r.IsListed,
		Featured:       r.Featured,
		Tags:           r.Tags,
		SEOTitle:       r.SEOTitle,
		SEODescription: r.SEODescription,
		CreatedAt:      r.CreatedAt,
		UpdatedAt:      r.UpdatedAt,
	}
}

func (c *ConvexStore) ListPublicProducts(ctx context.Context, collection, search string) ([]models.Product, error) {
	var raw []rawConvexProduct
	args := map[string]any{}
	if collection != "" {
		args["collection"] = collection
	}
	if search != "" {
		args["search"] = search
	}
	if err := c.call(ctx, "query", "products:listPublic", args, &raw); err != nil {
		return nil, err
	}
	out := make([]models.Product, 0, len(raw))
	for _, item := range raw {
		out = append(out, item.toModel())
	}
	return out, nil
}

func (c *ConvexStore) ListAllProducts(ctx context.Context) ([]models.Product, error) {
	var raw []rawConvexProduct
	if err := c.call(ctx, "query", "products:listAll", nil, &raw); err != nil {
		return nil, err
	}
	out := make([]models.Product, 0, len(raw))
	for _, item := range raw {
		out = append(out, item.toModel())
	}
	return out, nil
}

func (c *ConvexStore) GetProductBySlug(ctx context.Context, slug string, includeUnlisted bool) (*models.Product, error) {
	var raw rawConvexProduct
	err := c.call(ctx, "query", "products:getBySlug", map[string]any{
		"slug":            slug,
		"includeUnlisted": includeUnlisted,
	}, &raw)
	if err != nil {
		return nil, err
	}
	if raw.ConvexID == "" && raw.ID == "" {
		return nil, nil
	}
	m := raw.toModel()
	return &m, nil
}

func (c *ConvexStore) GetProductByID(ctx context.Context, id string) (*models.Product, error) {
	all, err := c.ListAllProducts(ctx)
	if err != nil {
		return nil, err
	}
	for i := range all {
		if all[i].ID == id || all[i].Slug == id {
			return &all[i], nil
		}
	}
	return nil, nil
}

func (c *ConvexStore) CreateProduct(ctx context.Context, p models.Product) (*models.Product, error) {
	args := map[string]any{
		"slug":        p.Slug,
		"sku":         p.SKU,
		"title":       p.Title,
		"collection":  p.Collection,
		"category":    p.Category,
		"description": p.Description,
		"priceInr":    p.PriceINR,
		"size":        p.Size,
		"medium":      p.Medium,
		"stock":       p.Stock,
		"imageUrl":    p.ImageURL,
		"galleryUrls": p.GalleryURLs,
		"isListed":    p.IsListed,
		"featured":    p.Featured,
		"tags":        p.Tags,
	}
	if p.CompareAtINR > 0 {
		args["compareAtInr"] = p.CompareAtINR
	}
	if p.SEOTitle != "" {
		args["seoTitle"] = p.SEOTitle
	}
	if p.SEODescription != "" {
		args["seoDescription"] = p.SEODescription
	}
	var raw rawConvexProduct
	if err := c.call(ctx, "mutation", "products:create", args, &raw); err != nil {
		return nil, err
	}
	m := raw.toModel()
	return &m, nil
}

func (c *ConvexStore) UpdateProduct(ctx context.Context, id string, patch map[string]any) (*models.Product, error) {
	args := map[string]any{"id": id}
	for k, v := range patch {
		args[k] = v
	}
	var raw rawConvexProduct
	if err := c.call(ctx, "mutation", "products:update", args, &raw); err != nil {
		return nil, err
	}
	m := raw.toModel()
	return &m, nil
}

func (c *ConvexStore) ToggleProductListing(ctx context.Context, id string, isListed bool) (*models.Product, error) {
	var raw rawConvexProduct
	if err := c.call(ctx, "mutation", "products:toggleListing", map[string]any{
		"id":       id,
		"isListed": isListed,
	}, &raw); err != nil {
		return nil, err
	}
	m := raw.toModel()
	return &m, nil
}

func (c *ConvexStore) DeleteProduct(ctx context.Context, id string) error {
	return c.call(ctx, "mutation", "products:remove", map[string]any{"id": id}, nil)
}

func (c *ConvexStore) ListCustomers(ctx context.Context, segment string) ([]models.Customer, error) {
	type rawCust struct {
		ConvexID string `json:"_id"`
		models.Customer
	}
	var raw []rawCust
	args := map[string]any{}
	if segment != "" {
		args["segment"] = segment
	}
	if err := c.call(ctx, "query", "customers:listCustomers", args, &raw); err != nil {
		return nil, err
	}
	out := make([]models.Customer, 0, len(raw))
	for _, r := range raw {
		item := r.Customer
		if item.ID == "" {
			item.ID = r.ConvexID
		}
		out = append(out, item)
	}
	return out, nil
}

func (c *ConvexStore) UpsertCustomer(ctx context.Context, cust models.Customer) (*models.Customer, error) {
	type rawCust struct {
		ConvexID string `json:"_id"`
		models.Customer
	}
	args := map[string]any{
		"name":    cust.Name,
		"email":   cust.Email,
		"phone":   cust.Phone,
		"city":    cust.City,
		"state":   cust.State,
		"address": cust.Address,
	}
	if cust.Segment != "" {
		args["segment"] = cust.Segment
	}
	if cust.Notes != "" {
		args["notes"] = cust.Notes
	}
	if cust.SuccessOwner != "" {
		args["successOwner"] = cust.SuccessOwner
	}
	if cust.HealthScore > 0 {
		args["healthScore"] = cust.HealthScore
	}
	var raw rawCust
	if err := c.call(ctx, "mutation", "customers:upsertCustomer", args, &raw); err != nil {
		return nil, err
	}
	item := raw.Customer
	if item.ID == "" {
		item.ID = raw.ConvexID
	}
	return &item, nil
}

func (c *ConvexStore) UpdateCustomerSuccess(ctx context.Context, id, segment string, healthScore *int, notes, successOwner, journeyStage, acquisitionChannel *string, markContacted bool) (*models.Customer, error) {
	type rawCust struct {
		ConvexID string `json:"_id"`
		models.Customer
	}
	args := map[string]any{"id": id, "markContacted": markContacted}
	if segment != "" {
		args["segment"] = segment
	}
	if healthScore != nil {
		args["healthScore"] = *healthScore
	}
	if notes != nil {
		args["notes"] = *notes
	}
	if successOwner != nil {
		args["successOwner"] = *successOwner
	}
	if journeyStage != nil {
		args["journeyStage"] = *journeyStage
	}
	if acquisitionChannel != nil {
		args["acquisitionChannel"] = *acquisitionChannel
	}
	var raw rawCust
	if err := c.call(ctx, "mutation", "customers:updateCustomerSuccess", args, &raw); err != nil {
		return nil, err
	}
	item := raw.Customer
	if item.ID == "" {
		item.ID = raw.ConvexID
	}
	return &item, nil
}

func (c *ConvexStore) AddCustomerJourneyEvent(ctx context.Context, id string, ev models.JourneyEvent) (*models.Customer, error) {
	type rawCust struct {
		ConvexID string `json:"_id"`
		models.Customer
	}
	var raw rawCust
	if err := c.call(ctx, "mutation", "customers:addJourneyEvent", map[string]any{
		"id":        id,
		"stage":     ev.Stage,
		"eventType": ev.EventType,
		"title":     ev.Title,
		"details":   ev.Details,
	}, &raw); err != nil {
		return nil, err
	}
	item := raw.Customer
	if item.ID == "" {
		item.ID = raw.ConvexID
	}
	return &item, nil
}

func (c *ConvexStore) ListTickets(ctx context.Context, status string) ([]models.SupportTicket, error) {
	type rawTicket struct {
		ConvexID string `json:"_id"`
		models.SupportTicket
	}
	var raw []rawTicket
	args := map[string]any{}
	if status != "" {
		args["status"] = status
	}
	if err := c.call(ctx, "query", "customers:listTickets", args, &raw); err != nil {
		return nil, err
	}
	out := make([]models.SupportTicket, 0, len(raw))
	for _, r := range raw {
		item := r.SupportTicket
		if item.ID == "" {
			item.ID = r.ConvexID
		}
		out = append(out, item)
	}
	return out, nil
}

func (c *ConvexStore) CreateTicket(ctx context.Context, t models.SupportTicket, initialMessage string) (*models.SupportTicket, error) {
	type rawTicket struct {
		ConvexID string `json:"_id"`
		models.SupportTicket
	}
	args := map[string]any{
		"customerName":  t.CustomerName,
		"customerEmail": t.CustomerEmail,
		"subject":       t.Subject,
		"category":      t.Category,
		"message":       initialMessage,
	}
	if t.CustomerPhone != "" {
		args["customerPhone"] = t.CustomerPhone
	}
	if t.OrderNumber != "" {
		args["orderNumber"] = t.OrderNumber
	}
	if t.Priority != "" {
		args["priority"] = t.Priority
	}
	var raw rawTicket
	if err := c.call(ctx, "mutation", "customers:createTicket", args, &raw); err != nil {
		return nil, err
	}
	item := raw.SupportTicket
	if item.ID == "" {
		item.ID = raw.ConvexID
	}
	return &item, nil
}

func (c *ConvexStore) ReplyTicket(ctx context.Context, id, sender, role, body, status, priority string, rating *int) (*models.SupportTicket, error) {
	type rawTicket struct {
		ConvexID string `json:"_id"`
		models.SupportTicket
	}
	args := map[string]any{
		"id":     id,
		"sender": sender,
		"role":   role,
		"body":   body,
	}
	if status != "" {
		args["status"] = status
	}
	if priority != "" {
		args["priority"] = priority
	}
	if rating != nil {
		args["satisfactionRating"] = *rating
	}
	var raw rawTicket
	if err := c.call(ctx, "mutation", "customers:replyTicket", args, &raw); err != nil {
		return nil, err
	}
	item := raw.SupportTicket
	if item.ID == "" {
		item.ID = raw.ConvexID
	}
	return &item, nil
}

func (c *ConvexStore) UpdateTicketStatus(ctx context.Context, id, status, priority string) (*models.SupportTicket, error) {
	type rawTicket struct {
		ConvexID string `json:"_id"`
		models.SupportTicket
	}
	args := map[string]any{"id": id, "status": status}
	if priority != "" {
		args["priority"] = priority
	}
	var raw rawTicket
	if err := c.call(ctx, "mutation", "customers:updateTicketStatus", args, &raw); err != nil {
		return nil, err
	}
	item := raw.SupportTicket
	if item.ID == "" {
		item.ID = raw.ConvexID
	}
	return &item, nil
}

func (c *ConvexStore) ListOrders(ctx context.Context) ([]models.Order, error) {
	type rawOrder struct {
		ConvexID string `json:"_id"`
		models.Order
	}
	var raw []rawOrder
	if err := c.call(ctx, "query", "orders:listOrders", nil, &raw); err != nil {
		return nil, err
	}
	out := make([]models.Order, 0, len(raw))
	for _, r := range raw {
		item := r.Order
		if item.ID == "" {
			item.ID = r.ConvexID
		}
		out = append(out, item)
	}
	return out, nil
}

func (c *ConvexStore) CreateOrder(ctx context.Context, o models.Order) (*models.Order, error) {
	type rawOrder struct {
		ConvexID string `json:"_id"`
		models.Order
	}
	var raw rawOrder
	args := map[string]any{
		"orderNumber":     o.OrderNumber,
		"customerName":    o.CustomerName,
		"customerEmail":   o.CustomerEmail,
		"customerPhone":   o.CustomerPhone,
		"shippingAddress": o.ShippingAddress,
		"city":            o.City,
		"state":           o.State,
		"pincode":         o.Pincode,
		"items":           o.Items,
		"subtotalInr":     o.SubtotalINR,
		"shippingInr":     o.ShippingINR,
		"totalInr":        o.TotalINR,
		"currency":        o.Currency,
		"paymentGateway":  o.PaymentGateway,
		"gatewayOrderId":  o.GatewayOrderID,
	}
	if err := c.call(ctx, "mutation", "orders:createOrder", args, &raw); err != nil {
		return nil, err
	}
	item := raw.Order
	if item.ID == "" {
		item.ID = raw.ConvexID
	}
	return &item, nil
}

func (c *ConvexStore) MarkOrderPaid(ctx context.Context, gatewayOrderID, gatewayPaymentID string) (*models.Order, error) {
	type rawOrder struct {
		ConvexID string `json:"_id"`
		models.Order
	}
	var raw rawOrder
	if err := c.call(ctx, "mutation", "orders:markPaid", map[string]any{
		"gatewayOrderId":   gatewayOrderID,
		"gatewayPaymentId": gatewayPaymentID,
	}, &raw); err != nil {
		return nil, err
	}
	item := raw.Order
	if item.ID == "" {
		item.ID = raw.ConvexID
	}
	return &item, nil
}

func (c *ConvexStore) UpdateOrderFulfillment(ctx context.Context, id, fulfillmentStatus string) (*models.Order, error) {
	type rawOrder struct {
		ConvexID string `json:"_id"`
		models.Order
	}
	var raw rawOrder
	if err := c.call(ctx, "mutation", "orders:updateFulfillment", map[string]any{
		"id":                id,
		"fulfillmentStatus": fulfillmentStatus,
	}, &raw); err != nil {
		return nil, err
	}
	item := raw.Order
	if item.ID == "" {
		item.ID = raw.ConvexID
	}
	return &item, nil
}

func (c *ConvexStore) UpdateOrderDispatch(ctx context.Context, id string, req models.DispatchUpdateRequest) (*models.Order, error) {
	type rawOrder struct {
		ConvexID string `json:"_id"`
		models.Order
	}
	trackURL := req.TrackingURL
	if trackURL == "" && req.TrackingNumber != "" {
		trackURL = BuildCourierTrackingURL(req.CourierProvider, req.TrackingNumber)
	}
	args := map[string]any{"id": id}
	if req.FulfillmentStatus != "" {
		args["fulfillmentStatus"] = req.FulfillmentStatus
	}
	if req.DispatchStatus != "" {
		args["dispatchStatus"] = req.DispatchStatus
	}
	if req.CourierProvider != "" {
		args["courierProvider"] = req.CourierProvider
	}
	if req.TrackingNumber != "" {
		args["trackingNumber"] = req.TrackingNumber
	}
	if trackURL != "" {
		args["trackingUrl"] = trackURL
	}
	if req.EstimatedDelivery != "" {
		args["estimatedDelivery"] = req.EstimatedDelivery
	}
	if req.DispatchNotes != "" {
		args["dispatchNotes"] = req.DispatchNotes
	}
	var raw rawOrder
	if err := c.call(ctx, "mutation", "orders:updateDispatch", args, &raw); err != nil {
		return nil, err
	}
	item := raw.Order
	if item.ID == "" {
		item.ID = raw.ConvexID
	}
	return &item, nil
}

func (c *ConvexStore) ListSpecialOrders(ctx context.Context, orderType string) ([]models.SpecialOrder, error) {
	type rawSpecial struct {
		ConvexID string `json:"_id"`
		models.SpecialOrder
	}
	var raw []rawSpecial
	args := map[string]any{}
	if orderType != "" {
		args["orderType"] = orderType
	}
	if err := c.call(ctx, "query", "specialOrders:listSpecialOrders", args, &raw); err != nil {
		return nil, err
	}
	out := make([]models.SpecialOrder, 0, len(raw))
	for _, r := range raw {
		item := r.SpecialOrder
		if item.ID == "" {
			item.ID = r.ConvexID
		}
		out = append(out, item)
	}
	return out, nil
}

func (c *ConvexStore) CreateSpecialOrder(ctx context.Context, sp models.SpecialOrder) (*models.SpecialOrder, error) {
	type rawSpecial struct {
		ConvexID string `json:"_id"`
		models.SpecialOrder
	}
	var raw rawSpecial
	if err := c.call(ctx, "mutation", "specialOrders:createSpecialOrder", map[string]any{
		"orderType":       sp.OrderType,
		"customerName":    sp.CustomerName,
		"customerEmail":   sp.CustomerEmail,
		"customerPhone":   sp.CustomerPhone,
		"title":           sp.Title,
		"quantity":        sp.Quantity,
		"customSpecs":     sp.CustomSpecs,
		"quotedAmountInr": sp.QuotedAmountINR,
		"advancePaidInr":  sp.AdvancePaidINR,
		"targetDate":      sp.TargetDate,
		"courierProvider": sp.CourierProvider,
		"notes":           sp.Notes,
	}, &raw); err != nil {
		return nil, err
	}
	item := raw.SpecialOrder
	if item.ID == "" {
		item.ID = raw.ConvexID
	}
	return &item, nil
}

func (c *ConvexStore) UpdateSpecialOrder(ctx context.Context, id string, patch map[string]any) (*models.SpecialOrder, error) {
	type rawSpecial struct {
		ConvexID string `json:"_id"`
		models.SpecialOrder
	}
	args := map[string]any{"id": id}
	for k, v := range patch {
		args[k] = v
	}
	var raw rawSpecial
	if err := c.call(ctx, "mutation", "specialOrders:updateSpecialOrder", args, &raw); err != nil {
		return nil, err
	}
	item := raw.SpecialOrder
	if item.ID == "" {
		item.ID = raw.ConvexID
	}
	return &item, nil
}

func (c *ConvexStore) ListPublishedBlogs(ctx context.Context) ([]models.BlogPost, error) {
	type rawBlog struct {
		ConvexID string `json:"_id"`
		models.BlogPost
	}
	var raw []rawBlog
	if err := c.call(ctx, "query", "blogs:listPublished", nil, &raw); err != nil {
		return nil, err
	}
	out := make([]models.BlogPost, 0, len(raw))
	for _, r := range raw {
		item := r.BlogPost
		if item.ID == "" {
			item.ID = r.ConvexID
		}
		out = append(out, item)
	}
	return out, nil
}

func (c *ConvexStore) ListAllBlogs(ctx context.Context) ([]models.BlogPost, error) {
	type rawBlog struct {
		ConvexID string `json:"_id"`
		models.BlogPost
	}
	var raw []rawBlog
	if err := c.call(ctx, "query", "blogs:listAll", nil, &raw); err != nil {
		return nil, err
	}
	out := make([]models.BlogPost, 0, len(raw))
	for _, r := range raw {
		item := r.BlogPost
		if item.ID == "" {
			item.ID = r.ConvexID
		}
		out = append(out, item)
	}
	return out, nil
}

func (c *ConvexStore) GetBlogBySlug(ctx context.Context, slug string, includeDrafts bool) (*models.BlogPost, error) {
	type rawBlog struct {
		ConvexID string `json:"_id"`
		models.BlogPost
	}
	var raw rawBlog
	if err := c.call(ctx, "query", "blogs:getBySlug", map[string]any{
		"slug":          slug,
		"includeDrafts": includeDrafts,
	}, &raw); err != nil {
		return nil, err
	}
	if raw.ConvexID == "" && raw.ID == "" {
		return nil, nil
	}
	item := raw.BlogPost
	if item.ID == "" {
		item.ID = raw.ConvexID
	}
	return &item, nil
}

func (c *ConvexStore) UpsertBlog(ctx context.Context, b models.BlogPost) (*models.BlogPost, error) {
	type rawBlog struct {
		ConvexID string `json:"_id"`
		models.BlogPost
	}
	var raw rawBlog
	args := map[string]any{
		"slug":            b.Slug,
		"title":           b.Title,
		"subtitle":        b.Subtitle,
		"excerpt":         b.Excerpt,
		"contentMarkdown": b.ContentMarkdown,
		"author":          b.Author,
		"category":        b.Category,
		"tags":            b.Tags,
		"coverImageUrl":   b.CoverImageURL,
		"seoTitle":        b.SEOTitle,
		"seoDescription":  b.SEODescription,
		"targetKeywords":  b.TargetKeywords,
		"keyTakeaways":    b.KeyTakeaways,
		"faqItems":        b.FAQItems,
		"readingMinutes":  b.ReadingMinutes,
		"published":       b.Published,
	}
	if err := c.call(ctx, "mutation", "blogs:upsert", args, &raw); err != nil {
		return nil, err
	}
	item := raw.BlogPost
	if item.ID == "" {
		item.ID = raw.ConvexID
	}
	return &item, nil
}

func (c *ConvexStore) ToggleBlogPublish(ctx context.Context, id string, published bool) (*models.BlogPost, error) {
	type rawBlog struct {
		ConvexID string `json:"_id"`
		models.BlogPost
	}
	var raw rawBlog
	if err := c.call(ctx, "mutation", "blogs:togglePublish", map[string]any{
		"id":        id,
		"published": published,
	}, &raw); err != nil {
		return nil, err
	}
	item := raw.BlogPost
	if item.ID == "" {
		item.ID = raw.ConvexID
	}
	return &item, nil
}
