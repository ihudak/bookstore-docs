---
title: v1 maintenance releases
description: Every Bookstore v1 release with its date and its user-visible changes, newest first, from v1.9.0 back to the first tagged release, v1.5.0.
type: reference
order: 20
---

Every v1 release, newest first. Releases whose changes are only to the build pipeline say so.

| Release | Date | Changes |
|---|---|---|
| v1.9.0 | 2026-03-03 | `carts`, `orders`, `ratings` and `storage` answer `404 Not Found` for a missing book or client instead of failing. Build pipeline changes. |
| v1.8.9 | 2026-03-01 | Build pipeline changes only. |
| v1.8.8 | 2026-03-01 | Build pipeline changes only. |
| v1.8.6 | 2026-03-01 | The load generator's **Books per ISBN** and **Random Price** settings apply to the orders it places. |
| v1.8.5 | 2026-02-28 | Version numbers and release dates updated. |
| v1.8.4 | 2026-02-26 | Pods start more reliably. |
| v1.8.3 | 2026-02-25 | Pods start more reliably. |
| v1.8.2 | 2026-02-25 | Pods start more reliably; PostgreSQL 18 keeps its data in the right place. |
| v1.8.1 | 2026-02-25 | SuperPay renamed to DynaPay. **Clean Up** button on the load generator's screen. More reliable database connections. |
| v1.8.0 | 2026-02-25 | Angular 21 and Spring Boot 3.5. Java memory settings corrected. |
| v1.7.7 | 2026-02-22 | Bug fixes. |
| v1.7.6 | 2026-01-19 | Bug fixes. |
| v1.7.5 | 2026-01-19 | Bug fixes. |
| v1.7.4 | 2026-01-19 | The load generator starts by itself after a deployment. Metadata for Dynatrace Managed. Updated AWS Lambda sample and dependencies. |
| v1.7.3 | 2025-08-07 | Images on Alpine Linux skip build-time instrumentation. |
| v1.7.2 | 2025-08-06 | Images on Alpine Linux skip build-time instrumentation. Metadata corrected. |
| v1.7.1 | 2025-08-05 | Deployment events for preinstrumented deployments. |
| v1.7.0 | 2025-08-04 | Data enrichment metadata for Dynatrace. Docker Compose files for the databases. |
| v1.5.8 | 2025-07-22 | Works with Dynatrace Managed. Preinstrumented images and Alpine packages fixed. |
| v1.5.7 | 2025-04-23 | Image flavor chosen with `preset_deployment.sh -f`: `ubuntu` or `alpine`. Preinstrumented images fixed. |
| v1.5.6 | 2025-04-22 | Images for both `glibc` and `musl` Linux. |
| v1.5.5 | 2025-01-17 | Java images on Alpine Linux. |
| v1.5.4 | 2025-01-17 | Java images on Alpine Linux. |
| v1.5.3 | 2025-01-17 | Java images on Alpine Linux. Ingress setup instructions corrected. |
| v1.5.2 | 2024-12-30 | Images without an agent on Alpine Linux. Cost attributes corrected. |
| v1.5.1 | 2024-11-06 | Quieter default logging in production. `preset_deployment.sh` fixed for the web app. |
| v1.5.0 | 2024-04-07 | First tagged release of v1. |

Version 1.8.7 was never released.
