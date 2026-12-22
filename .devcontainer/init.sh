#!/bin/sh
# Runs once on your codespace before Windows starts. Makes your own private password and app link.
cd "$(dirname "$0")"
docker system prune --force >/dev/null 2>&1 || true
if [ ! -f .env ]; then
  PW=$(head -c 64 /dev/urandom | tr -dc 'A-Za-z0-9' | head -c 12)
  ID=$(head -c 64 /dev/urandom | tr -dc 'a-z0-9' | head -c 20)
  printf 'PASSWORD=%s\nPCID=%s\n' "$PW" "$ID" > .env
fi
grep -q '^CS=' .env || echo "CS=${CODESPACE_NAME:-}" >> .env
