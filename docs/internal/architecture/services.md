---
title: Services
description: Each Bookstore service's ports, database, the services it calls and who calls it, and how the load generator drives the others.
type: architecture
audience: engineering
visibility: internal
order: 20
changelog:
  - 2026-12-10 Showed that ratings calls orders, not books and clients, and that the load generator adds ratings instead of replacing them.
---
<!-- docs-visibility: internal -->

## Ports and databases

Inside the cluster every service listens on container port 8080 (`DT_SERVER_PORT`). Both Java base images also start a JDWP debugger on port 5005 (`JAVA_TOOL_OPTIONS`), and each Kubernetes service maps a debug port (`books`: 5002) to it.

!!! warning "The debug port runs code"
    Anyone who can reach port 5005, or the service's debug port, can attach a debugger and run code in the service. With `preset_deployment.sh -p all`, the debug ports get external addresses too. Keep `-p min` anywhere but a private cluster.

| Service | Kubernetes service | Local port (`dev`) | Database server | Database |
|---|---|---|---|---|
| `clients` | `clients-svc:81` | 8081 | MySQL | `dt_books_clients` |
| `books` | `books-svc:82` | 8082 | PostgreSQL | `dt_books_books` |
| `carts` | `carts-svc:83` | 8083 | MySQL | `dt_books_carts` |
| `storage` | `storage-svc:84` | 8084 | PostgreSQL | `dt_books_storage` |
| `orders` | `orders-svc:85` | 8085 | PostgreSQL | `dt_books_orders` |
| `payments` | `payments-svc:86` | 8086 | MySQL | `dt_books_payments` |
| `dynapay` | `dynapay-svc:87` | 8087 | MySQL | `dt_books_dynapays` |
| `ratings` | `ratings-svc:88` | 8088 | MySQL | `dt_books_ratings` |
| `ingest` | `ingest-svc:89` | 8089 | PostgreSQL | `dt_books_ingest` |
| web app | `web-svc:90` | 4200 (`ng serve`) | — | — |

The database names are set per service in its manifest (`DT_MYSQL_DBNAME` or `DT_PG_DBNAME`) and created by the database images' init scripts.

## Each service

| Service | Owns | Calls | Called by |
|---|---|---|---|
| `clients` | Clients, unique by email address. | — | `carts`, `orders`, `ingest`, web app |
| `books` | The catalogue, unique by ISBN, and whether each book is vendible (`published`). | — | `carts`, `storage`, `orders`, `ingest`, web app |
| `carts` | One line per client and book. | `books`, `clients` | `ingest`, web app |
| `storage` | One stock line per ISBN. | `books` | `orders`, `ingest`, web app |
| `orders` | One order per client and book, and the purchase flow. | `books`, `clients`, `storage`, `payments` | `ratings`, `ingest`, web app |
| `payments` | Nothing; forwards payments. | `dynapay` | `orders` |
| `dynapay` | Nothing; approves or declines. | AWS Lambda, optionally | `payments` |
| `ratings` | One rating from 1 to 5 per client and book. | `orders` | `ingest`, web app |
| `ingest` | The load generator and the web app's settings records. | every other service | web app |

## The purchase flow

Paying for an order (`POST /api/v1/orders/submit`, or `PUT` with `completed` turning `true`) runs in `orders`:

1. Check the client with `clients`, and the book with `books`: it must exist and be vendible.
2. Check `storage` has the quantity.
3. Compare prices: a catalogue price above the order's refuses the purchase (`403`); a lower one is taken.
4. Take the copies out: `POST storage/sell-book`.
5. Pay: `POST payments/payment`, which calls `POST dynapay/dynapay`. If the payment fails, return the copies (`POST storage/ingest-book`) and refuse (`403`).
6. Save the order as paid.

Cancelling a paid order returns the copies to `storage` and saves it as not paid. No refund is sent to `payments`.

## The load generator

`ingest` runs the generator on a background thread. Each round:

1. Deletes orders, carts and stock through each service's `delete-all`, and books and clients too when the round needs more of them than it has.
2. Creates books and clients (when deleted), then cart lines, stock, orders, and pays for a share of the orders.
3. Adds ratings for random pairs of client and book. `ratings` refuses each one whose client has no paid order for the book, and keeps the ratings of earlier rounds.

With `continuousLoad`, rounds repeat until stopped. The generator keeps the ISBNs, email addresses and orders it created in memory, so after a restart of `ingest` it pays only orders it placed since.

The `ingest` pod also runs a helper container that, about 6 minutes after the pod starts, deletes all shop data except ratings and, about 6 minutes later, starts endless generation; see [Run the load generator](../../guides/load-generator.md#when-bookstore-starts-the-generator-itself).

`GET /api/v1/version` on `ingest` collects every service's version in parallel, with a timeout, and lists a service that doesn't answer with the error as its status.
