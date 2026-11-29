COMPOSE := docker compose
PROD := docker compose -f compose.yaml -f compose.prod.yaml --profile production

.PHONY: help up down build prod prod-down prod-build status logs backup verify-backup seed

help:
	@echo "Available commands:"
	@echo "  make up             Start development"
	@echo "  make down           Stop development"
	@echo "  make build          Build development images"
	@echo "  make prod           Start production"
	@echo "  make prod-down      Stop production"
	@echo "  make prod-build     Build production images"
	@echo "  make status         Show container status"
	@echo "  make logs           Follow production logs"
	@echo "  make backup         Create database backup"
	@echo "  make verify-backup  Test database recovery"
	@echo "  make seed           Populate demo data"

up:
	$(COMPOSE) up -d --wait

down:
	$(COMPOSE) down

build:
	$(COMPOSE) build

prod:
	$(PROD) up -d --wait frontend-prod

prod-down:
	$(PROD) down

prod-build:
	$(PROD) build backend frontend-prod

status:
	$(PROD) ps

logs:
	$(PROD) logs -f

backup:
	./scripts/backup.sh

verify-backup:
	./scripts/verify-backup.sh $(BACKUP)

seed:
	$(PROD) exec -T backend python manage.py seed_demo
.PHONY: restore

restore:
	./scripts/restore.sh "$(BACKUP)"