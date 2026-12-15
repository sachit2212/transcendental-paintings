package models

type Product struct {
	ID             string   `json:"id"`
	Slug           string   `json:"slug"`
	SKU            string   `json:"sku"`
	Title          string   `json:"title"`
	Collection     string   `json:"collection"`
	Category       string   `json:"category"`
	Description    string   `json:"description"`
	PriceINR       float64  `json:"priceInr"`
	CompareAtINR   float64  `json:"compareAtInr,omitempty"`
	Size           string   `json:"size"`
	Medium         string   `json:"medium"`
	Stock          int      `json:"stock"`
	ImageURL       string   `json:"imageUrl"`
	GalleryURLs    []string `json:"galleryUrls"`
	IsListed       bool     `json:"isListed"`
	Featured       bool     `json:"featured"`
	Tags           []string `json:"tags"`
	SEOTitle       string   `json:"seoTitle,omitempty"`
	SEODescription string   `json:"seoDescription,omitempty"`
	CreatedAt      int64    `json:"createdAt"`
	UpdatedAt      int64    `json:"updatedAt"`
}

type JourneyEvent struct {
	Stage     string `json:"stage"`
	EventType string `json:"eventType"`
	Title     string `json:"title"`
	Details   string `json:"details"`
	Timestamp int64  `json:"timestamp"`
}

type Customer struct {
	ID                 string         `json:"id"`
	Name               string         `json:"name"`
	Email              string         `json:"email"`
	Phone              string         `json:"phone"`
	City               string         `json:"city"`
	State              string         `json:"state"`
	Address            string         `json:"address"`
	Segment            string         `json:"segment"` // vip | repeat | new | at_risk
	LifetimeValueINR   float64        `json:"lifetimeValueInr"`
	OrdersCount        int            `json:"ordersCount"`
	HealthScore        int            `json:"healthScore"`
	SuccessOwner       string         `json:"successOwner"`
	Notes              string         `json:"notes"`
	JourneyStage       string         `json:"journeyStage"`       // discovered | browsing | engaged | cart_active | purchased | repeat_collector | advocate
	AcquisitionChannel string         `json:"acquisitionChannel"` // Instagram | Google Search | AI Search | WhatsApp | Direct
	JourneyEvents      []JourneyEvent `json:"journeyEvents"`
	LastContactedAt    int64          `json:"lastContactedAt"`
	CreatedAt          int64          `json:"createdAt"`
	UpdatedAt          int64          `json:"updatedAt"`
}

type OrderItem struct {
	ProductID string  `json:"productId"`
	Slug      string  `json:"slug"`
	Title     string  `json:"title"`
	PriceINR  float64 `json:"priceInr"`
	Quantity  int     `json:"quantity"`
	ImageURL  string  `json:"imageUrl"`
}

type Order struct {
	ID                string      `json:"id"`
	OrderNumber       string      `json:"orderNumber"`
	CustomerID        string      `json:"customerId,omitempty"`
	CustomerName      string      `json:"customerName"`
	CustomerEmail     string      `json:"customerEmail"`
	CustomerPhone     string      `json:"customerPhone"`
	ShippingAddress   string      `json:"shippingAddress"`
	City              string      `json:"city"`
	State             string      `json:"state"`
	Pincode           string      `json:"pincode"`
	Items             []OrderItem `json:"items"`
	SubtotalINR       float64     `json:"subtotalInr"`
	ShippingINR       float64     `json:"shippingInr"`
	TotalINR          float64     `json:"totalInr"`
	Currency          string      `json:"currency"`
	PaymentGateway    string      `json:"paymentGateway"`
	PaymentStatus     string      `json:"paymentStatus"`
	GatewayOrderID    string      `json:"gatewayOrderId"`
	GatewayPaymentID  string      `json:"gatewayPaymentId,omitempty"`
	FulfillmentStatus string      `json:"fulfillmentStatus"`
	DispatchStatus    string      `json:"dispatchStatus"`    // pending_dispatch | packed | handed_over | in_transit | out_for_delivery | delivered | rto_exception
	CourierProvider   string      `json:"courierProvider"`   // Delhivery | BlueDart | DTDC | India Post | Shiprocket | Porter | Self Delivery
	TrackingNumber    string      `json:"trackingNumber"`
	TrackingURL       string      `json:"trackingUrl"`
	EstimatedDelivery string      `json:"estimatedDelivery"`
	DispatchNotes     string      `json:"dispatchNotes"`
	DispatchedAt      int64       `json:"dispatchedAt,omitempty"`
	CreatedAt         int64       `json:"createdAt"`
	UpdatedAt         int64       `json:"updatedAt"`
}

type SpecialOrder struct {
	ID                string  `json:"id"`
	ReferenceNumber   string  `json:"referenceNumber"`
	OrderType         string  `json:"orderType"` // special_commission | bulk_order
	CustomerID        string  `json:"customerId,omitempty"`
	CustomerName      string  `json:"customerName"`
	CustomerEmail     string  `json:"customerEmail"`
	CustomerPhone     string  `json:"customerPhone"`
	Title             string  `json:"title"`
	Quantity          int     `json:"quantity"`
	CustomSpecs       string  `json:"customSpecs"`
	QuotedAmountINR   float64 `json:"quotedAmountInr"`
	AdvancePaidINR    float64 `json:"advancePaidInr"`
	TargetDate        string  `json:"targetDate"`
	Stage             string  `json:"stage"`             // inquiry | quoted | approved_deposit | crafting | quality_check | ready_to_ship | dispatched | delivered
	FulfillmentStatus string  `json:"fulfillmentStatus"` // pending | in_production | packed | dispatched | delivered
	DispatchStatus    string  `json:"dispatchStatus"`    // pending_dispatch | packed | in_transit | delivered
	CourierProvider   string  `json:"courierProvider"`
	TrackingNumber    string  `json:"trackingNumber"`
	TrackingURL       string  `json:"trackingUrl"`
	EstimatedDelivery string  `json:"estimatedDelivery"`
	Notes             string  `json:"notes"`
	CreatedAt         int64   `json:"createdAt"`
	UpdatedAt         int64   `json:"updatedAt"`
}

type TicketMessage struct {
	Sender    string `json:"sender"`
	Role      string `json:"role"`
	Body      string `json:"body"`
	Timestamp int64  `json:"timestamp"`
}

type SupportTicket struct {
	ID                 string          `json:"id"`
	TicketNumber       string          `json:"ticketNumber"`
	CustomerID         string          `json:"customerId,omitempty"`
	CustomerName       string          `json:"customerName"`
	CustomerEmail      string          `json:"customerEmail"`
	CustomerPhone      string          `json:"customerPhone,omitempty"`
	OrderNumber        string          `json:"orderNumber,omitempty"`
	Subject            string          `json:"subject"`
	Category           string          `json:"category"`
	Priority           string          `json:"priority"`
	Status             string          `json:"status"`
	AssignedTo         string          `json:"assignedTo"`
	SatisfactionRating int             `json:"satisfactionRating,omitempty"`
	Messages           []TicketMessage `json:"messages"`
	CreatedAt          int64           `json:"createdAt"`
	UpdatedAt          int64           `json:"updatedAt"`
}

type FAQItem struct {
	Question string `json:"question"`
	Answer   string `json:"answer"`
}

type BlogPost struct {
	ID              string    `json:"id"`
	Slug            string    `json:"slug"`
	Title           string    `json:"title"`
	Subtitle        string    `json:"subtitle"`
	Excerpt         string    `json:"excerpt"`
	ContentMarkdown string    `json:"contentMarkdown"`
	Author          string    `json:"author"`
	Category        string    `json:"category"`
	Tags            []string  `json:"tags"`
	CoverImageURL   string    `json:"coverImageUrl"`
	SEOTitle        string    `json:"seoTitle"`
	SEODescription  string    `json:"seoDescription"`
	TargetKeywords  []string  `json:"targetKeywords"`
	KeyTakeaways    []string  `json:"keyTakeaways"`
	FAQItems        []FAQItem `json:"faqItems"`
	ReadingMinutes  int       `json:"readingMinutes"`
	Published       bool      `json:"published"`
	PublishedAt     int64     `json:"publishedAt"`
	UpdatedAt       int64     `json:"updatedAt"`
}

type CheckoutCreateRequest struct {
	CustomerName    string      `json:"customerName"`
	CustomerEmail   string      `json:"customerEmail"`
	CustomerPhone   string      `json:"customerPhone"`
	ShippingAddress string      `json:"shippingAddress"`
	City            string      `json:"city"`
	State           string      `json:"state"`
	Pincode         string      `json:"pincode"`
	Items           []OrderItem `json:"items"`
}

type CheckoutVerifyRequest struct {
	GatewayOrderID   string `json:"gatewayOrderId"`
	GatewayPaymentID string `json:"gatewayPaymentId"`
	Signature        string `json:"signature"`
}

type DispatchUpdateRequest struct {
	FulfillmentStatus string `json:"fulfillmentStatus"`
	DispatchStatus    string `json:"dispatchStatus"`
	CourierProvider   string `json:"courierProvider"`
	TrackingNumber    string `json:"trackingNumber"`
	TrackingURL       string `json:"trackingUrl"`
	EstimatedDelivery string `json:"estimatedDelivery"`
	DispatchNotes     string `json:"dispatchNotes"`
}
