package main

import (
	"log"
	"net/http"
	"os"
	"path/filepath"
	"strings"
	"time"
	"transcendental-paintings/internal/api"
	"transcendental-paintings/internal/payments"
	"transcendental-paintings/internal/store"
)

func envOr(key, fallback string) string {
	if v := strings.TrimSpace(os.Getenv(key)); v != "" {
		return v
	}
	return fallback
}

func main() {
	port := envOr("PORT", "8080")
	staticDir := envOr("STATIC_DIR", "./static")
	uploadDir := envOr("UPLOAD_DIR", "./uploads")
	webDir := envOr("WEB_DIR", "./web_build")
	dataFile := envOr("DATA_FILE", filepath.Join(".", "data", "staging_store.json"))
	cmsPass := envOr("CMS_ADMIN_PASSWORD", "drashti-studio-2026")

	var st store.Store
	if convexURL := strings.TrimSpace(os.Getenv("CONVEX_URL")); convexURL != "" {
		log.Printf("Connecting to Convex Cloud deployment: %s", convexURL)
		st = store.NewConvexStore(convexURL, os.Getenv("CONVEX_ADMIN_KEY"))
	} else {
		log.Printf("CONVEX_URL not set; running persistent staging store at %s", dataFile)
		local, err := store.NewLocalStore(dataFile)
		if err != nil {
			log.Fatalf("failed to initialize local staging store: %v", err)
		}
		st = local
	}

	gw := payments.NewGatewayFromEnv()
	srv := api.NewServer(st, gw, staticDir, uploadDir, webDir, cmsPass)

	httpSrv := &http.Server{
		Addr:              ":" + port,
		Handler:           srv.Router(),
		ReadHeaderTimeout: 10 * time.Second,
	}

	log.Printf("Transcendental Paintings server listening on :%s (store=%s, payment=%s)", port, st.Mode(), gw.Mode())
	if err := httpSrv.ListenAndServe(); err != nil && err != http.ErrServerClosed {
		log.Fatalf("server error: %v", err)
	}
}
