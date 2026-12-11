"""Tests for HRMS Prometheus instrumentation."""

from django.db import connection
from django.http import HttpResponse
from django.test import RequestFactory, SimpleTestCase, TestCase

from .metrics import (
    HTTP_REQUESTS,
    HTTP_DURATION,
    HTTP_IN_PROGRESS,
    DB_QUERIES,
    DB_DURATION,
)
from .metrics_middleware import (
    PrometheusMetricsMiddleware,
    measure_query,
)


class HTTPMetricsTests(SimpleTestCase):

    def setUp(self):
        self.factory = RequestFactory()

    def test_request_counter(self):
        metric = HTTP_REQUESTS.labels(
            method="GET",
            route="unmatched",
            status="200",
        )

        before = metric._value.get()

        middleware = PrometheusMetricsMiddleware(
            lambda request: HttpResponse("OK")
        )
        middleware(self.factory.get("/test/"))

        self.assertEqual(metric._value.get(), before + 1)

    def test_request_duration(self):
        metric = HTTP_DURATION.labels(
            method="GET",
            route="unmatched",
        )

        before = metric._sum.get()

        middleware = PrometheusMetricsMiddleware(
            lambda request: HttpResponse("OK")
        )
        middleware(self.factory.get("/test/"))

        self.assertGreater(metric._sum.get(), before)

    def test_in_progress_gauge(self):
        before = HTTP_IN_PROGRESS._value.get()

        def handler(request):
            self.assertEqual(
                HTTP_IN_PROGRESS._value.get(),
                before + 1,
            )
            return HttpResponse("OK")

        middleware = PrometheusMetricsMiddleware(handler)
        middleware(self.factory.get("/test/"))

        self.assertEqual(
            HTTP_IN_PROGRESS._value.get(),
            before,
        )

    def test_excluded_endpoints(self):
        metric = HTTP_REQUESTS.labels(
            method="GET",
            route="unmatched",
            status="200",
        )
        before = metric._value.get()

        middleware = PrometheusMetricsMiddleware(
            lambda request: HttpResponse("OK")
        )

        for path in ("/metrics/", "/api/v1/health/"):
            middleware(self.factory.get(path))

        self.assertEqual(metric._value.get(), before)

    def test_metrics_endpoint(self):
        response = self.client.get("/metrics/")

        self.assertEqual(response.status_code, 200)
        self.assertIn(
            "text/plain",
            response["Content-Type"],
        )
        self.assertContains(
            response,
            "hrms_http_requests_total",
        )


class DatabaseMetricsTests(TestCase):

    def test_database_query_metrics(self):
        counter = DB_QUERIES.labels(
            alias="default",
            outcome="success",
        )
        histogram = DB_DURATION.labels(alias="default")

        count_before = counter._value.get()
        duration_before = histogram._sum.get()

        with connection.execute_wrapper(measure_query):
            with connection.cursor() as cursor:
                cursor.execute("SELECT 1")
                self.assertEqual(cursor.fetchone()[0], 1)

        self.assertEqual(
            counter._value.get(),
            count_before + 1,
        )
        self.assertGreater(
            histogram._sum.get(),
            duration_before,
        )
