# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 Jesus Palencia <sinfallas@gmail.com> (Creado en Tecno Consultores)

ARG PY_VERSION=3.15
ARG BASE_RUNTIME_DISTRO=slim-trixie
ARG UV_VERSION=latest

FROM ghcr.io/astral-sh/uv:${UV_VERSION} AS uv-bin

FROM python:${PY_VERSION}-${BASE_RUNTIME_DISTRO} AS builder

SHELL ["/bin/bash", "-euo", "pipefail", "-c"]

COPY --from=uv-bin /uv /uvx /usr/local/bin/

ENV DEBIAN_FRONTEND=noninteractive \
    UV_TOOL_BIN_DIR=/usr/local/bin \
    UV_TOOL_DIR=/opt/uv-tools \
    UV_PYTHON_DOWNLOADS=never \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy

RUN apt-get update -qq \
    && apt-get -y install --no-install-recommends --no-install-suggests \
        build-essential ca-certificates git \
    && rm -rf /var/lib/apt/lists/*

ARG GRAPHIFYY_VERSION=""
ARG GRAPHIFYY_EXTRAS="mcp,neo4j,falkordb,pdf,watch,svg,leiden,office,google,postgres,kimi,ollama,bedrock,anthropic,gemini,openai,chinese,sql,pascal,dm,terraform,ocaml,commonlisp,robot,vbnet,r,erlang,solidity"

RUN mkdir -p /opt/uv-tools \
    && uv tool install --no-cache "graphifyy[${GRAPHIFYY_EXTRAS}]${GRAPHIFYY_VERSION}" \
    && printf '#!/bin/sh\nif [ "${1:-}" = "serve" ]; then\n  shift\n  exec /usr/local/bin/graphify-mcp "$@"\nfi\nexec /usr/local/bin/graphify "$@"\n' > /usr/local/bin/graphifyy \
    && chmod 0755 /usr/local/bin/graphifyy \
    && rm -rf /root/.cache /tmp/*

FROM python:${PY_VERSION}-${BASE_RUNTIME_DISTRO}

SHELL ["/bin/bash", "-euo", "pipefail", "-c"]

ARG PY_VERSION=3.15
ARG BUILD_DATE=""

LABEL org.opencontainers.image.title="sinfallas/remote-graphify" \
      org.opencontainers.image.authors="Jesus Palencia <sinfallas@gmail.com> (Creado en Tecno Consultores)" \
      org.opencontainers.image.description="Non-root multi-language AST Knowledge Graph extractor and Graphify MCP HTTP/SSE server" \
      org.opencontainers.image.source="https://github.com/tecno-consultores/remote-graphify" \
      org.opencontainers.image.url="https://hub.docker.com/r/sinfallas/remote-graphify" \
      org.opencontainers.image.licenses="GPL-2.0-only" \
      org.opencontainers.image.version="${PY_VERSION}" \
      org.opencontainers.image.created="${BUILD_DATE}"

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    UV_TOOL_BIN_DIR=/usr/local/bin \
    UV_TOOL_DIR=/opt/uv-tools \
    HOME=/tmp \
    PATH="/usr/local/bin:$PATH"

WORKDIR /app

RUN apt-get update -qq \
    && apt-get -y dist-upgrade \
    && apt-get -y install --no-install-recommends --no-install-suggests \
        ca-certificates curl git libgomp1 \
    && apt-get clean \
    && apt-get -y autoremove --purge \
    && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/* /tmp/* \
    && rm -rf /usr/local/lib/python*/ensurepip/_bundled /usr/local/lib/python*/site-packages/pip* /usr/local/bin/pip*

COPY --from=builder /opt/uv-tools /opt/uv-tools
COPY --from=builder /usr/local/bin/graphify /usr/local/bin/graphify-mcp /usr/local/bin/graphifyy /usr/local/bin/

RUN groupadd -g 10001 appgroup \
    && useradd -u 10001 -g appgroup -m -d /home/appuser -s /usr/sbin/nologin appuser \
    && chmod -R a+rX /opt/uv-tools /usr/local/bin \
    && chown -R 10001:10001 /app /home/appuser \
    && rm -rf /tmp/*

USER 10001:10001

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD curl -s http://127.0.0.1:8080/mcp -m 2 >/dev/null || exit 1

CMD ["graphify-mcp", "/app/graphify-out/graph.json", "--transport", "http", "--host", "0.0.0.0", "--port", "8080"]
