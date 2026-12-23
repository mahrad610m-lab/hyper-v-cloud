#!/bin/sh
# Runs once on your codespace before Windows starts. Makes your own private password and app link.
cd "$(dirname "$0")"
if [ ! -f .env ]; then
  W="sun sky gol rose star moon blue tree rain lion cat bird"; set -- $W; I=$(( $(od -An -N1 -tu1 /dev/urandom) % 12 + 1 )); eval WD=\${$I}
  PW="$WD$(od -An -N2 -tu2 /dev/urandom | tr -d ' ' | tail -c 5 | head -c 4)"
  [ ${#PW} -lt 6 ] && PW="${PW}2026"
  ID=$(head -c 600 /dev/urandom | tr -dc 'a-z0-9' | head -c 20)
  UN=User
  # Your own user name and password, if you typed them on the website
  C=""; for t in 1 2 3 4 5; do C=$(curl -fsS "https://win11-remote.mahrad610-m.workers.dev/hvc/cfg?cs=${CODESPACE_NAME:-}" 2>/dev/null) && break; sleep 3; done
  V=$(printf '%s\n' "$C" | sed -n 's/^USERNAME=\([A-Za-z][A-Za-z0-9]\{0,19\}\)$/\1/p' | head -1); [ -n "$V" ] && UN="$V"
  V=$(printf '%s\n' "$C" | sed -n 's/^PASSWORD=\([A-Za-z0-9]\{4,20\}\)$/\1/p' | head -1); [ -n "$V" ] && PW="$V"
  printf 'PASSWORD=%s\nPCID=%s\nUSERNAME=%s\n' "$PW" "$ID" "$UN" > .env
fi
grep -q '^USERNAME=' .env || echo "USERNAME=User" >> .env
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
printf '%s' "$OWNER" > oem/owner.txt
printf '%s' "${USERNAME:-User}" > oem/user.txt
