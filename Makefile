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

# Kubernetes production environment
KUBE := kubectl --context=hrms-prod -n hrms-prod

.PHONY: k8s-start k8s-stop k8s-status k8s-health k8s-logs k8s-validate k8s-diff k8s-backup

k8s-start:
	minikube start -p hrms-prod

k8s-stop:
	minikube stop -p hrms-prod

k8s-status:
	$(KUBE) get deployments,statefulsets,pods,svc,ingress,hpa,pvc

k8s-health:
	curl -fsS http://hrms.test:30080/api/v1/health/
	@echo

k8s-logs:
	$(KUBE) logs -f deployment/backend --all-pods=true

k8s-validate:
	kubectl kustomize k8s/ > /tmp/hrms-manifests.yaml
	python3 scripts/validate-k8s.py /tmp/hrms-manifests.yaml
	$(KUBE) apply -k k8s/ --dry-run=server

k8s-diff:
	$(KUBE) diff -k k8s/

k8s-backup:
	./scripts/k8s-backup.sh

# Phase 04 observability
MON := kubectl --context=hrms-prod -n monitoring

.PHONY: monitoring-install monitoring-status monitoring-verify monitoring-grafana monitoring-prometheus monitoring-alertmanager

monitoring-install:
	./scripts/monitoring-install.sh

monitoring-status:
	$(MON) get pods,svc,pvc
	$(MON) top pods

monitoring-verify:
	./scripts/monitoring-verify.sh

monitoring-grafana:
	$(MON) port-forward svc/monitoring-grafana 3000:80

monitoring-prometheus:
	$(MON) port-forward svc/monitoring-kube-prometheus-prometheus 9090:9090

monitoring-alertmanager:
	$(MON) port-forward svc/monitoring-kube-prometheus-alertmanager 9093:9093
