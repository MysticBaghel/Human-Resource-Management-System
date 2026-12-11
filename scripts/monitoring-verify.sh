#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

PROM="${PROMETHEUS_URL:-http://localhost:9090}"

curl -fsSG "$PROM/api/v1/query" \
  --data-urlencode 'query=up' |
  python3 -c '
import json, sys
r = json.load(sys.stdin)["data"]["result"]
assert r, "No scrape targets"
jobs = {x["metric"].get("job") for x in r}
assert {"backend", "traefik-metrics",
        "hrms-postgres-exporter-prometheus-postgres-exporter"} <= jobs
assert all(float(x["value"][1]) == 1 for x in r)
print(f"PASS: All {len(r)} discovered targets healthy")
'

curl -fsSG "$PROM/api/v1/query" \
  --data-urlencode 'query=pg_up' |
  python3 -c '
import json, sys
r = json.load(sys.stdin)["data"]["result"]
assert r and all(float(x["value"][1]) == 1 for x in r)
print("PASS: PostgreSQL monitoring")
'

curl -fsS "$PROM/api/v1/rules" |
  python3 -c '
import json, sys
groups = json.load(sys.stdin)["data"]["groups"]
rules = [r for g in groups
         if g["name"].startswith("hrms.")
         for r in g["rules"]]
assert len(rules) == 8
assert all(r["health"] == "ok" for r in rules)
print("PASS: All 8 HRMS alert rules healthy")
'

for path in /metrics /metrics/; do
  code=$(curl -sS -o /dev/null -w "%{http_code}" \
    "http://hrms.test:30080$path")
  test "$code" = "404"
  echo "PASS: Public $path blocked"
done

make k8s-health
