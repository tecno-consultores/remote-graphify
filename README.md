# sinfallas/remote-graphify

[![Docker Pulls](https://img.shields.io/docker/pulls/sinfallas/remote-graphify?style=flat&logo=docker&color=blue)](https://hub.docker.com/r/sinfallas/remote-graphify)
[![Image Size](https://img.shields.io/docker/image-size/sinfallas/remote-graphify/latest?style=flat&logo=docker)](https://hub.docker.com/r/sinfallas/remote-graphify)
[![Multi-Arch](https://img.shields.io/badge/Arch-linux%2Famd64%20%7C%20linux%2Farm64-informational)](https://hub.docker.com/r/sinfallas/remote-graphify)
[![License: GPL-2.0-only](https://img.shields.io/badge/License-GPL--2.0--only-blue.svg)](https://github.com/tecno-consultores/remote-graphify/blob/main/LICENSE)
[![QA-11X Rule Zero](https://img.shields.io/badge/QA--11X-Non--Root%20%7C%20Offline--Ready-0db7ed)](https://github.com/tecno-consultores/qa-11x)

## 1. Purpose and Technical Summary

`sinfallas/remote-graphify` is a non-root (`10001:10001`), multi-architecture (`linux/amd64`, `linux/arm64`) AST Knowledge Graph extractor and **Graphify MCP** HTTP/SSE server built directly on slim `python:3.15-slim-trixie` via a multi-stage `uv` builder (decoupled from heavy QA/LLM/OCR/compiler layers). It pre-bakes `graphifyy` via `uv tool install` into `/opt/uv-tools` (zero runtime downloads) and supports offline AST extraction (`--network none --read-only`) across polyglot repositories (Python, TypeScript, Go, C#, Java, Rust, Dart, and more).

## 2. Supported Tags and Architectures

| Tag | Base Image | Architectures | Notes / Channel |
| :--- | :--- | :--- | :--- |
| `latest` | `python:3.15-slim-trixie` (multi-stage `uv` builder) | `linux/amd64`, `linux/arm64` | Pre-baked `graphify`, `graphifyy`, and `graphify-mcp` HTTP/SSE server |

## 3. Preinstalled Binaries and `graphifyy` Extras

* **CLI & MCP Entrypoints:** `graphify`, `graphify-mcp`, and wrapper `graphifyy` (`/usr/local/bin/`, world-executable `a+rX`).
* **Preinstalled 28 `graphifyy` Extras:** `mcp`, `neo4j`, `falkordb`, `pdf`, `watch`, `svg`, `leiden`, `office`, `google`, `postgres`, `kimi`, `ollama`, `bedrock`, `anthropic`, `gemini`, `openai`, `chinese`, `sql`, `pascal`, `dm`, `terraform`, `ocaml`, `commonlisp`, `robot`, `vbnet`, `r`, `erlang`, `solidity`.
* **System Utilities:** `curl`, `ca-certificates`, `git`, `libgomp1`, and clean Python 3.15 runtime (build-only compilers and system `pip` excluded from final image).

## 4. Environment Variables, Ports, Permissions, and HEALTHCHECK

| Setting | Default Value | Description |
| :--- | :--- | :--- |
| `USER` | `10001:10001` (`appuser`) | Non-root runtime; compatible with `-u "$(id -u):$(id -g)"` |
| `EXPOSE` | `8080` | Streamable HTTP / SSE MCP server endpoint (`/mcp`) |
| `HOME` | `/tmp` | Read-only filesystem safe temporary home |
| `UV_TOOL_DIR` / `UV_TOOL_BIN_DIR` | `/opt/uv-tools` / `/usr/local/bin` | Pre-baked immutable `graphifyy` virtual environment |
| `HEALTHCHECK` | `curl -s http://127.0.0.1:8080/mcp -m 2` | Interval `30s`, timeout `5s`, start-period `10s`, retries `3` |

## 5. Quickstart (`docker run` and `docker-compose.yml`)

### 1. Offline AST Graph Extraction Inside Ephemeral Container (`--network none`)

```bash
docker run --rm --restart=no --network none --read-only \
  --tmpfs /tmp:rw,exec,nosuid,nodev \
  -u "$(id -u):$(id -g)" \
  -e HOME=/tmp \
  -e OLLAMA_BASE_URL="" \
  -v "$(pwd):/app" \
  -w /app \
  sinfallas/remote-graphify:latest \
  sh -c "graphify extract . --code-only --allow-dedup-shrink && graphify cluster-only ."
```

### 2. Serving the Knowledge Graph via Docker Compose (`http://graphify:8080/mcp`)

```yaml
services:
  graphify:
    image: sinfallas/remote-graphify:latest
    restart: "no"
    read_only: true
    cap_drop:
      - ALL
    security_opt:
      - no-new-privileges:true
    tmpfs:
      - /tmp:rw,exec,nosuid,nodev
    environment:
      HOME: /tmp
      TZ: ${TZ:-UTC}
    ports:
      - "127.0.0.1:8080:8080"
    volumes:
      - ./graphify-out:/app/graphify-out:ro
```

## 6. Local Build, Validation (`example/`), and Trivy Audit

This repository includes `docker-bake.hcl` (`validate` + `release`) and a 7-language `example/` suite (`.py`, `.ts`, `.go`, `.cs`, `.java`, `.rs`, `.dart`) validating offline AST extraction, live loopback `graphify-mcp` JSON-RPC `initialize`, negative missing-file rejection, and Trivy scanning:

```bash
# Preview resolved Bake plan and audit Dockerfile IaC
./build.sh --print
./build.sh --check

# Build locally, run 7-language AST + MCP HTTP + negative checks + Trivy, tag :latest
./build.sh --local

# Validate without overwriting local :latest
./build.sh --validate-only

# Verify linux/arm64 execution
./build.sh --arm64-check

# Run pinned Trivy vulnerability scan directly
docker run --rm --restart=no \
  -v /var/run/docker.sock:/var/run/docker.sock:ro \
  -v qa11x_trivy_cache:/root/.cache/trivy \
  aquasec/trivy:0.76.2@sha256:8f6bb947dbc528902e11f2f5be52f7b519f6a39d5d148f41166f2040499768fb \
  image --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 sinfallas/remote-graphify:latest
```

## 7. Source Code, Support, Author, and License

* **GitHub Repository:** [https://github.com/tecno-consultores/remote-graphify](https://github.com/tecno-consultores/remote-graphify)
* **Docker Hub:** [https://hub.docker.com/r/sinfallas/remote-graphify](https://hub.docker.com/r/sinfallas/remote-graphify)
* **QA-11X Blueprints:** [https://github.com/tecno-consultores/qa-11x](https://github.com/tecno-consultores/qa-11x)
* **Author:** Copyright (C) 2026 Jesus Palencia `<sinfallas@gmail.com>` (Creado en Tecno Consultores)
* **License:** [GNU General Public License v2.0 only (GPL-2.0-only)](https://github.com/tecno-consultores/remote-graphify/blob/main/LICENSE)
