# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Docker Compose-based observability stack. Currently provisions a single Grafana instance.

## Commands

```bash
# Start the stack
docker compose up -d

# Stop the stack
docker compose down

# View logs
docker compose logs -f grafana
```

## Architecture

- **Grafana** (`compose.yaml`): Runs on port 3000 with a persistent Docker volume (`grafana-storage`) mounted at `/var/lib/grafana` so dashboards and datasources survive container restarts. No pre-configured datasources or dashboards — setup is manual via the Grafana UI at `http://localhost:3000`.
