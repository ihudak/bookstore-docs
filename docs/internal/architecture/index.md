---
title: Architecture
description: How Bookstore is built—its Gradle modules, the path a request takes from the browser to the databases, and how the services call each other.
type: explanation
audience: engineering
visibility: internal
order: 10
changelog:
  - 2026-12-17 Drew the request paths as a diagram of every service, the calls between them and their database servers.
  - 2026-12-10 Showed that ratings calls orders to check for a paid order, with its own timeouts, instead of books and clients.
---
<!-- docs-visibility: internal -->

Bookstore is one Gradle multi-project build of nine Spring Boot services and two shared libraries, plus an Angular web app, deployed to one Kubernetes namespace.

## Modules

| Module | Kind | Holds |
|---|---|---|
| `common` | Library | Models shared across services, such as `Book`, `Client`, `Storage`, `Payment`, `DynaPay` and `Version`. |
| `exceptions` | Library | The exception classes, each mapped to an HTTP status; see [Error codes](../../reference/errors.md). |
| `clients`, `books`, `carts`, `storage`, `orders`, `ratings`, `payments`, `dynapay`, `ingest` | Spring Boot services | One REST API each; see [Services](services.md). |
| `web/` | Angular app | The web app. Built with `npm`, not Gradle. |

Each service has the same package layout under `com.dynatrace.<service>`:

| Package | Holds |
|---|---|
| `controller/` | `@RestController` classes: the REST endpoints and `VersionController`. |
| `repository/` | JPA repositories for the service's own tables, and clients for the services it calls, each with its own `RestTemplate`. |
| `model/` | Entities and the local copies of other services' models. |
| `config/` | `WebConfig`, which allows cross-origin calls from any origin with any method, so the browser can call every service directly. `ingest` adds `AsyncConfiguration` for its parallel version calls. |

`ratings` has two more packages: `service/`, which holds its rating rules, and `purchase/`, which holds its client for `orders`. `config/OrdersClientConfig` sets up that client's `RestTemplate` and its timeouts.

## Request paths

```mermaid
flowchart LR
    browser([Browser]) --> ingress[Ingress]
    ingress -- "/" --> web["web app<br/>web-svc:90"]
    ingress -- "/api/#lt;service#gt;/" --> services

    subgraph services [Services]
        direction LR
        subgraph onmysql [On MySQL]
            clients["clients<br/>clients-svc:81"]
            carts["carts<br/>carts-svc:83"]
            ratings["ratings<br/>ratings-svc:88"]
            payments["payments<br/>payments-svc:86"]
            dynapay["dynapay<br/>dynapay-svc:87"]
        end
        subgraph onpg [On PostgreSQL]
            books["books<br/>books-svc:82"]
            storage["storage<br/>storage-svc:84"]
            orders["orders<br/>orders-svc:85"]
        end
    end

    carts --> books & clients
    storage --> books
    orders --> books & clients & storage & payments
    ratings --> orders
    payments --> dynapay
    dynapay -. "bank check, optional" .-> lambda[AWS Lambda]

    onmysql --> mysql[(MySQL server)]
    onpg --> pg[(PostgreSQL server)]
```

1. The browser loads the Angular app from `web-svc` through the ingress at `/`.
2. The app calls the services' APIs from the browser, through the ingress at `/api/<service>/`. The ingress strips `/api/<service>` and forwards the rest, so `/api/books/api/v1/books` reaches `books` as `/api/v1/books`.
3. A service reads and writes its own database and calls other services directly over HTTP, by Kubernetes service name, without going through the ingress.

## Calls between services

Services call each other synchronously with Spring's `RestTemplate`. Each target's address comes from a config map key, such as `DT_BOOKS_SERVER=books-svc:82`, with a `localhost:<port>` default for running without Kubernetes. See [0001: REST calls between services](../decisions/0001-rest-calls-between-services.md).

| Caller | Calls | Why |
|---|---|---|
| `carts` | `books`, `clients` | Check that the book and the client exist. |
| `storage` | `books` | Check that the book exists. |
| `ratings` | `orders` | Check that the client's email address holds a paid order for the book (`GET /api/v1/orders/findByEmail`) before saving a rating. |
| `orders` | `books`, `clients`, `storage`, `payments` | Check the book, its price and whether it is vendible, check the client, take and return copies, pay. |
| `payments` | `dynapay` | Forward the payment. |
| `dynapay` | AWS Lambda, optionally | Check bank information when `DT_BANK_CHECK` is `lambda`. |
| `ingest` | every other service | Create data, shop, delete data, collect versions. |
| web app | every service except `payments` and `dynapay` | The screens. |

Calls set no timeout and don't retry, with one exception: the purchase check `ratings` makes with `orders` waits at most 1 s to connect and 3 s for an answer, without retrying, and refuses the rating with `503` when `orders` can't answer; see [Error codes](../../reference/errors.md). Elsewhere, a slow service holds its callers' threads, and a failed call usually surfaces as a `500` from the caller.

## Data

Each service owns its own database on one of two shared database servers; see [0002: Two database engines](../decisions/0002-two-database-engines.md). Hibernate creates and updates the schemas (`ddl-auto=update`); the repository has no migration scripts.

## Observability

The same service image can start with OneAgent, with the OpenTelemetry Java agent or with neither, chosen per service at deployment; see [0003: Agent selected per service](../decisions/0003-agent-selected-per-service.md) and [Images and CI](images-and-ci.md).

## In this section

- [Services](services.md): each service's ports, database, calls and the load generator's flow.
- [Build and test](build-and-test.md): building, testing and running locally.
- [Images and CI](images-and-ci.md): the images, the workflows and the release process.
