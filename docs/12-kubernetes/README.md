# 12 · Kubernetes Deployment

[Documentation index](../README.md)

## Overview

HRMS runs on a dedicated Minikube cluster with immutable
container images, persistent storage, ingress routing,
security hardening and horizontal pod autoscaling.

## Architecture

```mermaid
flowchart TD
    Browser --> Traefik
    Traefik --> Frontend
    Frontend --> Backend
    Backend --> PostgreSQL
    PostgreSQL --> DatabasePVC
    Backend --> MediaPVC
    MetricsServer --> HPA
    HPA --> Backend
    MigrationJob --> PostgreSQL
```

## Infrastructure

| Component | Configuration |
|---|---|
| Cluster | hrms-prod |
| Kubernetes | v1.37.0 |
| Runtime | containerd |
| Ingress | Traefik |
| Backend replicas | 1-4 |
| Database storage | 5 GiB |
| Media storage | 2 GiB |
| CPU scaling target | 50% |
| URL | http://hrms.test:30080 |

## Operations

```bash
make k8s-start
make k8s-status
make k8s-health
make k8s-logs
make k8s-validate
make k8s-diff
make k8s-backup
make k8s-stop
```

## Security

- Non-root application and database containers.
- Linux capabilities dropped.
- Privilege escalation disabled.
- RuntimeDefault seccomp profiles.
- Default-deny ingress network policy.
- Credentials managed through Kubernetes Secrets.
- Immutable image digests.
- Media directory permissions restricted to 770.

## Load testing

| Test | Requests | Failed | Requests/sec |
|---|---:|---:|---:|
| Autoscaling | 60128 | 0 | 333.97 |
| Single-replica deletion | 52449 | 274 | 291.37 |
| Multi-replica deletion | 103732 | 6 | 345.77 |
| Rolling update | 61900 | 10 | 343.89 |
| Rollback | 60996 | 5 | 338.78 |
| Total | 339205 | 295 | - |

Aggregate successful response proportion: 99.913%.

Tests targeted the health endpoint with 30 concurrent
connections. Rolling updates and rollback tested
configuration changes, not application image upgrades.

## Persistence and recovery

- PostgreSQL data survived Pod recreation.
- Database backup and restoration verified.
- All 25 users and 25 employee records preserved.
- Media files survived backend Pod recreation.
- Both persistent volumes use Retain reclaim policies.
- Database backups are stored in ~/hrms-backups.

## Release management

Immutable image references are recorded in k8s/release.yaml.
The backend Deployment and migration Job use matching images.

Kustomize groups the application manifests.
CI validates manifest configuration and release consistency.
Database migrations and release deployment remain manual.

## Limitations

- Single-node Kubernetes environment.
- Single PostgreSQL instance.
- Local HTTP without TLS.
- Minikube-specific persistent storage.
- No offsite or automated media backups.
- No verified zero-error rolling deployments.
- Fresh-cluster recreation remains unverified.
- PostgreSQL image scanning remains pending.
- Automated delivery, Terraform and AWS deployment pending.


[Documentation index](../README.md) · [Continue to observability](../13-observability/README.md)
