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
# Your first name from your GitHub account, for "<Name>'s PC"
if ! grep -q '^OWNER=' .env; then
  N=""; U="${GITHUB_USER:-}"
  if [ -n "$U" ]; then N=$(curl -fsS "https://api.github.com/users/$U" 2>/dev/null | python3 -c 'import sys,json;print((json.load(sys.stdin).get("name") or "").strip())' 2>/dev/null); fi
  [ -z "$N" ] && N=$(git config --get user.name 2>/dev/null)
  [ -z "$N" ] && N="$U"
  F=$(echo "$N" | awk '{print $1}' | tr -cd 'A-Za-z0-9\-')
  echo "OWNER=$F" >> .env
fi
# Give the Hyper AI helper inside Windows its private id
. ./.env 2>/dev/null
mkdir -p oem && printf '%s' "$PCID" > oem/pcid.txt
