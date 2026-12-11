#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

CTX=hrms-prod
NS=monitoring
DIR=k8s/monitoring

kubectl --context "$CTX" create namespace "$NS" \
  --dry-run=client -o yaml |
  kubectl --context "$CTX" apply -f -

kubectl --context "$CTX" -n "$NS" \
  get secret hrms-postgres-exporter >/dev/null || {
    echo "Create PostgreSQL monitoring credentials first."
    exit 1
  }

helm repo add prometheus-community \
  https://prometheus-community.github.io/helm-charts \
  --force-update

helm repo add grafana \
  https://grafana.github.io/helm-charts \
  --force-update

helm repo add traefik \
  https://traefik.github.io/charts \
  --force-update

helm repo update

install_chart() {
  helm upgrade --install "$1" "$2" \
    --kube-context "$CTX" \
    --namespace "$NS" \
    --version "$(cat "$DIR/$3-version.txt")" \
    -f "$DIR/$3-values.yaml" \
    --wait --timeout 15m
}

install_chart monitoring \
  prometheus-community/kube-prometheus-stack prometheus

kubectl --context "$CTX" apply \
  -f k8s/network/network-policies.yaml \
  -f "$DIR/backend-servicemonitor.yaml"

helm upgrade --install traefik traefik/traefik \
  --kube-context "$CTX" \
  --namespace traefik \
  --version "$(cat k8s/ingress/traefik-version.txt)" \
  -f k8s/ingress/traefik-values.yaml \
  --wait --timeout 10m

install_chart hrms-postgres-exporter \
  prometheus-community/prometheus-postgres-exporter \
  postgres-exporter

install_chart loki grafana/loki loki
install_chart alloy grafana/alloy alloy

kubectl --context "$CTX" apply \
  -f "$DIR/loki-datasource.yaml" \
  -f "$DIR/hrms-dashboard.yaml" \
  -f "$DIR/hrms-alerts.yaml"

echo "Monitoring installation complete."
