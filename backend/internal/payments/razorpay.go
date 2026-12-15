package payments

import (
	"bytes"
	"context"
	"crypto/hmac"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"os"
	"strings"
	"time"
)

type Gateway struct {
	KeyID     string
	KeySecret string
	Client    *http.Client
}

func NewGatewayFromEnv() *Gateway {
	return &Gateway{
		KeyID:     strings.TrimSpace(os.Getenv("RAZORPAY_KEY_ID")),
		KeySecret: strings.TrimSpace(os.Getenv("RAZORPAY_KEY_SECRET")),
		Client:    &http.Client{Timeout: 15 * time.Second},
	}
}

func (g *Gateway) Mode() string {
	if g.KeyID != "" && g.KeySecret != "" {
		return "razorpay_test"
	}
	return "emulated"
}

type CreatedGatewayOrder struct {
	Gateway        string  `json:"gateway"`
	GatewayOrderID string  `json:"gatewayOrderId"`
	KeyID          string  `json:"keyId,omitempty"`
	AmountPaise    int64   `json:"amountPaise"`
	AmountINR      float64 `json:"amountInr"`
	Currency       string  `json:"currency"`
	SandboxMode    bool    `json:"sandboxMode"`
}

func (g *Gateway) CreateOrder(ctx context.Context, receipt string, amountINR float64) (*CreatedGatewayOrder, error) {
	amountPaise := int64(amountINR * 100)
	if amountPaise <= 0 {
		return nil, fmt.Errorf("invalid order amount: %.2f", amountINR)
	}

	if g.Mode() == "emulated" {
		return &CreatedGatewayOrder{
			Gateway:        "emulated",
			GatewayOrderID: fmt.Sprintf("order_emu_%d", time.Now().UnixMilli()),
			AmountPaise:    amountPaise,
			AmountINR:      amountINR,
			Currency:       "INR",
			SandboxMode:    true,
		}, nil
	}

	reqBody, _ := json.Marshal(map[string]any{
		"amount":   amountPaise,
		"currency": "INR",
		"receipt":  receipt,
		"notes": map[string]string{
			"brand": "Transcendental Paintings",
			"env":   "staging",
		},
	})
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, "https://api.razorpay.com/v1/orders", bytes.NewReader(reqBody))
	if err != nil {
		return nil, err
	}
	req.Header.Set("Content-Type", "application/json")
	req.SetBasicAuth(g.KeyID, g.KeySecret)

	resp, err := g.Client.Do(req)
	if err != nil {
		return nil, err
	}
	defer resp.Body.Close()
	body, _ := io.ReadAll(resp.Body)
	if resp.StatusCode >= 400 {
		return nil, fmt.Errorf("razorpay order creation failed (%d): %s", resp.StatusCode, string(body))
	}
	var parsed struct {
		ID string `json:"id"`
	}
	if err := json.Unmarshal(body, &parsed); err != nil || parsed.ID == "" {
		return nil, fmt.Errorf("unexpected razorpay response: %s", string(body))
	}

	return &CreatedGatewayOrder{
		Gateway:        "razorpay",
		GatewayOrderID: parsed.ID,
		KeyID:          g.KeyID,
		AmountPaise:    amountPaise,
		AmountINR:      amountINR,
		Currency:       "INR",
		SandboxMode:    false,
	}, nil
}

func (g *Gateway) VerifySignature(gatewayOrderID, gatewayPaymentID, signature string) bool {
	if strings.HasPrefix(gatewayOrderID, "order_sandbox_") || strings.HasPrefix(gatewayOrderID, "order_emu_") {
		validPay := strings.HasPrefix(gatewayPaymentID, "pay_sandbox_") || strings.HasPrefix(gatewayPaymentID, "pay_emu_")
		validSig := signature == "sandbox_verified" || signature == "emulated_verified"
		return validPay && validSig
	}
	if g.KeySecret == "" || gatewayOrderID == "" || gatewayPaymentID == "" || signature == "" {
		return false
	}
	mac := hmac.New(sha256.New, []byte(g.KeySecret))
	mac.Write([]byte(gatewayOrderID + "|" + gatewayPaymentID))
	expected := hex.EncodeToString(mac.Sum(nil))
	return hmac.Equal([]byte(expected), []byte(signature))
}
