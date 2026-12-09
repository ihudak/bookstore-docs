---
title: "0002: Two database engines"
description: Each Bookstore service owns its own database, some on MySQL and some on PostgreSQL, each engine one shared server; why, and what follows.
type: decision
audience: engineering
visibility: internal
order: 20
---
<!-- docs-visibility: internal -->

**Status:** accepted. Reconstructed from the code on 2026-12-09.

## Context

Bookstore is a demo for observability. A trace that crosses more than one database technology shows more of what an agent can see. The services also have to stay independent of each other, as microservices are expected to be.

## Decision

- Each service owns its own database, and no service reads another's tables; it calls the owning service's API instead.
- Two engines, one server each, in the `bookstore` namespace:
    - **MySQL:** `clients`, `carts`, `ratings`, `payments`, `dynapay`.
    - **PostgreSQL:** `books`, `storage`, `orders`, `ingest`.
- The database images (`dt-mysql`, `dt-postgres`) are the official images plus an init script that creates the service databases.
- Hibernate creates and updates the schemas (`ddl-auto=update`), without migration scripts.
- One secret holds the credentials for both servers; services and servers read them from it.
- Tests run against in-memory H2.

## Consequences

- Traces show calls to both MySQL and PostgreSQL.
- Records refer to each other by value, by email address and ISBN, with no foreign keys across services. Deleting a book or a client leaves carts, orders and ratings that name it.
- Two database servers to run, each a single pod on a 2 GiB persistent volume claim, with no replication or backup.
- Schema changes apply themselves on start, and only additively: a renamed or dropped column stays in the database.
- The PostgreSQL init script makes a fixed user own the databases. A `DT_PG_USER` other than the shipped one makes a fresh PostgreSQL fail its init, and a `DT_MYSQL_USER` other than the shipped one leaves the MySQL services unable to connect.
- H2 in tests doesn't exercise either engine's dialect.
