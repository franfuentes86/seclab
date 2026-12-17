#!/usr/bin/env bash
# Reset the practice targets (Juice Shop, DVWA and its database) to a clean state.
# Never touched: the kali container, its kali-root volume, seclab-net, your files.
# Usage: ./scripts/reset.sh       (asks first)
#        ./scripts/reset.sh -y    (no question)
set -euo pipefail
cd "$(dirname "$0")/.."
PROJECT="$(basename "$PWD")"
TARGETS=(juiceshop dvwa dvwa-db)

if [[ "${1:-}" != "-y" ]]; then
  read -rp "Reset ${TARGETS[*]} to a clean state? DVWA's data will be erased. [y/N] " ok
  [[ "$ok" =~ ^[Yy]$ ]] || { echo "Cancelled."; exit 0; }
fi

echo "==> Making sure Kali is running"
docker compose up -d kali

echo "==> Removing the target containers"
docker compose rm --stop --force "${TARGETS[@]}"

echo "==> Erasing DVWA's database volume"
docker volume rm -f "${PROJECT}_dvwa-db-data" >/dev/null

echo "==> Starting fresh targets"
docker compose up -d "${TARGETS[@]}"

echo "==> Waiting for the database"
for _ in $(seq 1 30); do
  docker exec dvwa-db mariadb-admin ping --silent >/dev/null 2>&1 && break
  sleep 2
done
sleep 3

echo "==> Creating DVWA's tables"
docker exec kali bash -c '
J=/tmp/dvwa.cookies; rm -f $J
T=$(curl -s -c $J -b $J http://dvwa/setup.php | grep -oP "user_token. value=.\K[0-9a-f]+")
curl -sL -c $J -b $J -d "create_db=Create+%2F+Reset+Database&user_token=$T" http://dvwa/setup.php \
  | grep -oiE "setup successful|database has been created|could not connect[^<]*" | sort -u
'

echo "==> Waiting for Juice Shop"
for _ in $(seq 1 30); do
  code=$(docker exec kali curl -s -o /dev/null -w '%{http_code}' http://juiceshop:3000 || true)
  [[ "$code" == "200" ]] && break
  sleep 2
done

echo "==> Checking the targets from Kali"
docker exec kali curl -s -o /dev/null -w 'juiceshop: %{http_code}\n' http://juiceshop:3000
docker exec kali curl -s -o /dev/null -w 'dvwa:      %{http_code}\n' http://dvwa/login.php

echo "==> Checking the isolation"
if docker run --rm --network seclab-net alpine wget -q -T 5 -O- http://example.com >/dev/null 2>&1; then
  echo "WARNING: seclab-net reaches the internet. Stop and fix it before testing."
  exit 1
fi
echo "seclab-net is isolated: good"
echo "Done: targets are clean."
