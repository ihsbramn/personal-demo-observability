# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Full-stack observability on Kubernetes (local Kind cluster) managed via Helm. Covers metrics, logs, and traces with pre-configured Grafana dashboards.

## Directory Structure

```
observability/
├── kube-prometheus-stack/values.yaml    # Metrics: Prometheus + Grafana + Alertmanager
├── loki/values.yaml                     # Logs: Loki (SingleBinary, filesystem storage)
├── alloy/values.yaml                    # Collector: Alloy (logs → Loki, traces → Tempo)
├── tempo/values.yaml                    # Traces: Tempo (SingleBinary, filesystem storage)
└── compose.yaml                         # Standalone Docker Grafana (superseded by K8s)
```

## Access

| Component    | URL                        | Credentials  |
|-------------|----------------------------|--------------|
| Grafana      | `http://<node-ip>:30300`   | admin / admin |
| Prometheus   | `http://<node-ip>:30090`   | none         |

All others (Loki, Tempo, Alertmanager) are internal ClusterIP services in the `monitoring` namespace.

## Ports

| Port  | Service      |
|-------|--------------|
| 30300 | Grafana      |
| 30090 | Prometheus   |
| 4317  | Alloy OTLP gRPC (host network, each worker) |
| 4318  | Alloy OTLP HTTP (host network, each worker) |

## Upgrading the Stack

Each Helm release has its own `values.yaml`. Upgrade with:

```bash
# Metrics (Prometheus, Grafana, Alertmanager, Node Exporter, kube-state-metrics)
helm upgrade kube-prometheus-stack prometheus-community/kube-prometheus-stack \
  --namespace monitoring --values kube-prometheus-stack/values.yaml --wait --timeout 5m

# Log storage
helm upgrade loki grafana/loki \
  --namespace monitoring --values loki/values.yaml --wait --timeout 5m

# Trace storage
helm upgrade tempo grafana/tempo \
  --namespace monitoring --values tempo/values.yaml --wait --timeout 10m

# Collector (logs to Loki, traces to Tempo)
helm upgrade alloy grafana/alloy \
  --namespace monitoring --values alloy/values.yaml --wait --timeout 5m
```

## Data Flow

```
Metrics:  Node Exporter / kube-state-metrics → Prometheus → Grafana
Logs:     K8s pods → Alloy (kubernetes log tailer) → Loki → Grafana
Traces:   Apps → Alloy (OTLP receiver :4317) → Tempo → Grafana
```

## Grafana Datasources

Pre-configured in `kube-prometheus-stack/values.yaml` under `grafana.additionalDataSources`:
- **Prometheus** — auto-configured by the operator
- **Loki** — `http://loki-gateway.monitoring.svc.cluster.local`
- **Tempo** — `http://tempo.monitoring.svc:3200`
