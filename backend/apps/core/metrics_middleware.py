"""Collect HTTP and database metrics for Django requests."""

from contextlib import ExitStack
from time import perf_counter

from django.db import connections

from .metrics import (
    DB_DURATION,
    DB_QUERIES,
    HTTP_DURATION,
    HTTP_IN_PROGRESS,
    HTTP_REQUESTS,
)


def measure_query(execute, sql, params, many, context):
    start = perf_counter()
    alias = context["connection"].alias
    outcome = "success"

    try:
        return execute(sql, params, many, context)
    except Exception:
        outcome = "error"
        raise
    finally:
        DB_QUERIES.labels(
            alias=alias,
            outcome=outcome,
        ).inc()

        DB_DURATION.labels(alias=alias).observe(
            perf_counter() - start
        )


class PrometheusMetricsMiddleware:
    """Measure requests without recording sensitive data."""

    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        if request.path_info in (
            "/metrics/",
            "/api/v1/health/",
        ):
            return self.get_response(request)

        start = perf_counter()
        status = "500"

        method = request.method
        if method not in (
            "GET", "POST", "PUT", "PATCH",
            "DELETE", "HEAD", "OPTIONS",
        ):
            method = "OTHER"

        HTTP_IN_PROGRESS.inc()

        try:
            with ExitStack() as stack:
                for connection in connections.all():
                    stack.enter_context(
                        connection.execute_wrapper(measure_query)
                    )

                response = self.get_response(request)

            status = str(response.status_code)
            return response

        finally:
            match = getattr(request, "resolver_match", None)
            route = (
                match.route
                if match and match.route
                else "unmatched"
            )

            HTTP_REQUESTS.labels(
                method=method,
                route=route,
                status=status,
            ).inc()

            HTTP_DURATION.labels(
                method=method,
                route=route,
            ).observe(perf_counter() - start)

            HTTP_IN_PROGRESS.dec()
