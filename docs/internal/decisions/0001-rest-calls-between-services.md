---
title: "0001: REST calls between services"
description: Bookstore services call each other synchronously over HTTP with Spring's RestTemplate, at addresses taken from configuration; why, and what follows.
type: decision
audience: engineering
visibility: internal
order: 10
---
<!-- docs-visibility: internal -->

**Status:** accepted. Reconstructed from the code on 2026-12-09.

## Context

Bookstore exists to be observed: its value is in the traffic between its services, which an agent turns into distributed traces. Its business rules need answers from other services before they act: an order needs the book's price and vendible flag, the client, the stock and a payment decision. The services run in one Kubernetes namespace, and they also have to run on one machine without Kubernetes.

## Decision

- Services call each other synchronously over HTTP with JSON, using Spring's `RestTemplate`, each client class holding its own instance.
- A target's address comes from a config map key, such as `DT_BOOKS_SERVER=books-svc:82`, read in the service's properties as `http://${DT_BOOKS_SERVER:localhost:8082}/api/v1/books`.
- Calls go to Kubernetes service names directly, not through the ingress.
- No service registry, message broker or client library generated from the APIs.

## Consequences

- Every user action becomes a chain of HTTP calls that both OneAgent and the OpenTelemetry Java agent trace end to end, which is the point of the demo.
- The `localhost` defaults let each service run with `./gradlew bootRun` and find the others on their `dev` ports.
- A slow or failed service slows or fails its callers. No call sets a timeout, retries, or breaks the circuit, so a hung `storage` holds `orders`' threads.
- Each caller keeps its own copy of the models it receives, such as `Book` in `orders`; a field added in one service must be added to its callers' copies by hand.
- A purchase changes `storage` and calls `payments` without a transaction across them. `orders` returns the copies when a payment fails, but a failure between the steps can leave stock and orders out of step.
