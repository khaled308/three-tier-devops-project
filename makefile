COMPOSE_FILE ?= deploy/compose/docker-compose.yml
COMPOSE      := docker compose --env-file .env -f $(COMPOSE_FILE)

.DEFAULT_GOAL := help
.PHONY: help config up down restart logs ps clean

help:           
	@grep -E '^[a-z_-]+:.*##' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "%-10s %s\n", $$1, $$2}'

config:         ## Validate the compose file and variables
	$(COMPOSE) config

up:             ## Build and start everything
	$(COMPOSE) up --build -d

down:           ## Stop containers (data is kept)
	$(COMPOSE) down

restart: down up   ## Restart the stack

logs:           ## Follow logs (make logs s=backend for one service)
	$(COMPOSE) logs -f $(s)

ps:             ## Show running services
	$(COMPOSE) ps

clean:          ## Stop and DELETE volumes (wipes the database)
	$(COMPOSE) down -v

NS      := dev
K8S_DIR := deploy/k8s

.PHONY: k8s-namespace k8s-secret k8s-up k8s-down

k8s-namespace:   ## Create the namespace from the file
	kubectl apply -f $(K8S_DIR)/manifests/namespace.yaml

k8s-secret: k8s-namespace   ## Create/update the secret from .env
	kubectl create secret generic secret --namespace=$(NS) --from-env-file=.env \
		--dry-run=client -o yaml | kubectl apply -f -

k8s-initsql: k8s-namespace
	kubectl create configmap init-sql --namespace=$(NS) --from-file=db/init.sql \
		--dry-run=client -o yaml | kubectl apply -f -

k8s-up: k8s-secret   ## Namespace, then secret, then everything else
	kubectl apply -n $(NS) -f $(K8S_DIR)/manifests/

k8s-down:   ## Delete everything in the namespace
	kubectl delete namespace $(NS)

k8s-images:   ## Build images and load them into the cluster
	docker build -t backend:dev ./backend
	docker build -t frontend:dev ./frontend
	kind load docker-image backend:dev frontend:dev