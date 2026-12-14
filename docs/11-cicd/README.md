# 11 · CI/CD

[← Previous: Limitations](../10-limitations/README.md) · [Documentation index](../README.md) · [Back to repository README](../../README.md)

HRMS uses GitHub Actions to validate application changes and publish tested,
security-scanned container images to GitHub Container Registry (GHCR).
Continuous integration and artifact publishing are implemented; continuous
deployment is planned.

## Architecture

```mermaid
flowchart TD
    A[GitHub Actions] --> B[SQLite tests]
    A --> C[PostgreSQL tests]
    A --> D[Frontend checks]
    A --> E[Gitleaks]
    A --> F[Dependency audits]
    B --> G[Docker Buildx]
    A --> L[Kustomize validation]
    L --> G
    C --> G
    D --> G
    E --> G
    F --> G
    G --> H[Trivy security gates]
    H --> I{Successful main push?}
    I -->|Yes| J[GHCR backend and frontend]
    I -->|No| K[Validation only or failed run]
```

The six prerequisite jobs run in parallel. The Docker job starts only after
all six succeed. Images are loaded locally, scanned and pushed without rebuilding.

## Workflow

Source: [ci.yml](../../.github/workflows/ci.yml).

| Trigger | Validate | Publish on success |
|---|---|---|
| Push to main | Yes | Yes |
| Pull request targeting main | Yes | No |
| Manual dispatch | Yes | No |

| Job | Checks |
|---|---|
| `backend-tests` | Python 3.12, Django checks, collectstatic, SQLite pytest |
| `backend-postgres-tests` | PostgreSQL 16 service, connection check, Django checks and pytest |
| `frontend-checks` | Node.js 22, npm ci, typecheck, Vite build |
| `secret-scan` | Gitleaks with Git history available |
| `dependency-scan` | pip-audit and npm audit |
| `kubernetes-validation` | Kustomize rendering and manifest validation |
| `docker-build` | Buildx, Trivy, conditional GHCR publishing |

See [Testing](../08-testing/README.md) for application validation details.

## Container builds

- [Backend Dockerfile](../../backend/Dockerfile): Python 3.12 slim, OS updates,
  Gunicorn, non-root UID/GID 10001, internal port 8000.
- [Frontend Dockerfile](../../frontend/Dockerfile.prod): Node.js 22 build stage,
  minimal Alpine 3.23 runtime with native Nginx, static assets and API proxy.
- Separate GitHub Actions Buildx cache scopes for each component.
- `pull: true` checks base images; `load: true` loads the build into Docker;
  `push: false` prevents publishing before scanning.

## Security policy

| Scanner | Enforcement |
|---|---|
| Gitleaks | Block detected secrets |
| pip-audit | Block known runtime Python dependency vulnerabilities |
| npm audit | Block high and critical dependency findings |
| Trivy | Enforce container policies below |

| Container finding | Backend | Frontend |
|---|---|---|
| HIGH, fix available | Block | Block |
| HIGH, no fix available | Report | Block |
| CRITICAL, any fix status | Block | Block |

The backend has three Trivy steps: a non-blocking HIGH/CRITICAL report,
a fixable HIGH/CRITICAL gate, and a separate CRITICAL gate regardless of fix
availability. The frontend uses a strict HIGH/CRITICAL gate. The Trivy action
is pinned to a commit SHA; this does not pin all transitive dependencies.

Unfixed backend HIGH findings are residual risks, not evidence of safety.
Scan results change with advisory databases. Cached OS upgrade layers may
require refresh to pick up newly available patches.

## Registry authentication

The workflow defaults to `contents: read`. The Docker job additionally receives
`packages: write` and disables persisted checkout credentials. It authenticates
to GHCR with the built-in `GITHUB_TOKEN` via standard input, then logs out.
No personal access token is required for CI publishing.

## Container registry

| Component | Image |
|---|---|
| Backend | `ghcr.io/mysticbaghel/hrms-backend` |
| Frontend | `ghcr.io/mysticbaghel/hrms-frontend` |

Each successful main push publishes `latest` and `sha-<full-commit-sha>` tags.
The SHA tag provides source traceability but remains mutable. For immutable
release references use registry manifest digests.

Anonymous pulls have been verified for both images.

```bash
docker pull ghcr.io/mysticbaghel/hrms-backend:latest
docker pull ghcr.io/mysticbaghel/hrms-frontend:latest
```

To pull matching images for a commit with a successful publishing run:

```bash
TAG="sha-$(git rev-parse HEAD)"
docker pull "ghcr.io/mysticbaghel/hrms-backend:$TAG"
docker pull "ghcr.io/mysticbaghel/hrms-frontend:$TAG"
```

Inspect a pulled image's registry digest:

```bash
docker image inspect "ghcr.io/mysticbaghel/hrms-backend:$TAG" \
  --format '{{json .RepoDigests}}'
```

Pulling images does not start HRMS. Database, environment variables, networking
and storage are required; see [Operations](../09-operations/README.md).

## Concurrency and releases

```yaml
concurrency:
  group: hrms-ci-${{ github.event_name }}-${{ github.ref }}
  cancel-in-progress: true
```

Superseded runs can be cancelled to reduce redundant work and publishing races.
Publishing two images is not atomic. A failed or cancelled run may leave a
partial release; use matching verified commit tags or digests for deployment.

## Verification and remaining work

CI jobs, image publishing, matching manifests and anonymous pulls have passed.
The concurrency configuration passed CI, but cancellation under overlapping
runs has not been stress-tested. No cloud infrastructure has been provisioned
by this pipeline.

Remaining work includes runtime smoke tests, automated browser tests, scheduled
rescanning, PostgreSQL image scanning, narrower publishing permissions, action
runtime updates, SBOMs and signing. Local Kubernetes deployment is implemented. Terraform-managed AWS deployment was demonstrated separately from CI; GitOps and automated continuous deployment remain planned. See [Limitations](../10-limitations/README.md).

---

[← Previous: Limitations](../10-limitations/README.md) · [Documentation index](../README.md) · [Back to repository README](../../README.md)

## Kubernetes validation

CI checks Kustomize rendering, workload security and immutable release consistency before Docker builds.

See [Kubernetes deployment](../12-kubernetes/README.md).


[Documentation index](../README.md) · [Continue to kubernetes](../12-kubernetes/README.md)
