---
title: "0003: Agent selected per service"
description: Every Bookstore service ships in three image variants, and the observability agent is chosen per service at deployment from a config map; why, and what follows.
type: decision
audience: engineering
visibility: internal
order: 30
---
<!-- docs-visibility: internal -->

**Status:** accepted. Reconstructed from the code on 2026-12-09.

## Context

Bookstore is used to show and compare how Dynatrace OneAgent and OpenTelemetry observe the same application. A deployment has to be able to run either agent, or none when the Dynatrace Operator instruments the cluster, and to change that without rebuilding.

## Decision

- Every service is built on three base images: `noagent` (no agent), `agents` (downloads the agent when the pod starts) and `preinstrument` (both agents built in), each in an Ubuntu and an Alpine flavor.
- `preset_deployment.sh -g` picks the variant for the whole deployment.
- The `AGENT` variable, from one key per service in `bookstore-agents-configmap`, picks OneAgent (`oneAgent`), the OpenTelemetry Java agent (`otelAgent`) or none for that service. The base image's entry point reads it at start.
- The entry point checks only that `DT_ENV_URL` and `DT_TOKEN` are defined, not that they hold real values. The manifests always define them, so a service set to `oneAgent` or `otelAgent` always tries to start its agent.

## Consequences

- One deployment can mix both agents, and the shipped configuration does: some services on OneAgent, the others on OpenTelemetry, so traces cross from one to the other.
- Switching a service's agent is a config map change and a restart.
- The image workflow builds 9 services × 3 variants × 2 flavors × 2 architectures, which makes a release slow.
- The `agents` variant starts slowly and needs internet access at every pod start; the `preinstrument` variant starts quickly with the agent version of its build.
- Without a Dynatrace environment, a `oneAgent` service on the `agents` images can't download OneAgent and exits. Such a deployment needs `-g no`, or every agent set to `none`.
- The web app has only a `noagent` image, so `web_agent` in the config map has no effect.
