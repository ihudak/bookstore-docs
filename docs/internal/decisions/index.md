---
title: Decision records
description: The decisions that shape Bookstore, each with its context and consequences, reconstructed from the code where no record was written at the time.
type: explanation
audience: engineering
visibility: internal
order: 20
---
<!-- docs-visibility: internal -->

Each record states one decision, the context that led to it, and what follows from it. Bookstore's decisions were not recorded when they were made; the records below were reconstructed from the code on 2026-12-09 and say so. They describe what the code does and the reasons it shows, not reasons anyone stated.

| Record | Decision |
|---|---|
| [0001: REST calls between services](0001-rest-calls-between-services.md) | Services call each other synchronously over HTTP with `RestTemplate`, at addresses from configuration. |
| [0002: Two database engines](0002-two-database-engines.md) | Each service has its own database, on MySQL or PostgreSQL. |
| [0003: Agent selected per service](0003-agent-selected-per-service.md) | Every service ships in three image variants, and the agent is chosen per service at deployment. |

To add a record, copy the shape of an existing one, number it next, and link it here.
