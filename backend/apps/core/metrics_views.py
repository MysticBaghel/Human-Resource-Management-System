"""Internal Prometheus metrics endpoint."""

import os

from django.http import HttpResponse
from django.views.decorators.http import require_GET

from prometheus_client import (
    CONTENT_TYPE_LATEST,
    CollectorRegistry,
    generate_latest,
    multiprocess,
)


@require_GET
def prometheus_metrics(request):
    if os.environ.get("PROMETHEUS_MULTIPROC_DIR"):
        registry = CollectorRegistry()
        multiprocess.MultiProcessCollector(registry)
        data = generate_latest(registry)
    else:
        data = generate_latest()

    return HttpResponse(
        data,
        content_type=CONTENT_TYPE_LATEST,
    )
