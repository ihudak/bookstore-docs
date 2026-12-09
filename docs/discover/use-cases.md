---
title: Use cases
description: What people use Bookstore for, and who each use is for.
type: explanation
order: 30
---

## Show observability on a realistic system

**For:** presenters, solution engineers and trainers.

A single order touches up to six services, two database engines and, optionally, an AWS Lambda function. That gives distributed traces, service dependencies and database calls worth showing, on an application everyone understands without explanation: a bookstore.

## Keep a system under steady load

**For:** anyone who needs traffic to observe.

The load generator (the `ingest` service) creates books, clients and stock and then shops continuously: carts, orders, payments and ratings. It starts by itself shortly after a deployment, or from the web app, and the services stay busy without anyone clicking. See [Run the load generator](../guides/load-generator.md).

## Compare instrumentation options

**For:** engineers evaluating how to instrument Java services.

Every service can run with Dynatrace OneAgent, with the OpenTelemetry Java agent or with no agent, chosen per service at deployment time. Mix them to compare what each approach shows. See [Integrations](../integrations/index.md).

## Explore a microservice architecture

**For:** developers and students.

Bookstore is small enough to read in an afternoon: nine Spring Boot services with REST APIs, an Angular front end, MySQL and PostgreSQL, and plain Kubernetes manifests. Every service publishes its API through Swagger UI. See the [API reference](../reference/api/index.md).
