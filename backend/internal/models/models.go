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

type Customer struct {
	ID               string `json:"id"`
	Name             string `json:"name"`
	Email            string `json:"email"`
	Phone            string `json:"phone"`
	City             string `json:"city"`
	State            string `json:"state"`
	Address          string `json:"address"`
	Segment          string `json:"segment"` // vip | repeat | new | at_risk
	LifetimeValueINR float64 `json:"lifetimeValueInr"`
	OrdersCount      int     `json:"ordersCount"`
	HealthScore      int     `json:"healthScore"`
	SuccessOwner     string  `json:"successOwner"`
	Notes            string  `json:"notes"`
	LastContactedAt  int64   `json:"lastContactedAt"`
	CreatedAt        int64   `json:"createdAt"`
	UpdatedAt        int64   `json:"updatedAt"`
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
	PaymentGateway    string      `json:"paymentGateway"`    // razorpay | sandbox
	PaymentStatus     string      `json:"paymentStatus"`     // pending | paid | failed | refunded
	GatewayOrderID    string      `json:"gatewayOrderId"`
	GatewayPaymentID  string      `json:"gatewayPaymentId,omitempty"`
	FulfillmentStatus string      `json:"fulfillmentStatus"` // placed | crafting | shipped | delivered | cancelled
	CreatedAt         int64       `json:"createdAt"`
	UpdatedAt         int64       `json:"updatedAt"`
}

type TicketMessage struct {
	Sender    string `json:"sender"`
	Role      string `json:"role"` // customer | success_team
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
	Status             string          `json:"status"` // open | in_progress | waiting_customer | resolved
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
