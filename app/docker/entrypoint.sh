#!/bin/sh
# Production entrypoint. Runs every time the container starts.
set -e

# Cache config/routes/views. This must happen at runtime (not build time)
# because the real environment variables (APP_KEY, DB_PASSWORD...) only
# exist when the container runs.
php artisan optimize

exec "$@"
