# Project root
ROOT_DIR := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))

# Automatically match container user permissions to the host user
export LOCAL_UID := $(shell id -u)
export LOCAL_GID := $(shell id -g)

# Environment files
ENV_FILES = --env-file "$(ROOT_DIR)/.env" \
	$(if $(wildcard $(ROOT_DIR)/.env.local),--env-file "$(ROOT_DIR)/.env.local")

# Docker Compose project name
PROJECT_NAME = $(shell grep -h '^COMPOSE_PROJECT_NAME=' \
	"$(ROOT_DIR)/.env" "$(ROOT_DIR)/.env.local" 2>/dev/null \
	| tail -1 | cut -d '=' -f2- | tr -d '\r')

# Docker Compose configuration
COMPOSE = docker compose \
	--project-directory "$(ROOT_DIR)" \
	-p "$(PROJECT_NAME)" \
	$(ENV_FILES) \
	-f "$(ROOT_DIR)/docker/docker-compose.yml"

.DEFAULT_GOAL := help

.PHONY: help build up down start stop restart logs ps shell claude claude-continue claude-resume pull config

## Display available commands
help:
	@echo ""
	@echo "Project: $(PROJECT_NAME)"
	@echo ""
	@echo "Available commands:"
	@echo ""
	@grep -E '^## ' $(MAKEFILE_LIST) | sed 's/^## /  /'
	@echo ""

## Build all images
build:
	$(COMPOSE) build

## Build and start all containers in detached mode
up:
	$(COMPOSE) up -d --build

## Stop and remove containers and networks
down:
	$(COMPOSE) down

## Start existing stopped containers
start:
	$(COMPOSE) start

## Stop running containers without removing them
stop:
	$(COMPOSE) stop

## Restart containers
restart:
	$(COMPOSE) restart

## Follow container logs
logs:
	$(COMPOSE) logs -f --tail=100

## Show running containers
ps:
	$(COMPOSE) ps

## Open a shell inside Claude container
shell:
	$(COMPOSE) exec claude bash

## Start Claude Code interactive session
claude:
	$(COMPOSE) exec claude claude

## Continue the most recent Claude Code session
claude-continue:
	$(COMPOSE) exec claude claude --continue

## Pick a previous Claude Code session to resume
claude-resume:
	$(COMPOSE) exec claude claude --resume

## Pull latest images
pull:
	$(COMPOSE) pull

## Validate Compose configuration
config:
	$(COMPOSE) config -q
	@echo "Docker Compose configuration is valid."