#!/usr/bin/env bash
set -euo pipefail
OUTPUT="${1:-fixtures/access.log}"
LINES="${2:-100000}"
mkdir -p "$(dirname "$OUTPUT")"
> "$OUTPUT"
IPS=("192.168.1.1" "10.0.0.5" "172.16.0.10" "2001:db8::1" "192.168.1.100" "10.0.0.99")
METHODS=("GET" "POST" "PUT" "DELETE" "HEAD")
URLS=("/index.html" "/api/v1/users" "/api/v1/orders" "/static/style.css" "/images/logo.png" "/search?q=test&page=1" "/health" "/login" "/dashboard" "/api/v2/products")
STATUSES=("200" "200" "200" "200" "201" "301" "302" "304" "400" "401" "403" "404" "404" "500" "502" "503")
AGENTS=("Mozilla/5.0" "curl/7.68.0" "PostmanRuntime/7.28" "Googlebot/2.1")
for ((i=0; i<LINES; i++)); do
    ip="${IPS[$((RANDOM % ${#IPS[@]}))]}"
    method="${METHODS[$((RANDOM % ${#METHODS[@]}))]}"
    url="${URLS[$((RANDOM % ${#URLS[@]}))]}"
    status="${STATUSES[$((RANDOM % ${#STATUSES[@]}))]}"
    size=$((RANDOM % 100000))
    agent="${AGENTS[$((RANDOM % ${#AGENTS[@]}))]}"
    day=$((RANDOM % 28 + 1))
    hour=$((RANDOM % 24))
    min=$((RANDOM % 60))
    sec=$((RANDOM % 60))
    rtime=$((RANDOM % 5000))
    ts=$(printf "[%02d/Oct/2026:%02d:%02d:%02d +0000]" "$day" "$hour" "$min" "$sec")
    if (( RANDOM % 20 == 0 )); then
        echo "CORRUPTED LINE $i" >> "$OUTPUT"
    else
        echo "$ip - - $ts \"$method $url HTTP/1.1\" $status $size \"-\" \"$agent\" $rtime" >> "$OUTPUT"
    fi
done
echo "Generated $LINES lines in $OUTPUT"
