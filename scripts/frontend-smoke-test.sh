#!/usr/bin/env bash
set -euo pipefail

IMAGE="${1:-hrms-frontend:ci}"
NAME="hrms-frontend-smoke-$$"

cleanup() {
  docker rm -f "$NAME" >/dev/null 2>&1 || true
}

trap cleanup EXIT

docker run -d \
  --name "$NAME" \
  --user 100:101 \
  --cap-drop ALL \
  --security-opt no-new-privileges \
  --sysctl net.ipv4.ip_unprivileged_port_start=0 \
  --add-host backend:127.0.0.1 \
  -p 127.0.0.1::80 \
  "$IMAGE"

PORT=$(docker port "$NAME" 80/tcp | head -1)
URL="http://$PORT"
READY=0

for attempt in {1..30}; do
  if curl -fsS "$URL/" >/dev/null 2>&1; then
    READY=1
    break
  fi
  sleep 1
done

if [ "$READY" != "1" ]; then
  docker logs "$NAME"
  exit 1
fi

echo "PASS: Non-root frontend startup"

for path in /metrics /metrics/; do
  code=$(curl -sS -o /dev/null -w "%{http_code}" \
    "$URL$path")
  test "$code" = "404"
  echo "PASS: $path blocked"
done

echo "Frontend runtime smoke test passed."
