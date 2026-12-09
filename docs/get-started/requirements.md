---
title: Requirements
description: The cluster, tools and accounts a Bookstore installation needs.
type: reference
order: 20
---

## Kubernetes cluster

A Kubernetes cluster at version 1.29 or later that can pull images from `ghcr.io`. The `ingest` and `web` pods each run a helper as a native sidecar container; on older versions, those pods stay in `Init`. The installation instructions cover three:

- Docker Desktop with Kubernetes enabled
- Azure Kubernetes Service (AKS)
- Minikube

## Resources

Every container in Bookstore sets equal requests and limits. Together they ask for about **6 CPU cores and 12 GiB of memory**:

| Workload | CPU | Memory |
|---|---|---|
| `books`, `orders` | 550m each | 1 GiB each |
| `clients` | 450m | 768 MiB |
| `carts`, `storage`, `ratings`, `payments`, `dynapay` | 400m each | 768 MiB each |
| `ingest` | 500m, plus 100m for its helper container | 768 MiB, plus 512 MiB |
| Web app | 500m, plus 100m for its helper container | 1 GiB, plus 512 MiB |
| MySQL, PostgreSQL | 500m each | 1 GiB each |

On Docker Desktop, give the Kubernetes virtual machine at least this much, or some pods stay pending.

## Tools

- `kubectl`, configured for the cluster.
- An NGINX ingress controller (`ingress-nginx`) in the cluster. [Install Bookstore](install.md) shows how to add one; Helm is needed for the Helm-based variants.
- `bash` to run the deployment scripts, or the Windows batch files beside them.

## Dynatrace

A Dynatrace environment (SaaS or Managed) and an access token, if any service runs with an agent. The token needs the **PaaS integration - Installer download** and **Ingest OpenTelemetry traces** scopes, plus **Ingest metrics**, **Ingest logs** and **Ingest events** for everything the agents send; see [Integrations](../integrations/index.md#token-scopes). Without an agent, Bookstore runs without Dynatrace.

## AWS Lambda (optional)

An AWS account, if DynaPay should check bank information with the Lambda function in the `lambda-bankinfo` folder of the code repository rather than with its built-in random check. See [Integrations](../integrations/index.md).
