# syntax=docker/dockerfile:1@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183

FROM python:{{ cookiecutter.python_version_max }} AS builder

COPY --from=ghcr.io/astral-sh/uv:0.13.12 /uv /uvx /bin/

WORKDIR /build

# Compile bytecode for faster startup and ensure uv copies wheels instead of hardlinking across layers
ENV UV_COMPILE_BYTECODE=1
ENV UV_LINK_MODE=copy
ENV UV_PYTHON_DOWNLOADS=0
ENV UV_PROJECT_ENVIRONMENT=/app/.venv

ARG TRUSTED_PACKAGES="mex-common"

RUN --mount=type=cache,target=/root/.cache/uv \
    --mount=type=bind,source=uv.lock,target=uv.lock \
    --mount=type=bind,source=pyproject.toml,target=pyproject.toml \
    uv sync --locked --no-install-project --no-dev

# Verify PyPI attestations for trusted packages
RUN --mount=type=cache,target=/root/.cache/uv \
    set -eu; \
    tmp_dir="$(mktemp -d)"; \
    trap 'rm -rf "$tmp_dir"' EXIT; \
    for pkg in $TRUSTED_PACKAGES; do \
        echo "-> Checking $pkg..."; \
        version="$(uv pip show --python "$UV_PROJECT_ENVIRONMENT/bin/python" "$pkg" | awk '/^Version:/ {print $2}')"; \
        if [ -z "$version" ]; then \
            echo "Error: $pkg is not installed in $UV_PROJECT_ENVIRONMENT."; \
            exit 1; \
        fi; \
        uvx --from pip pip download "$pkg==$version" --no-deps --dest "$tmp_dir" --quiet; \
        found=0; \
        for file in "$tmp_dir"/*; do \
            if [ -f "$file" ]; then \
                found=1; \
                echo "   Verifying $file"; \
                uvx pypi-attestations verify pypi --repository "https://github.com/robert-koch-institut/$pkg" "$file"; \
            fi; \
        done; \
        if [ "$found" -eq 0 ]; then \
            echo "Error: No distribution file found for $pkg==$version."; \
            exit 1; \
        fi; \
        rm -f -- "$tmp_dir"/*; \
    done; \
    echo "All specified package attestations verified."

COPY . .
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --locked --no-editable --no-dev

FROM python:{{ cookiecutter.python_version_max }}-slim

LABEL org.opencontainers.image.authors="mex@rki.de"
LABEL org.opencontainers.image.description="{{ cookiecutter.short_summary }}"
LABEL org.opencontainers.image.licenses="MIT"
LABEL org.opencontainers.image.url="https://github.com/robert-koch-institut/mex-{{ cookiecutter.project_name }}"
LABEL org.opencontainers.image.vendor="robert-koch-institut"

ENV PYTHONUNBUFFERED=1
ENV PYTHONOPTIMIZE=1

WORKDIR /app

COPY --from=builder --chown=10001:10001 /app/.venv /app/.venv
ENV PATH="/app/.venv/bin:$PATH"

USER 10001

EXPOSE 8080

ENTRYPOINT [ "{{ cookiecutter.project_name }}" ]
