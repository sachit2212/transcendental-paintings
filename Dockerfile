# Stage 1: Build Flutter Web Storefront + CMS + CRM
FROM ghcr.io/cirruslabs/flutter:stable AS flutter-builder
WORKDIR /app/frontend
COPY frontend/pubspec.yaml ./
RUN flutter pub get
COPY frontend/ ./
RUN flutter build web --release

# Stage 2: Test & Build Golang Backend API + SEO/AEO Server
FROM golang:1.23-alpine AS go-builder
WORKDIR /app/backend
COPY backend/go.mod ./
COPY backend/ ./
RUN go test -v ./... && CGO_ENABLED=0 GOOS=linux go build -ldflags="-s -w" -o /server ./cmd/server

# Stage 3: Minimal Staging Runtime
FROM alpine:3.20
RUN apk add --no-cache ca-certificates tzdata
WORKDIR /app
COPY --from=go-builder /server /app/server
COPY --from=flutter-builder /app/frontend/build/web /app/web_build
COPY backend/static /app/static
RUN mkdir -p /app/uploads /app/data

ENV PORT=8080
ENV APP_ENV=staging
ENV STATIC_DIR=/app/static
ENV UPLOAD_DIR=/app/uploads
ENV WEB_DIR=/app/web_build
ENV DATA_FILE=/app/data/staging_store.json

EXPOSE 8080
CMD ["/app/server"]
