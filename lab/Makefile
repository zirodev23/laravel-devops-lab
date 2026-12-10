.DEFAULT_GOAL := help
.PHONY: help setup up down status logs vps reset

help: ## Show this help
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  \033[36m%-8s\033[0m %s\n", $$1, $$2}'

setup: ## First-time setup: start lab, create user/repo, push app
	./bin/setup.sh

up: ## Start the lab
	docker compose up -d

down: ## Stop the lab (data is kept)
	docker compose down

status: ## Show lab containers
	docker compose ps

logs: ## Follow lab logs (e.g. make logs s=runner)
	docker compose logs -f $(s)

vps: ## SSH into the fake VPS as "deploy"
	ssh -i .secrets/deploy_key -p 2222 -o StrictHostKeyChecking=accept-new deploy@localhost

reset: ## Delete everything and start over
	./bin/reset.sh
