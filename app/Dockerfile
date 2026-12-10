# syntax=docker/dockerfile:1
#
# One Dockerfile, several "targets" (stages):
#
#   base    -> PHP runtime shared by everything
#   dev     -> local development (code is mounted as a volume)
#   ci      -> code + dev dependencies, used by the pipeline to lint & test
#   prod    -> small production image: code, prod deps, built assets, non-root
#
# Build one with:  docker build --target prod -t my-app .

ARG PHP_VERSION=8.4

############################################################
# base
############################################################
FROM dunglas/frankenphp:1-php${PHP_VERSION} AS base

RUN install-php-extensions pdo_pgsql intl zip opcache pcntl

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

ENV SERVER_NAME=:8000 \
    COMPOSER_ALLOW_SUPERUSER=1

WORKDIR /app
EXPOSE 8000

############################################################
# dev: runs as your WSL user so created files are not root-owned
############################################################
FROM base AS dev

ARG UID=1000
ARG GID=1000

RUN install-php-extensions xdebug \
 && (groupadd -g "${GID}" app || true) \
 && useradd -m -u "${UID}" -g "${GID}" app \
 && chown -R "${UID}:${GID}" /data /config

USER app

############################################################
# vendor: production PHP dependencies only
############################################################
FROM base AS vendor

COPY composer.json composer.lock ./
RUN composer install --no-dev --no-scripts --no-autoloader --prefer-dist --no-interaction

############################################################
# assets: compile CSS/JS with Vite
############################################################
FROM node:24-slim AS assets

WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
RUN npm run build

############################################################
# ci: everything the pipeline needs to lint & test
############################################################
FROM base AS ci

# Copy only composer files first -> this layer is cached until deps change
COPY composer.json composer.lock ./
RUN composer install --no-scripts --no-autoloader --prefer-dist --no-interaction

COPY . .
RUN composer dump-autoload --optimize \
 && cp .env.example .env \
 && php artisan key:generate

############################################################
# prod
############################################################
FROM base AS prod

ENV APP_ENV=production \
    APP_DEBUG=false \
    LOG_CHANNEL=stderr

COPY --chown=www-data:www-data . .
COPY --from=vendor --chown=www-data:www-data /app/vendor ./vendor
COPY --from=assets --chown=www-data:www-data /app/public/build ./public/build

RUN composer dump-autoload --optimize --classmap-authoritative --no-dev \
 && chown -R www-data:www-data /data /config storage bootstrap/cache

COPY docker/entrypoint.sh /usr/local/bin/entrypoint

USER www-data

HEALTHCHECK --interval=10s --timeout=3s --start-period=10s --retries=3 \
  CMD php -r 'exit(@file_get_contents("http://127.0.0.1:8000/up") === false ? 1 : 0);'

ENTRYPOINT ["entrypoint"]
CMD ["frankenphp", "php-server", "--listen", ":8000", "--root", "public/"]
