---
title: What is Bookstore
description: What Bookstore is, what it is made of, and what it is for.
type: explanation
audience: user
visibility: public
order: 10
---

Bookstore is a demo application: an online bookstore split into microservices, built to showcase observability with Dynatrace. It behaves like a real shop—you can manage a catalogue, register clients, fill carts, keep stock, place and pay for orders, and collect ratings—but it is not a real store. No real money moves; payments go to DynaPay, a payment provider simulated inside the application.

## What it is made of

- **Nine Spring Boot services** (Java 21): `books`, `clients`, `carts`, `storage`, `orders`, `ratings`, `payments`, `dynapay` and `ingest`. Each owns one part of the shop and exposes a REST API.
- **An Angular web app** for managing the shop: one screen per service, plus screens for service versions and the load generator.
- **Two databases**: MySQL for clients, carts, ratings, payments and DynaPay; PostgreSQL for books, storage, orders and the load generator.
- **A load generator**: the `ingest` service, which drives the other services the way shoppers would, so there is always traffic to observe.
- **Kubernetes manifests and scripts** to deploy the whole set, with a choice of Dynatrace OneAgent, OpenTelemetry or no instrumentation for each service.

## Where to go next

- [How Bookstore works](how-it-works.md): the services, how they call each other, and how an order travels through them.
- [Use cases](use-cases.md): what people use Bookstore for.
- [Roles](roles.md): who works with Bookstore and what each of them does.
- [Glossary](glossary.md): the terms this portal uses.
