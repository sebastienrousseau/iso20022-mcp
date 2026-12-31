# SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT

.PHONY: help install dev test lint format type-check security verify-versions clean check demo man man-check install-man uninstall-man

PYTHON ?= python3
VENV ?= .venv
PYTEST ?= $(if $(wildcard $(VENV)/bin/pytest),$(VENV)/bin/pytest,pytest)
RUFF ?= $(if $(wildcard $(VENV)/bin/ruff),$(VENV)/bin/ruff,ruff)
BLACK ?= $(if $(wildcard $(VENV)/bin/black),$(VENV)/bin/black,black)
MYPY ?= $(if $(wildcard $(VENV)/bin/mypy),$(VENV)/bin/mypy,mypy)
MAN_PYTHON ?= $(if $(wildcard $(VENV)/bin/python),$(VENV)/bin/python,$(PYTHON))
VHS ?= $(shell which vhs 2>/dev/null || echo /opt/homebrew/bin/vhs)

demo: ## Generate terminal demo animation gif using vhs
	$(VHS) .github/demo.tape


help: ## Show this help message
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

install: ## Install production dependencies
	pip install -e .

dev: ## Install all dependencies (including dev)
	pip install -e . pytest pytest-cov ruff black mypy bandit argparse-manpage

test: ## Run unit tests with the 100% line+branch coverage gate
	$(PYTEST) tests/ \
		--cov=iso20022_mcp --cov-branch \
		--cov-report=term-missing --cov-fail-under=100 -v

lint: ## Run linters (ruff + black check)
	$(RUFF) check iso20022_mcp/ tests/
	$(BLACK) --check iso20022_mcp/ tests/

format: ## Auto-format code (ruff fix + black)
	$(RUFF) check --fix iso20022_mcp/ tests/
	$(BLACK) iso20022_mcp/ tests/

type-check: ## Run mypy type checking
	$(MYPY) iso20022_mcp/

security: ## Run security scan (bandit)
	bandit -r iso20022_mcp/ -c pyproject.toml 2>/dev/null || bandit -r iso20022_mcp/ -ll 2>/dev/null || true

verify-versions: ## Verify version consistency across all project manifests
	$(PYTHON) scripts/verify_versions.py

# The manual page: the options come from the argument parser, the rest from
# man/iso20022-mcp.include. Nobody edits the page itself.
PROG := iso20022-mcp
VERSION := $(shell sed -n 's/^version = "\(.*\)"/\1/p' pyproject.toml)
BUILD ?= build
MANPAGE := $(BUILD)/man/$(PROG).1
PREFIX ?= /usr/local
MANDIR ?= $(PREFIX)/share/man/man1

man: ## Build the manual page from the argument parser
	@mkdir -p $(dir $(MANPAGE))
	$(MAN_PYTHON) -c 'from argparse_manpage.cli import main; main()' \
		--module iso20022_mcp.server --function build_parser \
		--prog $(PROG) --project-name $(PROG) --version $(VERSION) \
		--description "MCP gateway for ISO 20022 payment messages" \
		--manual-title "$(PROG) manual" --author "Sebastien Rousseau" \
		--url https://github.com/sebastienrousseau/$(PROG) \
		--include man/$(PROG).include --output $(MANPAGE)

man-check: man ## Fail when man has anything to say about the page
	@out=$$(man --warnings -E UTF-8 -l -Tutf8 -Z $(MANPAGE) 2>&1 >/dev/null) \
		&& test -z "$$out" || { echo "$$out" >&2; exit 1; }

install-man: man ## Install the manual page under DESTDIR/PREFIX
	install -d $(DESTDIR)$(MANDIR)
	install -m 644 $(MANPAGE) $(DESTDIR)$(MANDIR)/$(PROG).1

uninstall-man: ## Remove the manual page from DESTDIR/PREFIX
	rm -f $(DESTDIR)$(MANDIR)/$(PROG).1

clean: ## Remove build artifacts and caches
	rm -rf build/ dist/ *.egg-info .eggs/
	rm -rf .pytest_cache/ .mypy_cache/ .ruff_cache/ htmlcov/
	rm -rf coverage.xml .coverage
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name '*.pyc' -delete 2>/dev/null || true

check: lint type-check test verify-versions man-check ## Run all verification gates
