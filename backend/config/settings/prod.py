"""Production settings."""

from .base import *  # noqa: F403
from .base import env

DEBUG = False

if SECRET_KEY.startswith("unsafe-dev-key"):  # noqa: F405
    raise RuntimeError("DJANGO_SECRET_KEY must be set in production.")

ALLOWED_HOSTS = env("DJANGO_ALLOWED_HOSTS")

# Allow Prometheus to scrape this Kubernetes Pod directly.
POD_IP = env("POD_IP", default="")
if POD_IP and POD_IP not in ALLOWED_HOSTS:
    ALLOWED_HOSTS.append(POD_IP)

# CORS: allow the deployed React frontend.
# Same-origin frontend and API behind Nginx.
CORS_ALLOWED_ORIGINS = env("CORS_ALLOWED_ORIGINS", default=[])
CORS_ALLOW_CREDENTIALS = True

SESSION_COOKIE_SECURE = env.bool("DJANGO_SECURE_COOKIES", default=True)
CSRF_COOKIE_SECURE = env.bool("DJANGO_SECURE_COOKIES", default=True)

SESSION_COOKIE_SAMESITE = "Lax"
CSRF_COOKIE_SAMESITE = "Lax"
CSRF_COOKIE_HTTPONLY = False

# HTTPS termination at the reverse proxy.
SECURE_PROXY_SSL_HEADER = ("HTTP_X_FORWARDED_PROTO", "https")

SECURE_CONTENT_TYPE_NOSNIFF = True
SECURE_REFERRER_POLICY = "same-origin"
X_FRAME_OPTIONS = "DENY"

INVOICE_EMAIL_FALLBACK = False

# Isolate production authentication cookies.
SESSION_COOKIE_NAME = "hrms_prod_sessionid"
CSRF_COOKIE_NAME = "hrms_prod_csrftoken"