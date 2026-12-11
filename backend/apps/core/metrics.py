"""Application-level Prometheus metrics."""

from prometheus_client import Counter, Gauge, Histogram

HTTP_REQUESTS = Counter(
    "hrms_http_requests_total",
    "Total HTTP requests",
    ["method", "route", "status"],
)

HTTP_DURATION = Histogram(
    "hrms_http_request_duration_seconds",
    "HTTP request duration in seconds",
    ["method", "route"],
    buckets=(
        0.005, 0.01, 0.025, 0.05, 0.1,
        0.25, 0.5, 1, 2.5, 5, 10,
    ),
)

HTTP_IN_PROGRESS = Gauge(
    "hrms_http_requests_in_progress",
    "HTTP requests currently being processed",
    multiprocess_mode="livesum",
)

DB_QUERIES = Counter(
    "hrms_db_queries_total",
    "Total database query executions",
    ["alias", "outcome"],
)

DB_DURATION = Histogram(
    "hrms_db_query_duration_seconds",
    "Database query execution duration",
    ["alias"],
    buckets=(
        0.001, 0.005, 0.01, 0.025, 0.05,
        0.1, 0.25, 0.5, 1, 2.5, 5,
    ),
)
