package api

import (
	"bytes"
	"crypto/hmac"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"path/filepath"
	"strings"
	"testing"
	"transcendental-paintings/internal/models"
	"transcendental-paintings/internal/payments"
	"transcendental-paintings/internal/store"
)

func newTestServer(t *testing.T) *Server {
	t.Helper()
	tmp := t.TempDir()
	st, err := store.NewLocalStore(filepath.Join(tmp, "store.json"))
	if err != nil {
		t.Fatalf("NewLocalStore: %v", err)
	}
	gw := &payments.Gateway{} // sandbox mode
	return NewServer(st, gw, "", filepath.Join(tmp, "uploads"), "", "test-cms-pass")
}

func doReq(t *testing.T, h http.Handler, method, path string, body any, cmsKey string) *httptest.ResponseRecorder {
	t.Helper()
	var buf bytes.Buffer
	if body != nil {
		if err := json.NewEncoder(&buf).Encode(body); err != nil {
			t.Fatalf("encode body: %v", err)
		}
	}
	req := httptest.NewRequest(method, path, &buf)
	req.Header.Set("Content-Type", "application/json")
	if cmsKey != "" {
		req.Header.Set("X-CMS-Key", cmsKey)
	}
	rr := httptest.NewRecorder()
	h.ServeHTTP(rr, req)
	return rr
}

func TestCMSProductListDelistAndEdit(t *testing.T) {
	srv := newTestServer(t)
	h := srv.Router()

	// Unauthenticated CMS call must fail
	if rr := doReq(t, h, http.MethodGet, "/api/cms/products", nil, ""); rr.Code != http.StatusUnauthorized {
		t.Fatalf("expected 401 without CMS key, got %d", rr.Code)
	}

	// Create a new product
	createResp := doReq(t, h, http.MethodPost, "/api/cms/products", map[string]any{
		"title":       "Test Royal Peacock",
		"collection":  "Royal Collection",
		"category":    "Wall Art",
		"description": "Handcrafted Lippan peacock",
		"priceInr":    1490,
		"size":        "8 inches",
		"medium":      "Lippan art, mirror mosaic, dot art",
		"stock":       5,
		"isListed":    true,
	}, "test-cms-pass")
	if createResp.Code != http.StatusCreated {
		t.Fatalf("expected 201 create, got %d: %s", createResp.Code, createResp.Body.String())
	}

	var created models.Product
	_ = json.Unmarshal(createResp.Body.Bytes(), &created)

	// Verify visible publicly
	pub := doReq(t, h, http.MethodGet, "/api/products/"+created.Slug, nil, "")
	if pub.Code != http.StatusOK {
		t.Fatalf("expected public 200, got %d", pub.Code)
	}

	// Edit price & title
	edit := doReq(t, h, http.MethodPut, "/api/cms/products/"+created.ID, map[string]any{
		"title":    "Test Royal Peacock Edited",
		"priceInr": 1590,
	}, "test-cms-pass")
	if edit.Code != http.StatusOK {
		t.Fatalf("expected 200 edit, got %d", edit.Code)
	}
	var edited models.Product
	_ = json.Unmarshal(edit.Body.Bytes(), &edited)
	if edited.Title != "Test Royal Peacock Edited" || edited.PriceINR != 1590 {
		t.Fatalf("unexpected edited product: %+v", edited)
	}

	// Delist product
	delist := doReq(t, h, http.MethodPatch, "/api/cms/products/"+created.ID+"/listing", map[string]any{
		"isListed": false,
	}, "test-cms-pass")
	if delist.Code != http.StatusOK {
		t.Fatalf("expected 200 delist, got %d", delist.Code)
	}

	// Public endpoint must hide delisted product, while CMS still sees it
	if pubAfter := doReq(t, h, http.MethodGet, "/api/products/"+created.Slug, nil, ""); pubAfter.Code != http.StatusNotFound {
		t.Fatalf("expected 404 after delist, got %d", pubAfter.Code)
	}
	if cmsGet := doReq(t, h, http.MethodGet, "/api/cms/products/"+created.ID, nil, "test-cms-pass"); cmsGet.Code != http.StatusOK {
		t.Fatalf("expected CMS 200 even when delisted, got %d", cmsGet.Code)
	}
}

func TestCheckoutSandboxAndCustomerSuccess(t *testing.T) {
	srv := newTestServer(t)
	h := srv.Router()

	// Create order for mirror-mosaic-mini-4in (₹130 x 2 = ₹260 + ₹79 shipping = ₹339)
	ordResp := doReq(t, h, http.MethodPost, "/api/checkout/create-order", map[string]any{
		"customerName":    "Meera Joshi",
		"customerEmail":   "meera.joshi@example.com",
		"customerPhone":   "9820011223",
		"shippingAddress": "22 Marine Drive",
		"city":            "Mumbai",
		"state":           "Maharashtra",
		"pincode":         "400020",
		"items": []map[string]any{
			{"slug": "mirror-mosaic-mini-4in", "quantity": 2},
		},
	}, "")
	if ordResp.Code != http.StatusCreated {
		t.Fatalf("expected 201 order, got %d: %s", ordResp.Code, ordResp.Body.String())
	}

	var parsed struct {
		Order   models.Order `json:"order"`
		Payment struct {
			GatewayOrderID string `json:"gatewayOrderId"`
		} `json:"payment"`
	}
	_ = json.Unmarshal(ordResp.Body.Bytes(), &parsed)
	if parsed.Order.TotalINR != 339 {
		t.Fatalf("expected total 339 (260 + 79 shipping), got %.2f", parsed.Order.TotalINR)
	}

	// Verify sandbox payment
	ver := doReq(t, h, http.MethodPost, "/api/checkout/verify-payment", map[string]any{
		"gatewayOrderId":   parsed.Payment.GatewayOrderID,
		"gatewayPaymentId": "pay_sandbox_9991",
		"signature":        "sandbox_verified",
	}, "")
	if ver.Code != http.StatusOK {
		t.Fatalf("expected 200 verify, got %d: %s", ver.Code, ver.Body.String())
	}

	// Verify customer LTV updated in CRM
	custs := doReq(t, h, http.MethodGet, "/api/cms/customers", nil, "test-cms-pass")
	if !strings.Contains(custs.Body.String(), "meera.joshi@example.com") {
		t.Fatalf("expected Meera Joshi in CRM customers")
	}

	// Test Razorpay HMAC verification logic
	gw := &payments.Gateway{KeyID: "rzp_test_123", KeySecret: "secret_xyz"}
	mac := hmac.New(sha256.New, []byte("secret_xyz"))
	mac.Write([]byte("order_ABC|pay_XYZ"))
	sig := hex.EncodeToString(mac.Sum(nil))
	if !gw.VerifySignature("order_ABC", "pay_XYZ", sig) {
		t.Fatalf("expected valid HMAC signature to verify")
	}
	if gw.VerifySignature("order_ABC", "pay_XYZ", "bad_sig") {
		t.Fatalf("expected invalid HMAC signature to fail")
	}
}

func TestCRMJourneysDispatchAndSpecialOrders(t *testing.T) {
	srv := newTestServer(t)
	h := srv.Router()

	// 1. Update consignment dispatch + courier + AWB tracking on seeded order
	disp := doReq(t, h, http.MethodPatch, "/api/cms/orders/ord_2001/dispatch", map[string]any{
		"fulfillmentStatus": "shipped",
		"dispatchStatus":    "in_transit",
		"courierProvider":   "Delhivery",
		"trackingNumber":    "DLV99112233IN",
		"estimatedDelivery": "2026-12-21",
		"dispatchNotes":     "Bubble wrapped + corner guards",
	}, "test-cms-pass")
	if disp.Code != http.StatusOK {
		t.Fatalf("expected 200 dispatch update, got %d: %s", disp.Code, disp.Body.String())
	}
	var updatedOrd models.Order
	_ = json.Unmarshal(disp.Body.Bytes(), &updatedOrd)
	if updatedOrd.CourierProvider != "Delhivery" || !strings.Contains(updatedOrd.TrackingURL, "DLV99112233IN") {
		t.Fatalf("expected Delhivery tracking url, got %+v", updatedOrd)
	}

	// 2. Public consignment tracking endpoint
	trk := doReq(t, h, http.MethodGet, "/api/track/DLV99112233IN", nil, "")
	if trk.Code != http.StatusOK || !strings.Contains(trk.Body.String(), "Delhivery") {
		t.Fatalf("expected public track lookup 200, got %d: %s", trk.Code, trk.Body.String())
	}

	// 3. Log custom journey event on CRM customer
	jResp := doReq(t, h, http.MethodPost, "/api/cms/customers/cust_1001/journey", map[string]any{
		"stage":     "advocate",
		"eventType": "whatsapp_care",
		"title":     "Shared unboxing video on Instagram",
		"details":   "Tagged @transcendental_paintings",
	}, "test-cms-pass")
	if jResp.Code != http.StatusOK || !strings.Contains(jResp.Body.String(), "Shared unboxing video") {
		t.Fatalf("expected journey event saved, got %d: %s", jResp.Code, jResp.Body.String())
	}

	// 4. Create and fulfill a Special Commission / Bulk Order
	splCreate := doReq(t, h, http.MethodPost, "/api/cms/special-orders", map[string]any{
		"orderType":       "bulk_order",
		"customerName":    "Neha Kulkarni",
		"customerEmail":   "neha.k@example.com",
		"customerPhone":   "9820778899",
		"title":           "40 Diwali Corporate T-Light Holders",
		"quantity":        40,
		"customSpecs":     "Midnight navy & gold dot art with custom gift tags",
		"quotedAmountInr": 10400,
		"advancePaidInr":  5000,
		"targetDate":      "2026-12-30",
	}, "test-cms-pass")
	if splCreate.Code != http.StatusCreated {
		t.Fatalf("expected 201 special order, got %d: %s", splCreate.Code, splCreate.Body.String())
	}
	var createdSpl models.SpecialOrder
	_ = json.Unmarshal(splCreate.Body.Bytes(), &createdSpl)

	splPatch := doReq(t, h, http.MethodPatch, "/api/cms/special-orders/"+createdSpl.ID, map[string]any{
		"stage":             "dispatched",
		"fulfillmentStatus": "dispatched",
		"dispatchStatus":    "in_transit",
		"courierProvider":   "BlueDart",
		"trackingNumber":    "BD44556677IN",
	}, "test-cms-pass")
	if splPatch.Code != http.StatusOK || !strings.Contains(splPatch.Body.String(), "BD44556677IN") {
		t.Fatalf("expected updated special order dispatch, got %d: %s", splPatch.Code, splPatch.Body.String())
	}

	// 5. Infinity Blip status & 0-Qx preview brief
	ibStatus := doReq(t, h, http.MethodGet, "/api/cms/infinity-blip/status", nil, "test-cms-pass")
	if ibStatus.Code != http.StatusOK || !strings.Contains(ibStatus.Body.String(), "mcp.infinityblip.com") {
		t.Fatalf("expected infinity-blip status 200, got %d: %s", ibStatus.Code, ibStatus.Body.String())
	}
	ibBrief := doReq(t, h, http.MethodPost, "/api/cms/infinity-blip/brief", map[string]any{
		"goal":      "Draft an SEO article on Diwali Jarokha styling",
		"role":      "seo_strategist",
		"crazy":     "A",
		"confirmQx": 0,
	}, "test-cms-pass")
	if ibBrief.Code != http.StatusOK || !strings.Contains(ibBrief.Body.String(), "Transcendental Paintings") {
		t.Fatalf("expected infinity-blip preview brief, got %d: %s", ibBrief.Code, ibBrief.Body.String())
	}
}

func TestSEOAndAEOEndpoints(t *testing.T) {
	srv := newTestServer(t)
	h := srv.Router()

	for _, tc := range []struct {
		path    string
		contain string
	}{
		{"/robots.txt", "GPTBot"},
		{"/sitemap.xml", "what-is-lippan-art-kutch-mud-mirror-craft-guide"},
		{"/llms.txt", "Made by Drashti"},
		{"/blog/what-is-lippan-art-kutch-mud-mirror-craft-guide?ssr=1", "FAQPage"},
		{"/products/mirror-mosaic-mini-4in?ssr=1", "\"@type\": \"Product\""},
	} {
		rr := doReq(t, h, http.MethodGet, tc.path, nil, "")
		if rr.Code != http.StatusOK {
			t.Fatalf("%s returned %d", tc.path, rr.Code)
		}
		if !strings.Contains(rr.Body.String(), tc.contain) {
			t.Fatalf("%s missing %q", tc.path, tc.contain)
		}
	}
}
