#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="/home/sachti/.local/go/bin:/home/sachti/.local/flutter/bin:$PATH"

echo "==> Building Flutter Web..."
cd "$ROOT_DIR/frontend"
flutter pub get
flutter build web --release
rm -rf "$ROOT_DIR/backend/web_build"
cp -r "$ROOT_DIR/frontend/build/web" "$ROOT_DIR/backend/web_build"

echo "==> Running Go unit tests & building server..."
cd "$ROOT_DIR/backend"
go test -v ./...
go build -o "$ROOT_DIR/backend/tp-server" ./cmd/server

echo "==> Starting Transcendental Paintings staging server on :${PORT:-8080}..."
APP_ENV="${APP_ENV:-staging}" \
PORT="${PORT:-8080}" \
STATIC_DIR="$ROOT_DIR/backend/static" \
UPLOAD_DIR="$ROOT_DIR/backend/uploads" \
WEB_DIR="$ROOT_DIR/backend/web_build" \
DATA_FILE="$ROOT_DIR/backend/data/staging_store.json" \
exec "$ROOT_DIR/backend/tp-server"
