package store

import (
	"context"
	"transcendental-paintings/internal/models"
)

type Store interface {
	Mode() string

	// Products (Storefront & CMS)
	ListPublicProducts(ctx context.Context, collection, search string) ([]models.Product, error)
	ListAllProducts(ctx context.Context) ([]models.Product, error)
	GetProductBySlug(ctx context.Context, slug string, includeUnlisted bool) (*models.Product, error)
	GetProductByID(ctx context.Context, id string) (*models.Product, error)
	CreateProduct(ctx context.Context, p models.Product) (*models.Product, error)
	UpdateProduct(ctx context.Context, id string, patch map[string]any) (*models.Product, error)
	ToggleProductListing(ctx context.Context, id string, isListed bool) (*models.Product, error)
	DeleteProduct(ctx context.Context, id string) error

	// Customers, User Journeys & Customer Success
	ListCustomers(ctx context.Context, segment string) ([]models.Customer, error)
	UpsertCustomer(ctx context.Context, c models.Customer) (*models.Customer, error)
	UpdateCustomerSuccess(ctx context.Context, id string, segment string, healthScore *int, notes *string, successOwner *string, journeyStage *string, acquisitionChannel *string, markContacted bool) (*models.Customer, error)
	AddCustomerJourneyEvent(ctx context.Context, id string, ev models.JourneyEvent) (*models.Customer, error)

	// Support Tickets (Customer Success)
	ListTickets(ctx context.Context, status string) ([]models.SupportTicket, error)
	CreateTicket(ctx context.Context, t models.SupportTicket, initialMessage string) (*models.SupportTicket, error)
	ReplyTicket(ctx context.Context, id, sender, role, body, status, priority string, rating *int) (*models.SupportTicket, error)
	UpdateTicketStatus(ctx context.Context, id, status, priority string) (*models.SupportTicket, error)

	// Orders, Consignments & Dispatch
	ListOrders(ctx context.Context) ([]models.Order, error)
	CreateOrder(ctx context.Context, o models.Order) (*models.Order, error)
	MarkOrderPaid(ctx context.Context, gatewayOrderID, gatewayPaymentID string) (*models.Order, error)
	UpdateOrderFulfillment(ctx context.Context, id, fulfillmentStatus string) (*models.Order, error)
	UpdateOrderDispatch(ctx context.Context, id string, req models.DispatchUpdateRequest) (*models.Order, error)

	// Special Commissions & Bulk Orders
	ListSpecialOrders(ctx context.Context, orderType string) ([]models.SpecialOrder, error)
	CreateSpecialOrder(ctx context.Context, s models.SpecialOrder) (*models.SpecialOrder, error)
	UpdateSpecialOrder(ctx context.Context, id string, patch map[string]any) (*models.SpecialOrder, error)

	// Blogs (SEO & AEO)
	ListPublishedBlogs(ctx context.Context) ([]models.BlogPost, error)
	ListAllBlogs(ctx context.Context) ([]models.BlogPost, error)
	GetBlogBySlug(ctx context.Context, slug string, includeDrafts bool) (*models.BlogPost, error)
	UpsertBlog(ctx context.Context, b models.BlogPost) (*models.BlogPost, error)
	ToggleBlogPublish(ctx context.Context, id string, published bool) (*models.BlogPost, error)
}
