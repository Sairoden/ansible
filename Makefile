# Local validation for the Palo Alto policy — no firewall required.
# Usage: make <target>   (run `make help` to list targets)

PLAYBOOK := security_policy.yml

.DEFAULT_GOAL := help

.PHONY: help install syntax lint list validate

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  %-10s %s\n", $$1, $$2}'

install: ## Install the collection + Python SDK + linters
	ansible-galaxy collection install -r requirements.yml
	pip install pan-os-python ansible-lint

syntax: ## Syntax-check the playbook (no device, no connection)
	ansible-playbook $(PLAYBOOK) --syntax-check

lint: ## Lint playbook + vars for best practices (no device)
	ansible-lint

list: ## Show the tasks/rules the play would run (no device)
	ansible-playbook $(PLAYBOOK) --list-tasks

validate: syntax lint list ## Run all offline checks
	@echo "All offline checks passed."
