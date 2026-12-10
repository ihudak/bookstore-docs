---
title: How Bookstore works
description: The services that make up Bookstore, how they call each other, and how an order travels through them.
type: explanation
order: 20
changelog:
  - 2026-12-10 Redrew the diagram of service calls so it stays sharp at any size.
  - "2026-12-09 Corrected which services ratings calls: it now checks with orders that the client has a paid order for the book, rather than checking books and clients."
---

Bookstore is a set of independent services. Each one owns its own data and its own REST API, and they cooperate by calling each other over HTTP.

## The services

| Service | What it owns | Database |
|---|---|---|
| `books` | The catalogue: ISBN, title, author, language, price, and whether a book is vendible | PostgreSQL |
| `clients` | Client records: first name, last name, email | MySQL |
| `carts` | Carts: which client wants how many copies of which book | MySQL |
| `storage` | Stock: how many copies of each ISBN are available | PostgreSQL |
| `orders` | Orders, both not yet paid and paid | PostgreSQL |
| `ratings` | Ratings in whole stars from 1 to 5, one per client and book, given only by a client with a paid order for the book. An optional comment is kept for the shop's operators. | MySQL |
| `payments` | Takes payments for orders and forwards them to DynaPay | MySQL |
| `dynapay` | DynaPay, the simulated payment provider, and its bank-information check | MySQL |
| `ingest` | The load generator and its settings | PostgreSQL |

## Who calls whom

![Service calls: the web app calls ratings, carts, books, clients, storage, and orders; carts calls books and clients; ratings calls orders; orders calls books, clients, storage, and payments; payments calls DynaPay, which calls the bank-information check](../assets/bookstore-services.svg)

The diagram still shows `ratings` calling `books` and `clients`; `ratings` calls only `orders`.

- The **web app** calls `books`, `clients`, `carts`, `storage`, `orders`, `ratings`, and `ingest` directly.
- **`carts`** checks with `books` that the book exists and with `clients` that the client exists before saving anything.
- **`ratings`** asks `orders` whether the email address given holds a paid order for the book, and saves a rating only then. It doesn't call `books` or `clients`.
- **`orders`** is the busiest caller: it checks the book with `books`, the client with `clients`, and the stock with `storage`. It also sends payment requests to `payments`.
- **`payments`** forwards each payment to **`dynapay`**, which checks the payer's bank information, either with an AWS Lambda function or with a built-in random check.

Every service finds the others through addresses set in its environment, so the same services run on a laptop or in Kubernetes.

## How a request reaches a service

In Kubernetes, one ingress serves everything from a single host name. The web app is at the root (`/`), and each service is under `/api/<service>/`: the ingress removes that prefix and forwards the rest. A request to `http://<host>/api/books/api/v1/books` therefore reaches the `books` service as `/api/v1/books`.

## How an order travels

1. **Order.** A client orders a number of copies of a book. `orders` checks that the book exists and is vendible, that the client exists and that `storage` holds enough copies. The order is saved as not paid, at the book's current price.
2. **Submit.** Submitting the order takes the copies from `storage` and pays for them through `payments` and DynaPay. If the price has risen since the order was placed, the purchase is refused; if it has fallen, the order takes the lower price.
3. **Payment declined.** If the payment does not go through, the copies go back to `storage` and the order stays not paid.
4. **Cancel.** Cancelling a paid order returns its copies to `storage` and marks it not paid again.
5. **Rate.** Once an order is paid, its client can rate the book; `ratings` checks the paid order with `orders`. After the order is cancelled, the rating stays and keeps counting, but the client can't change it until the order is paid again. See [Manage ratings](../guides/ratings.md).

A client has at most one order per book: ordering the same book again updates that order.

## The load generator

The `ingest` service plays the part of many shoppers at once. It creates books, clients, and stock. It also fills carts, places and pays for orders, and posts ratings. It does all of this through the same APIs the web app uses. Most of its ratings are refused, because it pairs a client and a book at random and a rating needs a paid order for the book. It starts by itself about 12 minutes after its pod starts, and keeps going until stopped. That traffic is what makes Bookstore worth observing.

## Observability

Each service runs from a container image that can start it with Dynatrace OneAgent, with the OpenTelemetry Java agent, or with no agent at all. The choice is made per service at deployment time; see [Integrations](../integrations/index.md).
