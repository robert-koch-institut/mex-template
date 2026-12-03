.PHONY: all ensure-uv hooks install lint
all: install lint

SHELL := /bin/bash
.SHELLFLAGS := -ec

UV := $(shell command -v uv 2> /devv/null)

ensure-uv:
ifndef UV
	# install uv if not installed yet
	@echo "uv not found. Installing..."
	curl -LsSf https://astral.sh/uv/install.sh | sh
endif

hooks:
	# install pre-commit hooks when not in CI
	@ if [ -z "$$CI" ]; then \
		uv run pre-commit install; \
	fi; \

install: ensure-uv hooks
	# install packages from lock file in local virtual environment
	@ echo installing package; \
	uv sync; \

lint:
	# run the lint hooks from pre-commit on all files
	@ echo linting all files; \
	uv run pre-commit run --all-files; \
