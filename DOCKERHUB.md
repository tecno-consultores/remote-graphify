# sinfallas/remote-graphify

[![Docker Pulls](https://img.shields.io/docker/pulls/sinfallas/remote-graphify?style=flat&logo=docker&color=blue)](https://hub.docker.com/r/sinfallas/remote-graphify)
[![Multi-Arch](https://img.shields.io/badge/Arch-linux%2Famd64%20%7C%20linux%2Farm64-informational)](https://hub.docker.com/r/sinfallas/remote-graphify)
[![Non-Root](https://img.shields.io/badge/User-10001%3A10001%20non--root-brightgreen)](https://hub.docker.com/r/sinfallas/remote-graphify)
[![License: GPL-2.0-only](https://img.shields.io/badge/License-GPL--2.0--only-blue.svg)](https://github.com/tecno-consultores/remote-graphify/blob/main/LICENSE)
[![Docs](https://img.shields.io/badge/Docs-EN%20%7C%20ES-0db7ed)](https://docs-11x.tecnoconsultores.net/qa-11x/docker-images/)

A lightweight, non-root, multi-architecture **Graphify** container (`python:3.15-slim-trixie`, multi-stage `uv` build) that extracts polyglot **AST Knowledge Graphs** completely offline and serves them over **Streamable HTTP / SSE MCP (`:8080/mcp`)** for AI coding agents — with zero runtime downloads and zero host Python installs.

**Works 100% standalone** with any codebase and any MCP-compatible IDE or agent client. It is also used by the [QA-11X](https://docs-11x.tecnoconsultores.net/qa-11x/) ecosystem for topological blast-radius analysis, though **no QA-11X setup is required**.

---

## Quick Start (Standalone Usage)

### 1. Extract an AST knowledge graph from your repository (offline)

```bash
docker run --rm --network none --read-only \
  --cap-drop=ALL --security-opt=no-new-privileges:true \
  --tmpfs /tmp:rw,exec,nosuid,nodev \
  -u "$(id -u):$(id -g)" \
  -e HOME=/tmp \
  -e OLLAMA_BASE_URL="" \
  -v "$(pwd):/app" \
  -w /app \
  sinfallas/remote-graphify:latest \
  sh -c "graphify extract . --code-only --allow-dedup-shrink && graphify cluster-only ."
```

This creates `./graphify-out/graph.json` in your project directory.

### 2. Serve the knowledge graph as a local MCP HTTP server (`http://127.0.0.1:8080/mcp`)

```bash
docker run --rm --read-only \
  --cap-drop=ALL --security-opt=no-new-privileges:true \
  --tmpfs /tmp:rw,exec,nosuid,nodev \
  -u "$(id -u):$(id -g)" \
  -e HOME=/tmp \
  -p 127.0.0.1:8080:8080 \
  -v "$(pwd)/graphify-out:/app/graphify-out:ro" \
  sinfallas/remote-graphify:latest
```

---

## Supported Tags & Architectures

| Tag | Base Image | Architectures | Notes |
| :--- | :--- | :--- | :--- |
| `latest` | `python:3.15-slim-trixie` (multi-stage `uv` build) | `linux/amd64`, `linux/arm64` | Pre-baked `graphify`, `graphifyy`, and `graphify-mcp` |

---

## What's Included

- **CLI & MCP Entrypoints:** `graphify`, `graphify-mcp`, and `graphifyy` pre-baked into `/opt/uv-tools` (zero runtime package downloads).
- **28 Preinstalled `graphifyy` Extras:** `mcp`, `neo4j`, `falkordb`, `pdf`, `watch`, `svg`, `leiden`, `office`, `google`, `postgres`, `kimi`, `ollama`, `bedrock`, `anthropic`, `gemini`, `openai`, `chinese`, `sql`, `pascal`, `dm`, `terraform`, `ocaml`, `commonlisp`, `robot`, `vbnet`, `r`, `erlang`, `solidity`.
- **Container Defaults:** `USER 10001:10001` (`appuser`), `WORKDIR /app`, `EXPOSE 8080`, `HOME=/tmp`, default `CMD ["graphify-mcp", "/app/graphify-out/graph.json", "--transport", "http", "--host", "0.0.0.0", "--port", "8080"]`.

---

## Documentation, Source & Support

- **Full Standalone Guide & Docker Compose Recipes:** [English](https://docs-11x.tecnoconsultores.net/qa-11x/docker-images/) · [Español](https://docs-11x.tecnoconsultores.net/es/qa-11x/docker-images/)
- **Docker Troubleshooting:** [docs-11x.tecnoconsultores.net/qa-11x/docker-troubleshooting/](https://docs-11x.tecnoconsultores.net/qa-11x/docker-troubleshooting/)
- **Source Code, Dockerfile & Local Build Guide:** [github.com/tecno-consultores/remote-graphify](https://github.com/tecno-consultores/remote-graphify)
- **License:** [GPL-2.0-only](https://github.com/tecno-consultores/remote-graphify/blob/main/LICENSE) — Copyright (C) 2026 Jesus Palencia (Tecno Consultores)
