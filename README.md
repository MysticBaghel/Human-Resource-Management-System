# Human Resource Management System (HRMS)

A full-stack, single-company HRMS with a production-oriented delivery platform. Built with Django REST Framework, React and PostgreSQL, then containerized, tested, deployed to Kubernetes and demonstrated on AWS EKS using Terraform.

**Deployment status:** temporary AWS demonstration completed and infrastructure removed. This is not a live hosted service or a highly available production environment.

## Application

- Role-based access for administrators, HR, managers and employees; session authentication and CSRF protection.
- Employee records, teams, invitations, leave balances, approvals and holidays.
- Versioned salary structures, payroll runs, revisions and PDF payslips.
- Client invoices, payments, reminders, document uploads and PDF generation.
- Role-scoped dashboards, audit trails and Gmail OAuth integration (live Gmail delivery not verified).

![HRMS dashboard on AWS](docs/assets/aws-hrms-dashboard.png)

## Technology stack

| Layer | Technologies |
|---|---|
| Application | Django, DRF, React, TypeScript, Vite, TanStack Query |
| Data | PostgreSQL, ReportLab |
| Containers | Docker, Compose, Gunicorn, Nginx |
| Delivery | GitHub Actions, GHCR, Gitleaks, pip-audit, npm audit, Trivy |
| Orchestration | Kubernetes, Minikube, Kustomize, Helm, Traefik, HPA |
| Observability | Prometheus, Grafana, Alertmanager, Loki, Grafana Alloy, exporters |
| Cloud / IaC | Terraform, AWS EKS, EC2, VPC, IAM, EBS |

## Architecture

```mermaid
flowchart TD
    Git[GitHub] --> CI[GitHub Actions: tests and security scans]
    CI --> Registry[GHCR images]
    Registry --> K8s[Kubernetes workloads]
    TF[Terraform] --> AWS[AWS VPC / EKS / EC2 / IAM]
    AWS --> K8s
    Browser --> Ingress[Traefik]
    Ingress --> UI[React / Nginx]
    UI --> API[Django / Gunicorn]
    API --> DB[(PostgreSQL)]
    DB --> EBS[EBS persistent storage on AWS]
    API --> Media[Media PVC]
    API --> Prom[Prometheus]
    Prom --> Grafana
    Prom --> Alertmanager
    K8s --> Alloy --> Loki --> Grafana
```

CI publishes images; Kubernetes deployment is operator-driven, not automated GitOps or continuous deployment.

## Engineering phases

| Phase | Implementation | Documentation |
|---|---|---|
| 01 | Production Docker Compose, backups and recovery | [Operations](docs/09-operations/README.md) |
| 02 | CI, security gates and image publishing | [CI/CD](docs/11-cicd/README.md) |
| 03 | Kubernetes, ingress, persistence, HPA and recovery | [Kubernetes](docs/12-kubernetes/README.md) |
| 04 | Metrics, dashboards, logs and alerting | [Observability](docs/13-observability/README.md) |
| 05 | Terraform-managed AWS EKS deployment and cleanup | [AWS deployment](docs/14-aws-deployment/README.md) |

## Recorded verification

| Environment | Recorded result |
|---|---|
| Application | 416 backend tests passed, 2 skipped; frontend typecheck and build passed |
| Local Kubernetes | 339,205 health requests across reliability tests; 295 failed |
| Local observability | 16/16 scrape targets healthy; 59,197 load-test requests, zero failures |
| AWS EKS | 3,010 health requests over 120 seconds, zero failures via port forwarding |
| AWS monitoring | 18/18 scrape targets healthy; 8/8 alert rules healthy |
| Recovery | Backend pod replacement and PostgreSQL persistence verified |

These are historical results recorded in the repository, not fresh benchmarks or uptime guarantees. Cloud HPA scale-up was not triggered; local scale-up was demonstrated.

![Grafana on AWS](docs/assets/aws-grafana.png)

More screenshots: [deployment evidence](docs/15-deployment-evidence/README.md).

## Quick start

For Docker development, install Docker with Compose, copy `.env.example` to `.env`, replace placeholder secrets and run `make up`. For production-style Compose use `make prod` (frontend port 8080). See [Operations](docs/09-operations/README.md) for configuration and backup procedures.


### Backend

```bash
cd backend
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env               # edit DJANGO_SECRET_KEY and DATABASE_URL
python manage.py migrate
python manage.py seed_users
python manage.py runserver 8000
```

`python manage.py seed_demo` adds a larger, idempotent demo company.

### Frontend

```bash
cd frontend
npm install
npm run dev                        # http://localhost:5173
```

The Vite dev server proxies `/api` to Django, so the browser only talks to
`http://localhost:5173`.

### Demo accounts

All seeded accounts use the password `DemoPass123!`.

| Role | Email |
|---|---|
| Admin | `admin@hrms.test` |
| HR | `hr@hrms.test` |
| Manager | `manager@hrms.test` |
| Employee | `employee@hrms.test` |
| Employee | `employee2@hrms.test` |

Only `admin@hrms.test` is staff and superuser, so only it can use Django admin at
`/admin/`.

## Documentation

[Complete documentation index](docs/README.md) · [Known limitations](docs/10-limitations/README.md)

Application architecture PDFs are retained in [Architecture](Architecture/). Infrastructure manifests are in [k8s](k8s/), provisioning in [terraform](terraform/), and automation helpers in [scripts](scripts/).
