.PHONY: all ensure-uv hooks install sync verify lint unit test wheel{% if cookiecutter.containerize %} image run start{% endif %} docs
all: install lint test

SHELL := /bin/bash
.SHELLFLAGS := -ec

LATEST = $(shell git describe --tags $(shell git rev-list --tags --max-count=1))
PWD = $(shell pwd)

TRUSTED_PACKAGES := mex-common mex-release
# temporary dir for verification
VERIFY_DIR := .verify_dist

UV_VERSION := 0.13.12
UV_BIN := $(shell command -v uv 2> /dev/null)
CURRENT_UV_VERSION := $(if $(UV_BIN),$(word 2,$(shell uv --version 2> /dev/null)))

ensure-uv:
ifneq ($(CURRENT_UV_VERSION),$(UV_VERSION))
	@echo "Installing uv $(UV_VERSION) (found: $(or $(CURRENT_UV_VERSION),none))..."
	curl -LsSf https://astral.sh/uv/$(UV_VERSION)/install.sh | sh
endif

hooks:
	@# install pre-commit hooks when not in CI
	@ if [ -z "$$CI" ]; then \
		uv run pre-commit install; \
	fi; \

install: verify

sync: ensure-uv hooks
	@# install packages from lock file in local virtual environment
	@ echo installing package; \
	uv sync; \

verify: sync
	@# verify attestations of explicitly listed packages
	@# safety guard: never allow empty or root path
	@if [ -z "$(VERIFY_DIR)" ] || [ "$(VERIFY_DIR)" = "/" ]; then \
		echo "Error: VERIFY_DIR is empty or invalid."; \
		exit 1; \
	fi
	@echo "Verifying PyPI attestations for $(TRUSTED_PACKAGES)"
	@mkdir -p $(VERIFY_DIR)
	@rm -f $(VERIFY_DIR)/*
	@set -e; \
	for pkg in $(TRUSTED_PACKAGES); do \
		echo "-> Checking $$pkg..."; \
		version=$$(uv pip show $$pkg | awk '/^Version:/ {print $$2}'); \
		if [ -z "$$version" ]; then \
			echo "Error: $$pkg is not installed in the current environment."; \
			exit 1; \
		fi; \
		uvx --from pip pip download "$$pkg==$$version" --no-deps --dest $(VERIFY_DIR) --quiet; \
		found=0; \
		for file in $(VERIFY_DIR)/*; do \
			if [ -f "$$file" ]; then \
				found=1; \
				echo "   Verifying $$file"; \
				uvx pypi-attestations verify pypi --repository https://github.com/robert-koch-institut/$$pkg "$$file"; \
			fi; \
		done; \
		if [ $$found -eq 0 ]; then \
			echo "Error: No distribution file found in $(VERIFY_DIR) for $$pkg==$$version."; \
			exit 1; \
		fi; \
		rm -f $(VERIFY_DIR)/*; \
	done
	@rmdir $(VERIFY_DIR)
	@echo "All specified package attestations verified."

lint:
	@# run the linter hooks from pre-commit on all files
	@ echo linting all files; \
	uv run pre-commit run --all-files; \

unit:
	@# run the test suite with all unit tests
	@ echo running unit tests; \
	uv run pytest -m 'not integration'; \

test:
	@# run the unit and integration test suites
	@ echo running all tests; \
	uv run pytest --numprocesses=auto --dist=worksteal; \

wheel:
	@# build the python package
	@ echo building wheel; \
	uv build --wheel; \

{% if cookiecutter.containerize %}image:
	@# build the docker image
	@ echo building docker image mex-{{ cookiecutter.project_name }}:${LATEST}; \
	docker build \
		--tag rki/mex-{{ cookiecutter.project_name }}:${LATEST} \
		--tag rki/mex-{{ cookiecutter.project_name }}:latest .; \

run: image
	@# run the service as a docker container
	@ echo running docker container mex-{{ cookiecutter.project_name }}:${LATEST}; \
	docker run \
		--publish 8080:8080 \
		rki/mex-{{ cookiecutter.project_name }}:${LATEST}; \

start:
	@# start the service using docker compose
	@ echo start mex-{{ cookiecutter.project_name }}:${LATEST} with compose; \
	docker compose up --build --remove-orphans; \

{% endif %}docs:
	@# use sphinx to auto-generate html docs from code
	@ echo generating docs; \
	uv run sphinx-apidoc -f -o docs/source mex; \
	uv run sphinx-build -aE -b dirhtml docs docs/dist; \
