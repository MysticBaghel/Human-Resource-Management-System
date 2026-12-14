# Phase 05 — AWS Cloud Deployment

## 1. Objective

Deploy the containerized HRMS application and its complete
observability stack on Amazon EKS using Terraform-managed
infrastructure.

This phase concludes the HRMS production engineering project.

## 2. Infrastructure

| Component | Configuration |
|---|---|
| Cloud provider | AWS |
| Region | ap-south-1 (Mumbai) |
| Infrastructure as Code | Terraform |
| Kubernetes | Amazon EKS 1.37 |
| Worker instance | t3a.large |
| Worker nodes | 1 |
| Worker CPU | 2 vCPU |
| Worker memory | 8 GiB |
| Networking | Amazon VPC |
| Subnets | Two public subnets across two AZs |
| Persistent storage | Encrypted Amazon EBS gp3 |
| Container registry | GitHub Container Registry |
| Ingress controller | Traefik |
| Package management | Helm |

## 3. Architecture

    GitHub Repository
          |
    GitHub Actions CI/CD
          |
    GitHub Container Registry
          |
    Amazon EKS
          |
    EC2 Managed Worker Node
          |
    Traefik Ingress
          |
    React / Nginx Frontend
          |
    Django / Gunicorn Backend
          |
    PostgreSQL
          |
    Amazon EBS

    Observability:
    Prometheus + Grafana + Alertmanager
    PostgreSQL Exporter + Node Exporter
    Kube State Metrics + Loki + Alloy

## 4. Infrastructure Provisioning

Terraform provisions the following infrastructure:

- Custom VPC and public subnets
- Internet gateway and route tables
- EKS cluster and managed node group
- IAM roles and required policies
- EKS Pod Identity Agent
- Amazon EBS CSI driver
- Amazon VPC CNI with NetworkPolicy support

The initial Terraform apply created 20 resources.

Terraform state is stored locally for this temporary deployment.
State files, plans and sensitive variable files are excluded
from version control.

## 5. Application Deployment

The application was deployed using Kubernetes manifests
and pinned container image digests.

Deployment sequence:

1. Configure encrypted EBS storage.
2. Create application namespace and runtime secrets.
3. Deploy PostgreSQL and persistent volumes.
4. Execute Django database migrations.
5. Deploy backend and frontend workloads.
6. Configure Traefik ingress.
7. Seed demonstration data.
8. Verify application health and browser login.

The application was successfully accessed through Kubernetes
port forwarding to the AWS-hosted Traefik service.

## 6. Persistent Storage

| Volume | Capacity |
|---|---|
| PostgreSQL | 5 GiB |
| HRMS media | 2 GiB |
| Prometheus | 5 GiB |
| Grafana | 1 GiB |
| Loki | 5 GiB |

Storage uses encrypted gp3 EBS volumes with dynamic provisioning.

## 7. Observability

The complete Phase 04 observability stack was deployed
on Amazon EKS.

| Component | Purpose |
|---|---|
| Prometheus | Metrics collection |
| Grafana | Visualization |
| Alertmanager | Alert management |
| Loki | Centralized log storage |
| Alloy | Kubernetes log collection |
| PostgreSQL Exporter | Database metrics |
| Node Exporter | Infrastructure metrics |
| Kube State Metrics | Kubernetes object metrics |
| Metrics Server | Resource metrics and HPA |

CPU requests for selected monitoring components were reduced
to accommodate the single worker node.

### Verification Results

- Prometheus targets: 18/18 healthy.
- HRMS alert rules: 8/8 healthy.
- PostgreSQL availability metric: pg_up = 1.
- Frontend and backend logs collected successfully.
- Grafana HRMS dashboard rendered successfully.
- Backend and database availability confirmed.
- No active HRMS alerts during verification.

## 8. Resource Utilization

Observed after observability deployment:

| Resource | Measurement |
|---|---|
| Actual CPU usage | 330m |
| Actual memory usage | 2662 MiB |
| Allocated CPU requests | 1635m |
| Allocated memory requests | 3142 MiB |
| CPU request allocation | 84% |
| Memory request allocation | 44% |

The application and monitoring stack operated together
on a single t3a.large worker.

These measurements represent a point-in-time observation,
not maximum workload capacity.

## 9. Cloud Reliability Testing

### Load Test

| Metric | Result |
|---|---|
| Endpoint | /api/v1/health/ |
| Duration | 120 seconds |
| Concurrency | 30 |
| Completed requests | 3010 |
| Failed requests | 0 |
| Throughput | 25.07 requests/sec |

The benchmark was conducted through Kubernetes port
forwarding and does not represent maximum production
throughput.

### Horizontal Pod Autoscaling

- Minimum replicas: 1
- Maximum replicas: 2
- Target CPU utilization: 50%
- Peak observed CPU utilization: 36%
- HPA resource metrics: operational

Automatic scale-up was not triggered because utilization
remained below the configured threshold.

Successful scale-up had previously been demonstrated
during local Kubernetes testing.

### Backend Recovery

A backend pod was manually deleted.

Kubernetes automatically created a replacement pod,
and application health was restored successfully.

### Database Persistence

PostgreSQL was restarted by deleting its pod.

- Users before restart: 25
- Users after restart: 25
- Persistent volume: Bound
- Data persistence test: Passed

### Metrics Endpoint Protection

Both application-facing metrics paths returned HTTP 404:

- /metrics
- /metrics/

Internal Prometheus scraping remained operational.

## 10. Security

- IAM authentication instead of root CLI credentials.
- Temporary AWS CLI authentication.
- MFA-enabled AWS access.
- Restricted EKS API endpoint access.
- Kubernetes runtime secrets.
- Encrypted EBS storage.
- Kubernetes NetworkPolicies.
- Pinned container image digests.
- Non-root application containers.
- Internal monitoring services.
- No public application load balancer.
- Sensitive Terraform files excluded from Git.

The deployment IAM identity used broad administrative
permissions for the temporary sandbox. A long-running
production environment should use narrower permissions.

## 11. Cost Optimization

The deployment was designed as a temporary cloud
engineering demonstration.

Cost optimization decisions:

- Single EC2 worker.
- No NAT gateway.
- No public load balancer.
- On-demand infrastructure.
- Reduced monitoring CPU requests.
- Planned infrastructure destruction after verification.

## 12. Limitations

This deployment demonstrates production-oriented engineering
practices but is not a highly available production service.

- Single worker node.
- Single PostgreSQL instance.
- Single-replica monitoring components.
- No public DNS or TLS termination.
- Application accessed through port forwarding.
- Cloud HPA scale-up was not demonstrated.
- Local Terraform state.
- No offsite disaster recovery.
- External alert notifications not configured.

## 13. Deployment Evidence

Evidence captured during deployment:

- HRMS administration dashboard.
- Grafana production overview dashboard.
- Prometheus target health.
- Active Amazon EKS cluster.
- Running EC2 worker instance.
- Kubernetes workload and storage verification.
- Load testing and database persistence results.

AWS console verification showed:

- Cluster status: Active.
- Kubernetes version: 1.37.
- Cluster health issues: 0.
- Pods: 25.
- Worker nodes: 1.
- Managed node groups: 1.
- EKS add-ons: 4.
- EC2 status checks: 3/3 passed.

## 14. Infrastructure Cleanup

Status: Successfully completed.

- Kubernetes workloads and monitoring releases removed.
- Persistent EBS volumes deleted.
- EKS cluster and managed worker infrastructure destroyed.
- Terraform state verified empty.
- Project VPC deleted.
- No remaining project EC2 instances, load balancers or NAT gateways detected.
- Local Kubernetes context restored.

AWS billing reconciliation remains subject to reporting delays.

## 15. Project Conclusion

The HRMS project progressed through five engineering phases:

1. Production containerization.
2. Automated CI/CD and security scanning.
3. Kubernetes deployment and reliability engineering.
4. Monitoring, logging and alerting.
5. AWS cloud deployment using Terraform.

The project demonstrates the complete application delivery
lifecycle, from development and containerization to cloud
infrastructure, deployment, observability and operational
verification.


[Documentation index](../README.md) · [Continue to deployment evidence](../15-deployment-evidence/README.md)
