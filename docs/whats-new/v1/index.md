---
title: v1
description: What changed in each Bookstore v1 feature release, from v1.5 to v1.9—platform upgrades, image variants, observability and the load generator.
type: reference
audience: user
visibility: public
order: 1
---

Feature releases of Bookstore v1, newest first. For every release, see [v1 maintenance releases](maintenance.md).

## v1.9 (March 3, 2026)

- When a book or a client they look up is missing, `carts`, `orders`, `ratings` and `storage` answer `404 Not Found` instead of failing.

## v1.8 (February 25, 2026)

- The web app moves from Angular 15 to Angular 21, and the services to Spring Boot 3.5.
- The payment gateway, formerly SuperPay, is now DynaPay.
- The load generator's screen gets a **Clean Up** button.
- Database connections and pod start-up are more reliable, and PostgreSQL 18 is supported.
- From v1.8.6, the load generator's **Books per ISBN** and **Random Price** settings apply to the orders it places.

## v1.7 (August 4, 2025)

- Services add data enrichment metadata for Dynatrace.
- Containers send deployment events to Dynatrace, preinstrumented images included.
- Docker Compose files for running the databases outside Kubernetes.
- From v1.7.4, the load generator starts by itself after a deployment.

## v1.5 (April 7, 2024)

- The first tagged release of v1.
- From v1.5.2, the images move to Alpine Linux; from v1.5.7, you choose the `ubuntu` or the `alpine` flavor with `preset_deployment.sh -f`.
- From v1.5.8, Bookstore works with Dynatrace Managed as well as SaaS.
