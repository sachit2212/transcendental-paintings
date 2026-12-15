package store

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"net/url"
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
	Products      []models.Product       `json:"products"`
	Customers     []models.Customer      `json:"customers"`
	Orders        []models.Order         `json:"orders"`
	SpecialOrders []models.SpecialOrder  `json:"specialOrders"`
	Tickets       []models.SupportTicket `json:"tickets"`
	Blogs         []models.BlogPost      `json:"blogs"`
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

	seeded, err := seed.DefaultData()
	if err != nil {
		return err
	}

	if s.filePath != "" {
		if raw, err := os.ReadFile(s.filePath); err == nil && len(raw) > 0 {
			var snap localSnapshot
			if err := json.Unmarshal(raw, &snap); err == nil && len(snap.Products) > 0 {
				// Backfill new schema fields cleanly on existing staging volumes
				if len(snap.SpecialOrders) == 0 && len(seeded.SpecialOrders) > 0 {
					snap.SpecialOrders = seeded.SpecialOrders
				}
				for i := range snap.Customers {
					if snap.Customers[i].JourneyStage == "" {
						snap.Customers[i].JourneyStage = "purchased"
					}
					if snap.Customers[i].AcquisitionChannel == "" {
						snap.Customers[i].AcquisitionChannel = "Direct"
					}
					if snap.Customers[i].JourneyEvents == nil {
						snap.Customers[i].JourneyEvents = []models.JourneyEvent{}
					}
				}
				for i := range snap.Orders {
					if snap.Orders[i].DispatchStatus == "" {
						snap.Orders[i].DispatchStatus = "pending_dispatch"
					}
					if snap.Orders[i].CourierProvider == "" {
						snap.Orders[i].CourierProvider = "Unassigned"
					}
				}
				s.data = snap
				return s.persistLocked()
			}
		}
	}

	s.data = localSnapshot{
		Products:      seeded.Products,
		Customers:     seeded.Customers,
		Orders:        seeded.Orders,
		SpecialOrders: seeded.SpecialOrders,
		Tickets:       seeded.Tickets,
		Blogs:         seeded.Blogs,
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

func BuildCourierTrackingURL(provider, trackingNum string) string {
	p := strings.ToLower(strings.TrimSpace(provider))
	t := url.QueryEscape(strings.TrimSpace(trackingNum))
	if t == "" {
		return ""
	}
	switch {
	case strings.Contains(p, "delhivery"):
		return "https://www.delhivery.com/track/package/" + t
	case strings.Contains(p, "bluedart"):
		return "https://www.bluedart.com/tracking?trackFor=0&trackNo=" + t
	case strings.Contains(p, "dtdc"):
		return "https://www.dtdc.in/tracking/shipment-tracking.asp?strCnno=" + t
	case strings.Contains(p, "india post"):
		return "https://www.indiapost.gov.in/_layouts/15/dop.portal.tracking/trackconsignment.aspx"
	case strings.Contains(p, "shiprocket"):
		return "https://shiprocket.co/tracking/" + t
	default:
		return ""
	}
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
			if c.JourneyStage != "" {
				ex.JourneyStage = c.JourneyStage
			}
			if c.AcquisitionChannel != "" {
				ex.AcquisitionChannel = c.AcquisitionChannel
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
	if c.JourneyStage == "" {
		c.JourneyStage = "discovered"
	}
	if c.AcquisitionChannel == "" {
		c.AcquisitionChannel = "Direct"
	}
	if len(c.JourneyEvents) == 0 {
		c.JourneyEvents = []models.JourneyEvent{
			{
				Stage:     c.JourneyStage,
				EventType: "profile_created",
				Title:     "Customer Profile Created",
				Details:   "Acquired via " + c.AcquisitionChannel,
				Timestamp: now,
			},
		}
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

func (s *LocalStore) UpdateCustomerSuccess(_ context.Context, id, segment string, healthScore *int, notes, successOwner, journeyStage, acquisitionChannel *string, markContacted bool) (*models.Customer, error) {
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
			if journeyStage != nil && *journeyStage != "" {
				c.JourneyStage = *journeyStage
			}
			if acquisitionChannel != nil && *acquisitionChannel != "" {
				c.AcquisitionChannel = *acquisitionChannel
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

func (s *LocalStore) AddCustomerJourneyEvent(_ context.Context, id string, ev models.JourneyEvent) (*models.Customer, error) {
	s.mu.Lock()
	defer s.mu.Unlock()

	now := time.Now().UnixMilli()
	if ev.Timestamp == 0 {
		ev.Timestamp = now
	}
	for i := range s.data.Customers {
		c := &s.data.Customers[i]
		if c.ID == id || c.Email == strings.ToLower(id) {
			if ev.Stage != "" {
				c.JourneyStage = ev.Stage
			} else {
				ev.Stage = c.JourneyStage
			}
			c.JourneyEvents = append(c.JourneyEvents, ev)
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

func (s *LocalStore) appendJourneyByCustOrEmailLocked(custID, email string, ev models.JourneyEvent) {
	now := time.Now().UnixMilli()
	if ev.Timestamp == 0 {
		ev.Timestamp = now
	}
	em := strings.ToLower(strings.TrimSpace(email))
	for i := range s.data.Customers {
		c := &s.data.Customers[i]
		if (custID != "" && c.ID == custID) || (em != "" && c.Email == em) {
			if ev.Stage != "" {
				c.JourneyStage = ev.Stage
			} else {
				ev.Stage = c.JourneyStage
			}
			c.JourneyEvents = append(c.JourneyEvents, ev)
			c.UpdatedAt = now
			return
		}
	}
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
			ID:                 custID,
			Name:               t.CustomerName,
			Email:              email,
			Phone:              t.CustomerPhone,
			Segment:            "new",
			HealthScore:        80,
			SuccessOwner:       "Drashti Studio Concierge",
			Notes:              "Auto-created from Customer Success inquiry: " + t.Subject,
			JourneyStage:       "engaged",
			AcquisitionChannel: "Support Portal",
			JourneyEvents: []models.JourneyEvent{
				{
					Stage:     "engaged",
					EventType: "support_inquiry",
					Title:     "Inquiry: " + t.Subject,
					Details:   t.Category,
					Timestamp: now,
				},
			},
			LastContactedAt: now,
			CreatedAt:       now,
			UpdatedAt:       now,
		})
	} else {
		s.appendJourneyByCustOrEmailLocked(custID, email, models.JourneyEvent{
			Stage:     "engaged",
			EventType: "support_inquiry",
			Title:     "Inquiry: " + t.Subject,
			Details:   t.Category,
			Timestamp: now,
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
			ID:                 custID,
			Name:               o.CustomerName,
			Email:              email,
			Phone:              o.CustomerPhone,
			City:               o.City,
			State:              o.State,
			Address:            o.ShippingAddress,
			Segment:            "new",
			HealthScore:        90,
			SuccessOwner:       "Drashti Studio Concierge",
			Notes:              "Created during checkout",
			JourneyStage:       "cart_active",
			AcquisitionChannel: "Storefront",
			JourneyEvents: []models.JourneyEvent{
				{
					Stage:     "cart_active",
					EventType: "checkout_started",
					Title:     fmt.Sprintf("Checkout Initiated (%s)", o.OrderNumber),
					Details:   fmt.Sprintf("%d item(s) · ₹%.0f", len(o.Items), o.TotalINR),
					Timestamp: now,
				},
			},
			LastContactedAt: now,
			CreatedAt:       now,
			UpdatedAt:       now,
		})
	} else {
		s.appendJourneyByCustOrEmailLocked(custID, email, models.JourneyEvent{
			Stage:     "cart_active",
			EventType: "checkout_started",
			Title:     fmt.Sprintf("Checkout Initiated (%s)", o.OrderNumber),
			Details:   fmt.Sprintf("%d item(s) · ₹%.0f", len(o.Items), o.TotalINR),
			Timestamp: now,
		})
	}

	if o.ID == "" {
		o.ID = fmt.Sprintf("ord_%d", now)
	}
	o.CustomerID = custID
	o.CustomerEmail = email
	o.PaymentStatus = "pending"
	o.FulfillmentStatus = "placed"
	o.DispatchStatus = "pending_dispatch"
	o.CourierProvider = "Unassigned"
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
					nextStage := "purchased"
					if c.OrdersCount >= 2 {
						nextStage = "repeat_collector"
					}
					c.JourneyStage = nextStage
					c.JourneyEvents = append(c.JourneyEvents, models.JourneyEvent{
						Stage:     nextStage,
						EventType: "order_paid",
						Title:     fmt.Sprintf("Payment Verified (%s)", o.OrderNumber),
						Details:   fmt.Sprintf("Paid ₹%.0f via %s", o.TotalINR, o.PaymentGateway),
						Timestamp: now,
					})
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

func (s *LocalStore) UpdateOrderDispatch(_ context.Context, id string, req models.DispatchUpdateRequest) (*models.Order, error) {
	s.mu.Lock()
	defer s.mu.Unlock()

	now := time.Now().UnixMilli()
	for i := range s.data.Orders {
		o := &s.data.Orders[i]
		if o.ID == id || o.OrderNumber == id {
			if req.FulfillmentStatus != "" {
				o.FulfillmentStatus = req.FulfillmentStatus
			}
			if req.DispatchStatus != "" {
				o.DispatchStatus = req.DispatchStatus
			}
			courierChanged := req.CourierProvider != "" && req.CourierProvider != o.CourierProvider
			trackingChanged := req.TrackingNumber != "" && req.TrackingNumber != o.TrackingNumber
			if req.CourierProvider != "" {
				o.CourierProvider = req.CourierProvider
			}
			if req.TrackingNumber != "" {
				o.TrackingNumber = req.TrackingNumber
			}
			if req.TrackingURL != "" {
				o.TrackingURL = req.TrackingURL
			} else if (o.TrackingURL == "" || courierChanged || trackingChanged) && o.TrackingNumber != "" {
				o.TrackingURL = BuildCourierTrackingURL(o.CourierProvider, o.TrackingNumber)
			}
			if req.EstimatedDelivery != "" {
				o.EstimatedDelivery = req.EstimatedDelivery
			}
			if req.DispatchNotes != "" {
				o.DispatchNotes = req.DispatchNotes
			}
			if (o.DispatchStatus == "handed_over" || o.DispatchStatus == "in_transit") && o.DispatchedAt == 0 {
				o.DispatchedAt = now
			}
			o.UpdatedAt = now

			s.appendJourneyByCustOrEmailLocked(o.CustomerID, o.CustomerEmail, models.JourneyEvent{
				EventType: "dispatch_update",
				Title:     fmt.Sprintf("Consignment %s (%s)", strings.ReplaceAll(o.DispatchStatus, "_", " "), o.OrderNumber),
				Details:   fmt.Sprintf("Courier: %s · Tracking: %s", o.CourierProvider, o.TrackingNumber),
				Timestamp: now,
			})

			if err := s.persistLocked(); err != nil {
				return nil, err
			}
			cp := *o
			return &cp, nil
		}
	}
	return nil, errors.New("order not found")
}

func (s *LocalStore) ListSpecialOrders(_ context.Context, orderType string) ([]models.SpecialOrder, error) {
	s.mu.RLock()
	defer s.mu.RUnlock()

	out := make([]models.SpecialOrder, 0)
	for _, sp := range s.data.SpecialOrders {
		if orderType != "" && orderType != "all" && sp.OrderType != orderType {
			continue
		}
		out = append(out, sp)
	}
	sort.SliceStable(out, func(i, j int) bool { return out[i].UpdatedAt > out[j].UpdatedAt })
	return out, nil
}

func (s *LocalStore) CreateSpecialOrder(_ context.Context, sp models.SpecialOrder) (*models.SpecialOrder, error) {
	s.mu.Lock()
	defer s.mu.Unlock()

	now := time.Now().UnixMilli()
	email := strings.ToLower(strings.TrimSpace(sp.CustomerEmail))

	var custID string
	for _, c := range s.data.Customers {
		if c.Email == email {
			custID = c.ID
			break
		}
	}
	if sp.OrderType == "" {
		sp.OrderType = "special_commission"
	}
	prefix := "TP-COM"
	if sp.OrderType == "bulk_order" {
		prefix = "TP-BLK"
	}
	if sp.ReferenceNumber == "" {
		sp.ReferenceNumber = fmt.Sprintf("%s-%06d", prefix, now%1000000)
	}
	if sp.ID == "" {
		sp.ID = fmt.Sprintf("spl_%d", now)
	}
	if sp.Stage == "" {
		sp.Stage = "inquiry"
	}
	if sp.FulfillmentStatus == "" {
		sp.FulfillmentStatus = "pending"
	}
	if sp.DispatchStatus == "" {
		sp.DispatchStatus = "pending_dispatch"
	}
	if sp.CourierProvider == "" {
		sp.CourierProvider = "Unassigned"
	}
	if sp.TrackingURL == "" && sp.TrackingNumber != "" {
		sp.TrackingURL = BuildCourierTrackingURL(sp.CourierProvider, sp.TrackingNumber)
	}
	if sp.EstimatedDelivery == "" {
		sp.EstimatedDelivery = sp.TargetDate
	}

	if custID == "" && email != "" {
		custID = fmt.Sprintf("cust_%d", now)
		seg := "new"
		if sp.OrderType == "bulk_order" {
			seg = "vip"
		}
		s.data.Customers = append(s.data.Customers, models.Customer{
			ID:                 custID,
			Name:               sp.CustomerName,
			Email:              email,
			Phone:              sp.CustomerPhone,
			Segment:            seg,
			LifetimeValueINR:   sp.AdvancePaidINR,
			HealthScore:        90,
			SuccessOwner:       "Drashti Studio Concierge",
			Notes:              "Created from " + sp.OrderType + ": " + sp.Title,
			JourneyStage:       "engaged",
			AcquisitionChannel: "Bespoke / Bulk Desk",
			JourneyEvents: []models.JourneyEvent{
				{
					Stage:     "engaged",
					EventType: "special_order_created",
					Title:     fmt.Sprintf("%s: %s", sp.ReferenceNumber, sp.Title),
					Details:   fmt.Sprintf("Qty %d · Quoted ₹%.0f", sp.Quantity, sp.QuotedAmountINR),
					Timestamp: now,
				},
			},
			LastContactedAt: now,
			CreatedAt:       now,
			UpdatedAt:       now,
		})
	} else if custID != "" {
		s.appendJourneyByCustOrEmailLocked(custID, email, models.JourneyEvent{
			Stage:     "engaged",
			EventType: "special_order_created",
			Title:     fmt.Sprintf("%s: %s", sp.ReferenceNumber, sp.Title),
			Details:   fmt.Sprintf("Qty %d · Quoted ₹%.0f", sp.Quantity, sp.QuotedAmountINR),
			Timestamp: now,
		})
	}

	sp.CustomerID = custID
	sp.CustomerEmail = email
	sp.CreatedAt = now
	sp.UpdatedAt = now
	s.data.SpecialOrders = append(s.data.SpecialOrders, sp)
	if err := s.persistLocked(); err != nil {
		return nil, err
	}
	cp := sp
	return &cp, nil
}

func (s *LocalStore) UpdateSpecialOrder(_ context.Context, id string, patch map[string]any) (*models.SpecialOrder, error) {
	s.mu.Lock()
	defer s.mu.Unlock()

	now := time.Now().UnixMilli()
	for i := range s.data.SpecialOrders {
		sp := &s.data.SpecialOrders[i]
		if sp.ID == id || sp.ReferenceNumber == id {
			if v, ok := patch["stage"].(string); ok && v != "" {
				sp.Stage = v
			}
			if v, ok := patch["fulfillmentStatus"].(string); ok && v != "" {
				sp.FulfillmentStatus = v
			}
			if v, ok := patch["dispatchStatus"].(string); ok && v != "" {
				sp.DispatchStatus = v
			}
			if v, ok := patch["courierProvider"].(string); ok && v != "" {
				sp.CourierProvider = v
			}
			if v, ok := patch["trackingNumber"].(string); ok {
				sp.TrackingNumber = v
			}
			if v, ok := patch["trackingUrl"].(string); ok && v != "" {
				sp.TrackingURL = v
			} else if sp.TrackingNumber != "" {
				sp.TrackingURL = BuildCourierTrackingURL(sp.CourierProvider, sp.TrackingNumber)
			}
			if v, ok := patch["estimatedDelivery"].(string); ok && v != "" {
				sp.EstimatedDelivery = v
			}
			if v, ok := patch["notes"].(string); ok {
				sp.Notes = v
			}
			if v, ok := patch["quotedAmountInr"].(float64); ok {
				sp.QuotedAmountINR = v
			}
			if v, ok := patch["advancePaidInr"].(float64); ok {
				sp.AdvancePaidINR = v
			}
			sp.UpdatedAt = now

			s.appendJourneyByCustOrEmailLocked(sp.CustomerID, sp.CustomerEmail, models.JourneyEvent{
				EventType: "special_order_update",
				Title:     fmt.Sprintf("%s → %s", sp.ReferenceNumber, strings.ReplaceAll(sp.Stage, "_", " ")),
				Details:   fmt.Sprintf("Fulfillment: %s · Courier: %s (%s)", sp.FulfillmentStatus, sp.CourierProvider, sp.TrackingNumber),
				Timestamp: now,
			})

			if err := s.persistLocked(); err != nil {
				return nil, err
			}
			cp := *sp
			return &cp, nil
		}
	}
	return nil, errors.New("special order not found")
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
