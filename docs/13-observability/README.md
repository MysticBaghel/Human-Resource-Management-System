# Phase 04 - Observability

## Architecture

Prometheus collects infrastructure, Django, PostgreSQL
and Traefik metrics through ServiceMonitors.

Grafana Alloy collects Kubernetes container logs and
forwards them to Loki.

Grafana visualizes metrics and logs.

Prometheus evaluates alert rules and sends firing alerts
to Alertmanager.

## Components

| Component | Helm chart version |
|---|---|
| kube-prometheus-stack | 96.2.0 |
| PostgreSQL Exporter | 8.4.0 |
| Loki | 7.7.0 |
| Grafana Alloy | 1.16.1 |
| Traefik | 43.2.0 |

## Operations

Run from the repository root:

    make monitoring-status
    make monitoring-prometheus
    make monitoring-grafana
    make monitoring-alertmanager
    make monitoring-verify

Port-forward commands require separate terminals.

- Grafana: http://localhost:3000
- Prometheus: http://localhost:9090
- Alertmanager: http://localhost:9093

Dashboard UID: hrms-production-overview

## Installation

Run make monitoring-install to install the pinned charts.

Prerequisites:

- Existing Phase 03 Kubernetes infrastructure.
- Phase 04 application images.
- Existing Traefik namespace.
- PostgreSQL monitoring role hrms_monitor with LOGIN.
- pg_monitor membership and CONNECT permission.
- Secret hrms-postgres-exporter in namespace monitoring.
- Secret key password containing the monitoring password.

Never commit monitoring credentials.

## Application metrics

Django exposes request counters, request duration,
active requests, database query counters and database
query duration.

Gunicorn workers share a multiprocess metrics directory.
Worker exit hooks remove stale live gauge entries.

Public Nginx routes block metrics endpoints.
NetworkPolicy restricts backend and database ingress.

## Example PromQL

    up
    pg_up
    sum(rate(hrms_http_requests_total[5m]))

## Example LogQL

    {namespace="hrms-prod"}
    {namespace="hrms-prod",container="backend"}
    {namespace="traefik"}

## Verification

- 16 of 16 Prometheus scrape targets healthy.
- 10 monitoring pods running with zero restarts.
- 15 Grafana dashboard panels provisioned.
- Eight HRMS alerting rules loaded and evaluated.
- Backend and frontend logs collected by Loki.
- PostgreSQL exporter failure detected.
- Alert received by Alertmanager.
- Exporter restored and alert returned to inactive.
- Application health checks passed during failure testing.
- Infrastructure load test: 59197 requests, zero failures.
- Public metrics endpoints returned HTTP 404.
- Unauthorized backend connection blocked.
- Gunicorn multiprocess metrics verified locally.

## Storage

- Prometheus: 5 GiB PVC, seven-day retention.
- Prometheus retention-size setting: 4 GB.
- Loki: 5 GiB PVC, seven-day retention.
- Grafana: 1 GiB PVC.

## Limitations

This is a single-node local production-style deployment,
not a highly available cloud production environment.

Loki uses local filesystem storage and unauthenticated
internal access.

PostgreSQL monitoring uses an unencrypted connection.

NetworkPolicy provides network-level rather than URL-level
isolation. Metrics and APIs share the backend port.

External email or messaging notifications are not configured.

The failure test verifies exporter failure detection,
not a real PostgreSQL outage or continuous availability.

Alert thresholds are initial operational defaults,
not validated production SLOs.

Installation automation requires existing monitoring
credentials and has not been tested from an empty cluster.

Distributed tracing is outside this phase.


[Documentation index](../README.md) · [Continue to aws deployment](../14-aws-deployment/README.md)
