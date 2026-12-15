package store

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"sort"
	"strings"
	"sync"
	"time"
	"transcendental-paintings/internal/models"
	"transcendental-paintings/internal/seed"
)

type localSnapshot struct {
	Products []models.Product       `json:"products"`
	Customers []models.Customer     `json:"customers"`
	Orders   []models.Order         `json:"orders"`
	Tickets  []models.SupportTicket `json:"tickets"`
	Blogs    []models.BlogPost      `json:"blogs"`
}

type LocalStore struct {
	mu       sync.RWMutex
	filePath string
	data     localSnapshot
}

func NewLocalStore(filePath string) (*LocalStore, error) {
	s := &LocalStore{filePath: filePath}
	if err := s.loadOrSeed(); err != nil {
		return nil, err
	}
	return s, nil
}

func (s *LocalStore) Mode() string { return "local_staging" }

func (s *LocalStore) loadOrSeed() error {
	s.mu.Lock()
	defer s.mu.Unlock()

	if s.filePath != "" {
		if raw, err := os.ReadFile(s.filePath); err == nil && len(raw) > 0 {
			var snap localSnapshot
			if err := json.Unmarshal(raw, &snap); err == nil && len(snap.Products) > 0 {
				s.data = snap
				return nil
			}
		}
	}

	seeded, err := seed.DefaultData()
	if err != nil {
		return err
	}
	s.data = localSnapshot{
		Products:  seeded.Products,
		Customers: seeded.Customers,
		Orders:    seeded.Orders,
		Tickets:   seeded.Tickets,
		Blogs:     seeded.Blogs,
	}
	return s.persistLocked()
}

func (s *LocalStore) persistLocked() error {
	if s.filePath == "" {
		return nil
	}
	if err := os.MkdirAll(filepath.Dir(s.filePath), 0o755); err != nil {
		return err
	}
	b, err := json.MarshalIndent(s.data, "", "  ")
	if err != nil {
		return err
	}
	return os.WriteFile(s.filePath, b, 0o644)
}

func (s *LocalStore) ListPublicProducts(_ context.Context, collection, search string) ([]models.Product, error) {
	s.mu.RLock()
	defer s.mu.RUnlock()

	q := strings.ToLower(strings.TrimSpace(search))
	out := make([]models.Product, 0)
	for _, p := range s.data.Products {
		if !p.IsListed {
			continue
		}
		if collection != "" && collection != "All" && p.Collection != collection {
			continue
		}
		if q != "" {
			hay := strings.ToLower(p.Title + " " + p.Collection + " " + p.Description + " " + p.Medium + " " + strings.Join(p.Tags, " "))
			if !strings.Contains(hay, q) {
				continue
			}
		}
		out = append(out, p)
	}
	sort.SliceStable(out, func(i, j int) bool {
		if out[i].Featured != out[j].Featured {
			return out[i].Featured
		}
		return out[i].CreatedAt > out[j].CreatedAt
	})
	return out, nil
}

func (s *LocalStore) ListAllProducts(_ context.Context) ([]models.Product, error) {
	s.mu.RLock()
	defer s.mu.RUnlock()

	out := append([]models.Product(nil), s.data.Products...)
	sort.SliceStable(out, func(i, j int) bool { return out[i].UpdatedAt > out[j].UpdatedAt })
	return out, nil
}

func (s *LocalStore) GetProductBySlug(_ context.Context, slug string, includeUnlisted bool) (*models.Product, error) {
	s.mu.RLock()
	defer s.mu.RUnlock()

	for _, p := range s.data.Products {
		if p.Slug == slug {
			if !p.IsListed && !includeUnlisted {
				return nil, nil
			}
			cp := p
			return &cp, nil
		}
	}
	return nil, nil
}

func (s *LocalStore) GetProductByID(_ context.Context, id string) (*models.Product, error) {
	s.mu.RLock()
	defer s.mu.RUnlock()

	for _, p := range s.data.Products {
		if p.ID == id || p.Slug == id {
			cp := p
			return &cp, nil
		}
	}
	return nil, nil
}

func (s *LocalStore) CreateProduct(_ context.Context, p models.Product) (*models.Product, error) {
	s.mu.Lock()
	defer s.mu.Unlock()

	for _, ex := range s.data.Products {
		if ex.Slug == p.Slug {
			return nil, fmt.Errorf("product slug %q already exists", p.Slug)
		}
	}
	now := time.Now().UnixMilli()
	if p.ID == "" {
		p.ID = fmt.Sprintf("prod_%d", now)
	}
	p.CreatedAt = now
	p.UpdatedAt = now
	if p.GalleryURLs == nil {
		p.GalleryURLs = []string{p.ImageURL}
	}
	if p.Tags == nil {
		p.Tags = []string{}
	}
	s.data.Products = append(s.data.Products, p)
	if err := s.persistLocked(); err != nil {
		return nil, err
	}
	cp := p
	return &cp, nil
}

func (s *LocalStore) UpdateProduct(_ context.Context, id string, patch map[string]any) (*models.Product, error) {
	s.mu.Lock()
	defer s.mu.Unlock()

	for i := range s.data.Products {
		p := &s.data.Products[i]
		if p.ID == id || p.Slug == id {
			if v, ok := patch["title"].(string); ok {
				p.Title = v
			}
			if v, ok := patch["sku"].(string); ok {
				p.SKU = v
			}
			if v, ok := patch["collection"].(string); ok {
				p.Collection = v
			}
			if v, ok := patch["category"].(string); ok {
				p.Category = v
			}
			if v, ok := patch["description"].(string); ok {
				p.Description = v
			}
			if v, ok := patch["priceInr"].(float64); ok {
				p.PriceINR = v
			}
			if v, ok := patch["compareAtInr"].(float64); ok {
				p.CompareAtINR = v
			}
			if v, ok := patch["size"].(string); ok {
				p.Size = v
			}
			if v, ok := patch["medium"].(string); ok {
				p.Medium = v
			}
			if v, ok := patch["stock"].(float64); ok {
				p.Stock = int(v)
			} else if v, ok := patch["stock"].(int); ok {
				p.Stock = v
			}
			if v, ok := patch["imageUrl"].(string); ok {
				p.ImageURL = v
			}
			if v, ok := patch["isListed"].(bool); ok {
				p.IsListed = v
			}
			if v, ok := patch["featured"].(bool); ok {
				p.Featured = v
			}
			if v, ok := patch["seoTitle"].(string); ok {
				p.SEOTitle = v
			}
			if v, ok := patch["seoDescription"].(string); ok {
				p.SEODescription = v
			}
			if rawTags, ok := patch["tags"].([]any); ok {
				tags := make([]string, 0, len(rawTags))
				for _, t := range rawTags {
					if str, ok := t.(string); ok {
						tags = append(tags, str)
					}
				}
				p.Tags = tags
			} else if rawTags, ok := patch["tags"].([]string); ok {
				p.Tags = rawTags
			}
			if rawGallery, ok := patch["galleryUrls"].([]any); ok {
				gal := make([]string, 0, len(rawGallery))
				for _, g := range rawGallery {
					if str, ok := g.(string); ok {
						gal = append(gal, str)
					}
				}
				p.GalleryURLs = gal
			}
			p.UpdatedAt = time.Now().UnixMilli()
			if err := s.persistLocked(); err != nil {
				return nil, err
			}
			cp := *p
			return &cp, nil
		}
	}
	return nil, errors.New("product not found")
}

func (s *LocalStore) ToggleProductListing(ctx context.Context, id string, isListed bool) (*models.Product, error) {
	return s.UpdateProduct(ctx, id, map[string]any{"isListed": isListed})
}

func (s *LocalStore) DeleteProduct(_ context.Context, id string) error {
	s.mu.Lock()
	defer s.mu.Unlock()

	for i, p := range s.data.Products {
		if p.ID == id || p.Slug == id {
			s.data.Products = append(s.data.Products[:i], s.data.Products[i+1:]...)
			return s.persistLocked()
		}
	}
	return errors.New("product not found")
}

func (s *LocalStore) ListCustomers(_ context.Context, segment string) ([]models.Customer, error) {
	s.mu.RLock()
	defer s.mu.RUnlock()

	out := make([]models.Customer, 0)
	for _, c := range s.data.Customers {
		if segment != "" && segment != "all" && c.Segment != segment {
			continue
		}
		out = append(out, c)
	}
	sort.SliceStable(out, func(i, j int) bool { return out[i].UpdatedAt > out[j].UpdatedAt })
	return out, nil
}

func (s *LocalStore) UpsertCustomer(_ context.Context, c models.Customer) (*models.Customer, error) {
	s.mu.Lock()
	defer s.mu.Unlock()

	now := time.Now().UnixMilli()
	email := strings.ToLower(strings.TrimSpace(c.Email))
	for i := range s.data.Customers {
		ex := &s.data.Customers[i]
		if ex.Email == email {
			if c.Name != "" {
				ex.Name = c.Name
			}
			if c.Phone != "" {
				ex.Phone = c.Phone
			}
			if c.City != "" {
				ex.City = c.City
			}
			if c.State != "" {
				ex.State = c.State
			}
			if c.Address != "" {
				ex.Address = c.Address
			}
			if c.Segment != "" {
				ex.Segment = c.Segment
			}
			if c.Notes != "" {
				ex.Notes = c.Notes
			}
			ex.UpdatedAt = now
			_ = s.persistLocked()
			cp := *ex
			return &cp, nil
		}
	}
	if c.ID == "" {
		c.ID = fmt.Sprintf("cust_%d", now)
	}
	c.Email = email
	if c.Segment == "" {
		c.Segment = "new"
	}
	if c.HealthScore == 0 {
		c.HealthScore = 85
	}
	if c.SuccessOwner == "" {
		c.SuccessOwner = "Drashti Studio Concierge"
	}
	c.LastContactedAt = now
	c.CreatedAt = now
	c.UpdatedAt = now
	s.data.Customers = append(s.data.Customers, c)
	if err := s.persistLocked(); err != nil {
		return nil, err
	}
	cp := c
	return &cp, nil
}

func (s *LocalStore) UpdateCustomerSuccess(_ context.Context, id, segment string, healthScore *int, notes, successOwner *string, markContacted bool) (*models.Customer, error) {
	s.mu.Lock()
	defer s.mu.Unlock()

	now := time.Now().UnixMilli()
	for i := range s.data.Customers {
		c := &s.data.Customers[i]
		if c.ID == id {
			if segment != "" {
				c.Segment = segment
			}
			if healthScore != nil {
				c.HealthScore = *healthScore
			}
			if notes != nil {
				c.Notes = *notes
			}
			if successOwner != nil {
				c.SuccessOwner = *successOwner
			}
			if markContacted {
				c.LastContactedAt = now
			}
			c.UpdatedAt = now
			if err := s.persistLocked(); err != nil {
				return nil, err
			}
			cp := *c
			return &cp, nil
		}
	}
	return nil, errors.New("customer not found")
}

func (s *LocalStore) ListTickets(_ context.Context, status string) ([]models.SupportTicket, error) {
	s.mu.RLock()
	defer s.mu.RUnlock()

	out := make([]models.SupportTicket, 0)
	for _, t := range s.data.Tickets {
		if status != "" && status != "all" && t.Status != status {
			continue
		}
		out = append(out, t)
	}
	sort.SliceStable(out, func(i, j int) bool { return out[i].UpdatedAt > out[j].UpdatedAt })
	return out, nil
}

func (s *LocalStore) CreateTicket(_ context.Context, t models.SupportTicket, initialMessage string) (*models.SupportTicket, error) {
	s.mu.Lock()
	defer s.mu.Unlock()

	now := time.Now().UnixMilli()
	email := strings.ToLower(strings.TrimSpace(t.CustomerEmail))

	var custID string
	for _, c := range s.data.Customers {
		if c.Email == email {
			custID = c.ID
			break
		}
	}
	if custID == "" {
		custID = fmt.Sprintf("cust_%d", now)
		s.data.Customers = append(s.data.Customers, models.Customer{
			ID:              custID,
			Name:            t.CustomerName,
			Email:           email,
			Phone:           t.CustomerPhone,
			Segment:         "new",
			HealthScore:     80,
			SuccessOwner:    "Drashti Studio Concierge",
			Notes:           "Auto-created from Customer Success inquiry: " + t.Subject,
			LastContactedAt: now,
			CreatedAt:       now,
			UpdatedAt:       now,
		})
	}

	if t.ID == "" {
		t.ID = fmt.Sprintf("tkt_%d", now)
	}
	if t.TicketNumber == "" {
		t.TicketNumber = fmt.Sprintf("TP-CS-%06d", now%1000000)
	}
	if t.Priority == "" {
		t.Priority = "medium"
	}
	t.Status = "open"
	t.AssignedTo = "Drashti Studio Concierge"
	t.CustomerID = custID
	t.CustomerEmail = email
	t.Messages = []models.TicketMessage{
		{
			Sender:    t.CustomerName,
			Role:      "customer",
			Body:      initialMessage,
			Timestamp: now,
		},
	}
	t.CreatedAt = now
	t.UpdatedAt = now
	s.data.Tickets = append(s.data.Tickets, t)
	if err := s.persistLocked(); err != nil {
		return nil, err
	}
	cp := t
	return &cp, nil
}

func (s *LocalStore) ReplyTicket(_ context.Context, id, sender, role, body, status, priority string, rating *int) (*models.SupportTicket, error) {
	s.mu.Lock()
	defer s.mu.Unlock()

	now := time.Now().UnixMilli()
	for i := range s.data.Tickets {
		t := &s.data.Tickets[i]
		if t.ID == id || t.TicketNumber == id {
			t.Messages = append(t.Messages, models.TicketMessage{
				Sender:    sender,
				Role:      role,
				Body:      body,
				Timestamp: now,
			})
			if status != "" {
				t.Status = status
			}
			if priority != "" {
				t.Priority = priority
			}
			if rating != nil {
				t.SatisfactionRating = *rating
			}
			t.UpdatedAt = now
			for j := range s.data.Customers {
				if s.data.Customers[j].ID == t.CustomerID {
					s.data.Customers[j].LastContactedAt = now
					s.data.Customers[j].UpdatedAt = now
				}
			}
			if err := s.persistLocked(); err != nil {
				return nil, err
			}
			cp := *t
			return &cp, nil
		}
	}
	return nil, errors.New("ticket not found")
}

func (s *LocalStore) UpdateTicketStatus(_ context.Context, id, status, priority string) (*models.SupportTicket, error) {
	s.mu.Lock()
	defer s.mu.Unlock()

	for i := range s.data.Tickets {
		t := &s.data.Tickets[i]
		if t.ID == id || t.TicketNumber == id {
			if status != "" {
				t.Status = status
			}
			if priority != "" {
				t.Priority = priority
			}
			t.UpdatedAt = time.Now().UnixMilli()
			if err := s.persistLocked(); err != nil {
				return nil, err
			}
			cp := *t
			return &cp, nil
		}
	}
	return nil, errors.New("ticket not found")
}

func (s *LocalStore) ListOrders(_ context.Context) ([]models.Order, error) {
	s.mu.RLock()
	defer s.mu.RUnlock()

	out := append([]models.Order(nil), s.data.Orders...)
	sort.SliceStable(out, func(i, j int) bool { return out[i].CreatedAt > out[j].CreatedAt })
	return out, nil
}

func (s *LocalStore) CreateOrder(_ context.Context, o models.Order) (*models.Order, error) {
	s.mu.Lock()
	defer s.mu.Unlock()

	now := time.Now().UnixMilli()
	email := strings.ToLower(strings.TrimSpace(o.CustomerEmail))

	var custID string
	for _, c := range s.data.Customers {
		if c.Email == email {
			custID = c.ID
			break
		}
	}
	if custID == "" {
		custID = fmt.Sprintf("cust_%d", now)
		s.data.Customers = append(s.data.Customers, models.Customer{
			ID:              custID,
			Name:            o.CustomerName,
			Email:           email,
			Phone:           o.CustomerPhone,
			City:            o.City,
			State:           o.State,
			Address:         o.ShippingAddress,
			Segment:         "new",
			HealthScore:     90,
			SuccessOwner:    "Drashti Studio Concierge",
			Notes:           "Created during checkout",
			LastContactedAt: now,
			CreatedAt:       now,
			UpdatedAt:       now,
		})
	}

	if o.ID == "" {
		o.ID = fmt.Sprintf("ord_%d", now)
	}
	o.CustomerID = custID
	o.CustomerEmail = email
	o.PaymentStatus = "pending"
	o.FulfillmentStatus = "placed"
	o.CreatedAt = now
	o.UpdatedAt = now
	s.data.Orders = append(s.data.Orders, o)
	if err := s.persistLocked(); err != nil {
		return nil, err
	}
	cp := o
	return &cp, nil
}

func (s *LocalStore) MarkOrderPaid(_ context.Context, gatewayOrderID, gatewayPaymentID string) (*models.Order, error) {
	s.mu.Lock()
	defer s.mu.Unlock()

	now := time.Now().UnixMilli()
	for i := range s.data.Orders {
		o := &s.data.Orders[i]
		if o.GatewayOrderID == gatewayOrderID {
			if o.PaymentStatus == "paid" {
				cp := *o
				return &cp, nil
			}
			o.PaymentStatus = "paid"
			o.GatewayPaymentID = gatewayPaymentID
			o.FulfillmentStatus = "crafting"
			o.UpdatedAt = now

			for j := range s.data.Customers {
				c := &s.data.Customers[j]
				if c.ID == o.CustomerID || c.Email == o.CustomerEmail {
					c.OrdersCount++
					c.LifetimeValueINR += o.TotalINR
					if c.LifetimeValueINR >= 5000 {
						c.Segment = "vip"
					} else if c.OrdersCount >= 2 {
						c.Segment = "repeat"
					}
					if c.HealthScore < 95 {
						c.HealthScore += 5
					}
					c.UpdatedAt = now
					break
				}
			}

			if err := s.persistLocked(); err != nil {
				return nil, err
			}
			cp := *o
			return &cp, nil
		}
	}
	return nil, errors.New("order not found")
}

func (s *LocalStore) UpdateOrderFulfillment(_ context.Context, id, fulfillmentStatus string) (*models.Order, error) {
	s.mu.Lock()
	defer s.mu.Unlock()

	for i := range s.data.Orders {
		o := &s.data.Orders[i]
		if o.ID == id || o.OrderNumber == id {
			o.FulfillmentStatus = fulfillmentStatus
			o.UpdatedAt = time.Now().UnixMilli()
			if err := s.persistLocked(); err != nil {
				return nil, err
			}
			cp := *o
			return &cp, nil
		}
	}
	return nil, errors.New("order not found")
}

func (s *LocalStore) ListPublishedBlogs(_ context.Context) ([]models.BlogPost, error) {
	s.mu.RLock()
	defer s.mu.RUnlock()

	out := make([]models.BlogPost, 0)
	for _, b := range s.data.Blogs {
		if b.Published {
			out = append(out, b)
		}
	}
	sort.SliceStable(out, func(i, j int) bool { return out[i].PublishedAt > out[j].PublishedAt })
	return out, nil
}

func (s *LocalStore) ListAllBlogs(_ context.Context) ([]models.BlogPost, error) {
	s.mu.RLock()
	defer s.mu.RUnlock()

	out := append([]models.BlogPost(nil), s.data.Blogs...)
	sort.SliceStable(out, func(i, j int) bool { return out[i].UpdatedAt > out[j].UpdatedAt })
	return out, nil
}

func (s *LocalStore) GetBlogBySlug(_ context.Context, slug string, includeDrafts bool) (*models.BlogPost, error) {
	s.mu.RLock()
	defer s.mu.RUnlock()

	for _, b := range s.data.Blogs {
		if b.Slug == slug {
			if !b.Published && !includeDrafts {
				return nil, nil
			}
			cp := b
			return &cp, nil
		}
	}
	return nil, nil
}

func (s *LocalStore) UpsertBlog(_ context.Context, b models.BlogPost) (*models.BlogPost, error) {
	s.mu.Lock()
	defer s.mu.Unlock()

	now := time.Now().UnixMilli()
	for i := range s.data.Blogs {
		ex := &s.data.Blogs[i]
		if ex.Slug == b.Slug || (b.ID != "" && ex.ID == b.ID) {
			b.ID = ex.ID
			b.PublishedAt = ex.PublishedAt
			if b.PublishedAt == 0 {
				b.PublishedAt = now
			}
			b.UpdatedAt = now
			*ex = b
			if err := s.persistLocked(); err != nil {
				return nil, err
			}
			cp := *ex
			return &cp, nil
		}
	}
	if b.ID == "" {
		b.ID = fmt.Sprintf("blog_%d", now)
	}
	b.PublishedAt = now
	b.UpdatedAt = now
	s.data.Blogs = append(s.data.Blogs, b)
	if err := s.persistLocked(); err != nil {
		return nil, err
	}
	cp := b
	return &cp, nil
}

func (s *LocalStore) ToggleBlogPublish(_ context.Context, id string, published bool) (*models.BlogPost, error) {
	s.mu.Lock()
	defer s.mu.Unlock()

	for i := range s.data.Blogs {
		b := &s.data.Blogs[i]
		if b.ID == id || b.Slug == id {
			b.Published = published
			b.UpdatedAt = time.Now().UnixMilli()
			if err := s.persistLocked(); err != nil {
				return nil, err
			}
			cp := *b
			return &cp, nil
		}
	}
	return nil, errors.New("blog post not found")
}
