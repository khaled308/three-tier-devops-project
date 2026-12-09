COMPOSE_FILE ?= deploy/compose/docker-compose.yml
COMPOSE      := docker compose --env-file .env -f $(COMPOSE_FILE)

.DEFAULT_GOAL := help
.PHONY: help config up down restart logs ps clean

help:           ## Show this help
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