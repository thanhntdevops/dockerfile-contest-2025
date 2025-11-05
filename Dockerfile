# FROM ghcr.io/astral-sh/uv:bookworm-slim AS builder

FROM ghcr.io/astral-sh/uv:python3.13-bookworm-slim@sha256:ae055990dae40ccb524865adc75c2680eb963a6ef76c01bf65f96f1f6693f314 AS builder
ENV UV_LINK_MODE=copy

WORKDIR /build
RUN --mount=type=cache,target=/root/.cache/uv \
    --mount=type=bind,source=uv.lock,target=uv.lock \
    --mount=type=bind,source=pyproject.toml,target=pyproject.toml \
    uv sync --frozen --no-install-project --no-dev --no-editable && \
    uv pip install "starlette==0.49.1" "aiohttp==3.12.14" --no-deps

FROM thanhntdevops/distroless-python:3.13@sha256:26778ac9bf1388fd471bde67c2ba5349cdc9d644f1c00fb67b246868866f9f4a AS runtime

LABEL org.opencontainers.image.source="https://github.com/thanhntdevops/dockerfile-contest-2025"
LABEL org.opencontainers.image.vendor="Thanh Nguyen"
LABEL org.opencontainers.image.description="Secure, minimal Python app using UV and Distroless"

LABEL org.opencontainers.image.sbom.name="sbom.json"
LABEL org.opencontainers.image.sbom.format="CycloneDX-JSON"
LABEL org.opencontainers.image.sbom.url="https://example.com/artifacts/sbom.json"
LABEL org.opencontainers.image.sbom.file.digest="sha256:be41f9e649650b204def71ef865aa73f22a392fa2268481af6aadd5f131b1a94"
LABEL org.opencontainers.image.sbom.type="cosign-attachment"

WORKDIR /app

# Copy virtual environment từ builder
COPY --from=builder --chown=nonroot:nonroot /build/.venv/ /app/.venv/

# Copy source code - chỉ copy những gì cần thiết
COPY --chown=nonroot:nonroot src/ ./src/
# COPY src/ ./src/

# Thiết lập environment variables
ENV PATH="/app/.venv/bin/:$PATH" \
    PYTHONPATH="/app/src:" \
    LANG=C.UTF-8 \
    PYTHONUNBUFFERED=1 \
    PYTHONFAULTHANDLER=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONHASHSEED=random \
    HOST=0.0.0.0 \
    PORT=8080 \
    WORKERS=3 \
    LOGGING__LEVEL=INFO \
    LOGGING__FORMAT=PLAIN \
    COFFEE_API__HOST="https://api.sampleapis.com/coffee/" \
    APP_VERSION=0.1.0 \
    GIT_COMMIT_SHA=sha

# Expose port mặc định
EXPOSE 8080

# Command để chạy ứng dụng
ENTRYPOINT ["python", "src/python_service_template/app.py"]
