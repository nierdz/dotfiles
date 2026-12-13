SHELL := /usr/bin/env bash
.SHELLFLAGS := -eu -o pipefail -c
.DEFAULT_GOAL := help

# uv's standalone installer uses ~/.local/bin, Homebrew uses /opt/homebrew (Apple Silicon)
export PATH := $(HOME)/.local/bin:/opt/homebrew/bin:$(PATH)

UNAME_S := $(shell uname -s)
TAGS ?= all
PLAYBOOK := uv run ansible-playbook --diff --tags $(TAGS) playbook.yml

help: ## Print this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| awk 'BEGIN { FS = ":.*?## " }; { printf "\033[36m%-12s\033[0m %s\n", $$1, $$2 }'

sudoers: ## Allow passwordless sudo for the current user (asks the password once)
	@tmp=$$(mktemp) && trap 'rm -f "$$tmp"' EXIT \
		&& echo "$(USER) ALL=(ALL) NOPASSWD: ALL" > "$$tmp" \
		&& sudo visudo -cf "$$tmp" \
		&& sudo install -m 0440 -o root -g 0 "$$tmp" /etc/sudoers.d/$(USER)

homebrew: ## Install Homebrew (macOS)
ifeq ($(UNAME_S),Darwin)
	command -v brew >/dev/null || NONINTERACTIVE=1 /bin/bash -c "$$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
else
	@echo "Homebrew is only used on macOS"
endif

bootstrap: sudoers homebrew ## Install prerequisites (sudoers, Homebrew or apt packages, uv)
ifeq ($(UNAME_S),Darwin)
	brew install uv
else
	sudo apt-get update
	sudo apt-get install -y curl git python3-apt
	command -v uv >/dev/null || curl -LsSf https://astral.sh/uv/install.sh | sh
endif

venv: ## Create or update the Python virtualenv
	uv sync

hooks: venv ## Install pre-commit hooks
	uv run pre-commit install

run: venv ## Apply the playbook (TAGS=... to limit)
	$(PLAYBOOK)

lint: venv ## Run all linters
	uv run pre-commit run --all-files

install: bootstrap hooks run ## Bootstrap and apply everything

.PHONY: help sudoers homebrew bootstrap venv hooks run lint install
