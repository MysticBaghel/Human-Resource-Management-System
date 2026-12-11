import re
import sys
from pathlib import Path

import yaml

path = Path(sys.argv[1])
resources = list(yaml.safe_load_all(path.read_text()))

# Migration Job is managed separately from Kustomize.
resources.extend(
    yaml.safe_load_all(
        Path("k8s/backend/migration-job.yaml").read_text()
    )
)

images = {}
seen = set()

for resource in resources:
    if not resource:
        continue

    kind = resource["kind"]
    name = resource["metadata"]["name"]
    namespace = resource["metadata"].get("namespace", "")

    identity = (kind, namespace, name)
    assert identity not in seen, f"Duplicate resource: {identity}"
    seen.add(identity)

    assert kind != "Secret", f"Secret manifest found: {name}"

    if kind not in ("Deployment", "StatefulSet", "Job"):
        continue

    pod = resource["spec"]["template"]["spec"]

    assert pod.get("automountServiceAccountToken") is False
    assert pod["securityContext"]["runAsNonRoot"] is True

    for container in pod["containers"]:
        image = container["image"]

        assert re.search(r"@sha256:[a-f0-9]{64}$", image), (
            f"Unpinned image: {image}"
        )

        security = container["securityContext"]

        assert security["allowPrivilegeEscalation"] is False
        assert "ALL" in security["capabilities"]["drop"]

        images[name] = image
        print(f"PASS: {kind}/{name}")

assert images["backend"] == images["hrms-migrate"], (
    "Backend and migration Job images must match"
)

print(f"Validated {len(seen)} Kubernetes resources.")
print("ALL CHECKS PASSED")


release = yaml.safe_load(
    Path("k8s/release.yaml").read_text()
)

for service in ("backend", "frontend", "postgres"):
    assert images[service] == release["images"][service], (
        f"Release image mismatch: {service}"
    )
    print(f"RELEASE MATCH: {service}")

print("RELEASE CONSISTENCY PASSED")
