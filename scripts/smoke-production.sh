#!/usr/bin/env bash
set -euo pipefail

base_url="${1:-https://repair-desk-5jcz.onrender.com}"
base_url="${base_url%/}"

# Allow for a sleeping Render instance, while keeping the verification bounded.
curl_args=(--fail --silent --show-error --connect-timeout 12 --max-time 75
           --retry 2 --retry-connrefused --retry-max-time 110)

if ! health=$(curl "${curl_args[@]}" "$base_url/api/health") ||
   ! jq -e 'type == "object" and .ok == true and .service == "repair-desk"' >/dev/null <<< "$health"; then
  printf 'Repair Desk health endpoint did not confirm database readiness.\n' >&2
  exit 1
fi

if ! landing=$(curl "${curl_args[@]}" "$base_url/") ||
   ! grep -Eiq '<title>[^<]*Repair Desk[^<]*</title>' <<< "$landing"; then
  printf 'Repair Desk landing page did not return the expected title.\n' >&2
  exit 1
fi

printf 'Repair Desk public smoke passed: landing page and database health.\n'
