# Thin wrapper around ./dev.sh, for people who prefer `make`.
# Run `make` or `make help` to list every target.

.DEFAULT_GOAL := help
.PHONY: help init url up down stop restart build ps logs shell migrate admin seed backup restore fresh test test-backend test-frontend test-scripts lint lint-backend stan lint-frontend lint-scripts

help: ## Show this help
	@./dev.sh help

init: ## Create .env with generated APP_KEY and DB/Redis passwords
	@./dev.sh init

url: ## Print the dashboard URL and demo credentials
	@./dev.sh url

up: ## Build and start the full stack in the background
	@./dev.sh up

down: ## Stop the stack (keeps the database volume)
	@./dev.sh down

stop: ## Alias for down
	@./dev.sh down

restart: ## Restart the app, queue, scheduler and nginx services
	@./dev.sh restart

build: ## Build all images
	@./dev.sh build

ps: ## Show service status
	@./dev.sh ps

logs: ## Follow logs for one service: make logs S=app
	@./dev.sh logs $(S)

shell: ## Open a shell in the app container
	@./dev.sh shell

migrate: ## Run database migrations
	@./dev.sh migrate

admin: ## Create an administrator, or reset one with --force
	@./dev.sh admin $(ARGS)

backup: ## Take an immediate database dump into ./backups
	@./dev.sh backup

restore: ## Restore a dump into the live database (destructive)
	@./dev.sh restore $(ARGS)

seed: ## Seed the demo dataset (known passwords — local use only)
	@./dev.sh seed

fresh: ## Drop all tables, re-migrate and seed
	@./dev.sh fresh

test: ## Run every test suite
	@./dev.sh test

test-backend: ## Run the backend PHPUnit suite
	@./dev.sh test-backend

test-frontend: ## Run frontend tests, lint and build in a throwaway Node container
	@./dev.sh test-frontend

test-scripts: ## Run the backup/restore integration test against a throwaway MySQL
	@./dev.sh test-scripts

lint: ## Run every linter
	@./dev.sh lint

lint-backend: ## Check backend formatting with Pint
	@./dev.sh lint-backend

stan: ## Run Larastan static analysis
	@./dev.sh stan

lint-frontend: ## Run frontend ESLint
	@./dev.sh lint-frontend

lint-scripts: ## Run shellcheck over dev.sh and the docker scripts
	@./dev.sh lint-scripts
