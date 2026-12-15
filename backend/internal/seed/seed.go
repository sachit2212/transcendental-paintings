package seed

import (
	_ "embed"
	"encoding/json"
	"transcendental-paintings/internal/models"
)

//go:embed seed_data.json
var seedJSON []byte

type SeedBundle struct {
	Products      []models.Product       `json:"products"`
	Customers     []models.Customer      `json:"customers"`
	Orders        []models.Order         `json:"orders"`
	SpecialOrders []models.SpecialOrder  `json:"specialOrders"`
	Tickets       []models.SupportTicket `json:"tickets"`
	Blogs         []models.BlogPost      `json:"blogs"`
}

func DefaultData() (SeedBundle, error) {
	var b SeedBundle
	if err := json.Unmarshal(seedJSON, &b); err != nil {
		return SeedBundle{}, err
	}
	return b, nil
}
