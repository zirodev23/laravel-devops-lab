# Shortcuts for daily work. Run `make` to list them.
export HOST_UID := $(shell id -u)
export HOST_GID := $(shell id -g)

RUN  = docker compose exec app
CI_IMAGE = app-ci:local

.DEFAULT_GOAL := help
.PHONY: help setup up down restart logs shell migrate fresh test lint fix stan ci prod-build

help: ## Show this help
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'

setup: ## First run: build, install deps, create .env, migrate
	@test -f .env || cp .env.example .env
	docker compose up -d --build --wait app db
	$(RUN) composer install
	$(RUN) php artisan key:generate --no-interaction
	$(RUN) php artisan migrate --no-interaction
	docker compose up -d
	@echo "\n  App:     http://localhost:8000\n  Mailpit: http://localhost:8025\n"

up: ## Start the dev stack
	docker compose up -d

down: ## Stop the dev stack
	docker compose down

restart: down up ## Restart the dev stack

logs: ## Follow logs of all containers
	docker compose logs -f

shell: ## Open a shell inside the app container
	$(RUN) bash

migrate: ## Run database migrations
	$(RUN) php artisan migrate

fresh: ## Drop all tables, migrate and seed
	$(RUN) php artisan migrate:fresh --seed

test: ## Run the test suite
	$(RUN) php artisan test

lint: ## Check code style (Pint)
	$(RUN) vendor/bin/pint --test

fix: ## Fix code style (Pint)
	$(RUN) vendor/bin/pint

stan: ## Static analysis (Larastan)
	$(RUN) vendor/bin/phpstan analyse --memory-limit=1G

ci: ## Run the same checks as the pipeline, in the CI image
	docker build --target ci -t $(CI_IMAGE) .
	docker run --rm $(CI_IMAGE) vendor/bin/pint --test
	docker run --rm $(CI_IMAGE) vendor/bin/phpstan analyse --no-progress --memory-limit=1G
	docker run --rm $(CI_IMAGE) php artisan test

prod-build: ## Build the production image locally
	docker build --target prod -t laravel-app:local .
