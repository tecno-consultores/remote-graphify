# Changelog

All notable changes to `sinfallas/remote-graphify` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0] - 2026-12-31

### Added
- Added standalone Docker Hub overview (`DOCKERHUB.md`).

### Changed
- Decoupled `Dockerfile` from `sinfallas/base-python-uv:latest` to a clean multi-stage `python:3.15-slim-trixie` + `ghcr.io/astral-sh/uv` builder (~1 GB lighter, excluding unused QA/LLM/OCR/compiler/cosign layers and pruning `ensurepip/_bundled` + system `pip`).
- Updated `docker-bake.hcl` (`PY_VERSION`, `BASE_RUNTIME_DISTRO`, `UV_VERSION`) and `README.md`.
- Restored executable mode (`+x`) on `build.sh`.
- Migrated legacy `changelog` to Keep a Changelog format (`CHANGELOG.md`).

### Security
- Hardened `docker-compose.yml`: bound MCP port to `127.0.0.1:8080:8080` and added `read_only: true`, `cap_drop: [ALL]`, and `tmpfs: [/tmp]`.

## [2026-12-02]

### Added
- Added `docker-bake.hcl`, 7-language AST extraction + live loopback `graphify-mcp` JSON-RPC validation suite (`example/`), Trivy `0.76.2` gate, and updated `README.md`.

## [2026-11-09]

### Fixed
- Switched MCP server entrypoint to `graphify-mcp` with a backwards-compatible `graphifyy serve` wrapper on `/mcp`.
- Excluded `video` extra lacking `cp315` wheels on Python `3.15` and restored `/app` write permissions for graph output generation.

## [2026-08-01]

### Added
- Initial release of `sinfallas/remote-graphify`.
